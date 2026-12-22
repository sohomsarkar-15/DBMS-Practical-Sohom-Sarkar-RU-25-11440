
-- =====================================================
-- Name          : Sohom Sarkar
-- Roll Number   : RU-25-11440
-- Unit Number   : Unit 3
-- Question      : Q3.1
-- Practical     : Academic Records: DDL, DML & Constraints
-- DBMS          : MySQL 8.0
-- =====================================================


-- =====================================================
-- DATABASE ARCHITECTURE
--
--                  DATABASE USERS
--                       |
--          +------------+------------+
--          |            |            |
--        Admin        Faculty      Student
--          |            |            |
--          +------------+------------+
--                       |
--                EXTERNAL LEVEL
--                       |
--                CONCEPTUAL LEVEL
--                       |
--       +---------------+---------------+
--       |               |               |
--   Department       Student          Faculty
--       |               |               |
--       +----------- Course ------------+
--                       |
--                  Enrollment
--                       |
--                 INTERNAL LEVEL
--                       |
--             MySQL Database Storage
--
-- External Level:
-- Users access required academic information.
--
-- Conceptual Level:
-- Tables and relationships are defined.
--
-- Internal Level:
-- Data is stored in MySQL database files.
-- =====================================================


-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS Academic_Records;

USE Academic_Records;


-- STEP 2: DROP OLD TABLES

DROP TABLE IF EXISTS Enrollment;
DROP TABLE IF EXISTS Course;
DROP TABLE IF EXISTS Student;
DROP TABLE IF EXISTS Faculty;
DROP TABLE IF EXISTS Department;


-- STEP 3: CREATE DEPARTMENT TABLE

CREATE TABLE Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE,
    location VARCHAR(100)
);


-- STEP 4: CREATE FACULTY TABLE

CREATE TABLE Faculty (
    faculty_id INT PRIMARY KEY,
    faculty_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    dept_id INT NOT NULL,

    FOREIGN KEY (dept_id)
    REFERENCES Department(dept_id)
);


-- STEP 5: CREATE STUDENT TABLE

CREATE TABLE Student (
    student_id INT PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    age INT CHECK (age BETWEEN 16 AND 60),
    dept_id INT NOT NULL,

    FOREIGN KEY (dept_id)
    REFERENCES Department(dept_id)
);


-- STEP 6: CREATE COURSE TABLE

CREATE TABLE Course (
    course_id INT PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INT CHECK (credits BETWEEN 1 AND 6),
    dept_id INT NOT NULL,
    faculty_id INT NOT NULL,

    FOREIGN KEY (dept_id)
    REFERENCES Department(dept_id),

    FOREIGN KEY (faculty_id)
    REFERENCES Faculty(faculty_id)
);


-- STEP 7: CREATE ENROLLMENT TABLE

CREATE TABLE Enrollment (
    enrollment_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    course_id INT NOT NULL,
    enrollment_date DATE NOT NULL,
    grade VARCHAR(2),

    CHECK (grade IN ('A+', 'A', 'B+', 'B', 'C', 'F')),

    UNIQUE (student_id, course_id),

    FOREIGN KEY (student_id)
    REFERENCES Student(student_id),

    FOREIGN KEY (course_id)
    REFERENCES Course(course_id)
);


-- STEP 8: INSERT DEPARTMENTS

INSERT INTO Department VALUES
(1, 'Computer Science', 'Block A'),
(2, 'Mechanical Engineering', 'Block B'),
(3, 'Electronics Engineering', 'Block C');


-- STEP 9: INSERT FACULTY MEMBERS

INSERT INTO Faculty VALUES
(101, 'Rahul Sharma', 'rahul@college.com', 1),
(102, 'Priya Verma', 'priya@college.com', 1),
(103, 'Amit Singh', 'amit@college.com', 2),
(104, 'Neha Gupta', 'neha@college.com', 3);


-- STEP 10: INSERT STUDENTS

INSERT INTO Student VALUES
(201, 'Sohom Sarkar', 'sohom@gmail.com', 19, 1),
(202, 'Aarav Kumar', 'aarav@gmail.com', 20, 1),
(203, 'Riya Sharma', 'riya@gmail.com', 19, 2),
(204, 'Ankit Verma', 'ankit@gmail.com', 21, 2),
(205, 'Priya Singh', 'priya.student@gmail.com', 20, 3),
(206, 'Rahul Das', 'rahul@gmail.com', 22, 1),
(207, 'Sneha Patel', 'sneha@gmail.com', 19, 3),
(208, 'Karan Mehta', 'karan@gmail.com', 20, 2);


-- STEP 11: INSERT COURSES

INSERT INTO Course VALUES
(301, 'Database Management System', 4, 1, 101),
(302, 'Java Programming', 4, 1, 102),
(303, 'Data Structures', 4, 1, 101),
(304, 'Thermodynamics', 3, 2, 103),
(305, 'Digital Electronics', 3, 3, 104),
(306, 'Computer Networks', 4, 1, 102);


-- STEP 12: INSERT ENROLLMENTS

