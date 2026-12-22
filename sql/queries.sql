-- =====================================================================
-- DBA Mini-Project – <Group ID> – queries.sql
-- Each query: a comment with the question it answers.
-- Q1–Q5: the 5 queries also written in relational algebra (Ch. 4).
-- Q6–Q10: outer join, GROUP BY / HAVING, subquery… (Ch. 5).
-- =====================================================================

  -- ============================================================
-- CHAPTER 4: Q1-Q5 (SQL + RELATIONAL ALGEBRA)
-- ============================================================

-- Q1. List all patients with their names, dates of birth and
--     blood types.
SELECT
    patient_id,
    full_name,
    date_of_birth,
    blood_type
FROM patient
ORDER BY patient_id;

-- Relational Algebra:
-- pi_{patient_id, full_name, date_of_birth, blood_type}(PATIENT)

-- Q2. Display all scans that are still pending.
SELECT
    scan_id,
    patient_id,
    modality,
    body_part,
    scan_date,
    status
FROM medical_scan
WHERE status = 'pending'
ORDER BY scan_date;

-- Relational Algebra:
-- pi_{scan_id, patient_id, modality, body_part, scan_date, status}
-- (sigma_{status = 'pending'}(MEDICAL_SCAN))


-- Q3. Display the names and specialties of all radiologists.
SELECT
    doctor_id,
    full_name,
    specialty
FROM doctor
WHERE role = 'radiologist'
ORDER BY doctor_id;

-- Relational Algebra:
-- pi_{doctor_id, full_name, specialty}
-- (sigma_{role = 'radiologist'}(DOCTOR))

-- Q4. Display each scan with the name of its patient.
SELECT
    s.scan_id,
    p.full_name AS patient_name,
    s.modality,
    s.body_part,
    s.scan_date
FROM medical_scan AS s
JOIN patient AS p
    ON p.patient_id = s.patient_id
ORDER BY s.scan_id;

-- Relational Algebra:
-- pi_{scan_id, full_name, modality, body_part, scan_date}
-- (MEDICAL_SCAN bowtie_{MEDICAL_SCAN.patient_id = PATIENT.patient_id} PATIENT)

-- Q5. Display every AI prediction with the name and version
--     of the AI model that produced it.
SELECT
    pr.prediction_id,
    pr.scan_id,
    m.model_name,
    m.version,
    pr.predicted_label,
    pr.confidence_score
FROM ai_prediction AS pr
JOIN ai_model AS m
    ON m.model_id = pr.model_id
ORDER BY pr.prediction_id;

-- Relational Algebra:
-- pi_{prediction_id, scan_id, model_name, version, predicted_label, confidence_score}
-- (AI_PREDICTION bowtie_{AI_PREDICTION.model_id = AI_MODEL.model_id} AI_MODEL)

-- ============================================================
-- CHAPTER 5: Q6-Q10
-- OUTER JOIN, GROUP BY, HAVING, AND SUBQUERIES
-- ============================================================

-- Q6. Show every patient and their scans.
--     Patients without scans would also appear because this is
--     a LEFT OUTER JOIN.
SELECT
    p.patient_id,
    p.full_name AS patient_name,
    s.scan_id,
    s.modality,
    s.body_part,
    s.scan_date
FROM patient AS p
LEFT JOIN medical_scan AS s
    ON s.patient_id = p.patient_id
ORDER BY p.patient_id, s.scan_id;

-- Q7. Find doctors who requested more than 3 scans.
--     Show the number of scans requested by each doctor.
SELECT
    d.doctor_id,
    d.full_name,
    d.role,
    COUNT(s.scan_id) AS scans_requested
FROM doctor AS d
JOIN medical_scan AS s
    ON s.doctor_id = d.doctor_id
GROUP BY
    d.doctor_id,
    d.full_name,
    d.role
HAVING COUNT(s.scan_id) > 3
ORDER BY scans_requested DESC, d.doctor_id;
-- With the supplied sample data, doctors 2, 3 and 4 satisfy
-- this condition.

-- Q8. For each AI model, show the number of predictions and
--     the average confidence score.
--     Models with zero predictions are included.
SELECT
    m.model_id,
    m.model_name,
    m.version,
    COUNT(pr.prediction_id) AS number_of_predictions,
    ROUND(AVG(pr.confidence_score), 4) AS average_confidence
FROM ai_model AS m
LEFT JOIN ai_prediction AS pr
    ON pr.model_id = m.model_id
GROUP BY
    m.model_id,
    m.model_name,
    m.version
ORDER BY m.model_id;

-- Q9. Find patients who have no medical scans.
--     NOT EXISTS checks that no related scan exists.
SELECT
    p.patient_id,
    p.full_name
FROM patient AS p
WHERE NOT EXISTS (
    SELECT 1
    FROM medical_scan AS s
    WHERE s.patient_id = p.patient_id
)
ORDER BY p.patient_id;

-- With the supplied sample data, this query returns no rows:
-- every sample patient has at least one scan.

-- Q10. Find AI predictions whose confidence is higher than
--      the average confidence of predictions made by the same model.
--      This is a correlated subquery.
SELECT
    pr.prediction_id,
    pr.scan_id,
    pr.model_id,
    pr.predicted_label,
    pr.confidence_score
FROM ai_prediction AS pr
WHERE pr.confidence_score > (
    SELECT AVG(pr2.confidence_score)
    FROM ai_prediction AS pr2
    WHERE pr2.model_id = pr.model_id
)
ORDER BY pr.model_id, pr.confidence_score DESC;


-- ============================================================
-- TRANSACTION (CHAPTER 3)
-- Requirement: the scan status update and the insertion of its
-- final diagnosis must happen together (ALL OR NOTHING).
--
-- This example uses scan_id = 14 from the supplied data:
--   scan 14 is currently pending and has no diagnosis.
--   doctor_id = 3 (Karim Mansouri) exists in the supplied data.
--
-- Run this transaction only once. If scan 14 has already been
-- diagnosed, choose another scan that has no diagnosis and update
-- the IDs and diagnosis text below.
-- ============================================================
BEGIN;

WITH updated_scan AS (
    UPDATE medical_scan
    SET status = 'diagnosed'
    WHERE scan_id = 14
      AND status IN ('pending', 'analyzed')
      AND NOT EXISTS (
          SELECT 1
          FROM diagnosis
          WHERE diagnosis.scan_id = medical_scan.scan_id
      )
    RETURNING scan_id
)
INSERT INTO diagnosis (
    scan_id,
    doctor_id,
    ai_agreement,
    final_diagnosis,
    clinical_notes
)
SELECT
    scan_id,
    3,
    TRUE,
    'Final diagnosis to be confirmed by the doctor',
    'Example transaction for demonstrating atomicity.'
FROM updated_scan;

-- Check that exactly one row was inserted into diagnosis.
-- If one row was inserted, execute COMMIT.
-- If zero rows were inserted or an error occurred, execute ROLLBACK.
--
-- For a simple demonstration, verify with:
-- SELECT * FROM diagnosis WHERE scan_id = 14;
-- SELECT scan_id, status FROM medical_scan WHERE scan_id = 14;
--
-- Then execute COMMIT; if the operation is correct,
-- otherwise execute ROLLBACK;


-- ============================================================
-- END OF FILE
-- ============================================================
    
  
-- =====================================================================
-- Transaction (Ch. 3): <what must be all or nothing>
-- =====================================================================
-- BEGIN;
-- ...
-- COMMIT;
