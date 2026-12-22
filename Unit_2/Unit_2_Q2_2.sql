
/*
====================================================
NAME: Sohom Sarkar
ROLL NUMBER: RU-25-11440
UNIT NUMBER: 2
QUESTION NUMBER: 2.2

PRACTICAL TITLE:
Relational Model, Keys and Integrity Constraints

DATABASE: mysql 8.0

OBJECTIVE:
To design an Online Examination System using
relational tables, candidate keys, primary keys,
foreign keys and integrity constraints.
====================================================
*/


-- ==================================================
-- PART 0: DATABASE ARCHITECTURE
-- ==================================================

/*
ONLINE EXAMINATION SYSTEM

                 SUBJECT
                    |
                   1:N
                    |
                   EXAM
                    |
                   1:N
                    |
                 QUESTION
                    |
                   1:N
                    |
             STUDENT_RESPONSE
                    |
                   N:1
                    |
                 STUDENT

RELATIONAL SCHEMA:

STUDENT(
    Student_ID PK,
    Student_Name,
    Email CK,
    Department
)

SUBJECT(
    Subject_ID PK,
    Subject_Code CK,
    Subject_Name
)

EXAM(
    Exam_ID PK,
    Exam_Name,
    Exam_Date,
    Subject_ID FK
)

QUESTION(
    Question_ID PK,
    Exam_ID FK,
    Question_No,
    Question_Text,
    Correct_Option
)

STUDENT_RESPONSE(
    Student_ID PK, FK,
    Exam_ID PK, FK,
    Question_ID PK, FK,
    Selected_Option,
    Marks_Awarded
)

CK = Candidate Key / Alternate Unique Key
PK = Primary Key
FK = Foreign Key

Student_Response uses a composite primary key.
*/
create DATABASE if not exists Online_Examination_System;
USE Online_Examination_System;

-- ==================================================
-- PART 1: REMOVE OLD TABLES IF THEY EXIST
-- ==================================================

DROP TABLE IF EXISTS Student_Response CASCADE;
DROP TABLE IF EXISTS Question CASCADE;
DROP TABLE IF EXISTS Exam CASCADE;
DROP TABLE IF EXISTS Subject CASCADE;
DROP TABLE IF EXISTS Student CASCADE;


-- ==================================================
-- PART 2: CREATE STUDENT TABLE
-- ==================================================

CREATE TABLE Student (
    student_id INT PRIMARY KEY,

    student_name VARCHAR(100) NOT NULL,

    email VARCHAR(100) UNIQUE NOT NULL,

    department VARCHAR(100) NOT NULL
);


-- ==================================================
-- PART 3: CREATE SUBJECT TABLE
-- ==================================================

CREATE TABLE Subject (
    subject_id INT PRIMARY KEY,

    subject_code VARCHAR(20) UNIQUE NOT NULL,

    subject_name VARCHAR(100) NOT NULL
);


-- ==================================================
-- PART 4: CREATE EXAM TABLE
-- ==================================================

CREATE TABLE Exam (
    exam_id INT PRIMARY KEY,

    exam_name VARCHAR(100) NOT NULL,

    exam_date DATE NOT NULL,

    subject_id INT NOT NULL,

    CONSTRAINT fk_exam_subject
    FOREIGN KEY (subject_id)
    REFERENCES Subject(subject_id),

    CONSTRAINT uq_exam_details
    UNIQUE (subject_id, exam_name, exam_date)
);


-- ==================================================
-- PART 5: CREATE QUESTION TABLE
-- ==================================================

CREATE TABLE Question (
    question_id INT PRIMARY KEY,

    exam_id INT NOT NULL,

    question_no INT NOT NULL,

    question_text VARCHAR(500) NOT NULL,

    correct_option CHAR(1) NOT NULL,

    CONSTRAINT chk_question_no
    CHECK (question_no > 0),

    CONSTRAINT chk_correct_option
    CHECK (correct_option IN ('A', 'B', 'C', 'D')),

    CONSTRAINT fk_question_exam
    FOREIGN KEY (exam_id)
    REFERENCES Exam(exam_id),

    CONSTRAINT uq_exam_question_no
    UNIQUE (exam_id, question_no),

    CONSTRAINT uq_exam_question_id
    UNIQUE (exam_id, question_id)
);


