\set ON_ERROR_STOP on
-- CI rerun marker: exercise the corrected migration from the current main branch.
-- Run after migrations 0001 and 0002 in the disposable test database.
INSERT INTO auth.users(id,email) VALUES
 ('00000000-0000-4000-8000-000000000001','applicant-a@example.invalid'),
 ('00000000-0000-4000-8000-000000000002','applicant-b@example.invalid'),
 ('00000000-0000-4000-8000-000000000003','reviewer@example.invalid'),
 ('00000000-0000-4000-8000-000000000004','admin@example.invalid'),
 ('00000000-0000-4000-8000-000000000005','reviewer-two@example.invalid'),
 ('00000000-0000-4000-8000-000000000006','senior-moderator-two@example.invalid'),
 ('00000000-0000-4000-8000-000000000007','reviewer-expiry@example.invalid')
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
    PERFORM 1 FROM private.reviewer_conflicts;
    RAISE EXCEPTION 'FAIL: service role directly read reviewer conflicts';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read reviewer conflicts';
  END;
  BEGIN
    PERFORM 1 FROM private.application_review_controls;
    RAISE EXCEPTION 'FAIL: service role directly read independent review controls';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read independent review controls';
  END;
  BEGIN
    PERFORM 1 FROM private.application_review_control_events;
    RAISE EXCEPTION 'FAIL: service role directly read independent review configuration audit';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read independent review configuration audit';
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

RESET request.jwt.claim.sub;

-- Bootstrap senior moderators only through the trusted database-owner path.
INSERT INTO private.reviewer_roles(user_id,role,assigned_by) VALUES
 ('00000000-0000-4000-8000-000000000004','senior_moderator',NULL),
 ('00000000-0000-4000-8000-000000000006','senior_moderator',NULL);

DO $$
DECLARE v_count integer; v_actor uuid; v_source text;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000004'
    AND event_type='role_assigned' AND new_role='senior_moderator';
  SELECT actor_id,actor_identity_source INTO v_actor,v_source
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000004'
    AND event_type='role_assigned' AND new_role='senior_moderator';
  IF v_count <> 1 OR v_actor IS NOT NULL OR v_source <> 'database_owner_session_unattributed' THEN
    RAISE EXCEPTION 'FAIL: owner bootstrap falsely attributes a human actor';
  END IF;
  RAISE NOTICE 'PASS: database-owner role bootstrap is explicitly marked unattributed';
END $$;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.assign_reviewer_role('00000000-0000-4000-8000-000000000003');
SELECT public.assign_reviewer_role('00000000-0000-4000-8000-000000000005');
RESET ROLE;

DO $$
DECLARE v_count integer; v_actor uuid; v_source text; v_session text;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_assigned' AND new_role='reviewer';
  SELECT actor_id,actor_identity_source,database_session_user INTO v_actor,v_source,v_session
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_assigned' AND new_role='reviewer';
  IF v_count <> 1 OR v_actor <> '00000000-0000-4000-8000-000000000004'
     OR v_source <> 'authenticated_user' OR v_session <> session_user THEN
    RAISE EXCEPTION 'FAIL: reviewer grant audit does not identify the authenticated actor';
  END IF;
  RAISE NOTICE 'PASS: reviewer grant audit records the authenticated senior moderator';
END $$;

-- Grant a reviewer role with a bounded lifetime.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.assign_reviewer_role('00000000-0000-4000-8000-000000000007',now()+interval '30 days');
RESET ROLE;

DO $$
DECLARE v_expiry timestamptz; v_status text;
BEGIN
  SELECT expires_at,access_status INTO v_expiry,v_status
  FROM private.reviewer_roles WHERE user_id='00000000-0000-4000-8000-000000000007';
  IF v_expiry IS NULL OR v_expiry <= now() OR v_status <> 'active' THEN
    RAISE EXCEPTION 'FAIL: reviewer expiry was not stored';
  END IF;
  RAISE NOTICE 'PASS: reviewer access can be granted with an expiry date';
END $$;

-- Suspension immediately removes permissions but retains the role and history.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.suspend_reviewer_role('00000000-0000-4000-8000-000000000003','temporary_review_pause');
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  BEGIN
    PERFORM public.review_provider_application(v_id,'under_review','suspended_attempt','policy-v1');
    RAISE EXCEPTION 'FAIL: suspended reviewer retained decision access';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Reviewer permission required' THEN
      RAISE NOTICE 'PASS: suspended reviewer cannot review applications';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.declare_reviewer_conflict(v_id,'other');
    RAISE EXCEPTION 'FAIL: suspended reviewer declared a conflict';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Reviewer permission required' THEN
      RAISE NOTICE 'PASS: suspended reviewer cannot declare reviewer conflicts';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

