-- =====================================================================
-- College Database Management System
-- Student: Vishnu Mittal | Roll No: 2510993463 | 3rd Sem (G-15)
-- FILE 1: Database + CREATE TABLE statements (Phase 2 / Phase 3)
-- Run parent tables before child tables (order below is correct).
-- Requires MySQL 8.0.16+ (CHECK constraints are enforced from then on).
-- =====================================================================

DROP DATABASE IF EXISTS college_dbms;
CREATE DATABASE college_dbms;
USE college_dbms;

CREATE TABLE Department (
 Dept_ID INT PRIMARY KEY,
 Dept_Name VARCHAR(100) NOT NULL UNIQUE,
 Building_Block VARCHAR(30) NOT NULL,
 Building_Floor VARCHAR(20) NOT NULL,
 Establishment_Year SMALLINT,
 Contact_Extension VARCHAR(10)
);

CREATE TABLE Instructor (
 Instructor_ID INT PRIMARY KEY,
 Dept_ID INT NOT NULL,
 First_Name VARCHAR(60) NOT NULL,
 Last_Name VARCHAR(60) NOT NULL,
 Designation VARCHAR(30) NOT NULL CHECK
   (Designation IN ('Professor','Associate Professor','Assistant Professor')),
 Date_of_Joining DATE NOT NULL,
 Contact_Number VARCHAR(20),
 Email VARCHAR(254) UNIQUE,
 Salary DECIMAL(12,2) CHECK (Salary >= 0),
 FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID)
);

CREATE TABLE Instructor_Qualification (
 Instructor_ID INT NOT NULL,
 Qualification VARCHAR(100) NOT NULL,
 PRIMARY KEY (Instructor_ID, Qualification),
 FOREIGN KEY (Instructor_ID) REFERENCES Instructor(Instructor_ID)
);

CREATE TABLE Course (
 Course_Code VARCHAR(20) PRIMARY KEY,
 Dept_ID INT NOT NULL,
 Course_Title VARCHAR(150) NOT NULL,
 Credits TINYINT NOT NULL CHECK (Credits BETWEEN 1 AND 5),
 Course_Type VARCHAR(10) NOT NULL CHECK (Course_Type IN ('Core','Elective')),
 Semester_Offered TINYINT,
 Max_Seats INT CHECK (Max_Seats > 0),
 FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID)
);

CREATE TABLE Semester (
 Semester_ID INT PRIMARY KEY,
 Semester_No TINYINT NOT NULL,
 Academic_Year VARCHAR(9) NOT NULL,
 Start_Date DATE NOT NULL,
 End_Date DATE NOT NULL,
 CHECK (End_Date > Start_Date),
 UNIQUE (Semester_No, Academic_Year)
);

CREATE TABLE Classroom (
 Room_No VARCHAR(20) PRIMARY KEY,
 Building VARCHAR(80) NOT NULL,
 Capacity INT NOT NULL CHECK (Capacity > 0),
 Room_Type VARCHAR(10) NOT NULL CHECK (Room_Type IN ('Lecture','Lab'))
);

CREATE TABLE Section (
 Section_ID INT PRIMARY KEY,
 Dept_ID INT NOT NULL,
 Semester_ID INT NOT NULL,
 Room_No VARCHAR(20) NOT NULL,
 Section_Name VARCHAR(40) NOT NULL,
 Programme VARCHAR(80) NOT NULL,
 Year TINYINT NOT NULL,
 FOREIGN KEY (Dept_ID) REFERENCES Department(Dept_ID),
 FOREIGN KEY (Semester_ID) REFERENCES Semester(Semester_ID),
 FOREIGN KEY (Room_No) REFERENCES Classroom(Room_No)
);

CREATE TABLE Student (
 Roll_No VARCHAR(20) PRIMARY KEY,
 Section_ID INT NOT NULL,
 First_Name VARCHAR(60) NOT NULL,
 Last_Name VARCHAR(60) NOT NULL,
 Date_of_Birth DATE NOT NULL,
 Gender VARCHAR(20),
 Email VARCHAR(254) UNIQUE,
 Admission_Year SMALLINT NOT NULL,
 Street VARCHAR(120), City VARCHAR(80), State VARCHAR(80), Pincode VARCHAR(12),
 FOREIGN KEY (Section_ID) REFERENCES Section(Section_ID)
);

CREATE TABLE Student_Contact (
 Roll_No VARCHAR(20) NOT NULL,
 Contact_Number VARCHAR(20) NOT NULL,
 PRIMARY KEY (Roll_No, Contact_Number),
 FOREIGN KEY (Roll_No) REFERENCES Student(Roll_No)
);

