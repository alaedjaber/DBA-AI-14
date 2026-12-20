 
 
-- 1#. CREATE TABLES
 

-- 1. DOCTOR TABLE
-- Stores information about doctors.

CREATE TABLE doctor (
    doctor_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    specialty VARCHAR(100),
    email VARCHAR(150) NOT NULL,
    license_number VARCHAR(50) NOT NULL,
    role VARCHAR(20) NOT NULL,

    UNIQUE (email),
    UNIQUE (license_number),

    CHECK (role IN ('radiologist', 'specialist', 'admin'))
);


-- 2. PATIENT TABLE
-- Stores information about patients.

CREATE TABLE patient (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    gender VARCHAR(10),
    phone VARCHAR(20),
    blood_type VARCHAR(3),

    CHECK (date_of_birth <= CURRENT_DATE),
    CHECK (gender IN ('male', 'female', 'other')),
    CHECK (blood_type IN ('A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'))
);


-- 3. AI_MODEL TABLE
-- Stores AI models and their versions.

CREATE TABLE ai_model (
    model_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    model_name VARCHAR(100) NOT NULL,
    version VARCHAR(20) NOT NULL,
    target_modality VARCHAR(30) NOT NULL,
    accuracy_rate NUMERIC(5,2),

    UNIQUE (model_name, version),
    CHECK (accuracy_rate BETWEEN 0 AND 100)
);


-- 4. MEDICAL_SCAN TABLE
-- Each scan belongs to one patient and is requested by one doctor.

CREATE TABLE medical_scan (
    scan_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id INTEGER NOT NULL,
    doctor_id INTEGER NOT NULL,
    modality VARCHAR(30) NOT NULL,
    body_part VARCHAR(50) NOT NULL,
    image_path VARCHAR(255) NOT NULL,
    scan_date DATE DEFAULT CURRENT_DATE,
    status VARCHAR(20) DEFAULT 'pending',

    UNIQUE (image_path),

    CHECK (status IN ('pending', 'analyzed', 'diagnosed')),

    FOREIGN KEY (patient_id)
        REFERENCES patient(patient_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    FOREIGN KEY (doctor_id)
        REFERENCES doctor(doctor_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


-- 5. AI_PREDICTION TABLE
-- Stores predictions made by AI models for medical scans.
-- One scan can have predictions from different AI models.

CREATE TABLE ai_prediction (
    prediction_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    scan_id INTEGER NOT NULL,
    model_id INTEGER NOT NULL,
    predicted_label VARCHAR(100) NOT NULL,
    confidence_score NUMERIC(5,4) NOT NULL,
    analyzed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE (scan_id, model_id),

    CHECK (confidence_score BETWEEN 0 AND 1),

    FOREIGN KEY (scan_id)
        REFERENCES medical_scan(scan_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    FOREIGN KEY (model_id)
        REFERENCES ai_model(model_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


-- 6. DIAGNOSIS TABLE
-- Stores the final diagnosis made by a doctor.
-- Each scan can have only one diagnosis.

CREATE TABLE diagnosis (
    diagnosis_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    scan_id INTEGER NOT NULL,
    doctor_id INTEGER NOT NULL,
    ai_agreement BOOLEAN NOT NULL,
    final_diagnosis VARCHAR(200) NOT NULL,
    clinical_notes TEXT,
    diagnosed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    UNIQUE (scan_id),

    FOREIGN KEY (scan_id)
        REFERENCES medical_scan(scan_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    FOREIGN KEY (doctor_id)
        REFERENCES doctor(doctor_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);


-- 2#. CREATE INDEXES
 
-- Indexes help PostgreSQL find records faster.

CREATE INDEX idx_scan_patient
ON medical_scan(patient_id);

CREATE INDEX idx_scan_doctor
ON medical_scan(doctor_id);

CREATE INDEX idx_scan_status
ON medical_scan(status);

CREATE INDEX idx_prediction_model
ON ai_prediction(model_id);

CREATE INDEX idx_diagnosis_doctor
ON diagnosis(doctor_id);



-- 3#. CREATE VIEWS


-- VIEW 1: RADIOLOGIST WORKLIST
-- Shows scans that are not yet diagnosed.

CREATE VIEW v_radiologist_worklist AS
SELECT
    s.scan_id,
    p.full_name AS patient_name,
    s.modality,
    s.body_part,
    s.scan_date,
    s.status,

    (SELECT COUNT(*)
     FROM ai_prediction pr
     WHERE pr.scan_id = s.scan_id) AS nb_predictions

FROM medical_scan s
JOIN patient p
    ON s.patient_id = p.patient_id

WHERE s.status <> 'diagnosed';


-- VIEW 2: SPECIALIST CASES
-- Shows scans, AI predictions and final diagnoses.
-- requested_by_id identifies the doctor who requested the scan.

CREATE VIEW v_specialist_cases AS
SELECT
    s.scan_id,
    s.doctor_id AS requested_by_id,
    p.full_name AS patient_name,
    s.modality,
    s.body_part,
    s.status,

    pr.predicted_label,
    pr.confidence_score,

    m.model_name,
    m.version,

    d.final_diagnosis,
    d.ai_agreement,

    dg.full_name AS diagnosed_by

FROM medical_scan s

JOIN patient p
    ON s.patient_id = p.patient_id

LEFT JOIN ai_prediction pr
    ON s.scan_id = pr.scan_id

LEFT JOIN ai_model m
    ON pr.model_id = m.model_id

LEFT JOIN diagnosis d
    ON s.scan_id = d.scan_id

LEFT JOIN doctor dg
    ON d.doctor_id = dg.doctor_id;


-- VIEW 3: ADMIN DOCTOR WORKLOAD
-- Shows how many scans each doctor requested
-- and how many diagnoses each doctor made.

CREATE VIEW v_admin_doctor_workload AS
SELECT
    d.doctor_id,
    d.full_name,
    d.role,

    (SELECT COUNT(*)
     FROM medical_scan s
     WHERE s.doctor_id = d.doctor_id) AS scans_requested,

    (SELECT COUNT(*)
     FROM diagnosis g
     WHERE g.doctor_id = d.doctor_id) AS diagnoses_made

FROM doctor d;


-- VIEW 4: ADMIN MODEL PERFORMANCE
-- Shows the performance of each AI model version.

CREATE VIEW v_admin_model_performance AS
SELECT
    m.model_id,
    m.model_name,
    m.version,
    m.accuracy_rate,

    COUNT(pr.prediction_id) AS nb_predictions,

    ROUND(AVG(pr.confidence_score), 4) AS avg_confidence,

    COUNT(d.diagnosis_id) AS nb_diagnosed,

    COUNT(*) FILTER (
        WHERE d.ai_agreement = TRUE
    ) AS agreed_diagnoses

FROM ai_model m

LEFT JOIN ai_prediction pr
    ON m.model_id = pr.model_id

LEFT JOIN diagnosis d
    ON pr.scan_id = d.scan_id

GROUP BY
    m.model_id,
    m.model_name,
    m.version,
    m.accuracy_rate;


 

 