-- Only an active senior moderator can reinstate the reviewer.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.reinstate_reviewer_role('00000000-0000-4000-8000-000000000003','review_pause_resolved');
RESET ROLE;

DO $$
DECLARE v_status text; v_events integer;
BEGIN
  SELECT access_status INTO v_status FROM private.reviewer_roles
  WHERE user_id='00000000-0000-4000-8000-000000000003';
  SELECT count(*) INTO v_events FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_status_changed';
  IF v_status <> 'active' OR v_events < 2 THEN
    RAISE EXCEPTION 'FAIL: reviewer suspension/reinstatement lifecycle not audited';
  END IF;
  RAISE NOTICE 'PASS: reviewer suspension and reinstatement are audited';
END $$;

-- Expired roles remain in the audit history but no longer authorise actions.
RESET request.jwt.claim.sub;
UPDATE private.reviewer_roles SET expires_at=now()-interval '1 minute'
WHERE user_id='00000000-0000-4000-8000-000000000007';

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000007';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  BEGIN
    PERFORM public.review_provider_application(v_id,'under_review','expired_attempt','policy-v1');
    RAISE EXCEPTION 'FAIL: expired reviewer retained decision access';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Reviewer permission required' THEN
      RAISE NOTICE 'PASS: expired reviewer cannot review applications';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.declare_reviewer_conflict(v_id,'other');
    RAISE EXCEPTION 'FAIL: expired reviewer declared a conflict';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Reviewer permission required' THEN
      RAISE NOTICE 'PASS: expired reviewer cannot declare reviewer conflicts';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

DO $$
DECLARE v_actor uuid; v_source text; v_previous timestamptz; v_next timestamptz;
BEGIN
  SELECT actor_id,actor_identity_source,previous_expires_at,new_expires_at
  INTO v_actor,v_source,v_previous,v_next
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000007'
    AND event_type='role_status_changed'
  ORDER BY occurred_at DESC LIMIT 1;
  IF v_actor IS NOT NULL OR v_source <> 'database_owner_session_unattributed'
     OR v_previous IS NULL OR v_next >= now() THEN
    RAISE EXCEPTION 'FAIL: reviewer expiry audit does not preserve unattributed actor and timestamps';
  END IF;
  RAISE NOTICE 'PASS: reviewer expiry is audited without inventing a human actor';
END $$;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.assign_reviewer_role('00000000-0000-4000-8000-000000000001');
    RAISE EXCEPTION 'FAIL: ordinary reviewer assigned another reviewer';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator permission required' THEN
      RAISE NOTICE 'PASS: ordinary reviewer cannot assign reviewer roles';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.revoke_reviewer_role('00000000-0000-4000-8000-000000000005');
    RAISE EXCEPTION 'FAIL: ordinary reviewer revoked another reviewer';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator permission required' THEN
      RAISE NOTICE 'PASS: ordinary reviewer cannot revoke reviewer roles';
    ELSE RAISE; END IF;
  END;
  BEGIN
    UPDATE private.reviewer_roles SET role='senior_moderator'
    WHERE user_id='00000000-0000-4000-8000-000000000003';
    RAISE EXCEPTION 'FAIL: ordinary reviewer directly promoted themselves';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: ordinary reviewer cannot directly change role table';
  END;
  BEGIN
    DELETE FROM private.reviewer_roles
    WHERE user_id='00000000-0000-4000-8000-000000000005';
    RAISE EXCEPTION 'FAIL: ordinary reviewer directly revoked another role';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: ordinary reviewer cannot directly delete role records';
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.assign_reviewer_role('00000000-0000-4000-8000-000000000004');
    RAISE EXCEPTION 'FAIL: senior moderator self-assigned reviewer role';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'A senior moderator cannot assign reviewer access to themselves' THEN
      RAISE NOTICE 'PASS: senior moderator self-assignment denied';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.revoke_reviewer_role('00000000-0000-4000-8000-000000000004');
    RAISE EXCEPTION 'FAIL: senior moderator revoked their own access';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'A senior moderator cannot revoke their own access' THEN
      RAISE NOTICE 'PASS: senior moderator self-revocation denied';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.revoke_reviewer_role('00000000-0000-4000-8000-000000000006');
    RAISE EXCEPTION 'FAIL: senior moderator revoked another senior moderator';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator roles are managed through founder-controlled database-owner process' THEN
      RAISE NOTICE 'PASS: senior moderator role cannot be revoked through reviewer RPC';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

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