-- ==================================================
-- PART 6: CREATE STUDENT_RESPONSE TABLE
-- ==================================================

CREATE TABLE Student_Response (
    student_id INT NOT NULL,

    exam_id INT NOT NULL,

    question_id INT NOT NULL,

    selected_option CHAR(1),

    marks_awarded NUMERIC(4,2) DEFAULT 0,

    CONSTRAINT pk_student_response
    PRIMARY KEY (student_id, exam_id, question_id),

    CONSTRAINT fk_response_student
    FOREIGN KEY (student_id)
    REFERENCES Student(student_id),

    CONSTRAINT fk_response_question
    FOREIGN KEY (exam_id, question_id)
    REFERENCES Question(exam_id, question_id),

    CONSTRAINT chk_selected_option
    CHECK (
        selected_option IS NULL
        OR selected_option IN ('A', 'B', 'C', 'D')
    ),

    CONSTRAINT chk_marks
    CHECK (marks_awarded BETWEEN 0 AND 10)
);


-- ==================================================
-- PART 7: INSERT STUDENT RECORDS
-- ==================================================

INSERT INTO Student VALUES
(101, 'Aman Sharma', 'aman@gmail.com', 'CSE'),

(102, 'Riya Verma', 'riya@gmail.com', 'CSE'),

(103, 'Rahul Singh', 'rahul@gmail.com', 'Mechanical'),

(104, 'Priya Das', 'priya@gmail.com', 'Electrical'),

(105, 'Karan Patel', 'karan@gmail.com', 'CSE');


-- ==================================================
-- PART 8: INSERT SUBJECT RECORDS
-- ==================================================

INSERT INTO Subject VALUES
(201, 'CS101', 'Database Management System'),

(202, 'CS102', 'Java Programming'),

(203, 'CS103', 'Data Structures');


-- ==================================================
-- PART 9: INSERT EXAM RECORDS
-- ==================================================

INSERT INTO Exam VALUES
(301, 'DBMS Internal Exam', '2026-12-15', 201),

(302, 'Java Internal Exam', '2026-12-16', 202),

(303, 'DSA Internal Exam', '2026-12-17', 203);


-- ==================================================
-- PART 10: INSERT QUESTION RECORDS
-- ==================================================

INSERT INTO Question VALUES

(401, 301, 1,
 'What is the full form of DBMS?', 'B'),

(402, 301, 2,
 'Which language is used for SQL queries?', 'A'),

(403, 301, 3,
 'What is a primary key?', 'C'),

(404, 302, 1,
 'Which keyword creates a Java class?', 'B'),

(405, 302, 2,
 'Which method is the entry point in Java?', 'A'),

(406, 303, 1,
 'Which data structure follows FIFO?', 'C');


-- ==================================================
-- PART 11: INSERT STUDENT RESPONSES
-- ==================================================

INSERT INTO Student_Response VALUES

(101, 301, 401, 'B', 10),

(101, 301, 402, 'A', 10),

(101, 301, 403, 'C', 10),

(102, 301, 401, 'B', 10),

(102, 301, 402, 'B', 0),

(103, 301, 401, 'A', 0),

(104, 302, 404, 'B', 10),

(105, 303, 406, 'C', 10);


-- ==================================================
-- PART 12: DISPLAY ALL TABLES
-- ==================================================

SELECT * FROM Student;

SELECT * FROM Subject;

SELECT * FROM Exam;

SELECT * FROM Question;

SELECT * FROM Student_Response;


-- ==================================================
-- PART 13: DISPLAY STUDENT AND SUBJECT DETAILS
-- ==================================================

SELECT
    s.student_id,
    s.student_name,
    s.department
FROM Student s;


-- ==================================================
-- PART 14: DISPLAY EXAM AND SUBJECT DETAILS
-- ==================================================

SELECT
    e.exam_id,
    e.exam_name,
    e.exam_date,
    sub.subject_name
FROM Exam e
JOIN Subject sub
ON e.subject_id = sub.subject_id;


-- ==================================================
-- PART 15: DISPLAY EXAM QUESTIONS
-- ==================================================

SELECT
    e.exam_name,
    q.question_no,
    q.question_text,
    q.correct_option
FROM Question q
JOIN Exam e
ON q.exam_id = e.exam_id
ORDER BY e.exam_id, q.question_no;


-- ==================================================
-- PART 16: DISPLAY STUDENT ANSWERS
-- ==================================================

