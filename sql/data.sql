
-- ==========================================================
-- DBA Mini Project
-- Project: MedScan AI
-- File: data.sql
-- Insert sample data into all tables

-- =========================================================

-- 1. INSERT DOCTORS
-- We insert doctors first because other tables reference them.


INSERT INTO doctor
(full_name, specialty, email, license_number, role)
VALUES
('Amine Benali', 'Radiology', 'amine.benali@medscan.dz', 'DZ-MED-0001', 'radiologist'),
('Sara Haddad', 'Gastroenterology', 'sara.haddad@medscan.dz', 'DZ-MED-0002', 'specialist'),
('Karim Mansouri', 'Neurology', 'karim.mansouri@medscan.dz', 'DZ-MED-0003', 'specialist'),
('Meriem Cherif', 'Pneumology', 'meriem.cherif@medscan.dz', 'DZ-MED-0004', 'specialist'),
('Lina Zerrouki', NULL, 'lina.zerrouki@medscan.dz', 'DZ-MED-0005', 'admin'),
('Nassim Ouali', 'Radiology', 'nassim.ouali@medscan.dz', 'DZ-MED-0006', 'radiologist'),
('Houda Brahimi', 'Cardiology', 'houda.brahimi@medscan.dz', 'DZ-MED-0007', 'specialist'),
('Farid Meziane', 'Oncology', 'farid.meziane@medscan.dz', 'DZ-MED-0008', 'specialist'),
('Amel Guerroudj', 'Radiology', 'amel.guerroudj@medscan.dz', 'DZ-MED-0009', 'radiologist'),
('Toufik Slimani', 'Orthopedics', 'toufik.slimani@medscan.dz', 'DZ-MED-0010', 'specialist');

 
-- 2. INSERT PATIENTS
-- Phone numbers are VARCHAR because they are identifiers.
 

INSERT INTO patient
(full_name, date_of_birth, gender, phone, blood_type)
VALUES
('Yacine Boudiaf', '1985-03-12', 'male', '0550123456', 'O+'),
('Nadia Khelifi', '1992-07-30', 'female', '0661234567', 'A+'),
('Omar Taleb', '1970-11-05', 'male', '0770345678', 'B+'),
('Samia Rahmani', '1968-01-22', 'female', '0551456789', 'AB+'),
('Walid Messaoud', '2001-09-14', 'male', '0662567890', 'O+'),
('Fatima Belkacem', '1955-05-03', 'female', '0773678901', 'A+'),
('Rachid Amrani', '1979-12-27', 'male', NULL, 'O-'),
('Imene Salhi', '1996-04-18', 'female', '0554789012', 'O+'),
('Khaled Bensaid', '1988-06-09', 'male', '0555890123', 'A-'),
('Soumia Hamdi', '1983-02-15', 'female', '0666901234', 'B+');


-- ==========================================================
-- 3. INSERT AI MODELS
-- A model can have different versions.
-- ==========================================================

INSERT INTO ai_model
(model_name, version, target_modality, accuracy_rate)
VALUES
('ChestNet', '1.0', 'X-ray', 91.50),
('ChestNet', '2.0', 'X-ray', 94.20),
('BrainSeg', '1.0', 'MRI', 89.80),
('AbdoCT', '1.0', 'CT', 87.30),
('OrthoNet', '1.0', 'X-ray', 90.10);


 
-- 4. INSERT MEDICAL SCANS
-- Each scan belongs to a patient and a requesting doctor.
 

INSERT INTO medical_scan
(patient_id, doctor_id, modality, body_part,
 image_path, scan_date, status)
