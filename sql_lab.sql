CREATE TABLE COMPLAINANT (
    c_id  VARCHAR2(10),
    c_name  VARCHAR2(100) NOT NULL,
    c_phone VARCHAR2(20)  NOT NULL,
    c_email  VARCHAR2(100),
    city   VARCHAR2(50)  NOT NULL,
    country  VARCHAR2(50)  DEFAULT 'Bangladesh' NOT NULL,
    CONSTRAINT pk_complainant   PRIMARY KEY (c_id),
    CONSTRAINT uq_complainant_phone UNIQUE (c_phone),
    CONSTRAINT uq_complainant_email UNIQUE (c_email),
    CONSTRAINT ck_complainant_email CHECK (c_email IS NULL OR c_email LIKE '%@%.%')
);




CREATE TABLE STAFF (
    s_id  VARCHAR2(10),
    s_name  VARCHAR2(100) NOT NULL,
    s_phone  VARCHAR2(20)  NOT NULL,
    s_email      VARCHAR2(100)  NOT NULL,
    s_designation  VARCHAR2(50)  NOT NULL,
    s_role  VARCHAR2(30)  NOT NULL,
    s_joining_date DATE   NOT NULL,
    CONSTRAINT pk_staff PRIMARY KEY (s_id),
    CONSTRAINT uq_staff_phone UNIQUE (s_phone),
    CONSTRAINT uq_staff_email UNIQUE (s_email),
    CONSTRAINT ck_staff_role  CHECK (s_role IN ('Complaint Officer', 'Investigation Officer', 'Evidence Officer', 'Supervisor'))
);





CREATE TABLE COMPLAINT (
    com_id   VARCHAR2(10),
    c_id  VARCHAR2(10)  NOT NULL,
    received_by    VARCHAR2(10)  NOT NULL,
    com_date     DATE NOT NULL,
    incident_date    DATE  NOT NULL,
    incident_type  VARCHAR2(60)  NOT NULL,
    incident_description VARCHAR2(500) NOT NULL,
    com_status   VARCHAR2(20)  DEFAULT 'Pending' NOT NULL,
    CONSTRAINT pk_complaint   PRIMARY KEY (com_id),
    CONSTRAINT fk_complaint_complainant FOREIGN KEY (c_id) REFERENCES COMPLAINANT(c_id),
    CONSTRAINT fk_complaint_staff   FOREIGN KEY (received_by) REFERENCES STAFF(s_id),
    CONSTRAINT ck_complaint_dates CHECK (com_date >= incident_date),
    CONSTRAINT ck_complaint_status CHECK (com_status IN ('Pending', 'Accepted', 'Rejected'))
);



CREATE TABLE INVESTIGATION_CASE (
    case_id VARCHAR2(10),
    com_id   VARCHAR2(10)  NOT NULL,
    case_title   VARCHAR2(150) NOT NULL,
    case_description VARCHAR2(500) NOT NULL,
    opening_date DATE  NOT NULL,
    priority  VARCHAR2(15)  DEFAULT 'Medium' NOT NULL,
    case_status VARCHAR2(25)  DEFAULT 'Open' NOT NULL,
    closing_date DATE,
    final_findings VARCHAR2(500),
    CONSTRAINT pk_investigation_case PRIMARY KEY (case_id),
    CONSTRAINT uq_case_complaint  UNIQUE (com_id),
    CONSTRAINT fk_case_complaint FOREIGN KEY (com_id) REFERENCES COMPLAINT(com_id),
    CONSTRAINT ck_case_priority  CHECK (priority IN ('Low', 'Medium', 'High', 'Critical')),
    CONSTRAINT ck_case_status   CHECK (case_status IN ('Open', 'Under Investigation', 'Pending Review', 'Closed')),
    CONSTRAINT ck_case_dates  CHECK (closing_date IS NULL OR closing_date >= opening_date));




