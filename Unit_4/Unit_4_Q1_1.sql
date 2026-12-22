
-- =====================================================
-- Name          : Sohom Sarkar
-- Roll Number   : RU-25-11440
-- Unit Number   : Unit 4
-- Question      : Q4.1
-- Practical     : Functional Dependency & Candidate-Key
--                 Analyzer
-- Database      : MySQL 8.0
-- =====================================================


-- =====================================================
-- DATABASE ARCHITECTURE
--
--                 DATABASE USERS
--                      |
--             +--------+--------+
--             |        |        |
--           Admin   Faculty  Student
--                      |
--                EXTERNAL LEVEL
--                      |
--               CONCEPTUAL LEVEL
--                      |
--               UNIVERSITY_RECORD
--                      |
--                INTERNAL LEVEL
--                      |
--              MySQL Data Storage
--
-- External Level:
-- Users access required university information.
--
-- Conceptual Level:
-- University record relation and its attributes.
--
-- Internal Level:
-- Data stored in MySQL database tables.
-- =====================================================


-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS University_FD;

USE University_FD;


-- STEP 2: DROP OLD TABLE

DROP TABLE IF EXISTS UNIVERSITY_RECORD;


-- STEP 3: CREATE UNIVERSITY_RECORD TABLE

CREATE TABLE UNIVERSITY_RECORD (

    Student_ID INT NOT NULL,
    Student_Name VARCHAR(100) NOT NULL,

    Dept_ID INT NOT NULL,
    Dept_Name VARCHAR(100) NOT NULL,

    Course_ID INT NOT NULL,
    Course_Name VARCHAR(100) NOT NULL,

    Faculty_ID INT NOT NULL,
    Faculty_Name VARCHAR(100) NOT NULL,

    Grade VARCHAR(2) NOT NULL,

    PRIMARY KEY (Student_ID, Course_ID)

);


-- STEP 4: INSERT SAMPLE RECORDS

INSERT INTO UNIVERSITY_RECORD VALUES

(101, 'Sohom Sarkar', 1, 'Computer Science',
 301, 'DBMS', 501, 'Rahul Sharma', 'A'),

(101, 'Sohom Sarkar', 1, 'Computer Science',
 302, 'Java Programming', 502, 'Priya Verma', 'A+'),

(102, 'Aarav Kumar', 1, 'Computer Science',
 301, 'DBMS', 501, 'Rahul Sharma', 'B+'),

(102, 'Aarav Kumar', 1, 'Computer Science',
 303, 'Data Structures', 501, 'Rahul Sharma', 'A'),

(103, 'Riya Sharma', 2, 'Mechanical Engineering',
 304, 'Thermodynamics', 503, 'Amit Singh', 'B'),

(104, 'Ankit Verma', 2, 'Mechanical Engineering',
 304, 'Thermodynamics', 503, 'Amit Singh', 'A'),

(105, 'Priya Singh', 3, 'Electronics Engineering',
 305, 'Digital Electronics', 504, 'Neha Gupta', 'A+');


-- STEP 5: DISPLAY UNIVERSITY RECORDS

SELECT * FROM UNIVERSITY_RECORD;


-- STEP 6: DISPLAY FUNCTIONAL DEPENDENCIES

SELECT
'Student_ID -> Student_Name, Dept_ID' AS Functional_Dependency

UNION ALL

SELECT
'Dept_ID -> Dept_Name'

UNION ALL

SELECT
'Course_ID -> Course_Name, Faculty_ID'

UNION ALL

SELECT
'Faculty_ID -> Faculty_Name'

UNION ALL

SELECT
'Student_ID, Course_ID -> Grade';


-- STEP 7: ATTRIBUTE CLOSURE ANALYSIS
-- Closure of Student_ID

SELECT DISTINCT
    Student_ID,
    Student_Name,
    Dept_ID,
    Dept_Name
FROM UNIVERSITY_RECORD
ORDER BY Student_ID;


-- Closure of Course_ID

SELECT DISTINCT
    Course_ID,
    Course_Name,
    Faculty_ID,
    Faculty_Name
FROM UNIVERSITY_RECORD
ORDER BY Course_ID;


-- Closure of Student_ID + Course_ID

SELECT
    Student_ID,
    Student_Name,
    Dept_ID,
    Dept_Name,
    Course_ID,
    Course_Name,
    Faculty_ID,
    Faculty_Name,
    Grade
FROM UNIVERSITY_RECORD
ORDER BY Student_ID, Course_ID;


-- STEP 8: IDENTIFY STUDENT FUNCTIONAL DEPENDENCY

SELECT
    Student_ID,
    COUNT(DISTINCT Student_Name) AS Name_Count,
    COUNT(DISTINCT Dept_ID) AS Department_Count
FROM UNIVERSITY_RECORD
GROUP BY Student_ID;


-- STEP 9: IDENTIFY COURSE FUNCTIONAL DEPENDENCY

SELECT
    Course_ID,
    COUNT(DISTINCT Course_Name) AS Course_Name_Count,
    COUNT(DISTINCT Faculty_ID) AS Faculty_Count
FROM UNIVERSITY_RECORD
GROUP BY Course_ID;


-- STEP 10: CHECK CANDIDATE KEY
-- Student_ID + Course_ID uniquely identifies each record.

SELECT
    Student_ID,
    Course_ID,
    COUNT(*) AS Record_Count
FROM UNIVERSITY_RECORD
GROUP BY Student_ID, Course_ID
HAVING COUNT(*) > 1;


-- If the above query returns no rows,
-- Student_ID + Course_ID is unique in the sample data.


-- STEP 11: CHECK STUDENT_ID ALONE

SELECT
    Student_ID,
    COUNT(*) AS Total_Records
FROM UNIVERSITY_RECORD
GROUP BY Student_ID
HAVING COUNT(*) > 1;


-- STEP 12: CHECK COURSE_ID ALONE

SELECT
    Course_ID,
    COUNT(*) AS Total_Records
FROM UNIVERSITY_RECORD
GROUP BY Course_ID
HAVING COUNT(*) > 1;


-- STEP 13: DISPLAY ATTRIBUTE CLOSURE SUMMARY

CREATE TABLE Closure_Analysis (

    Attribute_Set VARCHAR(100),
    Attribute_Closure TEXT,
    Is_Super_Key VARCHAR(10),
    Is_Candidate_Key VARCHAR(10)

);


INSERT INTO Closure_Analysis VALUES

(
 'Student_ID',
 'Student_ID, Student_Name, Dept_ID, Dept_Name',
 'NO',
 'NO'
),

(
 'Course_ID',
 'Course_ID, Course_Name, Faculty_ID, Faculty_Name',
 'NO',
 'NO'
),

(
 'Student_ID + Course_ID',
 'All nine attributes of UNIVERSITY_RECORD',
 'YES',
 'YES'
);


SELECT * FROM Closure_Analysis;


-- STEP 14: DISPLAY PRIMARY KEY

SHOW KEYS
FROM UNIVERSITY_RECORD
WHERE Key_name = 'PRIMARY';


-- STEP 15: FINAL RECORD COUNT

SELECT COUNT(*) AS Total_University_Records
FROM UNIVERSITY_RECORD;


-- END OF UNIT 4 QUESTION 4.1
