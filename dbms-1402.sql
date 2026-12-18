-- ============================================================
-- ONLINE MENTOR CONNECT AND CAREER GUIDANCE SYSTEM
-- MySQL 8.0 | DBMS Project SQL Script
-- Based on the uploaded project PDF (Phases 2, 3 and 4)
-- Run this file in MySQL Workbench from top to bottom.
-- ============================================================

CREATE DATABASE IF NOT EXISTS Mentor_Connect;
USE Mentor_Connect;

-- ============================================================
-- PHASE 3: CREATE TABLES
-- ============================================================

CREATE TABLE Department (
    Department_ID INT PRIMARY KEY,
    Department_Name VARCHAR(100) NOT NULL,
    Department_Code VARCHAR(20) NOT NULL UNIQUE,
    Contact_Email VARCHAR(254),
    Office_Location VARCHAR(120)
) ENGINE=InnoDB;

CREATE TABLE Student (
    Student_ID BIGINT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    Date_of_Birth DATE,
    Department_ID INT NOT NULL,
    Year_of_Study SMALLINT,
    Career_Interest VARCHAR(200),
    Student_Status VARCHAR(20) NOT NULL
        CHECK (Student_Status IN ('Active','Graduated','Suspended','Inactive')),
    FOREIGN KEY (Department_ID) REFERENCES Department(Department_ID)
) ENGINE=InnoDB;

CREATE TABLE Mentor (
    Mentor_ID BIGINT PRIMARY KEY,
    First_Name VARCHAR(60) NOT NULL,
    Last_Name VARCHAR(60) NOT NULL,
    Email VARCHAR(254) NOT NULL UNIQUE,
    Phone VARCHAR(20),
    Current_Organization VARCHAR(150),
    Job_Title VARCHAR(100),
    Experience_Years DECIMAL(4,1) CHECK (Experience_Years >= 0),
    Bio TEXT,
    Mentor_Status VARCHAR(20) NOT NULL
        CHECK (Mentor_Status IN ('Available','Busy','On_Leave','Inactive'))
) ENGINE=InnoDB;

CREATE TABLE Skill (
    Skill_ID INT PRIMARY KEY,
    Skill_Name VARCHAR(100) NOT NULL UNIQUE,
    Skill_Category VARCHAR(80),
    Skill_Description TEXT
) ENGINE=InnoDB;

CREATE TABLE Student_Skill (
    StudentSkill_ID BIGINT PRIMARY KEY,
    Student_ID BIGINT NOT NULL,
    Skill_ID INT NOT NULL,
    Proficiency_Level VARCHAR(20) NOT NULL
        CHECK (Proficiency_Level IN ('Beginner','Intermediate','Advanced','Expert')),
    Interest_Level SMALLINT CHECK (Interest_Level BETWEEN 1 AND 5),
    Added_Date DATE,
    UNIQUE (Student_ID, Skill_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID)
) ENGINE=InnoDB;

CREATE TABLE Mentor_Skill (
    MentorSkill_ID BIGINT PRIMARY KEY,
    Mentor_ID BIGINT NOT NULL,
    Skill_ID INT NOT NULL,
    Proficiency_Level VARCHAR(20) NOT NULL
        CHECK (Proficiency_Level IN ('Beginner','Intermediate','Advanced','Expert')),
    Years_of_Experience DECIMAL(4,1) CHECK (Years_of_Experience >= 0),
    Added_Date DATE,
    UNIQUE (Mentor_ID, Skill_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    FOREIGN KEY (Skill_ID) REFERENCES Skill(Skill_ID)
) ENGINE=InnoDB;

CREATE TABLE Mentoring_Request (
    Request_ID BIGINT PRIMARY KEY,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Request_Date TIMESTAMP NOT NULL,
    Request_Message TEXT,
    Request_Status VARCHAR(20) NOT NULL
        CHECK (Request_Status IN ('Pending','Accepted','Rejected','Cancelled','Completed')),
    Response_Date TIMESTAMP,
    Priority_Level VARCHAR(15)
        CHECK (Priority_Level IN ('Low','Normal','High','Urgent')),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID)
) ENGINE=InnoDB;