SELECT
    s.student_name,
    e.exam_name,
    q.question_no,
    sr.selected_option,
    sr.marks_awarded
FROM Student_Response sr
JOIN Student s
ON sr.student_id = s.student_id
JOIN Exam e
ON sr.exam_id = e.exam_id
JOIN Question q
ON sr.question_id = q.question_id
ORDER BY s.student_id, q.question_no;


-- ==================================================
-- PART 17: CALCULATE STUDENT TOTAL MARKS
-- ==================================================

SELECT
    s.student_id,
    s.student_name,
    e.exam_name,
    SUM(sr.marks_awarded) AS total_marks
FROM Student_Response sr
JOIN Student s
ON sr.student_id = s.student_id
JOIN Exam e
ON sr.exam_id = e.exam_id
GROUP BY
    s.student_id,
    s.student_name,
    e.exam_id,
    e.exam_name
ORDER BY s.student_id;


-- ==================================================
-- PART 18: DEMONSTRATE CANDIDATE KEYS
-- ==================================================

/*
Student:
Candidate Keys = student_id, email
Primary Key = student_id
Alternate Key = email

Subject:
Candidate Keys = subject_id, subject_code
Primary Key = subject_id
Alternate Key = subject_code

Exam:
Candidate Keys = exam_id,
(subject_id, exam_name, exam_date)

Question:
Candidate Keys = question_id,
(exam_id, question_no)

Student_Response:
Candidate Key =
(student_id, exam_id, question_id)

Primary Key =
(student_id, exam_id, question_id)
*/

-- Display unique constraints and primary keys
SELECT
    tc.table_name,
    tc.constraint_name,
    tc.constraint_type
FROM information_schema.table_constraints tc
WHERE tc.table_schema = 'public'
AND tc.table_name IN (
    'student',
    'subject',
    'exam',
    'question',
    'student_response'
)
ORDER BY tc.table_name;


-- ==================================================
-- PART 19: INVALID INSERT TEST 1
-- DOMAIN INTEGRITY
-- ==================================================

/*
Marks cannot be greater than 10.
The following invalid insert must be rejected.
*/

DELIMITER $$

CREATE PROCEDURE TestInvalidInsert()
BEGIN
    -- Catch the CHECK constraint violation (Error 3819)
    DECLARE EXIT HANDLER FOR 3819
    BEGIN
        SELECT 'Rejected successfully: Marks must be between 0 and 10.' AS Message;
    END;

    INSERT INTO Student_Response VALUES (101, 301, 403, 'C', 20);
    
    -- This line only runs if the insert unexpectedly succeeds
    SELECT 'Unexpected: Invalid insert accepted' AS Message;
END$$

DELIMITER ;

-- Execute the test and clean up
CALL TestInvalidInsert();
DROP PROCEDURE TestInvalidInsert;


-- ==================================================
-- PART 20: INVALID INSERT TEST 2
-- ENTITY INTEGRITY
-- ==================================================

/*
Student_ID is a primary key.
Duplicate Student_ID is not allowed.
*/

DELIMITER $$

DELIMITER $$

DROP PROCEDURE IF EXISTS TestDuplicateStudent$$

CREATE PROCEDURE TestDuplicateStudent()
BEGIN
    -- Catch duplicate entry error (Error 1062 / SQLSTATE 23000)
    DECLARE EXIT HANDLER FOR 1062
    BEGIN
        SELECT 'Rejected successfully: Duplicate Student ID is not allowed.' AS Notice;
    END;

    INSERT INTO Student VALUES (101, 'Duplicate Student', 'duplicate@gmail.com', 'CSE');
    SELECT 'Unexpected: Duplicate ID accepted' AS Notice;
END$$

DELIMITER ;

-- Run the procedure to test it
CALL TestDuplicateStudent();

DELIMITER ;

-- Run the test
CALL TestDuplicateStudent();


-- ==================================================
-- PART 21: INVALID INSERT TEST 3
-- REFERENTIAL INTEGRITY
-- ==================================================

/*
Subject_ID 999 does not exist.
Therefore, this exam cannot be inserted.
*/

DELIMITER $$

DROP PROCEDURE IF EXISTS TestInvalidForeignKey$$

DELIMITER $$

DROP PROCEDURE IF EXISTS TestInvalidForeignKey$$