-- Reviewers may triage cases but cannot make final decisions on ordinary applications.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='a';
  v_status := public.review_provider_application(v_id,'under_review','initial_check','policy-v1');
  IF v_status <> 'under_review' THEN RAISE EXCEPTION 'FAIL: unexpected review status %',v_status; END IF;
  RAISE NOTICE 'PASS: authorised reviewer changed application status';
  BEGIN
    PERFORM public.review_provider_application(v_id,'approved_limited','reviewer_final_approval','policy-v1');
    RAISE EXCEPTION 'FAIL: reviewer finalised an unflagged approval';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator permission required for final decisions' THEN
      RAISE NOTICE 'PASS: reviewer cannot make final approval';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.review_provider_application(v_id,'declined','reviewer_final_decline','policy-v1');
    RAISE EXCEPTION 'FAIL: reviewer finalised a decline';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator permission required for final decisions' THEN
      RAISE NOTICE 'PASS: reviewer cannot make final refusal';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'moderator-final', public.submit_provider_application(
  'Synthetic Moderator Decision Case','sole_trader','Owner','moderator-final@example.invalid','privacy-v1','terms-v1',true,true,true);
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='moderator-final';
  v_status := public.review_provider_application(v_id,'approved_limited','moderator_approval','policy-v1');
  IF v_status <> 'approved_limited' THEN RAISE EXCEPTION 'FAIL: senior moderator final approval failed'; END IF;
  RAISE NOTICE 'PASS: senior moderator can make final application decision';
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

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='b';
  v_status := public.review_provider_application(v_id,'declined','synthetic_decline','policy-v1');
  IF v_status <> 'declined' THEN RAISE EXCEPTION 'FAIL: senior moderator final decision was not recorded'; END IF;
  RAISE NOTICE 'PASS: senior moderator can record a final refusal';
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='b';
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

-- The second ordinary reviewer was granted by senior moderator through the RPC above.

-- Create an application on which Reviewer One declares a conflict.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'conflict', public.submit_provider_application(
  'Synthetic Conflict Case','sole_trader','Owner','conflict@example.invalid','privacy-v1','terms-v1',true,true,true);
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='conflict';
  PERFORM public.declare_reviewer_conflict(v_id,'family_relationship');
  BEGIN
    PERFORM public.review_provider_application(v_id,'under_review','conflict_attempt','policy-v1');
    RAISE EXCEPTION 'FAIL: reviewer with declared conflict acted on application';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Declared conflict of interest; reviewer cannot act on this application' THEN
      RAISE NOTICE 'PASS: declared conflict blocks reviewer action';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- A different reviewer may act on the conflicted reviewer's case.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000005';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='conflict';
  v_status := public.review_provider_application(v_id,'under_review','independent_reviewer','policy-v1');
  IF v_status <> 'under_review' THEN RAISE EXCEPTION 'FAIL: unconflicted reviewer could not proceed'; END IF;
  RAISE NOTICE 'PASS: a different unconflicted reviewer can act';
END $$;
RESET ROLE;

-- Create an application that the database owner explicitly marks for two-person approval.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'independent', public.submit_provider_application(
  'Synthetic Independent Approval Case','sole_trader','Owner','independent@example.invalid','privacy-v1','terms-v1',true,true,true);
RESET ROLE;

-- Ordinary reviewers cannot impose an independent-review requirement.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000005';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='independent';
  BEGIN
    PERFORM public.require_independent_application_review(v_id,'founder_or_family_connection');
    RAISE EXCEPTION 'FAIL: ordinary reviewer configured independent review';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator permission required' THEN
      RAISE NOTICE 'PASS: independent-review configuration requires senior moderator';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

-- A senior moderator configures the requirement through the authenticated RPC.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.require_independent_application_review(
  (SELECT application_id FROM test_application_ids WHERE kind='independent'),
  'founder_or_family_connection'
);
RESET ROLE;

DO $$
DECLARE
  v_count integer;
  v_reason text;
  v_configured_by uuid;
  v_actor uuid;
  v_source text;
BEGIN
  SELECT count(*) INTO v_count
  FROM private.application_review_control_events
  WHERE application_id=(SELECT application_id FROM test_application_ids WHERE kind='independent');
  SELECT requirement_reason_code,configured_by,actor_id,actor_identity_source
    INTO v_reason,v_configured_by,v_actor,v_source
  FROM private.application_review_control_events
  WHERE application_id=(SELECT application_id FROM test_application_ids WHERE kind='independent');
  IF v_count <> 1 OR v_reason <> 'founder_or_family_connection'
     OR v_configured_by <> '00000000-0000-4000-8000-000000000004'
     OR v_actor <> '00000000-0000-4000-8000-000000000004'
     OR v_source <> 'authenticated_user' THEN
    RAISE EXCEPTION 'FAIL: independent-review configuration actor audit missing';
  END IF;
  RAISE NOTICE 'PASS: independent-review configuration records authenticated senior moderator';
END $$;

-- A database-owner session cannot forge a human identity through configured_by.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'owner-config', public.submit_provider_application(
  'Synthetic Owner Config Audit Case','sole_trader','Owner','owner-config@example.invalid','privacy-v1','terms-v1',true,true,true);