CREATE TABLE Mentoring_Session (
    Session_ID BIGINT PRIMARY KEY,
    Request_ID BIGINT NOT NULL UNIQUE,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Session_Title VARCHAR(150) NOT NULL,
    Session_Date DATE NOT NULL,
    Start_Time TIME NOT NULL,
    End_Time TIME NOT NULL,
    Session_Type VARCHAR(30),
    Session_Status VARCHAR(20) NOT NULL
        CHECK (Session_Status IN ('Scheduled','In_Progress','Completed','Cancelled')),
    Session_Notes TEXT,
    CHECK (End_Time > Start_Time),
    FOREIGN KEY (Request_ID) REFERENCES Mentoring_Request(Request_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID)
) ENGINE=InnoDB;

CREATE TABLE Appointment (
    Appointment_ID BIGINT PRIMARY KEY,
    Session_ID BIGINT NOT NULL UNIQUE,
    Booking_Date TIMESTAMP NOT NULL,
    Appointment_Status VARCHAR(20) NOT NULL
        CHECK (Appointment_Status IN ('Scheduled','Confirmed','Completed','Cancelled','No_Show')),
    Meeting_Mode VARCHAR(10) NOT NULL
        CHECK (Meeting_Mode IN ('Online','Offline','Hybrid')),
    Meeting_Link TEXT,
    FOREIGN KEY (Session_ID) REFERENCES Mentoring_Session(Session_ID)
) ENGINE=InnoDB;

CREATE TABLE Resource (
    Resource_ID BIGINT PRIMARY KEY,
    Mentor_ID BIGINT NOT NULL,
    Resource_Title VARCHAR(200) NOT NULL,
    Resource_Type VARCHAR(20) NOT NULL
        CHECK (Resource_Type IN ('Article','Video','Document','Course','Link')),
    Description TEXT,
    Upload_Date DATE NOT NULL,
    Resource_Link TEXT NOT NULL,
    Resource_Status VARCHAR(20),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID)
) ENGINE=InnoDB;

CREATE TABLE Student_Resource (
    Student_ID BIGINT NOT NULL,
    Resource_ID BIGINT NOT NULL,
    Access_Date TIMESTAMP,
    PRIMARY KEY (Student_ID, Resource_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Resource_ID) REFERENCES Resource(Resource_ID)
) ENGINE=InnoDB;

CREATE TABLE Feedback (
    Feedback_ID BIGINT PRIMARY KEY,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Session_ID BIGINT NOT NULL,
    Rating SMALLINT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    Comment TEXT,
    Feedback_Date TIMESTAMP NOT NULL,
    Feedback_Type VARCHAR(30),
    UNIQUE (Student_ID, Session_ID),
    FOREIGN KEY (Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Mentor_ID) REFERENCES Mentor(Mentor_ID),
    FOREIGN KEY (Session_ID) REFERENCES Mentoring_Session(Session_ID)
) ENGINE=InnoDB;

CREATE TABLE Message (
    Message_ID BIGINT PRIMARY KEY,
    Message_Content TEXT NOT NULL,
    Sent_Time TIMESTAMP NOT NULL,
    Message_Status VARCHAR(20),
    Attachment_Reference TEXT,
    Sender_Student_ID BIGINT,
    Sender_Mentor_ID BIGINT,
    Recipient_Student_ID BIGINT,
    Recipient_Mentor_ID BIGINT,
    CHECK (
        (Sender_Student_ID IS NOT NULL AND Sender_Mentor_ID IS NULL)
        OR (Sender_Student_ID IS NULL AND Sender_Mentor_ID IS NOT NULL)
    ),
    CHECK (
        (Recipient_Student_ID IS NOT NULL AND Recipient_Mentor_ID IS NULL)
        OR (Recipient_Student_ID IS NULL AND Recipient_Mentor_ID IS NOT NULL)
    ),
    FOREIGN KEY (Sender_Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Sender_Mentor_ID) REFERENCES Mentor(Mentor_ID),
    FOREIGN KEY (Recipient_Student_ID) REFERENCES Student(Student_ID),
    FOREIGN KEY (Recipient_Mentor_ID) REFERENCES Mentor(Mentor_ID)
) ENGINE=InnoDB;