CREATE PROCEDURE TestInvalidForeignKey()
BEGIN
    -- Catch foreign key constraint failure (MySQL Error 1452 / SQLSTATE 23000)
    DECLARE EXIT HANDLER FOR 1452
    BEGIN
        SELECT 'Rejected successfully: Referenced Subject does not exist.' AS Notice;
    END;

    INSERT INTO Exam VALUES (399, 'Invalid Exam', '2026-12-20', 999);
    SELECT 'Unexpected: Invalid foreign key accepted' AS Notice;
END$$

DELIMITER ;

-- Execute the procedure to verify the result
CALL TestInvalidForeignKey();


DELIMITER ;

CALL TestInvalidForeignKey();


-- ==================================================
-- PART 22: INVALID UPDATE TEST
-- DOMAIN INTEGRITY
-- ==================================================

/*
Selected option must be A, B, C or D.
The following update must be rejected.
*/

DELIMITER $$

DROP PROCEDURE IF EXISTS TestInvalidCheckOption$$

CREATE PROCEDURE TestInvalidCheckOption()
BEGIN
    -- Catch CHECK constraint violation (MySQL Error 3819 / SQLSTATE HY000)
    DECLARE EXIT HANDLER FOR 3819
    BEGIN
        SELECT 'Rejected successfully: Invalid answer option.' AS Notice;
    END;

    UPDATE Student_Response
    SET selected_option = 'Z'
    WHERE student_id = 101
      AND exam_id = 301
      AND question_id = 401;

    SELECT 'Unexpected: Invalid update accepted' AS Notice;
END$$

DELIMITER ;

-- Run the test
CALL TestInvalidCheckOption();

-- ==================================================
-- PART 23: VERIFY FINAL RECORD COUNTS
-- ==================================================

SELECT COUNT(*) AS total_students
FROM Student;

SELECT COUNT(*) AS total_subjects
FROM Subject;

SELECT COUNT(*) AS total_exams
FROM Exam;

SELECT COUNT(*) AS total_questions
FROM Question;

SELECT COUNT(*) AS total_responses
FROM Student_Response;


-- ==================================================
-- PART 24: FINAL VERIFICATION
-- ==================================================

SELECT
    s.student_name,
    sub.subject_name,
    e.exam_name,
    COUNT(sr.question_id) AS answered_questions,
    COALESCE(SUM(sr.marks_awarded), 0) AS total_marks
FROM Student s
CROSS JOIN Exam e
JOIN Subject sub
ON e.subject_id = sub.subject_id
LEFT JOIN Student_Response sr
ON s.student_id = sr.student_id
AND e.exam_id = sr.exam_id
GROUP BY
    s.student_id,
    s.student_name,
    sub.subject_name,
    e.exam_id,
    e.exam_name
HAVING COUNT(sr.question_id) > 0
ORDER BY s.student_id;

-- END OF PRACTICAL




          /*   ONLINE EXAMINATION SYSTEM
             ========================

                    SUBJECT
                  ------------
                  Subject_ID (PK)
                  Subject_Code (CK)
                  Subject_Name
                       |
                     1 : N
                       |
                      EXAM
                  ------------
                  Exam_ID (PK)
                  Exam_Name
                  Exam_Date
                  Subject_ID (FK)
                       |
                     1 : N
                       |
                    QUESTION
                  ------------
                  Question_ID (PK)
                  Question_No
                  Exam_ID (FK)
                  Question_Text
                  Correct_Option
                       |
                     1 : N
                       |
                STUDENT_RESPONSE
                ----------------
                Student_ID (PK, FK)
                Exam_ID (PK, FK)
                Question_ID (PK, FK)
                Selected_Option
                Marks_Awarded
                       |
                       |
                    STUDENT
                  ------------
                  Student_ID (PK)
                  Email (CK)
                  Student_Name
                  Department

RELATIONSHIPS:

1. One Subject can have many Exams (1:N).
2. One Exam contains many Questions (1:N).
3. One Student can submit many Responses (1:N).
4. One Question can receive many Student Responses (1:N).

STUDENT_RESPONSE is an associative entity
between STUDENT and QUESTION within an EXAM.

PRIMARY KEY:
Unique identifier of each record.

CANDIDATE KEY:
An attribute or combination that can uniquely
identify a record.

FOREIGN KEY:
Connects one table with another table.
