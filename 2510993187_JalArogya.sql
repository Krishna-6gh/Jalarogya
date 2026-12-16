

DROP DATABASE IF EXISTS jalarogya_db;
CREATE DATABASE jalarogya_db;
USE jalarogya_db;

CREATE TABLE Region (
    region_id INT PRIMARY KEY,
    district_name VARCHAR(100) NOT NULL,
    population_count INT NOT NULL,
    CONSTRAINT chk_population CHECK (population_count > 0)
);

CREATE TABLE Clinic (
    clinic_id INT PRIMARY KEY,
    clinic_name VARCHAR(150) NOT NULL
);

CREATE TABLE Clinic_Contact_Number (
    clinic_id INT NOT NULL,
    contact_number VARCHAR(15) NOT NULL,
    PRIMARY KEY (clinic_id, contact_number),
    CONSTRAINT fk_clinic_contact FOREIGN KEY (clinic_id)
        REFERENCES Clinic(clinic_id) ON DELETE CASCADE
);

CREATE TABLE HealthWorker (
    worker_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    specialization VARCHAR(100),
    hire_date DATE NOT NULL,
    clinic_id INT NOT NULL,
    CONSTRAINT fk_worker_clinic FOREIGN KEY (clinic_id)
        REFERENCES Clinic(clinic_id) ON DELETE RESTRICT
);

CREATE TABLE Patient (
    patient_id INT PRIMARY KEY,
    dob DATE NOT NULL,
    gender VARCHAR(10) NOT NULL,
    village VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    pin CHAR(6) NOT NULL,
    clinic_id INT NOT NULL,
    CONSTRAINT chk_patient_gender CHECK (gender IN ('Male', 'Female', 'Other')),
    CONSTRAINT fk_patient_clinic FOREIGN KEY (clinic_id)
        REFERENCES Clinic(clinic_id) ON DELETE RESTRICT
);

CREATE TABLE WaterSource (
    source_id INT PRIMARY KEY,
    source_type VARCHAR(50) NOT NULL,
    latitude DECIMAL(9, 6) NOT NULL,
    longitude DECIMAL(9, 6) NOT NULL,
    region_id INT NOT NULL,
    CONSTRAINT chk_latitude CHECK (latitude BETWEEN -90.000000 AND 90.000000),
    CONSTRAINT chk_longitude CHECK (longitude BETWEEN -180.000000 AND 180.000000),
    CONSTRAINT fk_source_region FOREIGN KEY (region_id)
        REFERENCES Region(region_id) ON DELETE RESTRICT
);

CREATE TABLE WaterQualityTest (
    test_id INT PRIMARY KEY,
    test_date DATE NOT NULL,
    contamination_level VARCHAR(20) NOT NULL,
    pathogen_found VARCHAR(100) NOT NULL DEFAULT 'None',
    source_id INT NOT NULL,
    CONSTRAINT chk_contamination CHECK (contamination_level IN ('Safe', 'Warning', 'Hazardous')),
    CONSTRAINT fk_test_source FOREIGN KEY (source_id)
        REFERENCES WaterSource(source_id) ON DELETE CASCADE
);

CREATE TABLE DiseaseCase (
    case_id INT PRIMARY KEY,
    diagnosis_date DATE NOT NULL,
    symptoms TEXT NOT NULL,
    severity_level VARCHAR(20) NOT NULL,
    patient_id INT NOT NULL,
    CONSTRAINT chk_severity CHECK (severity_level IN ('Low', 'Moderate', 'Critical')),
    CONSTRAINT fk_case_patient FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id) ON DELETE RESTRICT
);

CREATE TABLE Treatment (
    treatment_id INT PRIMARY KEY,
    treatment_name VARCHAR(150) NOT NULL,
    duration_days INT NOT NULL,
    CONSTRAINT chk_duration CHECK (duration_days > 0)
);

CREATE TABLE DiseaseCase_Treatment (
    case_id INT NOT NULL,
    treatment_id INT NOT NULL,
    prescription_date DATE NOT NULL,
    dosage_instructions TEXT NOT NULL,
    PRIMARY KEY (case_id, treatment_id),
    CONSTRAINT fk_prescribes_case FOREIGN KEY (case_id)
        REFERENCES DiseaseCase(case_id) ON DELETE CASCADE,
    CONSTRAINT fk_prescribes_treatment FOREIGN KEY (treatment_id)
        REFERENCES Treatment(treatment_id) ON DELETE RESTRICT
);

