\set ON_ERROR_STOP on
-- CI rerun marker: exercise the corrected migration from the current main branch.
-- Run after migrations 0001 and 0002 in the disposable test database.
INSERT INTO auth.users(id,email) VALUES
 ('00000000-0000-4000-8000-000000000001','applicant-a@example.invalid'),
 ('00000000-0000-4000-8000-000000000002','applicant-b@example.invalid'),
 ('00000000-0000-4000-8000-000000000003','reviewer@example.invalid'),
 ('00000000-0000-4000-8000-000000000004','admin@example.invalid')
ON CONFLICT DO NOTHING;

-- Test-only active versions are seeded by the database owner, never by browser roles.
INSERT INTO private.active_application_documents(config_key,privacy_notice_version,provider_terms_version)
VALUES ('active','privacy-v1','terms-v1');
INSERT INTO private.active_review_policy(config_key,policy_version)
VALUES ('active','policy-v1');

CREATE TEMP TABLE test_application_ids (kind text PRIMARY KEY, application_id uuid NOT NULL);
GRANT SELECT, INSERT ON test_application_ids TO authenticated;

-- Anonymous clients cannot execute the application RPC.
SET ROLE anon;
DO $$
BEGIN
  BEGIN
    PERFORM public.submit_provider_application('Demo','sole_trader','Owner','anon@example.invalid','privacy-v1','terms-v1', true, true, true);
    RAISE EXCEPTION 'FAIL: anonymous submission unexpectedly succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: anonymous submission execute denied';
  END;
END $$;
RESET ROLE;

-- The service role has no direct access to private application data.
SET ROLE service_role;
DO $$
BEGIN
  BEGIN
    PERFORM 1 FROM private.provider_applications;
    RAISE EXCEPTION 'FAIL: service role directly read private applications';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role has no direct private-table access';
  END;
  BEGIN
    PERFORM 1 FROM private.reviewer_roles;
    RAISE EXCEPTION 'FAIL: service role directly read reviewer roles';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read reviewer assignments';
  END;
  BEGIN
    INSERT INTO private.reviewer_roles(user_id,role,assigned_by)
    VALUES ('00000000-0000-4000-8000-000000000003','reviewer','00000000-0000-4000-8000-000000000004');
    RAISE EXCEPTION 'FAIL: service role directly assigned reviewer role';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot assign reviewer roles';
  END;
  BEGIN
    PERFORM 1 FROM private.reviewer_role_events;
    RAISE EXCEPTION 'FAIL: service role directly read reviewer role audit';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read reviewer role audit';
  END;
  BEGIN
    INSERT INTO public.provider_directory(public_slug,display_name,provider_publication_confirmed_at)
    VALUES ('synthetic-service-forbidden','Must Not Publish',now());
    RAISE EXCEPTION 'FAIL: service role directly wrote public directory';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot directly write public directory';
  END;
END $$;
RESET ROLE;

-- Even the server service role cannot change the active legal-document versions.
SET ROLE service_role;
DO $$
BEGIN
  BEGIN
    UPDATE private.active_application_documents
    SET privacy_notice_version='attacker-v9'
    WHERE config_key='active';
    RAISE EXCEPTION 'FAIL: service role changed active document versions';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot alter active document versions';
  END;
END $$;
RESET ROLE;

-- A browser cannot submit using an old or invented document version.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.submit_provider_application(
      'Synthetic Wrong Version','sole_trader','Owner','wrong@example.invalid','privacy-old','terms-v1',true,true,true
    );
    RAISE EXCEPTION 'FAIL: submission accepted a non-current privacy notice version';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Privacy notice or provider terms version is not current' THEN
      RAISE NOTICE 'PASS: non-current document version rejected';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- Applicant A can submit through the authenticated RPC.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'a', public.submit_provider_application(
  'Synthetic Demo Cleaning','sole_trader','Owner','a@example.invalid','privacy-v1','terms-v1', true, true, true);