RESET ROLE;
RESET request.jwt.claim.sub;

INSERT INTO private.application_review_controls(
  application_id,requires_independent_approval,requirement_reason_code,configured_by
)
SELECT application_id,true,'manual_owner_test','00000000-0000-4000-8000-000000000004'
FROM test_application_ids WHERE kind='owner-config';

DO $$
DECLARE v_configured_by uuid; v_actor uuid; v_source text;
BEGIN
  SELECT configured_by,actor_id,actor_identity_source
    INTO v_configured_by,v_actor,v_source
  FROM private.application_review_control_events
  WHERE application_id=(SELECT application_id FROM test_application_ids WHERE kind='owner-config');
  IF v_configured_by IS NOT NULL OR v_actor IS NOT NULL
     OR v_source <> 'database_owner_session_unattributed' THEN
    RAISE EXCEPTION 'FAIL: database-owner supplied UUID was treated as authenticated actor';
  END IF;
  RAISE NOTICE 'PASS: database-owner supplied actor UUID is not trusted';
END $$;

-- First senior moderator records a provisional approval; application is not finally approved.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='independent';
  v_status := public.review_provider_application(v_id,'approved_limited','first_review_pass','policy-v1');
  IF v_status <> 'pending_independent_review' THEN
    RAISE EXCEPTION 'FAIL: first approval did not require independent review';
  END IF;
  RAISE NOTICE 'PASS: first approval is held pending independent review';
  BEGIN
    PERFORM public.review_provider_application(v_id,'approved_limited','same_reviewer_second_pass','policy-v1');
    RAISE EXCEPTION 'FAIL: first reviewer completed their own second approval';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Second independent reviewer required' THEN
      RAISE NOTICE 'PASS: first reviewer cannot provide second approval';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
RESET ROLE;

-- The trusted database-owner path cannot silently remove the independent-review gate after first approval.
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='independent';
  BEGIN
    UPDATE private.application_review_controls
    SET requires_independent_approval=false
    WHERE application_id=v_id;
    RAISE EXCEPTION 'FAIL: independent review requirement changed after first approval';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Independent review requirement is locked after first approval' THEN
      RAISE NOTICE 'PASS: independent review requirement is locked after first approval';
    ELSE
      RAISE;
    END IF;
  END;
END $$;

-- A second ordinary reviewer cannot make the final decision.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000005';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='independent';
  BEGIN
    PERFORM public.review_provider_application(v_id,'approved_limited','reviewer_second_pass','policy-v1');
    RAISE EXCEPTION 'FAIL: ordinary reviewer finalised independent approval';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Senior moderator permission required for final decisions' THEN
      RAISE NOTICE 'PASS: second-review final decision is reserved to a senior moderator';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000006';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='independent';
  v_status := public.review_provider_application(v_id,'approved_limited','second_review_pass','policy-v1');
  IF v_status <> 'approved_limited' THEN RAISE EXCEPTION 'FAIL: second senior moderator did not finalise approval'; END IF;
  RAISE NOTICE 'PASS: distinct senior moderator completed final approval';
END $$;
RESET ROLE;

DO $$
DECLARE v_first uuid; v_second uuid; v_status text;
BEGIN
  SELECT first_approver_id,second_approver_id INTO v_first,v_second
  FROM private.application_review_controls
  WHERE application_id=(SELECT application_id FROM test_application_ids WHERE kind='independent');
  SELECT application_status INTO v_status FROM private.provider_applications
  WHERE id=(SELECT application_id FROM test_application_ids WHERE kind='independent');
  IF v_first IS NULL OR v_second IS NULL OR v_first = v_second OR v_status <> 'approved_limited' THEN
    RAISE EXCEPTION 'FAIL: independent approval identities/status not persisted correctly';
  END IF;
  RAISE NOTICE 'PASS: two distinct reviewer identities are stored for final approval';
END $$;

-- An applicant may still withdraw while a second reviewer is pending.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'withdraw-pending', public.submit_provider_application(
  'Synthetic Pending Withdrawal Case','sole_trader','Owner','pending-withdraw@example.invalid','privacy-v1','terms-v1',true,true,true);
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.require_independent_application_review(
  (SELECT application_id FROM test_application_ids WHERE kind='withdraw-pending'),
  'founder_or_family_connection'
);
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000003';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='withdraw-pending';
  v_status := public.review_provider_application(v_id,'approved_limited','first_pass','policy-v1');
  IF v_status <> 'pending_independent_review' THEN RAISE EXCEPTION 'FAIL: expected pending independent review'; END IF;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