CREATE TABLE AlertLog (
    region_id INT NOT NULL,
    alert_no INT NOT NULL,
    issue_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    alert_message TEXT NOT NULL,
    PRIMARY KEY (region_id, alert_no),
    CONSTRAINT fk_alert_region FOREIGN KEY (region_id)
        REFERENCES Region(region_id) ON DELETE CASCADE
);

-- Extra table used by trigger D2 (Phase 4)
CREATE TABLE DiseaseCase_Audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    case_id INT NOT NULL,
    old_severity VARCHAR(20) NOT NULL,
    new_severity VARCHAR(20) NOT NULL,
    changed_by VARCHAR(100) NOT NULL,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- ---------------------------------------------------------------------
-- PART 2: SAMPLE DATA (Phase 2)
-- ---------------------------------------------------------------------
INSERT INTO Region (region_id, district_name, population_count) VALUES
(101, 'Patiala', 189500),
(102, 'Fatehgarh Sahib', 98000),
(103, 'Rupnagar', 125000);

INSERT INTO Clinic (clinic_id, clinic_name) VALUES
(1, 'Primary Health Center Rajpura'),
(2, 'Community Health Center Sirhind'),
(3, 'Rural Hospital Morinda');

INSERT INTO Clinic_Contact_Number (clinic_id, contact_number) VALUES
(1, '+91-1762-224411'),
(1, '+91-1762-224412'),
(2, '+91-1763-231100'),
(3, '+91-1881-260555');

INSERT INTO HealthWorker (worker_id, first_name, last_name, specialization, hire_date, clinic_id) VALUES
(201, 'Aman', 'Kaur', 'Epidemiology Surveillance', '2021-03-15', 1),
(202, 'Harpreet', 'Singh', 'Community Sanitation', '2022-07-01', 1),
(203, 'Pooja', 'Sharma', 'Pediatric Care', '2020-01-10', 2),
(204, 'Gurdeep', 'Verma', 'Public Health Inspection', '2023-05-18', 3);

INSERT INTO Patient (patient_id, dob, gender, village, district, pin, clinic_id) VALUES
(301, '1998-05-12', 'Male', 'Jansla', 'Patiala', '140401', 1),
(302, '2004-11-23', 'Female', 'Banur', 'Patiala', '140601', 1),
(303, '1985-08-30', 'Male', 'Bassian', 'Fatehgarh Sahib', '140406', 2),
(304, '2015-02-14', 'Female', 'Kurali Rural', 'Rupnagar', '140103', 3);

INSERT INTO WaterSource (source_id, source_type, latitude, longitude, region_id) VALUES
(401, 'Community Borewell', 30.485120, 76.593210, 101),
(402, 'Village Pond', 30.521400, 76.621000, 101),
(403, 'Public Handpump', 30.641200, 76.388700, 102),
(404, 'Canal Outlet', 30.975400, 76.527300, 103);

INSERT INTO WaterQualityTest (test_id, test_date, contamination_level, pathogen_found, source_id) VALUES
(501, '2026-09-10', 'Safe', 'None', 401),
(502, '2026-09-15', 'Hazardous', 'Vibrio cholerae', 402),
(503, '2026-09-20', 'Warning', 'E. coli', 402),
(504, '2026-09-22', 'Hazardous', 'Giardia lamblia', 403),
(505, '2026-10-01', 'Safe', 'None', 404);

INSERT INTO DiseaseCase (case_id, diagnosis_date, symptoms, severity_level, patient_id) VALUES
(601, '2026-09-16', 'Acute watery diarrhea, dehydration', 'Critical', 301),
(602, '2026-09-18', 'Abdominal cramps, mild nausea', 'Moderate', 302),
(603, '2026-09-23', 'Severe cramps, chronic watery stools', 'Critical', 303),
(604, '2026-10-02', 'Low grade fever, vomiting', 'Low', 304);

INSERT INTO Treatment (treatment_id, treatment_name, duration_days) VALUES
(701, 'Oral Rehydration Salts (ORS) & Zinc', 5),
(702, 'Azithromycin 500mg Protocol', 3),
(703, 'Metronidazole 400mg Regimen', 7),
(704, 'Intravenous Ringer Lactate Infusion', 2);