DO $$
BEGIN
  BEGIN
    PERFORM 1 FROM private.provider_applications;
    RAISE EXCEPTION 'FAIL: authenticated user read private applications';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: authenticated direct private-schema read denied';
  END;
END $$;
RESET ROLE;

-- Confirm the submission records the exact notice/terms versions and acknowledgement timestamps.
DO $$
DECLARE
  v_id uuid;
  v_notice_version text;
  v_terms_version text;
  v_notice_at timestamptz;
  v_terms_at timestamptz;
  v_accuracy_at timestamptz;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  SELECT privacy_notice_version, provider_terms_version,
         privacy_notice_acknowledged_at, provider_terms_accepted_at, accuracy_confirmed_at
    INTO v_notice_version, v_terms_version, v_notice_at, v_terms_at, v_accuracy_at
  FROM private.provider_applications WHERE id = v_id;
  IF v_notice_version <> 'privacy-v1' OR v_terms_version <> 'terms-v1'
     OR v_notice_at IS NULL OR v_terms_at IS NULL OR v_accuracy_at IS NULL THEN
    RAISE EXCEPTION 'FAIL: notice/terms versions or acknowledgement timestamps were not persisted';
  END IF;
  RAISE NOTICE 'PASS: application stores notice/terms versions and acknowledgement timestamps';
END $$;

-- Applicant B cannot withdraw Applicant A's application.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  BEGIN
    PERFORM public.withdraw_provider_application(v_id);
    RAISE EXCEPTION 'FAIL: applicant B withdrew applicant A application';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Application not found' THEN
      RAISE NOTICE 'PASS: cross-applicant withdrawal denied';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- A reviewer role is provisioned out-of-band by the database owner.
INSERT INTO private.reviewer_roles(user_id,role,assigned_by)
VALUES ('00000000-0000-4000-8000-000000000003','reviewer','00000000-0000-4000-8000-000000000004');

-- Assignment creates a private audit event with subject, role and session context.
DO $$
DECLARE v_count integer; v_actor uuid; v_session text;
BEGIN
  SELECT count(*) INTO v_count
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_assigned' AND new_role='reviewer';
  SELECT actor_id, database_session_user INTO v_actor, v_session
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_assigned' AND new_role='reviewer';
  IF v_count <> 1 OR v_actor <> '00000000-0000-4000-8000-000000000004' OR v_session <> session_user THEN
    RAISE EXCEPTION 'FAIL: reviewer assignment audit record missing or incomplete';
  END IF;
  RAISE NOTICE 'PASS: reviewer assignment is recorded with assigning actor and database session';
END $$;

-- A reviewer cannot stamp a decision with an outdated or invented policy version.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  BEGIN
    PERFORM public.review_provider_application(v_id,'under_review','old_policy_test','policy-old');
    RAISE EXCEPTION 'FAIL: reviewer used a non-current policy version';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Review policy version is not current' THEN
      RAISE NOTICE 'PASS: non-current review policy version rejected';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- Reviewer can move another person's application into review.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  v_status := public.review_provider_application(v_id,'under_review','initial_check','policy-v1');
  IF v_status <> 'under_review' THEN RAISE EXCEPTION 'FAIL: unexpected review status %',v_status; END IF;
  RAISE NOTICE 'PASS: authorised reviewer changed application status';
END $$;
RESET ROLE;

-- No automatic public listing is created by submission or review.
DO $$
DECLARE v_count integer;
BEGIN
  SELECT count(*) INTO v_count FROM public.provider_directory;
  IF v_count <> 0 THEN RAISE EXCEPTION 'FAIL: workflow unexpectedly published a provider'; END IF;
  RAISE NOTICE 'PASS: application workflow does not auto-publish';
END $$;

