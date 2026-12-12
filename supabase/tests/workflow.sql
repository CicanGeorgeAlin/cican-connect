\set ON_ERROR_STOP on
-- CI rerun marker: exercise the corrected migration from the current main branch.
-- Run after migrations 0001 and 0002 in the disposable test database.
INSERT INTO auth.users(id,email) VALUES
 ('00000000-0000-4000-8000-000000000001','applicant-a@example.invalid'),
 ('00000000-0000-4000-8000-000000000002','applicant-b@example.invalid'),
 ('00000000-0000-4000-8000-000000000003','reviewer@example.invalid')
ON CONFLICT DO NOTHING;

CREATE TEMP TABLE test_application_ids (kind text PRIMARY KEY, application_id uuid NOT NULL);
GRANT SELECT, INSERT ON test_application_ids TO authenticated;

-- Anonymous clients cannot execute the application RPC.
SET ROLE anon;
DO $$
BEGIN
  BEGIN
    PERFORM public.submit_provider_application('Demo','sole_trader','Owner','anon@example.invalid','privacy-v1','terms-v1',true);
    RAISE EXCEPTION 'FAIL: anonymous submission unexpectedly succeeded';
  EXCEPTION WHEN insufficient_privilege THEN
    RAISE NOTICE 'PASS: anonymous submission execute denied';
  END;
END $$;
RESET ROLE;

-- Applicant A can submit through the authenticated RPC.
SET request.jwt.claim.sub = '00000000-0000-4000-8000-000000000001';
SET ROLE authenticated;
INSERT INTO test_application_ids
SELECT 'a', public.submit_provider_application(
  'Synthetic Demo Cleaning','sole_trader','Owner','a@example.invalid','privacy-v1','terms-v1',true
);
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
INSERT INTO private.reviewer_roles(user_id,role)
VALUES ('00000000-0000-4000-8000-000000000003','reviewer');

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

SELECT 'CICAN CONNECT PostgreSQL integration checks passed.' AS result;