INSERT INTO DiseaseCase_Treatment (case_id, treatment_id, prescription_date, dosage_instructions) VALUES
(601, 701, '2026-09-16', '1 sachet dissolved in 1L water after every loose stool'),
(601, 704, '2026-09-16', '2 Liters IV administered immediately under clinic supervision'),
(601, 702, '2026-09-17', '1 tablet OD after rehydration stabilizes'),
(602, 701, '2026-09-18', '2 sachets daily for 3 days'),
(603, 703, '2026-09-23', '1 tablet TID for 7 days post meals'),
(604, 701, '2026-10-02', 'Half sachet twice daily');

INSERT INTO AlertLog (region_id, alert_no, issue_date, alert_message) VALUES
(101, 1, '2026-09-15 14:30:00', 'Outbreak Alert: High cholera pathogen concentration detected in Source 402.'),
(101, 2, '2026-09-17 09:15:00', 'Secondary Advisory: Critical diarrhea cases reported in Jansla village cluster.'),
(102, 1, '2026-09-22 18:00:00', 'Contamination Warning: Handpump 403 tested positive for Giardia lamblia.');

-- ---------------------------------------------------------------------
-- PART 3: STORED PROGRAMS (Phase 4)
-- ---------------------------------------------------------------------

-- A1. Cursor: regional water risk report
DROP PROCEDURE IF EXISTS sp_cursor_water_risk_report;
DELIMITER $$
CREATE PROCEDURE sp_cursor_water_risk_report()
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_region_id, v_total, v_unsafe INT;
    DECLARE v_district VARCHAR(100);
    DECLARE v_msg TEXT;
    DECLARE cur_region CURSOR FOR
        SELECT region_id, district_name FROM Region ORDER BY region_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_msg = MESSAGE_TEXT;
        SELECT CONCAT('Report failed: ', v_msg) AS error_message;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_water_risk;
    CREATE TEMPORARY TABLE tmp_water_risk (
        region_id INT, district VARCHAR(100), total_tests INT,
        unsafe_tests INT, recommended_action VARCHAR(60));

    OPEN cur_region;
    region_loop: LOOP
        FETCH cur_region INTO v_region_id, v_district;
        IF v_done = 1 THEN
            LEAVE region_loop;
        END IF;
        SELECT COUNT(*), COALESCE(SUM(t.contamination_level <> 'Safe'), 0)
          INTO v_total, v_unsafe
          FROM WaterSource w
          JOIN WaterQualityTest t ON t.source_id = w.source_id
         WHERE w.region_id = v_region_id;
        INSERT INTO tmp_water_risk VALUES (
            v_region_id, v_district, v_total, v_unsafe,
            CASE WHEN v_total = 0 THEN 'Schedule first water test'
                 WHEN v_unsafe >= 2 THEN 'Disinfect sources and send field team'
                 WHEN v_unsafe = 1 THEN 'Retest the source within 7 days'
                 ELSE 'Routine monitoring' END);
    END LOOP;
    CLOSE cur_region;
    SELECT * FROM tmp_water_risk;
END$$
DELIMITER ;

-- A2. Cursor: patient follow-up schedule
DROP PROCEDURE IF EXISTS sp_cursor_followup_schedule;
DELIMITER $$
CREATE PROCEDURE sp_cursor_followup_schedule(IN p_severity VARCHAR(20))
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_case_id, v_patient_id, v_medicines, v_gap INT;
    DECLARE v_village VARCHAR(100);
    DECLARE v_clinic VARCHAR(150);
    DECLARE v_course_end DATE;
    DECLARE cur_case CURSOR FOR
        SELECT d.case_id, p.patient_id, p.village, c.clinic_name
          FROM DiseaseCase d
          JOIN Patient p ON p.patient_id = d.patient_id
          JOIN Clinic c ON c.clinic_id = p.clinic_id
         WHERE d.severity_level = p_severity
         ORDER BY d.case_id;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    IF p_severity IS NULL OR p_severity NOT IN ('Low', 'Moderate', 'Critical') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Severity must be Low, Moderate or Critical';
    END IF;

    SET v_gap = CASE p_severity WHEN 'Critical' THEN 2
                                WHEN 'Moderate' THEN 5 ELSE 7 END;

    DROP TEMPORARY TABLE IF EXISTS tmp_followup;
    CREATE TEMPORARY TABLE tmp_followup (
        case_id INT, patient_id INT, village VARCHAR(100), clinic VARCHAR(150),
        medicines INT, course_end DATE, follow_up_on DATE);

    OPEN cur_case;
    case_loop: LOOP
        FETCH cur_case INTO v_case_id, v_patient_id, v_village, v_clinic;
        IF v_done = 1 THEN
            LEAVE case_loop;
        END IF;
        SELECT COUNT(*),
               MAX(DATE_ADD(dt.prescription_date, INTERVAL t.duration_days DAY))
          INTO v_medicines, v_course_end
          FROM DiseaseCase_Treatment dt
          JOIN Treatment t ON t.treatment_id = dt.treatment_id
         WHERE dt.case_id = v_case_id;
        INSERT INTO tmp_followup VALUES (
            v_case_id, v_patient_id, v_village, v_clinic, v_medicines,
            v_course_end, DATE_ADD(v_course_end, INTERVAL v_gap DAY));
    END LOOP;
    CLOSE cur_case;
    SELECT * FROM tmp_followup;