-- Audit mutation trigger rejects privileged update attempts.
DO $$
BEGIN
  BEGIN
    UPDATE private.review_events SET reason_code='tampered';
    RAISE EXCEPTION 'FAIL: audit mutation unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'review_events are append-only' THEN
      RAISE NOTICE 'PASS: audit update trigger rejects mutation';
    ELSE
      RAISE;
    END IF;
  END;
END $$;

-- Applicants cannot execute reviewer RPC without a reviewer role.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  BEGIN
    PERFORM public.review_provider_application(v_id,'needs_information','test','policy-v1');
    RAISE EXCEPTION 'FAIL: non-reviewer called review RPC';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Reviewer permission required' THEN
      RAISE NOTICE 'PASS: non-reviewer review RPC denied';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;


-- Applicant A may withdraw their own reviewable application.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  v_status := public.withdraw_provider_application(v_id);
  IF v_status <> 'withdrawn' THEN RAISE EXCEPTION 'FAIL: own withdrawal did not succeed'; END IF;
  RAISE NOTICE 'PASS: applicant can withdraw own reviewable application';
END $$;
RESET ROLE;

-- An applicant cannot submit without accuracy confirmation or valid consent versions.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.submit_provider_application(
      'Invalid Synthetic Business','sole_trader','Owner','b@example.invalid','privacy-v1','terms-v1', true, true, false);
    RAISE EXCEPTION 'FAIL: submission without accuracy confirmation succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Accuracy and authority confirmation is required' THEN
      RAISE NOTICE 'PASS: submission without accuracy confirmation denied';
    ELSE
      RAISE;
    END IF;
  END;
  BEGIN
    PERFORM public.submit_provider_application(
      'Invalid Synthetic Business','sole_trader','Owner','b@example.invalid','','terms-v1', true, true, true);
    RAISE EXCEPTION 'FAIL: submission without privacy version succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Current privacy notice and provider terms versions are required' THEN
      RAISE NOTICE 'PASS: submission without privacy notice version denied';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.submit_provider_application(
      'Invalid Synthetic Business','sole_trader','Owner','b@example.invalid','privacy-v1','terms-v1',false,true,true
    );
    RAISE EXCEPTION 'FAIL: submission without privacy notice acknowledgement succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Privacy notice acknowledgement is required' THEN
      RAISE NOTICE 'PASS: submission without privacy notice acknowledgement denied';
    ELSE
      RAISE;
    END IF;
  END;
  BEGIN
    PERFORM public.submit_provider_application(
      'Invalid Synthetic Business','sole_trader','Owner','b@example.invalid','privacy-v1','terms-v1',true,false,true
    );
    RAISE EXCEPTION 'FAIL: submission without provider terms acceptance succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Provider terms acceptance is required' THEN
      RAISE NOTICE 'PASS: submission without provider terms acceptance denied';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- The reviewer cannot review an application submitted by the same account.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'reviewer-own', public.submit_provider_application(
  'Synthetic Reviewer-Owned Business','sole_trader','Owner','reviewer@example.invalid','privacy-v1','terms-v1', true, true, true);
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='reviewer-own';
  BEGIN
    PERFORM public.review_provider_application(v_id,'under_review','self_test','policy-v1');
    RAISE EXCEPTION 'FAIL: reviewer reviewed own application';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM LIKE 'Independent review required%' THEN
      RAISE NOTICE 'PASS: reviewer cannot review own application';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- Reviewer cannot set arbitrary statuses or reopen a final decision.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='reviewer-own';
  BEGIN
    PERFORM public.review_provider_application(v_id,'published','invalid_status','policy-v1');
    RAISE EXCEPTION 'FAIL: invalid review status accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Invalid review status' THEN
      RAISE NOTICE 'PASS: arbitrary review status rejected';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- The public directory is readable by anonymous users but not writable.