VALUES
(1, 4, 'X-ray', 'Chest', '/scans/scan_0001.png', '2026-11-20', 'diagnosed'),
(2, 4, 'X-ray', 'Chest', '/scans/scan_0002.png', '2026-11-22', 'diagnosed'),
(3, 3, 'MRI', 'Brain', '/scans/scan_0003.png', '2026-11-25', 'diagnosed'),
(4, 2, 'CT', 'Abdomen', '/scans/scan_0004.png', '2026-12-01', 'diagnosed'),
(5, 4, 'X-ray', 'Chest', '/scans/scan_0005.png', '2026-12-03', 'diagnosed'),
(6, 3, 'MRI', 'Brain', '/scans/scan_0006.png', '2026-12-05', 'diagnosed'),
(9, 10, 'X-ray', 'Wrist', '/scans/scan_0007.png', '2026-12-06', 'diagnosed'),
(10, 2, 'CT', 'Abdomen', '/scans/scan_0008.png', '2026-12-07', 'diagnosed'),
(7, 8, 'X-ray', 'Chest', '/scans/scan_0009.png', '2026-12-08', 'diagnosed'),
(8, 3, 'MRI', 'Brain', '/scans/scan_0010.png', '2026-12-09', 'diagnosed'),
(7, 4, 'X-ray', 'Chest', '/scans/scan_0011.png', '2026-12-10', 'analyzed'),
(8, 2, 'CT', 'Abdomen', '/scans/scan_0012.png', '2026-12-11', 'analyzed'),
(1, 3, 'MRI', 'Brain', '/scans/scan_0013.png', '2026-12-12', 'analyzed'),
(3, 7, 'X-ray', 'Chest', '/scans/scan_0014.png', '2026-12-17', 'pending'),
(2, 2, 'CT', 'Abdomen', '/scans/scan_0015.png', '2026-12-18', 'pending'),
(5, 3, 'MRI', 'Brain', '/scans/scan_0016.png', '2026-12-19', 'pending');

 
-- 5. INSERT AI PREDICTIONS
-- Each prediction belongs to one scan and one AI model.
 

INSERT INTO ai_prediction
(scan_id, model_id, predicted_label, confidence_score, analyzed_at)
VALUES
(1, 2, 'Pneumonia', 0.9120, '2026-11-20 10:15:00'),
(1, 1, 'Pneumonia', 0.8650, '2026-11-20 10:15:30'),
(2, 2, 'Normal', 0.9700, '2026-11-22 09:40:00'),
(3, 3, 'Glioma', 0.7800, '2026-11-25 14:05:00'),
(4, 4, 'Hydatid cyst', 0.8300, '2026-12-01 11:20:00'),
(5, 2, 'Tuberculosis', 0.6900, '2026-12-03 08:50:00'),
(5, 1, 'Pneumonia', 0.5400, '2026-12-03 08:50:30'),
(6, 3, 'Normal', 0.9100, '2026-12-05 15:30:00'),
(7, 5, 'Fracture', 0.8700, '2026-12-06 09:00:00'),
(8, 4, 'Hydatid cyst', 0.7600, '2026-12-07 10:30:00'),
(9, 2, 'Lung nodule', 0.6500, '2026-12-08 11:00:00'),
(10, 3, 'Meningioma', 0.8100, '2026-12-09 13:20:00'),
(11, 2, 'Pneumonia', 0.8800, '2026-12-10 13:10:00'),
(12, 4, 'Normal', 0.8900, '2026-12-11 16:00:00'),
(13, 3, 'Meningioma', 0.7200, '2026-12-12 12:45:00');


 
-- 6. INSERT DIAGNOSES
-- Each diagnosis belongs to one scan and one doctor.
 
INSERT INTO diagnosis
(scan_id, doctor_id, ai_agreement, final_diagnosis,
 clinical_notes, diagnosed_at)
VALUES
(1, 1, TRUE, 'Community-acquired pneumonia',
 'Right lower lobe opacity. Further clinical assessment required.',
 '2026-11-20 16:00:00'),

(2, 4, TRUE, 'Normal chest',
 'No abnormality identified in this sample.',
 '2026-11-22 11:00:00'),

(3, 3, TRUE, 'Glioma, grade II',
 'Refer for specialist assessment.',
 '2026-11-26 09:30:00'),

(4, 2, TRUE, 'Hydatid cyst of the liver',
 'Additional clinical evaluation required.',
 '2026-12-02 10:00:00'),

(5, 1, FALSE, 'Pulmonary tuberculosis',
 'AI prediction differed from the final diagnosis.',
 '2026-12-04 09:15:00'),

(6, 3, FALSE, 'Small vascular lesion',
 'Additional specialist review required.',
 '2026-12-06 10:20:00'),

(7, 6, TRUE, 'Distal radius fracture',
 'Orthopedic evaluation recorded.',
 '2026-12-06 14:00:00'),

(8, 2, FALSE, 'Pyogenic liver abscess',
 'AI prediction differed from the final diagnosis.',
 '2026-12-08 09:00:00'),

(9, 8, TRUE, 'Lung nodule, suspected tumour',
 'Additional examination requested.',
 '2026-12-09 10:30:00'),

(10, 3, TRUE, 'Meningioma',
 'Specialist follow-up recorded.',
 '2026-12-10 11:00:00');
 