CREATE TABLE CASE_ASSIGNMENT (
    assignment_id  VARCHAR2(10),
    case_id  VARCHAR2(10) NOT NULL,
    officer_id  VARCHAR2(10) NOT NULL,
    supervisor_id  VARCHAR2(10) NOT NULL,
    assigned_date  DATE  NOT NULL,
    assignment_end_date DATE,
    assignment_status VARCHAR2(20) DEFAULT 'Active' NOT NULL,
    CONSTRAINT pk_case_assignment  PRIMARY KEY (assignment_id),
    CONSTRAINT fk_assign_case  FOREIGN KEY (case_id) REFERENCES INVESTIGATION_CASE(case_id),
    CONSTRAINT fk_assign_officer FOREIGN KEY (officer_id) REFERENCES STAFF(s_id),
    CONSTRAINT fk_assign_supervisor FOREIGN KEY (supervisor_id) REFERENCES STAFF(s_id),
    CONSTRAINT ck_assign_diff_staff CHECK (officer_id <> supervisor_id),
    CONSTRAINT ck_assign_dates CHECK (assignment_end_date IS NULL OR assignment_end_date >= assigned_date),
    CONSTRAINT ck_assign_status CHECK (assignment_status IN ('Active', 'Completed', 'Reassigned')));



CREATE TABLE INVESTIGATION_UPDATE (
    update_id VARCHAR2(10),
    case_id VARCHAR2(10)  NOT NULL,
    recorded_by  VARCHAR2(10)  NOT NULL,
    update_date DATE NOT NULL,
    activity_description VARCHAR2(500) NOT NULL,
    findings VARCHAR2(500),
    next_action  VARCHAR2(300),
    CONSTRAINT pk_investigation_update PRIMARY KEY (update_id),
    CONSTRAINT fk_update_case FOREIGN KEY (case_id) REFERENCES INVESTIGATION_CASE(case_id),
    CONSTRAINT fk_update_staff FOREIGN KEY (recorded_by) REFERENCES STAFF(s_id));







CREATE TABLE DIGITAL_EVIDENCE (
    evidence_id VARCHAR2(10),
    case_id VARCHAR2(10) NOT NULL,
    received_by  VARCHAR2(10) NOT NULL,
    evidence_type VARCHAR2(50) NOT NULL,
    evidence_description VARCHAR2(500) NOT NULL,
    source VARCHAR2(150) NOT NULL,
    submission_date DATE NOT NULL,
    storage_reference VARCHAR2(200) NOT NULL,
    evidence_status  VARCHAR2(30)  DEFAULT 'Collected' NOT NULL,
    CONSTRAINT pk_digital_evidence PRIMARY KEY (evidence_id),
    CONSTRAINT uq_evidence_storage UNIQUE (storage_reference),
    CONSTRAINT fk_evidence_case FOREIGN KEY (case_id) REFERENCES INVESTIGATION_CASE(case_id),
    CONSTRAINT fk_evidence_staff FOREIGN KEY (received_by) REFERENCES STAFF(s_id),
    CONSTRAINT ck_evidence_status CHECK (evidence_status IN ('Collected', 'In Storage', 'Under Analysis', 'Submitted to Court', 'Returned')));
    
    
    
    
    
    
    
CREATE TABLE EVIDENCE_CUSTODY (
    custody_id VARCHAR2(10),
    evidence_id VARCHAR2(10) NOT NULL,
    transferred_by VARCHAR2(10) NOT NULL,
    received_by VARCHAR2(10) NOT NULL,
    transfer_date DATE NOT NULL,
    transfer_reason VARCHAR2(200) NOT NULL,
    remarks VARCHAR2(300),
    CONSTRAINT pk_evidence_custody PRIMARY KEY(custody_id),
    CONSTRAINT fk_custody_evidence FOREIGN KEY(evidence_id) REFERENCES DIGITAL_EVIDENCE(evidence_id),
    CONSTRAINT fk_custody_from_staff FOREIGN KEY(transferred_by) REFERENCES STAFF(s_id),
    CONSTRAINT fk_custody_to_staff FOREIGN KEY(received_by) REFERENCES STAFF(s_id),
    CONSTRAINT ck_custody_diff_staff CHECK (transferred_by <> received_by));
    
    

    

    
    
    
    
INSERT INTO COMPLAINANT (c_id, c_name, c_phone, c_email, city, country)
VALUES ('C001', 'Tanvir Ahmed', '01711223344', 'tanvir.ahmed@gmail.com', 'Dhaka', 'Bangladesh');