SET ROLE anon;
DO $$
BEGIN
  PERFORM count(*) FROM public.provider_directory;
  RAISE NOTICE 'PASS: anonymous visitor can read public directory projection';
  BEGIN
    INSERT INTO public.provider_directory(public_slug,display_name,provider_publication_confirmed_at)
    VALUES ('synthetic-forbidden','Must Not Publish',now());
    RAISE EXCEPTION 'FAIL: anonymous visitor wrote to public directory';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: anonymous visitor cannot write public directory';
  END;
END $$;
RESET ROLE;


-- Authenticated users also cannot write to the curated public projection.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    INSERT INTO public.provider_directory(public_slug,display_name,provider_publication_confirmed_at)
    VALUES ('synthetic-auth-forbidden','Must Not Publish',now());
    RAISE EXCEPTION 'FAIL: authenticated visitor wrote to public directory';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: authenticated visitor cannot write public directory';
  END;
END $$;
RESET ROLE;

-- Create Applicant B's own application, then make a final reviewer decision.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'b', public.submit_provider_application(
  'Synthetic Applicant B Business','sole_trader','Owner','b@example.invalid','privacy-v1','terms-v1', true, true, true);
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='b';
  v_status := public.review_provider_application(v_id,'declined','synthetic_decline','policy-v1');
  IF v_status <> 'declined' THEN RAISE EXCEPTION 'FAIL: final decision was not recorded'; END IF;
  BEGIN
    PERFORM public.review_provider_application(v_id,'needs_information','attempt_reopen','policy-v1');
    RAISE EXCEPTION 'FAIL: final application decision was reopened';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Application is not in a reviewable state' THEN
      RAISE NOTICE 'PASS: final application decision cannot be reopened';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- An applicant cannot withdraw after a final decision.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='b';
  BEGIN
    PERFORM public.withdraw_provider_application(v_id);
    RAISE EXCEPTION 'FAIL: applicant withdrew after final decision';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Application cannot be withdrawn in its current state' THEN
      RAISE NOTICE 'PASS: withdrawal after final decision denied';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- Audit history rejects DELETE as well as UPDATE.
DO $$
BEGIN
  BEGIN
    DELETE FROM private.review_events;
    RAISE EXCEPTION 'FAIL: audit deletion unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'review_events are append-only' THEN
      RAISE NOTICE 'PASS: audit delete trigger rejects mutation';
    ELSE
      RAISE;
    END IF;
  END;
END $$;

-- Reviewer role changes and revocation are audited and the audit log is immutable.
UPDATE private.reviewer_roles
SET role='senior_moderator'
WHERE user_id='00000000-0000-4000-8000-000000000003';
DO $$
DECLARE v_count integer;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_updated' AND previous_role='reviewer' AND new_role='senior_moderator';
  IF v_count <> 1 THEN RAISE EXCEPTION 'FAIL: reviewer role change was not audited'; END IF;
  RAISE NOTICE 'PASS: reviewer role change is audited';
END $$;

DELETE FROM private.reviewer_roles
WHERE user_id='00000000-0000-4000-8000-000000000003';
DO $$
DECLARE v_count integer;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_revoked' AND previous_role='senior_moderator';
  IF v_count <> 1 THEN RAISE EXCEPTION 'FAIL: reviewer role revocation was not audited'; END IF;
  RAISE NOTICE 'PASS: reviewer role revocation is audited';
  BEGIN
    UPDATE private.reviewer_role_events SET event_type='role_assigned';
    RAISE EXCEPTION 'FAIL: reviewer role audit update unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'reviewer_role_events are append-only' THEN
      RAISE NOTICE 'PASS: reviewer role audit update rejected';
    ELSE
      RAISE;
    END IF;
  END;
  BEGIN
    DELETE FROM private.reviewer_role_events;
    RAISE EXCEPTION 'FAIL: reviewer role audit delete unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'reviewer_role_events are append-only' THEN
      RAISE NOTICE 'PASS: reviewer role audit delete rejected';
    ELSE
      RAISE;
    END IF;
  END;
END $$;

SELECT 'CICAN CONNECT PostgreSQL integration checks passed.' AS result;