END$$
DELIMITER ;

-- B1. Procedure: register disease case with prescription (transaction)
DROP PROCEDURE IF EXISTS sp_register_disease_case;
DELIMITER $$
CREATE PROCEDURE sp_register_disease_case(
    IN p_case_id INT,
    IN p_patient_id INT,
    IN p_date DATE,
    IN p_symptoms TEXT,
    IN p_severity VARCHAR(20),
    IN p_treatment_id INT,
    IN p_dosage TEXT,
    OUT p_status VARCHAR(255))
BEGIN
    DECLARE v_region_id, v_alert_no INT;
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        ROLLBACK;
        SET p_status = 'FAILED: Case ID already exists';
    END;
    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        ROLLBACK;
        SET p_status = 'FAILED: Patient ID or Treatment ID does not exist';
    END;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 p_status = MESSAGE_TEXT;
        ROLLBACK;
        SET p_status = CONCAT('FAILED: ', p_status);
    END;

    START TRANSACTION;
    IF p_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Diagnosis date cannot be in the future';
    END IF;

    INSERT INTO DiseaseCase
        VALUES (p_case_id, p_date, p_symptoms, p_severity, p_patient_id);
    INSERT INTO DiseaseCase_Treatment
        VALUES (p_case_id, p_treatment_id, p_date, p_dosage);
    SET p_status = 'SUCCESS: Case and prescription saved';

    IF p_severity = 'Critical' THEN
        SELECT MAX(r.region_id) INTO v_region_id
          FROM Patient p
          JOIN Region r ON r.district_name = p.district
         WHERE p.patient_id = p_patient_id;
        IF v_region_id IS NOT NULL THEN
            SELECT COALESCE(MAX(alert_no), 0) + 1 INTO v_alert_no
              FROM AlertLog WHERE region_id = v_region_id;
            INSERT INTO AlertLog (region_id, alert_no, alert_message)
            VALUES (v_region_id, v_alert_no,
                    CONCAT('Critical case ', p_case_id, ' reported.'));
            SET p_status = 'SUCCESS: Case saved and regional alert raised';
        END IF;
    END IF;
    COMMIT;
END$$
DELIMITER ;

-- B2. Procedure: region health summary (OUT parameters)
DROP PROCEDURE IF EXISTS sp_region_health_summary;
DELIMITER $$
CREATE PROCEDURE sp_region_health_summary(
    IN p_region_id INT,
    OUT p_district VARCHAR(100),
    OUT p_total_cases INT,
    OUT p_critical_cases INT,
    OUT p_unsafe_tests INT)
BEGIN
    DECLARE EXIT HANDLER FOR NOT FOUND
    BEGIN
        SET p_district = 'Region not found';
        SET p_total_cases = 0, p_critical_cases = 0, p_unsafe_tests = 0;
    END;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    SELECT district_name INTO p_district
      FROM Region WHERE region_id = p_region_id;

    SELECT COUNT(*), COALESCE(SUM(d.severity_level = 'Critical'), 0)
      INTO p_total_cases, p_critical_cases
      FROM DiseaseCase d
      JOIN Patient p ON p.patient_id = d.patient_id
     WHERE p.district = p_district;

    SELECT COUNT(*) INTO p_unsafe_tests
      FROM WaterQualityTest t
      JOIN WaterSource w ON w.source_id = t.source_id
     WHERE w.region_id = p_region_id AND t.contamination_level <> 'Safe';
END$$
DELIMITER ;