INSERT INTO Enrollment VALUES
(401, 201, 301, '2026-07-10', 'A'),
(402, 201, 302, '2026-07-11', 'A+'),
(403, 202, 301, '2026-07-10', 'B+'),
(404, 202, 303, '2026-07-12', 'A'),
(405, 203, 304, '2026-07-13', 'B'),
(406, 204, 304, '2026-07-13', 'A'),
(407, 205, 305, '2026-07-14', 'A+'),
(408, 206, 302, '2026-07-15', 'B+'),
(409, 206, 306, '2026-07-16', 'A'),
(410, 207, 305, '2026-07-14', 'B'),
(411, 208, 304, '2026-07-17', 'A'),
(412, 208, 301, '2026-07-18', 'B+');


-- STEP 13: ALTER TABLE OPERATIONS

ALTER TABLE Student
ADD COLUMN phone_number VARCHAR(15);

ALTER TABLE Student
MODIFY COLUMN phone_number VARCHAR(20);


-- STEP 14: UPDATE RECORDS

UPDATE Student
SET phone_number = '9876543210'
WHERE student_id = 201;

UPDATE Student
SET phone_number = '9876543211'
WHERE student_id = 202;

UPDATE Student
SET age = 20
WHERE student_id = 201;

UPDATE Course
SET credits = 5
WHERE course_id = 301;

UPDATE Enrollment
SET grade = 'A+'
WHERE enrollment_id = 403;


-- STEP 15: DELETE RECORD SAFELY

DELETE FROM Enrollment
WHERE student_id = 208;

DELETE FROM Student
WHERE student_id = 208;


-- STEP 16: DROP TABLE DEMONSTRATION

CREATE TABLE Practical_Temp (
    temp_id INT PRIMARY KEY,
    temp_name VARCHAR(50)
);

DROP TABLE Practical_Temp;


-- STEP 17: DISPLAY ALL TABLES

SELECT * FROM Department;

SELECT * FROM Faculty;

SELECT * FROM Student;

SELECT * FROM Course;

SELECT * FROM Enrollment;


-- STEP 18: STUDENT AND DEPARTMENT DETAILS

SELECT
    Student.student_id,
    Student.student_name,
    Department.dept_name
FROM Student
INNER JOIN Department
ON Student.dept_id = Department.dept_id;


-- STEP 19: COURSE AND FACULTY DETAILS

SELECT
    Course.course_name,
    Faculty.faculty_name,
    Department.dept_name
FROM Course
INNER JOIN Faculty
ON Course.faculty_id = Faculty.faculty_id
INNER JOIN Department
ON Course.dept_id = Department.dept_id;


-- STEP 20: STUDENT ENROLLMENT DETAILS

SELECT
    Student.student_name,
    Course.course_name,
    Enrollment.grade
FROM Enrollment
INNER JOIN Student
ON Enrollment.student_id = Student.student_id
INNER JOIN Course
ON Enrollment.course_id = Course.course_id;


-- STEP 21: COUNT RECORDS

SELECT 'Department' AS table_name, COUNT(*) AS total_records
FROM Department

UNION ALL

SELECT 'Faculty', COUNT(*) FROM Faculty

UNION ALL

SELECT 'Student', COUNT(*) FROM Student

UNION ALL

SELECT 'Course', COUNT(*) FROM Course

UNION ALL

SELECT 'Enrollment', COUNT(*) FROM Enrollment;


-- STEP 22: TEST INVALID CONSTRAINTS
-- Each block catches its own error so the procedure continues.

DELIMITER $$

CREATE PROCEDURE Test_Invalid_Constraints()
BEGIN

    -- Test 1: Duplicate Primary Key
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SELECT 'Test 1 Passed: Duplicate Primary Key rejected'
        AS Test_Result;

        INSERT INTO Department
        VALUES (1, 'Duplicate Department', 'Block D');
    END;


    -- Test 2: Duplicate Email
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SELECT 'Test 2 Passed: Duplicate Email rejected'
        AS Test_Result;

        INSERT INTO Student
        VALUES (209, 'Test Student', 'sohom@gmail.com',
                20, 1, NULL);
    END;


    -- Test 3: Invalid Age
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SELECT 'Test 3 Passed: Invalid Age rejected'
        AS Test_Result;

        INSERT INTO Student
        VALUES (210, 'Invalid Student', 'invalid@gmail.com',
                12, 1, NULL);
    END;


    -- Test 4: Invalid Foreign Key
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SELECT 'Test 4 Passed: Invalid Department ID rejected'
        AS Test_Result;

        INSERT INTO Student
        VALUES (211, 'Test Student', 'test211@gmail.com',
                20, 999, NULL);
    END;


    -- Test 5: NULL Student Name
    BEGIN
        DECLARE CONTINUE HANDLER FOR SQLEXCEPTION
        SELECT 'Test 5 Passed: NULL Student Name rejected'
        AS Test_Result;

        INSERT INTO Student
        VALUES (212, NULL, 'test212@gmail.com',
                20, 1, NULL);
    END;

END $$

DELIMITER ;


-- EXECUTE CONSTRAINT TESTS

CALL Test_Invalid_Constraints();


-- STEP 23: FINAL RECORD COUNTS

SELECT 'Department' AS table_name, COUNT(*) AS total_records
FROM Department

UNION ALL

SELECT 'Faculty', COUNT(*) FROM Faculty

UNION ALL

SELECT 'Student', COUNT(*) FROM Student

UNION ALL

SELECT 'Course', COUNT(*) FROM Course

UNION ALL

SELECT 'Enrollment', COUNT(*) FROM Enrollment;


-- END OF UNIT 3 Q3.1