DECLARE v_id uuid; v_status text;
BEGIN
  SELECT application_id INTO v_id FROM test_application_ids WHERE kind='withdraw-pending';
  v_status := public.withdraw_provider_application(v_id);
  IF v_status <> 'withdrawn' THEN RAISE EXCEPTION 'FAIL: applicant could not withdraw pending independent review'; END IF;
  RAISE NOTICE 'PASS: applicant can withdraw while independent review is pending';
END $$;
RESET ROLE;

DO $$
BEGIN
  BEGIN
    UPDATE private.application_review_control_events SET requirement_reason_code='tampered';
    RAISE EXCEPTION 'FAIL: independent review config audit update unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'application_review_control_events are append-only' THEN
      RAISE NOTICE 'PASS: independent review configuration audit update rejected';
    ELSE RAISE; END IF;
  END;
  BEGIN
    DELETE FROM private.application_review_control_events;
    RAISE EXCEPTION 'FAIL: independent review config audit delete unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'application_review_control_events are append-only' THEN
      RAISE NOTICE 'PASS: independent review configuration audit delete rejected';
    ELSE RAISE; END IF;
  END;
END $$;

RESET request.jwt.claim.sub;

-- Founder/database-owner promotion and revocation are explicitly unattributed.
UPDATE private.reviewer_roles SET role='senior_moderator'
WHERE user_id='00000000-0000-4000-8000-000000000003';
DO $$
DECLARE v_count integer; v_actor uuid; v_source text;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_updated' AND previous_role='reviewer' AND new_role='senior_moderator';
  SELECT actor_id,actor_identity_source INTO v_actor,v_source
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_updated' AND previous_role='reviewer' AND new_role='senior_moderator';
  IF v_count <> 1 OR v_actor IS NOT NULL OR v_source <> 'database_owner_session_unattributed' THEN
    RAISE EXCEPTION 'FAIL: owner promotion was falsely attributed';
  END IF;
  RAISE NOTICE 'PASS: owner promotion is recorded as unattributed';
END $$;

DELETE FROM private.reviewer_roles
WHERE user_id='00000000-0000-4000-8000-000000000003';
DO $$
DECLARE v_count integer; v_actor uuid; v_source text;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_revoked' AND previous_role='senior_moderator';
  SELECT actor_id,actor_identity_source INTO v_actor,v_source
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000003'
    AND event_type='role_revoked' AND previous_role='senior_moderator';
  IF v_count <> 1 OR v_actor IS NOT NULL OR v_source <> 'database_owner_session_unattributed' THEN
    RAISE EXCEPTION 'FAIL: owner revocation was falsely attributed';
  END IF;
  RAISE NOTICE 'PASS: owner revocation is recorded as unattributed';
END $$;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000004';
SET ROLE authenticated;
SELECT public.revoke_reviewer_role('00000000-0000-4000-8000-000000000005');
RESET ROLE;

DO $$
DECLARE v_count integer; v_actor uuid; v_source text;
BEGIN
  SELECT count(*) INTO v_count FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000005'
    AND event_type='role_revoked' AND previous_role='reviewer';
  SELECT actor_id,actor_identity_source INTO v_actor,v_source
  FROM private.reviewer_role_events
  WHERE subject_user_id='00000000-0000-4000-8000-000000000005'
    AND event_type='role_revoked' AND previous_role='reviewer';
  IF v_count <> 1 OR v_actor <> '00000000-0000-4000-8000-000000000004'
     OR v_source <> 'authenticated_user' THEN
    RAISE EXCEPTION 'FAIL: reviewer revocation audit actor missing';
  END IF;
  RAISE NOTICE 'PASS: senior moderator reviewer revocation is audited';
  BEGIN
    UPDATE private.reviewer_role_events SET event_type='role_assigned';
    RAISE EXCEPTION 'FAIL: reviewer role audit update unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'reviewer_role_events are append-only' THEN
      RAISE NOTICE 'PASS: reviewer role audit update rejected';
    ELSE RAISE; END IF;
  END;
  BEGIN
    DELETE FROM private.reviewer_role_events;
    RAISE EXCEPTION 'FAIL: reviewer role audit delete unexpectedly succeeded';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'reviewer_role_events are append-only' THEN
      RAISE NOTICE 'PASS: reviewer role audit delete rejected';
    ELSE RAISE; END IF;
  END;
END $$;

SELECT 'CICAN CONNECT PostgreSQL integration checks passed.' AS result;

-- Version-specific provider confirmation is private and is never publication approval.
CREATE TEMP TABLE test_business_ids (business_id uuid NOT NULL);
GRANT SELECT ON test_business_ids TO authenticated;
UPDATE private.provider_applications
SET application_status='approved_limited'
WHERE id=(SELECT application_id FROM test_application_ids WHERE kind='a');
INSERT INTO private.business_profiles(
  application_id,business_name,public_display_name,description,website_url
)
SELECT application_id,'Synthetic Demo Cleaning','Synthetic Demo Cleaning',
       'Synthetic test profile','https://example.invalid'