INSERT INTO COMPLAINANT (c_id, c_name, c_phone, c_email, city, country)
VALUES ('C002', 'Nusrat Jahan', '01819334455', 'nusrat.jahan@yahoo.com', 'Chattogram', 'Bangladesh');

INSERT INTO COMPLAINANT (c_id, c_name, c_phone, c_email, city, country)
VALUES ('C003', 'Mahmudul Hasan', '01912445566', 'mahmud.hasan@outlook.com', 'Sylhet', 'Bangladesh');
COMMIT;







INSERT INTO STAFF (s_id, s_name, s_phone, s_email, s_designation, s_role, s_joining_date)
VALUES ('S001', 'Farhana Yasmin', '01755001122', 'farhana.yasmin@cyberunit.gov.bd', 'Sub-Inspector', 'Complaint Officer', TO_DATE('2022-03-15', 'YYYY-MM-DD'));

INSERT INTO STAFF (s_id, s_name, s_phone, s_email, s_designation, s_role, s_joining_date)
VALUES ('S002', 'Kamrul Islam', '01755002233', 'kamrul.islam@cyberunit.gov.bd', 'Inspector', 'Investigation Officer', TO_DATE('2021-07-01', 'YYYY-MM-DD'));

INSERT INTO STAFF (s_id, s_name, s_phone, s_email, s_designation, s_role, s_joining_date)
VALUES ('S003', 'Tariqul Alam', '01755003344', 'tariqul.alam@cyberunit.gov.bd', 'Additional SP', 'Supervisor', TO_DATE('2019-01-10', 'YYYY-MM-DD'));

COMMIT;





INSERT INTO COMPLAINT (com_id, c_id, received_by, com_date, incident_date, incident_type, incident_description, com_status)
VALUES ('CM001', 'C001', 'S001', TO_DATE('2026-11-02', 'YYYY-MM-DD'), TO_DATE('2026-11-01', 'YYYY-MM-DD'), 'Fake Social Media Account', 'Fake Facebook profile created using victim photo and sending scam messages.', 'Accepted');

INSERT INTO COMPLAINT (com_id, c_id, received_by, com_date, incident_date, incident_type, incident_description, com_status)
VALUES ('CM002', 'C002', 'S001', TO_DATE('2026-11-06', 'YYYY-MM-DD'), TO_DATE('2026-11-05', 'YYYY-MM-DD'), 'Financial Scam', 'Victim lost 45,000 BDT through a fake mobile banking OTP phishing link.', 'Accepted');

INSERT INTO COMPLAINT (com_id, c_id, received_by, com_date, incident_date, incident_type, incident_description, com_status)
VALUES ('CM003', 'C003', 'S001', TO_DATE('2026-11-12', 'YYYY-MM-DD'), TO_DATE('2026-11-10', 'YYYY-MM-DD'), 'Hacked Account', 'Business Instagram page hacked and used to promote fraudulent products.', 'Accepted');
COMMIT;

SELECT * FROM COMPLAINT;




INSERT INTO INVESTIGATION_CASE (case_id, com_id, case_title, case_description, opening_date, priority, case_status, closing_date, final_findings)
VALUES ('CS001', 'CM001', 'Fake Facebook Impersonation Case', 'Investigation into impersonation and defamation via fake social media profile.', TO_DATE('2026-11-03', 'YYYY-MM-DD'), 'High', 'Under Investigation', NULL, NULL);

INSERT INTO INVESTIGATION_CASE (case_id, com_id, case_title, case_description, opening_date, priority, case_status, closing_date, final_findings)
VALUES ('CS002', 'CM002', 'Mobile Banking OTP Phishing Scam', 'Tracing phishing URL, scammer mobile number, and transaction trail.', TO_DATE('2026-11-07', 'YYYY-MM-DD'), 'Critical', 'Open', NULL, NULL);