CREATE TABLE Enrollment (
 Roll_No VARCHAR(20) NOT NULL,
 Course_Code VARCHAR(20) NOT NULL,
 Semester_ID INT NOT NULL,
 Enrollment_Date DATE NOT NULL,
 Attendance_Percentage DECIMAL(5,2) CHECK (Attendance_Percentage BETWEEN 0 AND 100),
 Grade VARCHAR(5),
 PRIMARY KEY (Roll_No, Course_Code, Semester_ID),
 FOREIGN KEY (Roll_No) REFERENCES Student(Roll_No),
 FOREIGN KEY (Course_Code) REFERENCES Course(Course_Code),
 FOREIGN KEY (Semester_ID) REFERENCES Semester(Semester_ID)
);

CREATE TABLE Course_Allocation (
 Instructor_ID INT NOT NULL,
 Course_Code VARCHAR(20) NOT NULL,
 Semester_ID INT NOT NULL,
 Section_ID INT NOT NULL,
 PRIMARY KEY (Instructor_ID, Course_Code, Semester_ID, Section_ID),
 FOREIGN KEY (Instructor_ID) REFERENCES Instructor(Instructor_ID),
 FOREIGN KEY (Course_Code) REFERENCES Course(Course_Code),
 FOREIGN KEY (Semester_ID) REFERENCES Semester(Semester_ID),
 FOREIGN KEY (Section_ID) REFERENCES Section(Section_ID)
);

CREATE TABLE Exam (
 Exam_ID INT PRIMARY KEY,
 Course_Code VARCHAR(20) NOT NULL,
 Semester_ID INT NOT NULL,
 Exam_Type VARCHAR(20) NOT NULL CHECK (Exam_Type IN ('Mid-Term','End-Term','Quiz')),
 Exam_Date DATE NOT NULL,
 Max_Marks DECIMAL(6,2) NOT NULL CHECK (Max_Marks > 0),
 FOREIGN KEY (Course_Code) REFERENCES Course(Course_Code),
 FOREIGN KEY (Semester_ID) REFERENCES Semester(Semester_ID)
);

CREATE TABLE Result (
 Exam_ID INT NOT NULL,
 Roll_No VARCHAR(20) NOT NULL,
 Marks_Obtained DECIMAL(6,2) NOT NULL CHECK (Marks_Obtained >= 0),
 PRIMARY KEY (Exam_ID, Roll_No),
 FOREIGN KEY (Exam_ID) REFERENCES Exam(Exam_ID),
 FOREIGN KEY (Roll_No) REFERENCES Student(Roll_No)
);

CREATE TABLE Fee_Payment (
 Receipt_No VARCHAR(30) PRIMARY KEY,
 Roll_No VARCHAR(20) NOT NULL,
 Amount_Paid DECIMAL(12,2) NOT NULL CHECK (Amount_Paid > 0),
 Payment_Date DATE NOT NULL,
 Payment_Mode VARCHAR(10) NOT NULL CHECK (Payment_Mode IN ('Cash','Card','Online','Cheque')),
 Fee_Type VARCHAR(10) NOT NULL CHECK (Fee_Type IN ('Tuition','Hostel','Exam')),
 Semester_ID INT NOT NULL,
 FOREIGN KEY (Roll_No) REFERENCES Student(Roll_No),
 FOREIGN KEY (Semester_ID) REFERENCES Semester(Semester_ID)
);

CREATE TABLE Book (
 ISBN VARCHAR(20) PRIMARY KEY,
 Title VARCHAR(200) NOT NULL,
 Publisher VARCHAR(120),
 Total_Copies INT NOT NULL CHECK (Total_Copies >= 0)
);

CREATE TABLE Book_Author (
 ISBN VARCHAR(20) NOT NULL,
 Author VARCHAR(120) NOT NULL,
 PRIMARY KEY (ISBN, Author),
 FOREIGN KEY (ISBN) REFERENCES Book(ISBN)
);

CREATE TABLE Book_Issue (
 ISBN VARCHAR(20) NOT NULL,
 Roll_No VARCHAR(20) NOT NULL,
 Issue_Date DATE NOT NULL,
 Due_Date DATE NOT NULL,
 Return_Date DATE,
 PRIMARY KEY (ISBN, Roll_No, Issue_Date),
 FOREIGN KEY (ISBN) REFERENCES Book(ISBN),
 FOREIGN KEY (Roll_No) REFERENCES Student(Roll_No),
 CHECK (Due_Date >= Issue_Date),
 CHECK (Return_Date IS NULL OR Return_Date >= Issue_Date)
);

USE college_dbms;