-- ============================================================
-- PHASE 3: SAMPLE DATA
-- Insert parent records before child records.
-- These are fictional demonstration records from the report.
-- ============================================================

INSERT INTO Department VALUES
(1, 'Computer Science', 'CSE', 'cse@college.edu', 'Block A');

INSERT INTO Student VALUES
(1001, 'Aarav', 'Sharma', 'aarav@college.edu', '9876500001',
 '2005-04-10', 1, 2, 'Data Science', 'Active'),
(1002, 'Riya', 'Verma', 'riya@college.edu', '9876500002',
 '2006-02-14', 1, 1, 'Web Development', 'Active');

INSERT INTO Mentor VALUES
(2001, 'Neha', 'Kapoor', 'neha@college.edu', '9876500010',
 'TechNova', 'Software Engineer', 5.0, 'Backend mentor', 'Available');

INSERT INTO Skill VALUES
(10, 'Python', 'Programming', 'Python programming language'),
(11, 'SQL', 'Database', 'Relational database querying');

INSERT INTO Student_Skill VALUES
(3001, 1001, 10, 'Intermediate', 4, '2026-09-01'),
(3002, 1002, 11, 'Beginner', 5, '2026-09-02');

INSERT INTO Mentor_Skill VALUES
(4001, 2001, 10, 'Expert', 5.0, '2026-08-01'),
(4002, 2001, 11, 'Advanced', 4.0, '2026-08-01');

INSERT INTO Mentoring_Request VALUES
(5001, 1001, 2001, '2026-10-01 10:00:00',
 'Need help with Python', 'Accepted', '2026-10-01 12:00:00', 'High');

INSERT INTO Mentoring_Session VALUES
(6001, 5001, 1001, 2001, 'Python Career Guidance',
 '2026-10-05', '10:00:00', '11:00:00', 'Online',
 'Completed', 'Discussed roadmap');

INSERT INTO Appointment VALUES
(7001, 6001, '2026-10-02 09:00:00',
 'Completed', 'Online', 'https://meet.example/session');

INSERT INTO Resource VALUES
(8001, 2001, 'Python Roadmap', 'Document',
 'Beginner to advanced roadmap', '2026-10-03',
 'https://example.com/python', 'Active');

INSERT INTO Student_Resource VALUES
(1001, 8001, '2026-10-04 15:00:00');

INSERT INTO Feedback VALUES
(9001, 1001, 2001, 6001, 5, 'Very useful session',
 '2026-10-05 11:05:00', 'Session');

INSERT INTO Message VALUES
(9101, 'Thank you for the guidance', '2026-10-05 11:10:00',
 'Read', NULL, 1001, NULL, NULL, 2001);

-- ============================================================
-- PHASE 3: JOIN QUERIES
-- ============================================================

-- Query 1: Student, department and skills
SELECT s.Student_ID, s.First_Name, d.Department_Name,
       sk.Skill_Name, ss.Proficiency_Level
FROM Student s
JOIN Department d ON s.Department_ID = d.Department_ID
JOIN Student_Skill ss ON s.Student_ID = ss.Student_ID
JOIN Skill sk ON ss.Skill_ID = sk.Skill_ID
ORDER BY s.Student_ID;

-- Query 2: Mentoring request and session
SELECT r.Request_ID,
       st.First_Name AS Student,
       m.First_Name AS Mentor,
       r.Request_Status,
       se.Session_Title,
       se.Session_Status
FROM Mentoring_Request r
JOIN Student st ON r.Student_ID = st.Student_ID
JOIN Mentor m ON r.Mentor_ID = m.Mentor_ID
LEFT JOIN Mentoring_Session se ON r.Request_ID = se.Request_ID;

-- Query 3: Resources accessed by students
SELECT re.Resource_Title,
       m.First_Name AS Mentor,
       s.First_Name AS Student,
       sr.Access_Date
FROM Student_Resource sr
JOIN Student s ON sr.Student_ID = s.Student_ID
JOIN Resource re ON sr.Resource_ID = re.Resource_ID
JOIN Mentor m ON re.Mentor_ID = m.Mentor_ID;