FROM test_application_ids WHERE kind='a'
RETURNING id;
INSERT INTO test_business_ids
SELECT id FROM private.business_profiles
WHERE application_id=(SELECT application_id FROM test_application_ids WHERE kind='a');

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
SELECT public.confirm_provider_profile_for_publication(
  (SELECT business_id FROM test_business_ids),1
);
RESET ROLE;

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM private.provider_publication_confirmations
    WHERE business_id=(SELECT business_id FROM test_business_ids)
      AND profile_version=1
      AND provider_user_id='00000000-0000-4000-8000-000000000001'
      AND confirmed_at IS NOT NULL
  ) THEN
    RAISE EXCEPTION 'FAIL: provider confirmation was not recorded for version one';
  END IF;
  RAISE NOTICE 'PASS: provider confirmation is privately bound to the exact profile version';
END $$;

-- A material public-field edit increments the version and invalidates old confirmation.
UPDATE private.business_profiles
SET public_display_name='Synthetic Demo Cleaning Updated'
WHERE id=(SELECT business_id FROM test_business_ids);

DO $$
DECLARE v_version integer;
BEGIN
  SELECT profile_version INTO v_version FROM private.business_profiles
  WHERE id=(SELECT business_id FROM test_business_ids);
  IF v_version <> 2 THEN
    RAISE EXCEPTION 'FAIL: material profile edit did not increment profile version';
  END IF;
  RAISE NOTICE 'PASS: material profile edit increments the version';
END $$;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.confirm_provider_profile_for_publication(
      (SELECT business_id FROM test_business_ids),1
    );
    RAISE EXCEPTION 'FAIL: stale profile version was accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Profile version has changed; review the current version' THEN
      RAISE NOTICE 'PASS: stale profile confirmation rejected';
    ELSE
      RAISE;
    END IF;
  END;
END $$;
SELECT public.confirm_provider_profile_for_publication(
  (SELECT business_id FROM test_business_ids),2
);
RESET ROLE;

DO $$
BEGIN
  IF (SELECT count(*) FROM private.provider_publication_confirmations
      WHERE business_id=(SELECT business_id FROM test_business_ids)) <> 2 THEN
    RAISE EXCEPTION 'FAIL: version-specific confirmation history not retained';
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.provider_directory
    WHERE display_name IN ('Synthetic Demo Cleaning','Synthetic Demo Cleaning Updated')
  ) THEN
    RAISE EXCEPTION 'FAIL: provider confirmation unexpectedly published a directory record';
  END IF;
  RAISE NOTICE 'PASS: confirmation history retained and no public profile auto-published';
END $$;
RESET request.jwt.claim.sub;

-- Provider-owned profile editing is version-checked, private and never publication.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.update_own_provider_profile(
      (SELECT business_id FROM test_business_ids),2,
      'Unauthorised Name','Unauthorised Display','No permission','https://example.invalid'
    );
    RAISE EXCEPTION 'FAIL: a different applicant edited this profile';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Provider profile not found' THEN
      RAISE NOTICE 'PASS: another applicant cannot edit the provider profile';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.update_own_provider_profile(
      (SELECT business_id FROM test_business_ids),1,
      'Synthetic Demo Cleaning','Synthetic Demo Cleaning Updated',
      'Updated synthetic profile','https://example.invalid'
    );
    RAISE EXCEPTION 'FAIL: stale profile version was accepted for editing';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Profile version has changed; reload before editing' THEN
      RAISE NOTICE 'PASS: stale profile version rejected for editing';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.update_own_provider_profile(
      (SELECT business_id FROM test_business_ids),2,
      'Synthetic Demo Cleaning','Synthetic Demo Cleaning Updated',
      'Updated synthetic profile','javascript:alert(1)'
    );
    RAISE EXCEPTION 'FAIL: non-HTTPS website was accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM = 'Website must be a valid HTTPS URL' THEN
      RAISE NOTICE 'PASS: non-HTTPS website rejected';
    ELSE RAISE; END IF;
  END;
END $$;

SELECT public.update_own_provider_profile(
  (SELECT business_id FROM test_business_ids),2,
  'Synthetic Demo Cleaning','Synthetic Demo Cleaning Updated',
  'Updated synthetic profile','https://example.invalid'
);
RESET ROLE;