INSERT INTO Department VALUES
(1,'Computer Science','A','3',2010,'301'),
(2,'Management','B','2',2012,'205');

INSERT INTO Semester VALUES
(301,3,'2026-27','2026-07-01','2026-12-15');

INSERT INTO Classroom VALUES
('A-301','Block A',60,'Lecture'),
('A-LAB1','Block A',40,'Lab');

INSERT INTO Section VALUES
(15,1,301,'A-301','G-15','CSE AIML',2);

INSERT INTO Student VALUES
('2510993463',15,'Vishnu','Mittal','2007-05-10','Male',
 'vishnu.student@example.com',2025,'Sector 10','Rajpura','Punjab','140401');

INSERT INTO Student_Contact VALUES
('2510993463','9876543210');

INSERT INTO Instructor VALUES
(501,1,'Aman','Sharma','Assistant Professor','2021-08-01',
 '9811111111','aman.sharma@example.edu',65000.00);

INSERT INTO Instructor_Qualification VALUES
(501,'M.Tech Computer Science'),
(501,'B.Tech Computer Science');

INSERT INTO Course VALUES
('25CSE0204',1,'Object Oriented Programming',4,'Core',3,60),
('25CSE0209',1,'Database Management System',4,'Core',3,60);

INSERT INTO Enrollment VALUES
('2510993463','25CSE0204',301,'2026-07-10',92.50,'A'),
('2510993463','25CSE0209',301,'2026-07-10',88.00,'A');

INSERT INTO Course_Allocation VALUES
(501,'25CSE0204',301,15);

INSERT INTO Exam VALUES
(9001,'25CSE0204',301,'Mid-Term','2026-09-20',30.00),
(9002,'25CSE0204',301,'End-Term','2026-12-01',70.00);

INSERT INTO Result VALUES
(9001,'2510993463',26.00);

INSERT INTO Fee_Payment VALUES
('RCPT-2026-001','2510993463',175000.00,'2026-07-01','Online','Tuition',301);

INSERT INTO Book VALUES
('9780132350884','Clean Code','Prentice Hall',5);

INSERT INTO Book_Author VALUES
('9780132350884','Robert C. Martin');

INSERT INTO Book_Issue VALUES
('9780132350884','2510993463','2026-10-01','2026-10-15',NULL);

USE college_dbms;