-- Useful additional SELECT queries
SELECT * FROM Department;
SELECT * FROM Student;
SELECT * FROM Mentor;
SELECT * FROM Skill;
SELECT * FROM Mentoring_Request;
SELECT * FROM Mentoring_Session;
SELECT * FROM Appointment;
SELECT * FROM Resource;
SELECT * FROM Feedback;
SELECT * FROM Message;

-- ============================================================
-- PHASE 4: CURSOR PROCEDURE 1
-- Pending mentoring request report
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_cursor_pending_request_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_request_id BIGINT;
    DECLARE v_student_id BIGINT;
    DECLARE v_mentor_id BIGINT;
    DECLARE v_request_date TIMESTAMP;
    DECLARE v_status VARCHAR(20);

    DECLARE cur_requests CURSOR FOR
        SELECT Request_ID, Student_ID, Mentor_ID, Request_Date, Request_Status
        FROM Mentoring_Request
        ORDER BY Request_Date;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_request_report;
    CREATE TEMPORARY TABLE tmp_request_report (
        Request_ID BIGINT,
        Student_ID BIGINT,
        Mentor_ID BIGINT,
        Request_Date TIMESTAMP,
        Request_Status VARCHAR(20),
        Review_Note VARCHAR(40)
    );

    OPEN cur_requests;

    request_loop: LOOP
        FETCH cur_requests
        INTO v_request_id, v_student_id, v_mentor_id, v_request_date, v_status;

        IF v_done THEN
            LEAVE request_loop;
        END IF;

        INSERT INTO tmp_request_report
        VALUES (
            v_request_id, v_student_id, v_mentor_id, v_request_date, v_status,
            CASE WHEN v_status = 'Pending'
                 THEN 'Needs mentor response'
                 ELSE 'No action pending' END
        );
    END LOOP;

    CLOSE cur_requests;

    SELECT r.Request_ID,
           CONCAT(s.First_Name, ' ', s.Last_Name) AS Student_Name,
           CONCAT(m.First_Name, ' ', m.Last_Name) AS Mentor_Name,
           r.Request_Date, r.Request_Status, r.Review_Note
    FROM tmp_request_report r
    JOIN Student s ON s.Student_ID = r.Student_ID
    JOIN Mentor m ON m.Mentor_ID = r.Mentor_ID
    ORDER BY r.Request_Date;

    DROP TEMPORARY TABLE IF EXISTS tmp_request_report;
END$$

DELIMITER ;

CALL sp_cursor_pending_request_report();

-- ============================================================
-- PHASE 4: CURSOR PROCEDURE 2
-- Mentor session workload report
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_cursor_mentor_workload_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_mentor_id BIGINT;
    DECLARE v_mentor_name VARCHAR(130);
    DECLARE v_total INT;
    DECLARE v_completed INT;
    DECLARE v_scheduled INT;

    DECLARE cur_mentors CURSOR FOR
        SELECT m.Mentor_ID,
               CONCAT(m.First_Name, ' ', m.Last_Name),
               COUNT(se.Session_ID),
               SUM(CASE WHEN se.Session_Status = 'Completed' THEN 1 ELSE 0 END),
               SUM(CASE WHEN se.Session_Status = 'Scheduled' THEN 1 ELSE 0 END)
        FROM Mentor m
        LEFT JOIN Mentoring_Session se ON se.Mentor_ID = m.Mentor_ID
        GROUP BY m.Mentor_ID, m.First_Name, m.Last_Name
        ORDER BY m.Mentor_ID;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    DROP TEMPORARY TABLE IF EXISTS tmp_mentor_workload;
    CREATE TEMPORARY TABLE tmp_mentor_workload (
        Mentor_ID BIGINT,
        Mentor_Name VARCHAR(130),
        Total_Sessions INT,
        Completed_Sessions INT,
        Scheduled_Sessions INT
    );

    OPEN cur_mentors;

    mentor_loop: LOOP
        FETCH cur_mentors
        INTO v_mentor_id, v_mentor_name, v_total, v_completed, v_scheduled;

        IF v_done THEN
            LEAVE mentor_loop;
        END IF;

        INSERT INTO tmp_mentor_workload
        VALUES (v_mentor_id, v_mentor_name, v_total, v_completed, v_scheduled);
    END LOOP;

    CLOSE cur_mentors;

    SELECT * FROM tmp_mentor_workload
    ORDER BY Total_Sessions DESC, Mentor_ID;

    DROP TEMPORARY TABLE IF EXISTS tmp_mentor_workload;