DO $$
DECLARE v_version integer; v_actor uuid; v_fields jsonb;
BEGIN
  SELECT profile_version INTO v_version FROM private.business_profiles
  WHERE id=(SELECT business_id FROM test_business_ids);
  IF v_version <> 3 THEN
    RAISE EXCEPTION 'FAIL: provider edit did not increment profile version';
  END IF;
  SELECT actor_id,metadata_minimised->'changed_fields'
    INTO v_actor,v_fields
  FROM private.review_events
  WHERE entity_type='business_profile'
    AND entity_id=(SELECT business_id FROM test_business_ids)
    AND event_type='provider_profile_updated';
  IF v_actor <> '00000000-0000-4000-8000-000000000001'
     OR v_fields IS NULL OR NOT (v_fields ? 'description') THEN
    RAISE EXCEPTION 'FAIL: provider edit audit event missing actor or changed field names';
  END IF;
  IF EXISTS (
    SELECT 1 FROM public.provider_directory
    WHERE display_name='Synthetic Demo Cleaning Updated'
  ) THEN
    RAISE EXCEPTION 'FAIL: private profile edit unexpectedly published a directory record';
  END IF;
  RAISE NOTICE 'PASS: provider can edit own unpublished profile; version and audit updated; no publication occurred';
END $$;
RESET request.jwt.claim.sub;


-- Controlled Dublin service-area vocabulary accepts only the four documented local authorities.
DO $$
DECLARE v_business uuid := (SELECT business_id FROM test_business_ids);
BEGIN
  IF (SELECT count(*) FROM private.service_area_taxonomy WHERE is_active) <> 4 THEN
    RAISE EXCEPTION 'FAIL: expected four active controlled Dublin service areas';
  END IF;
  BEGIN
    INSERT INTO private.service_areas(business_id,area_id,area_type,approval_status)
    VALUES (v_business,'made_up_dublin_area','local_authority','pending');
    RAISE EXCEPTION 'FAIL: an unregistered service area was accepted';
  EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE 'PASS: unregistered service area rejected by controlled taxonomy';
  END;
  INSERT INTO private.service_areas(
    business_id,area_id,area_type,provider_confirmed_at,approval_status
  ) VALUES (
    v_business,'dublin_city','local_authority',now(),'pending'
  );
  IF NOT EXISTS (
    SELECT 1 FROM private.service_areas
    WHERE business_id=v_business AND area_id='dublin_city'
      AND approval_status='pending' AND provider_confirmed_at IS NOT NULL
  ) THEN
    RAISE EXCEPTION 'FAIL: controlled service area declaration was not retained as pending';
  END IF;
  RAISE NOTICE 'PASS: valid Dublin area is recorded as pending, not approved';
END $$;


-- Owner-managed service catalogue: controlled service IDs, version checks and pending-only declarations.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000002';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.save_own_service_offering(
      (SELECT business_id FROM test_business_ids),1,'domestic_cleaning',
      'Not my profile',null,'quote_required',null,null,null,null
    );
    RAISE EXCEPTION 'FAIL: another applicant edited this service catalogue';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM='Provider profile not found' THEN
      RAISE NOTICE 'PASS: cross-applicant service catalogue edit denied';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    PERFORM public.save_own_service_offering(
      (SELECT business_id FROM test_business_ids),1,'not_a_real_service',
      'Description',null,'quote_required',null,null,null,null
    );
    RAISE EXCEPTION 'FAIL: unregistered service taxonomy ID accepted';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM='Service is not in the active service taxonomy' THEN
      RAISE NOTICE 'PASS: unregistered service taxonomy ID rejected';
    ELSE RAISE; END IF;
  END;
  BEGIN
    PERFORM public.save_own_service_offering(
      (SELECT business_id FROM test_business_ids),1,'domestic_cleaning',
      'Description',null,'quote_required',25,'per visit',null,null
    );
    RAISE EXCEPTION 'FAIL: quote-required price accepted an amount';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM='Quote-required pricing must not include an amount or price unit' THEN
      RAISE NOTICE 'PASS: quote-required pricing rejects amount and unit';
    ELSE RAISE; END IF;
  END;
END $$;
SELECT public.save_own_service_offering(
  (SELECT business_id FROM test_business_ids),1,'domestic_cleaning',
  'Routine home cleaning by appointment.','Heavy restoration excluded.',
  'from',75,'per visit','Standard cleaning products and labour.','Materials beyond standard supplies excluded.'
);
RESET ROLE;