-- ---------------------------------------------------------------------
-- Supporting tables (report Section 10)
-- ---------------------------------------------------------------------
DROP TABLE IF EXISTS Attendance_Processing_Report;
CREATE TABLE Attendance_Processing_Report (
  Report_ID INT AUTO_INCREMENT PRIMARY KEY,
  Roll_No VARCHAR(20) NOT NULL,
  Course_Code VARCHAR(20) NOT NULL,
  Semester_ID INT NOT NULL,
  Attendance_Percentage DECIMAL(5,2),
  Attendance_Status VARCHAR(20) NOT NULL,
  Processed_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS Overdue_Book_Report;
CREATE TABLE Overdue_Book_Report (
  Report_ID INT AUTO_INCREMENT PRIMARY KEY,
  ISBN VARCHAR(20) NOT NULL,
  Roll_No VARCHAR(20) NOT NULL,
  Issue_Date DATE NOT NULL,
  Due_Date DATE NOT NULL,
  Return_Date DATE,
  Days_Overdue INT NOT NULL,
  Issue_Status VARCHAR(30) NOT NULL,
  Processed_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DROP TABLE IF EXISTS Fee_Payment_Audit;
CREATE TABLE Fee_Payment_Audit (
  Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
  Receipt_No VARCHAR(30) NOT NULL,
  Old_Amount DECIMAL(12,2),
  New_Amount DECIMAL(12,2),
  Old_Payment_Mode VARCHAR(10),
  New_Payment_Mode VARCHAR(10),
  Changed_On DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

DROP PROCEDURE IF EXISTS sp_build_attendance_report;
DROP PROCEDURE IF EXISTS sp_build_overdue_book_report;
DROP PROCEDURE IF EXISTS sp_student_academic_summary;
DROP PROCEDURE IF EXISTS sp_record_fee_payment;
DROP FUNCTION  IF EXISTS fn_result_percentage;
DROP FUNCTION  IF EXISTS fn_calculate_book_fine;
DROP TRIGGER   IF EXISTS trg_validate_result_before_insert;
DROP TRIGGER   IF EXISTS trg_audit_fee_payment_update;

DELIMITER $$

-- ---------------------------------------------------------------------
-- CURSOR 1: sp_build_attendance_report
-- Reads every Enrollment row and writes a processed attendance report.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_build_attendance_report()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_roll VARCHAR(20);
  DECLARE v_course VARCHAR(20);
  DECLARE v_sem INT;
  DECLARE v_att DECIMAL(5,2);

  DECLARE cur_enroll CURSOR FOR
    SELECT Roll_No, Course_Code, Semester_ID, Attendance_Percentage
    FROM Enrollment;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  DELETE FROM Attendance_Processing_Report;

  OPEN cur_enroll;
  read_loop: LOOP
    FETCH cur_enroll INTO v_roll, v_course, v_sem, v_att;
    IF v_done = 1 THEN
      LEAVE read_loop;
    END IF;

    INSERT INTO Attendance_Processing_Report
      (Roll_No, Course_Code, Semester_ID, Attendance_Percentage, Attendance_Status)
    VALUES
      (v_roll, v_course, v_sem, v_att,
       IF(v_att IS NULL, 'Not Recorded', 'Recorded'));
  END LOOP;
  CLOSE cur_enroll;

  COMMIT;
END$$

-- ---------------------------------------------------------------------
-- CURSOR 2: sp_build_overdue_book_report
-- Reads every Book_Issue row and calculates overdue days.
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_build_overdue_book_report()
BEGIN
  DECLARE v_done INT DEFAULT 0;
  DECLARE v_isbn VARCHAR(20);
  DECLARE v_roll VARCHAR(20);
  DECLARE v_issue DATE;
  DECLARE v_due DATE;
  DECLARE v_return DATE;
  DECLARE v_days INT;
  DECLARE v_status VARCHAR(30);

  DECLARE cur_issue CURSOR FOR
    SELECT ISBN, Roll_No, Issue_Date, Due_Date, Return_Date
    FROM Book_Issue;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    RESIGNAL;
  END;

  START TRANSACTION;
  DELETE FROM Overdue_Book_Report;

  OPEN cur_issue;
  read_loop: LOOP
    FETCH cur_issue INTO v_isbn, v_roll, v_issue, v_due, v_return;
    IF v_done = 1 THEN
      LEAVE read_loop;
    END IF;

    -- returned book: use Return_Date; not returned: use today
    SET v_days = GREATEST(DATEDIFF(COALESCE(v_return, CURDATE()), v_due), 0);

    IF v_return IS NULL AND v_days > 0 THEN
      SET v_status = 'Overdue - Not Returned';
    ELSEIF v_return IS NULL THEN
      SET v_status = 'Issued - Not Due';
    ELSEIF v_days > 0 THEN
      SET v_status = 'Returned Late';
    ELSE
      SET v_status = 'Returned On Time';
    END IF;

    INSERT INTO Overdue_Book_Report
      (ISBN, Roll_No, Issue_Date, Due_Date, Return_Date, Days_Overdue, Issue_Status)
    VALUES
      (v_isbn, v_roll, v_issue, v_due, v_return, v_days, v_status);
  END LOOP;
  CLOSE cur_issue;

  COMMIT;
END$$

-- ---------------------------------------------------------------------
-- STORED PROCEDURE 1: sp_student_academic_summary
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_student_academic_summary(
  IN  p_roll_no VARCHAR(20),
  OUT p_course_count INT,
  OUT p_avg_attendance DECIMAL(5,2),
  OUT p_status VARCHAR(20)
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    SET p_course_count = -1;
    SET p_avg_attendance = -1;
    SET p_status = 'ERROR';
  END;

  SELECT COUNT(*), ROUND(AVG(Attendance_Percentage), 2)
    INTO p_course_count, p_avg_attendance
  FROM Enrollment
  WHERE Roll_No = p_roll_no;

  SET p_status = 'SUCCESS';
END$$

-- ---------------------------------------------------------------------
-- STORED PROCEDURE 2: sp_record_fee_payment (uses a transaction)
-- ---------------------------------------------------------------------
CREATE PROCEDURE sp_record_fee_payment(
  IN  p_receipt_no VARCHAR(30),
  IN  p_roll_no VARCHAR(20),
  IN  p_amount DECIMAL(12,2),
  IN  p_payment_date DATE,
  IN  p_payment_mode VARCHAR(10),
  IN  p_fee_type VARCHAR(10),
  IN  p_semester_id INT,
  OUT p_status VARCHAR(60)
)
BEGIN
  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN
    ROLLBACK;
    SET p_status = 'FAILED - PAYMENT NOT SAVED';
  END;

  START TRANSACTION;
  INSERT INTO Fee_Payment
    (Receipt_No, Roll_No, Amount_Paid, Payment_Date, Payment_Mode, Fee_Type, Semester_ID)
  VALUES
    (p_receipt_no, p_roll_no, p_amount, p_payment_date, p_payment_mode, p_fee_type, p_semester_id);
  COMMIT;

  SET p_status = 'SUCCESS - PAYMENT SAVED';
END$$

-- ---------------------------------------------------------------------
-- FUNCTION 1: fn_result_percentage
-- Returns (Marks_Obtained / Max_Marks) * 100, or NULL if not found/invalid.
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_result_percentage(p_exam_id INT, p_roll_no VARCHAR(20))
RETURNS DECIMAL(6,2)
READS SQL DATA
BEGIN
  DECLARE v_marks DECIMAL(6,2);
  DECLARE v_max DECIMAL(6,2);

  DECLARE EXIT HANDLER FOR NOT FOUND RETURN NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

  SELECT r.Marks_Obtained, ex.Max_Marks
    INTO v_marks, v_max
  FROM Result r
  JOIN Exam ex ON ex.Exam_ID = r.Exam_ID
  WHERE r.Exam_ID = p_exam_id AND r.Roll_No = p_roll_no;

  IF v_max IS NULL OR v_max <= 0 THEN
    RETURN NULL;
  END IF;

  RETURN ROUND((v_marks / v_max) * 100, 2);
END$$

-- ---------------------------------------------------------------------
-- FUNCTION 2: fn_calculate_book_fine
-- Fine = overdue days * rate per day. Rate is an input (no fixed rate
-- is defined in the case study).
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_calculate_book_fine(
  p_isbn VARCHAR(20),
  p_roll_no VARCHAR(20),
  p_issue_date DATE,
  p_rate_per_day DECIMAL(8,2)
)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
  DECLARE v_due DATE;
  DECLARE v_return DATE;
  DECLARE v_days INT;

  DECLARE EXIT HANDLER FOR NOT FOUND RETURN NULL;
  DECLARE EXIT HANDLER FOR SQLEXCEPTION RETURN NULL;

  IF p_rate_per_day IS NULL OR p_rate_per_day < 0 THEN
    RETURN NULL;
  END IF;

  SELECT Due_Date, Return_Date
    INTO v_due, v_return
  FROM Book_Issue
  WHERE ISBN = p_isbn AND Roll_No = p_roll_no AND Issue_Date = p_issue_date;

  SET v_days = DATEDIFF(COALESCE(v_return, CURDATE()), v_due);

  IF v_days <= 0 THEN
    RETURN 0;
  END IF;

  RETURN v_days * p_rate_per_day;
END$$

-- ---------------------------------------------------------------------
-- TRIGGER 1: trg_validate_result_before_insert
-- Rejects marks above Max_Marks and results for students who are not
-- enrolled in the exam's course + semester.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_validate_result_before_insert
BEFORE INSERT ON Result
FOR EACH ROW
BEGIN
  DECLARE v_found INT DEFAULT 1;
  DECLARE v_max DECIMAL(6,2);
  DECLARE v_course VARCHAR(20);
  DECLARE v_sem INT;
  DECLARE v_enrolled INT DEFAULT 0;

  DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_found = 0;

  SELECT Max_Marks, Course_Code, Semester_ID
    INTO v_max, v_course, v_sem
  FROM Exam
  WHERE Exam_ID = NEW.Exam_ID;

  IF v_found = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Result rejected: exam does not exist.';
  END IF;

  IF NEW.Marks_Obtained < 0 OR NEW.Marks_Obtained > v_max THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Result rejected: marks must be between 0 and the exam maximum.';
  END IF;

  SELECT COUNT(*) INTO v_enrolled
  FROM Enrollment
  WHERE Roll_No = NEW.Roll_No AND Course_Code = v_course AND Semester_ID = v_sem;

  IF v_enrolled = 0 THEN
    SIGNAL SQLSTATE '45000'
      SET MESSAGE_TEXT = 'Result rejected: student is not enrolled in this exam course and semester.';
  END IF;
END$$

-- ---------------------------------------------------------------------
-- TRIGGER 2: trg_audit_fee_payment_update
-- Stores OLD and NEW amount / payment mode after a Fee_Payment update.
-- ---------------------------------------------------------------------
CREATE TRIGGER trg_audit_fee_payment_update
AFTER UPDATE ON Fee_Payment
FOR EACH ROW
BEGIN
  INSERT INTO Fee_Payment_Audit
    (Receipt_No, Old_Amount, New_Amount, Old_Payment_Mode, New_Payment_Mode)
  VALUES
    (OLD.Receipt_No, OLD.Amount_Paid, NEW.Amount_Paid, OLD.Payment_Mode, NEW.Payment_Mode);
END$$

DELIMITER ;