END$$

DELIMITER ;

CALL sp_cursor_mentor_workload_report();

-- ============================================================
-- PHASE 4: STORED PROCEDURE 1
-- Submit a mentoring request
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_submit_mentoring_request(
    IN p_request_id BIGINT,
    IN p_student_id BIGINT,
    IN p_mentor_id BIGINT,
    IN p_message TEXT,
    IN p_priority VARCHAR(15),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_student_status VARCHAR(20);
    DECLARE v_mentor_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Request failed; transaction rolled back';
        RESIGNAL;
    END;

    IF p_request_id IS NULL OR p_student_id IS NULL OR p_mentor_id IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Request and participant IDs are required';
    END IF;

    IF p_priority NOT IN ('Low','Normal','High','Urgent') OR p_priority IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid request priority';
    END IF;

    START TRANSACTION;

    SELECT Student_Status INTO v_student_status
    FROM Student WHERE Student_ID = p_student_id;

    SELECT Mentor_Status INTO v_mentor_status
    FROM Mentor WHERE Mentor_ID = p_mentor_id;

    IF v_student_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Only active students can submit requests';
    END IF;

    IF v_mentor_status <> 'Available' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Selected mentor is not available';
    END IF;

    INSERT INTO Mentoring_Request
        (Request_ID, Student_ID, Mentor_ID, Request_Date,
         Request_Message, Request_Status, Priority_Level)
    VALUES
        (p_request_id, p_student_id, p_mentor_id, CURRENT_TIMESTAMP,
         p_message, 'Pending', p_priority);

    COMMIT;
    SET p_result = 'Mentoring request submitted successfully';
END$$

DELIMITER ;

-- Example: use an unused Request_ID.
-- CALL sp_submit_mentoring_request(
--     5002, 1001, 2001, 'I need career guidance in Python',
--     'High', @request_result
-- );
-- SELECT @request_result AS Result;

-- ============================================================
-- PHASE 4: STORED PROCEDURE 2
-- Respond to a mentoring request
-- ============================================================

DELIMITER $$

CREATE PROCEDURE sp_respond_to_request(
    IN p_request_id BIGINT,
    IN p_new_status VARCHAR(20),
    OUT p_result VARCHAR(100)
)
BEGIN
    DECLARE v_rows INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_result = 'Response failed; transaction rolled back';
        RESIGNAL;
    END;

    IF p_new_status NOT IN ('Accepted','Rejected','Cancelled') OR p_new_status IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Status must be Accepted, Rejected, or Cancelled';
    END IF;

    START TRANSACTION;

    UPDATE Mentoring_Request
    SET Request_Status = p_new_status,
        Response_Date = CURRENT_TIMESTAMP
    WHERE Request_ID = p_request_id
      AND Request_Status = 'Pending';

    SET v_rows = ROW_COUNT();

    IF v_rows = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Request not found or is not Pending';
    END IF;

    COMMIT;
    SET p_result = 'Request response saved successfully';
END$$

DELIMITER ;

-- Example: run after creating request 5002 using the procedure above.
-- CALL sp_respond_to_request(5002, 'Accepted', @response_result);
-- SELECT @response_result AS Result;

-- ============================================================
-- PHASE 4: FUNCTION 1
-- Calculate a mentor's average rating
-- ============================================================

DELIMITER $$

CREATE FUNCTION fn_mentor_average_rating(p_mentor_id BIGINT)
RETURNS DECIMAL(4,2)
READS SQL DATA
BEGIN
    DECLARE v_average DECIMAL(4,2) DEFAULT 0.00;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    IF p_mentor_id IS NULL OR p_mentor_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid Mentor_ID is required';
    END IF;

    SELECT COALESCE(ROUND(AVG(Rating), 2), 0.00)
    INTO v_average
    FROM Feedback
    WHERE Mentor_ID = p_mentor_id;

    RETURN v_average;
END$$

DELIMITER ;

SELECT fn_mentor_average_rating(2001) AS Average_Rating;

-- ============================================================
-- PHASE 4: FUNCTION 2
-- Count a student's completed sessions
-- ============================================================

DELIMITER $$

CREATE FUNCTION fn_student_completed_sessions(p_student_id BIGINT)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_count INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        RESIGNAL;
    END;

    IF p_student_id IS NULL OR p_student_id <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A valid Student_ID is required';
    END IF;

    SELECT COUNT(*)
    INTO v_count
    FROM Mentoring_Session
    WHERE Student_ID = p_student_id
      AND Session_Status = 'Completed';

    RETURN v_count;
END$$

DELIMITER ;

SELECT fn_student_completed_sessions(1001) AS Completed_Sessions;

-- ============================================================
-- PHASE 4: TRIGGER 1
-- Validate feedback before insert
-- ============================================================

DELIMITER $$

CREATE TRIGGER trg_feedback_before_insert
BEFORE INSERT ON Feedback
FOR EACH ROW
BEGIN
    DECLARE v_match_count INT DEFAULT 0;
    DECLARE v_session_status VARCHAR(20);

    IF NEW.Rating < 1 OR NEW.Rating > 5 OR NEW.Rating IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback rating must be between 1 and 5';
    END IF;

    SELECT COUNT(*), COALESCE(MAX(Session_Status), '')
    INTO v_match_count, v_session_status
    FROM Mentoring_Session
    WHERE Session_ID = NEW.Session_ID
      AND Student_ID = NEW.Student_ID
      AND Mentor_ID = NEW.Mentor_ID;

    IF v_match_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback participants do not match the session';
    END IF;

    IF v_session_status <> 'Completed' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Feedback is allowed only after session completion';
    END IF;
END$$

DELIMITER ;

-- ============================================================
-- PHASE 4: TRIGGER 2
-- Audit newly inserted feedback
-- ============================================================

CREATE TABLE IF NOT EXISTS Feedback_Audit (
    Audit_ID BIGINT AUTO_INCREMENT PRIMARY KEY,
    Feedback_ID BIGINT NOT NULL,
    Student_ID BIGINT NOT NULL,
    Mentor_ID BIGINT NOT NULL,
    Rating SMALLINT NOT NULL,
    Audit_Time TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

DELIMITER $$

CREATE TRIGGER trg_feedback_after_insert_audit
AFTER INSERT ON Feedback
FOR EACH ROW
BEGIN
    INSERT INTO Feedback_Audit
        (Feedback_ID, Student_ID, Mentor_ID, Rating, Audit_Time)
    VALUES
        (NEW.Feedback_ID, NEW.Student_ID, NEW.Mentor_ID,
         NEW.Rating, CURRENT_TIMESTAMP);
END$$

DELIMITER ;

-- ============================================================
-- TEST / VIEW AUDIT DATA
-- Use a new Feedback_ID and a session without existing feedback.
-- The sample Feedback row already uses Session_ID 6001.
-- ============================================================

-- Example only; uncomment and use a fresh Session_ID and Feedback_ID:
-- INSERT INTO Feedback
--     (Feedback_ID, Student_ID, Mentor_ID, Session_ID,
--      Rating, Comment, Feedback_Date, Feedback_Type)
-- VALUES
--     (9004, 1001, 2001, 6001, 4,
--      'Useful session', CURRENT_TIMESTAMP, 'Session');

-- SELECT Audit_ID, Feedback_ID, Student_ID, Mentor_ID, Rating, Audit_Time
-- FROM Feedback_Audit;

-- ============================================================
-- END OF PROJECT SQL SCRIPT
-- Notes:
-- 1. Run CREATE TABLE and sample INSERT statements first.
-- 2. Run stored programs in MySQL Workbench with DELIMITER support.
-- 3. Sample data is illustrative. Avoid re-running INSERTs with
--    already-used primary keys.
-- 4. MySQL CHECK constraints are enforced in MySQL 8.0.16+.
-- ============================================================