INSERT INTO INVESTIGATION_CASE (case_id, com_id, case_title, case_description, opening_date, priority, case_status, closing_date, final_findings)
VALUES ('CS003', 'CM003', 'Business Instagram Account Hijack', 'Recovery analysis and IP tracing for compromised business page.', TO_DATE('2026-11-13', 'YYYY-MM-DD'), 'Medium', 'Closed', TO_DATE('2026-11-28', 'YYYY-MM-DD'), 'Account recovered; attacker IP traced to proxy server and report submitted.');

COMMIT;


INSERT INTO CASE_ASSIGNMENT (assignment_id, case_id, officer_id, supervisor_id, assigned_date, assignment_end_date, assignment_status)
VALUES ('AS001', 'CS001', 'S002', 'S003', TO_DATE('2026-11-03', 'YYYY-MM-DD'), NULL, 'Active');

INSERT INTO CASE_ASSIGNMENT (assignment_id, case_id, officer_id, supervisor_id, assigned_date, assignment_end_date, assignment_status)
VALUES ('AS002', 'CS002', 'S002', 'S003', TO_DATE('2026-11-07', 'YYYY-MM-DD'), NULL, 'Active');

INSERT INTO CASE_ASSIGNMENT (assignment_id, case_id, officer_id, supervisor_id, assigned_date, assignment_end_date, assignment_status)
VALUES ('AS003', 'CS003', 'S001', 'S003', TO_DATE('2026-11-13', 'YYYY-MM-DD'), TO_DATE('2026-11-28', 'YYYY-MM-DD'), 'Completed');
COMMIT;


INSERT INTO INVESTIGATION_UPDATE (update_id, case_id, recorded_by, update_date, activity_description, findings, next_action)
VALUES ('UP001', 'CS001', 'S002', TO_DATE('2026-11-05', 'YYYY-MM-DD'), 'Reviewed fake profile URL and preserved screenshots.', 'Profile created using newly registered SIM.', 'Request subscriber info from telecom operator.');

INSERT INTO INVESTIGATION_UPDATE (update_id, case_id, recorded_by, update_date, activity_description, findings, next_action)
VALUES ('UP002', 'CS002', 'S002', TO_DATE('2026-11-09', 'YYYY-MM-DD'), 'Analyzed phishing domain and transaction ID.', 'Funds routed to two agent numbers in Dhaka.', 'Freeze suspected accounts and collect CCTV.');

INSERT INTO INVESTIGATION_UPDATE (update_id, case_id, recorded_by, update_date, activity_description, findings, next_action)
VALUES ('UP003', 'CS003', 'S003', TO_DATE('2026-11-28', 'YYYY-MM-DD'), 'Final supervisor review and case closure.', 'Page restored to rightful owner with 2FA enabled.', 'Archive case records.');
COMMIT;


INSERT INTO DIGITAL_EVIDENCE (evidence_id, case_id, received_by, evidence_type, evidence_description, source, submission_date, storage_reference, evidence_status)
VALUES ('EV001', 'CS001', 'S001', 'Screenshot', 'Screenshots of fake Facebook profile and abusive chat messages.', 'Complainant Mobile', TO_DATE('2026-11-02', 'YYYY-MM-DD'), 'NAS-DHK-01/CS001/EV001_fb.png', 'Under Analysis');

INSERT INTO DIGITAL_EVIDENCE (evidence_id, case_id, received_by, evidence_type, evidence_description, source, submission_date, storage_reference, evidence_status)
VALUES ('EV002', 'CS002', 'S002', 'Transaction Record', 'Mobile banking PDF statement and phishing SMS link.', 'Bank and Victim Phone', TO_DATE('2026-11-06', 'YYYY-MM-DD'), 'NAS-DHK-01/CS002/EV002_txn.pdf', 'In Storage');

INSERT INTO DIGITAL_EVIDENCE (evidence_id, case_id, received_by, evidence_type, evidence_description, source, submission_date, storage_reference, evidence_status)
VALUES ('EV003', 'CS003', 'S001', 'Video and Login Log', 'Screen recording of hacked page activity and login alert emails.', 'Complainant Email', TO_DATE('2026-11-12', 'YYYY-MM-DD'), 'NAS-DHK-01/CS003/EV003_log.mp4', 'Submitted to Court');
COMMIT;