-- C1. Function: patient age
DROP FUNCTION IF EXISTS fn_patient_age;
DELIMITER $$
CREATE FUNCTION fn_patient_age(p_patient_id INT)
RETURNS INT
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_dob DATE;
    DECLARE EXIT HANDLER FOR NOT FOUND RETURN NULL;
    SELECT dob INTO v_dob FROM Patient WHERE patient_id = p_patient_id;
    RETURN TIMESTAMPDIFF(YEAR, v_dob, CURDATE());
END$$
DELIMITER ;

-- C2. Function: region risk level
DROP FUNCTION IF EXISTS fn_region_risk_level;
DELIMITER $$
CREATE FUNCTION fn_region_risk_level(p_region_id INT)
RETURNS VARCHAR(10)
NOT DETERMINISTIC
READS SQL DATA
BEGIN
    DECLARE v_district VARCHAR(100);
    DECLARE v_water_score, v_critical, v_score INT;
    DECLARE EXIT HANDLER FOR NOT FOUND RETURN 'UNKNOWN';
    DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN 'ERROR';

    SELECT district_name INTO v_district
      FROM Region WHERE region_id = p_region_id;

    SELECT COALESCE(SUM(CASE t.contamination_level
                            WHEN 'Hazardous' THEN 3
                            WHEN 'Warning' THEN 1
                            ELSE 0 END), 0)
      INTO v_water_score
      FROM WaterQualityTest t
      JOIN WaterSource w ON w.source_id = t.source_id
     WHERE w.region_id = p_region_id;

    SELECT COUNT(*) INTO v_critical
      FROM DiseaseCase d
      JOIN Patient p ON p.patient_id = d.patient_id
     WHERE p.district = v_district AND d.severity_level = 'Critical';

    SET v_score = v_water_score + (v_critical * 2);
    RETURN CASE WHEN v_score >= 5 THEN 'HIGH'
                WHEN v_score >= 2 THEN 'MEDIUM'
                ELSE 'LOW' END;
END$$
DELIMITER ;

-- D1. Trigger: water test validation and auto alert
DROP TRIGGER IF EXISTS trg_water_test_alert;
DELIMITER $$
CREATE TRIGGER trg_water_test_alert
AFTER INSERT ON WaterQualityTest
FOR EACH ROW
BEGIN
    DECLARE v_region_id, v_alert_no INT;
    IF NEW.test_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Test date cannot be in the future';
    END IF;
    IF NEW.contamination_level = 'Safe' AND NEW.pathogen_found <> 'None' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A Safe sample cannot report a pathogen';
    END IF;
    IF NEW.contamination_level = 'Hazardous' AND NEW.pathogen_found = 'None' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A Hazardous sample must name the pathogen';
    END IF;
    IF NEW.contamination_level = 'Hazardous' THEN
        SELECT region_id INTO v_region_id
          FROM WaterSource WHERE source_id = NEW.source_id;
        SELECT COALESCE(MAX(alert_no), 0) + 1 INTO v_alert_no
          FROM AlertLog WHERE region_id = v_region_id;
        INSERT INTO AlertLog (region_id, alert_no, alert_message)
        VALUES (v_region_id, v_alert_no,
                CONCAT('Hazard: ', NEW.pathogen_found,
                       ' found in Source ', NEW.source_id, '.'));
    END IF;
END$$
DELIMITER ;

-- D2. Trigger: disease case update audit
DROP TRIGGER IF EXISTS trg_case_update_audit;
DELIMITER $$
CREATE TRIGGER trg_case_update_audit
BEFORE UPDATE ON DiseaseCase
FOR EACH ROW
BEGIN
    IF NEW.patient_id <> OLD.patient_id THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A disease case cannot be moved to another patient';
    END IF;
    IF NEW.diagnosis_date > CURDATE() THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Diagnosis date cannot be in the future';
    END IF;
    IF NEW.severity_level <> OLD.severity_level THEN
        INSERT INTO DiseaseCase_Audit
            (case_id, old_severity, new_severity, changed_by)
        VALUES (OLD.case_id, OLD.severity_level, NEW.severity_level, USER());
    END IF;
END$$
DELIMITER ;

-- =====================================================================
-- DONE. Programs are created. To DEMO them, open
-- JalArogya_Demo_Calls.sql and run it one block at a time.
-- =====================================================================
SELECT 'Setup complete' AS status;