DO $$
DECLARE v_status text; v_version integer; v_amount numeric; v_actor uuid; v_audit_status text;
BEGIN
  SELECT approval_status,price_amount INTO v_status,v_amount
  FROM private.service_offerings
  WHERE business_id=(SELECT business_id FROM test_business_ids)
    AND taxonomy_service_id='domestic_cleaning';
  SELECT catalogue_version INTO v_version FROM private.business_profiles
  WHERE id=(SELECT business_id FROM test_business_ids);
  SELECT actor_id,metadata_minimised->>'approval_status' INTO v_actor,v_audit_status
  FROM private.review_events
  WHERE entity_type='service_offering'
    AND entity_id=(SELECT id FROM private.service_offerings
      WHERE business_id=(SELECT business_id FROM test_business_ids)
        AND taxonomy_service_id='domestic_cleaning')
    AND event_type='provider_service_offering_submitted';
  IF v_status<>'pending' OR v_amount<>75 OR v_version<>2
     OR v_actor<>'00000000-0000-4000-8000-000000000001'
     OR v_audit_status<>'pending' THEN
    RAISE EXCEPTION 'FAIL: service declaration, price, version or audit is incorrect';
  END IF;
  IF EXISTS (SELECT 1 FROM public.provider_directory
    WHERE display_name='Synthetic Demo Cleaning Updated') THEN
    RAISE EXCEPTION 'FAIL: service declaration auto-published a directory entry';
  END IF;
  RAISE NOTICE 'PASS: owner service declaration is private, pending, EUR-priced and audited';
END $$;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $test$
BEGIN
  BEGIN
    PERFORM public.set_own_service_area(
      (SELECT business_id FROM test_business_ids),2,'made_up_area',true
    );
    RAISE EXCEPTION 'FAIL: unregistered service area accepted through owner RPC';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM='Service area is not in the active area taxonomy' THEN
      RAISE NOTICE 'PASS: owner RPC rejects unregistered service area';
    ELSE RAISE; END IF;
  END;
END $test$;
SELECT public.set_own_service_area(
  (SELECT business_id FROM test_business_ids),2,'fingal',true
);
RESET ROLE;

DO $$
DECLARE v_status text; v_version integer;
BEGIN
  SELECT approval_status INTO v_status FROM private.service_areas
  WHERE business_id=(SELECT business_id FROM test_business_ids) AND area_id='fingal';
  SELECT catalogue_version INTO v_version FROM private.business_profiles
  WHERE id=(SELECT business_id FROM test_business_ids);
  IF v_status<>'pending' OR v_version<>3 THEN
    RAISE EXCEPTION 'FAIL: owner service-area declaration was not pending/versioned';
  END IF;
  RAISE NOTICE 'PASS: explicit Dublin area declaration remains pending and increments catalogue version';
END $$;

UPDATE private.service_area_taxonomy SET is_active=false WHERE area_id='fingal';
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
SELECT public.set_own_service_area(
  (SELECT business_id FROM test_business_ids),3,'fingal',false
);
DO $$
BEGIN
  BEGIN
    PERFORM public.set_own_service_area(
      (SELECT business_id FROM test_business_ids),3,'south_dublin',true
    );
    RAISE EXCEPTION 'FAIL: stale catalogue version accepted for area edit';
  EXCEPTION WHEN raise_exception THEN
    IF SQLERRM='Catalogue version has changed; reload before editing' THEN
      RAISE NOTICE 'PASS: stale catalogue version rejected for area edit';
    ELSE RAISE; END IF;
  END;
END $$;
RESET ROLE;

DO $$
DECLARE v_status text; v_version integer; v_event_count integer;
BEGIN
  SELECT approval_status INTO v_status FROM private.service_areas
  WHERE business_id=(SELECT business_id FROM test_business_ids) AND area_id='fingal';
  SELECT catalogue_version INTO v_version FROM private.business_profiles
  WHERE id=(SELECT business_id FROM test_business_ids);
  SELECT count(*) INTO v_event_count FROM private.review_events
  WHERE entity_type='service_area'
    AND event_type in ('provider_service_area_declared','provider_service_area_withdrawn');
  IF v_status<>'withdrawn' OR v_version<>4 OR v_event_count<>2 THEN
    RAISE EXCEPTION 'FAIL: area withdrawal, catalogue version or audit history incorrect';
  END IF;
  RAISE NOTICE 'PASS: service-area withdrawal is retained and audited';
END $$;
RESET request.jwt.claim.sub;


-- Catalogue tables remain inaccessible directly to browser and service roles.
SET ROLE service_role;
DO $$
BEGIN
  BEGIN
    PERFORM 1 FROM private.service_taxonomy;
    RAISE EXCEPTION 'FAIL: service role read private service taxonomy';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read private service taxonomy';
  END;
  BEGIN
    PERFORM 1 FROM private.service_offerings;
    RAISE EXCEPTION 'FAIL: service role read private service offerings';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: service role cannot read private service offerings';
  END;
END $$;
RESET ROLE;

SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
DO $$
BEGIN
  BEGIN
    INSERT INTO private.service_offerings(business_id,taxonomy_service_id,approval_status)
    VALUES ((SELECT business_id FROM test_business_ids),'handyman_small_repairs','approved');
    RAISE EXCEPTION 'FAIL: authenticated user directly wrote service offering';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: authenticated user cannot directly write service offerings';
  END;
END $$;
RESET ROLE;
RESET request.jwt.claim.sub;