INSERT INTO EVIDENCE_CUSTODY (custody_id, evidence_id, transferred_by, received_by, transfer_date, transfer_reason, remarks)
VALUES ('CU001', 'EV001', 'S001', 'S002', TO_DATE('2026-11-03', 'YYYY-MM-DD'), 'Forensic Analysis', 'Transferred from Complaint Officer to Investigation Officer.');

INSERT INTO EVIDENCE_CUSTODY (custody_id, evidence_id, transferred_by, received_by, transfer_date, transfer_reason, remarks)
VALUES ('CU002', 'EV002', 'S002', 'S003', TO_DATE('2026-11-08', 'YYYY-MM-DD'), 'Supervisor Verification', 'Submitted for transaction audit review.');

INSERT INTO EVIDENCE_CUSTODY (custody_id, evidence_id, transferred_by, received_by, transfer_date, transfer_reason, remarks)
VALUES ('CU003', 'EV003', 'S001', 'S003', TO_DATE('2026-11-14', 'YYYY-MM-DD'), 'Court Submission Review', 'Verified and prepared for final case report.');
COMMIT;





SELECT * FROM COMPLAINANT;
SELECT * FROM STAFF;
SELECT * FROM COMPLAINT;
SELECT * FROM INVESTIGATION_CASE;
SELECT * FROM CASE_ASSIGNMENT;
SELECT * FROM INVESTIGATION_UPDATE;
SELECT * FROM DIGITAL_EVIDENCE;
SELECT * FROM EVIDENCE_CUSTODY;


SELECT c.c_id, c.c_name, cm.com_id, cm.incident_type, ic.case_id, ic.case_status
FROM COMPLAINANT c
INNER JOIN COMPLAINT cm ON c.c_id = cm.c_id
INNER JOIN INVESTIGATION_CASE ic ON cm.com_id = ic.com_id;



SELECT s.s_id, s.s_name, s.s_role, ca.assignment_id, ca.case_id, ca.assignment_status
FROM STAFF s
LEFT OUTER JOIN CASE_ASSIGNMENT ca ON s.s_id = ca.officer_id;


SELECT cm.com_id, cm.incident_type, s.s_id, s.s_name, s.s_role
FROM COMPLAINT cm
RIGHT OUTER JOIN STAFF s ON cm.received_by = s.s_id;


SELECT s.s_id, s.s_name, e.evidence_id, e.evidence_type, e.evidence_status
FROM STAFF s
FULL OUTER JOIN DIGITAL_EVIDENCE e ON s.s_id = e.received_by;


SELECT case_id, case_title, priority, case_status
FROM INVESTIGATION_CASE
WHERE com_id IN (
    SELECT com_id
    FROM COMPLAINT
    WHERE c_id IN (SELECT c_id
                   FROM COMPLAINANT
                   WHERE city = 'Dhaka'));
                   
                   
SELECT s_id, s_name, s_designation, s_role, s_joining_date
FROM STAFF
WHERE s_joining_date = (
    SELECT MIN(s_joining_date)
    FROM STAFF);
    
    
CREATE OR REPLACE VIEW v_case_overview AS
SELECT ic.case_id,
       ic.case_title,
       ic.priority,
       ic.case_status,
       c.c_name AS complainant_name,
       cm.incident_type,
       s.s_name AS assigned_officer
       FROM INVESTIGATION_CASE ic
         JOIN COMPLAINT cm ON ic.com_id = cm.com_id
         JOIN COMPLAINANT c ON cm.c_id = c.c_id
         JOIN CASE_ASSIGNMENT ca ON ic.case_id = ca.case_id
         JOIN STAFF s ON ca.officer_id = s.s_id;   
         
         
         
GRANT CREATE VIEW TO SCOTT;         
         SELECT * FROM v_case_overview;
         
         
         
         
         
         
         
         
         
         
         
         
         
ALTER TABLE INVESTIGATION_CASE
DISABLE CONSTRAINT ck_case_priority;


SELECT constraint_name, status
FROM user_constraints
WHERE table_name = 'INVESTIGATION_CASE'
  AND constraint_name = 'CK_CASE_PRIORITY';
  
  
  
  ALTER TABLE INVESTIGATION_CASE
ENABLE CONSTRAINT ck_case_priority;
         