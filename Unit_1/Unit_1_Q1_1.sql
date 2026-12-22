-- Active: 1797915650571@@127.0.0.1@3306@mysql

/*
========================================================
Name           : Sohom Sarkar
Roll Number    : RU-25-11440
Unit Number    : 1
Question Number: 1.1
Practical Title: University Database Blueprint
DBMS           : MySQL 8.0
========================================================

OBJECTIVE:
To design a university database using DBMS concepts,
three-schema architecture, logical schema and data
independence.
*/


-- =====================================================
-- PART 1: DATABASE USERS AND THEIR RESPONSIBILITIES
-- =====================================================

/*
1. DATABASE ADMINISTRATOR (DBA)
   Responsibilities:
   - Manage database users and permissions.
   - Maintain database security.
   - Perform backup and recovery.
   - Monitor database performance.

   Required Data:
   - Student records
   - Faculty records
   - Department records
   - Course records
   - Enrollment records

2. FACULTY
   Responsibilities:
   - View student details.
   - View assigned courses.
   - Update student grades.

   Required Data:
   - Student information
   - Course information
   - Enrollment and grade information

3. STUDENT
   Responsibilities:
   - View personal information.
   - View department and course details.
   - Check enrollment information and grades.

   Required Data:
   - Own student profile
   - Course information
   - Enrollment and grades

4. EXAMINATION CELL
   Responsibilities:
   - Manage examination records.
   - Verify student enrollment.
   - Maintain student grades and results.

   Required Data:
   - Student records
   - Course records
   - Enrollment records
   - Grades
*/


-- =====================================================
-- PART 2: THREE-SCHEMA ARCHITECTURE
-- =====================================================

/*
                 THREE-SCHEMA ARCHITECTURE

                  EXTERNAL LEVEL
             (Different User Views)
                       |
          ---------------------------
          |            |            |
        Student      Faculty     Exam Cell
          |            |            |
          ---------------------------
                       |
                 CONCEPTUAL LEVEL
              (Complete Logical Schema)
                       |
          ---------------------------
          |            |            |
        Student    Department     Course
                       |
                   Enrollment
                       |
                  INTERNAL LEVEL
               (Physical Storage)
                       |
              Database Files
              Indexes and Records

1. External Level:
   Different users see only the data they need.

2. Conceptual Level:
   Defines complete database tables and relationships.

3. Internal Level:
   Defines physical storage and indexing methods.
*/


-- =====================================================
-- PART 3: CREATE UNIVERSITY DATABASE TABLES
-- =====================================================
create database if not exists UniversityDB;
use UniversityDB;
-- 3.1 Department Table

CREATE TABLE Department (
    dept_id INTEGER PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL UNIQUE
);


-- 3.2 Student Table

CREATE TABLE Student (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    admission_year INTEGER CHECK (admission_year >= 2000),
    dept_id INTEGER NOT NULL,

    FOREIGN KEY (dept_id)
    REFERENCES Department(dept_id)
);


-- 3.3 Course Table

CREATE TABLE Course (
    course_id INTEGER PRIMARY KEY,
    course_name VARCHAR(100) NOT NULL,
    credits INTEGER NOT NULL CHECK (credits BETWEEN 1 AND 6),
    dept_id INTEGER NOT NULL,

    FOREIGN KEY (dept_id)
    REFERENCES Department(dept_id)
);


-- 3.4 Enrollment Table

CREATE TABLE Enrollment (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    semester INTEGER NOT NULL CHECK (semester BETWEEN 1 AND 8),
    grade VARCHAR(2),

    PRIMARY KEY (student_id, course_id, semester),

    FOREIGN KEY (student_id)
    REFERENCES Student(student_id),

    FOREIGN KEY (course_id)
    REFERENCES Course(course_id)
);


-- =====================================================
-- PART 4: INSERT SAMPLE RECORDS
-- =====================================================

-- Insert Departments

INSERT INTO Department VALUES
(10, 'Computer Science'),
(20, 'Electronics'),
(30, 'Mechanical');


-- Insert Students

INSERT INTO Student VALUES
(101, 'Aarav Sharma', 'aarav@gmail.com', 2025, 10),
(102, 'Diya Verma', 'diya@gmail.com', 2025, 10),
(103, 'Rohan Singh', 'rohan@gmail.com', 2025, 20),
(104, 'Ananya Gupta', 'ananya@gmail.com', 2025, 20),
(105, 'Kabir Das', 'kabir@gmail.com', 2025, 30);


-- Insert Courses

INSERT INTO Course VALUES
(501, 'Database Management Systems', 4, 10),
(502, 'Java Programming', 4, 10),
(503, 'Digital Electronics', 3, 20),
(504, 'Computer Networks', 4, 10),
(505, 'Engineering Mechanics', 3, 30);


-- Insert Enrollment Records

INSERT INTO Enrollment VALUES
(101, 501, 3, 'A'),
(101, 502, 3, 'B'),
(102, 501, 3, 'A+'),
(102, 504, 3, 'B+'),
(103, 503, 3, 'A'),
(104, 503, 3, 'B'),
(105, 505, 3, 'A'),
(101, 504, 3, 'A'),
(103, 501, 3, 'B+'),
(104, 504, 3, 'A'),
(105, 501, 3, 'B'),
(102, 502, 4, 'A');


-- =====================================================
-- PART 5: DISPLAY DATABASE RECORDS
-- =====================================================

-- Display Department

SELECT * FROM Department;


-- Display Student

SELECT * FROM Student;


-- Display Course

SELECT * FROM Course;


-- Display Enrollment

SELECT * FROM Enrollment;


-- =====================================================
-- PART 6: CREATE EXTERNAL USER VIEWS
-- =====================================================

-- Student View

CREATE VIEW Student_View AS
SELECT
    student_id,
    student_name,
    email,
    dept_id
FROM Student;


-- Faculty View

CREATE VIEW Faculty_View AS
SELECT
    s.student_id,
    s.student_name,
    c.course_name,
    e.semester,
    e.grade
FROM Student s
JOIN Enrollment e
ON s.student_id = e.student_id
JOIN Course c
ON e.course_id = c.course_id;


-- Examination Cell View

CREATE VIEW Examination_Cell_View AS
SELECT
    s.student_id,
    s.student_name,
    c.course_name,
    e.semester,
    e.grade
FROM Student s
JOIN Enrollment e
ON s.student_id = e.student_id
JOIN Course c
ON e.course_id = c.course_id;


-- Display User Views

SELECT * FROM Student_View;

SELECT * FROM Faculty_View;

SELECT * FROM Examination_Cell_View;


-- =====================================================
-- PART 7: LOGICAL DATA INDEPENDENCE
-- =====================================================

/*
Logical Data Independence:

It means changes in the conceptual schema should not
require changes in unaffected external views.

Example:
Adding a new phone_number column to Student table
should not affect the existing Student_View.
*/

ALTER TABLE Student
ADD COLUMN phone_number VARCHAR(15);


-- Existing view continues to work.

SELECT * FROM Student_View;


-- Display new column

SELECT student_id, student_name, phone_number
FROM Student;


-- =====================================================
-- PART 8: PHYSICAL DATA INDEPENDENCE
-- =====================================================

/*
Physical Data Independence:

It means changes in physical storage or access methods
do not require changes in the logical database schema.

Example:
Creating an index on student_name improves searching
without changing the Student table structure.
*/

CREATE INDEX idx_student_name
ON Student(student_name);


-- Search using indexed column

SELECT *
FROM Student
WHERE student_name = 'Aarav Sharma';


-- =====================================================
-- PART 9: FINAL DATABASE VERIFICATION
-- =====================================================

-- Display all student and department details

SELECT
    s.student_id,
    s.student_name,
    d.dept_name
FROM Student s
JOIN Department d
ON s.dept_id = d.dept_id;


-- Display course enrollment count

SELECT
    c.course_id,
    c.course_name,
    COUNT(e.student_id) AS total_students
FROM Course c
LEFT JOIN Enrollment e
ON c.course_id = e.course_id
GROUP BY c.course_id, c.course_name
ORDER BY c.course_id;


-- Display complete enrollment details

SELECT
    s.student_name,
    c.course_name,
    e.semester,
    e.grade
FROM Enrollment e
JOIN Student s
ON e.student_id = s.student_id
JOIN Course c
ON e.course_id = c.course_id
ORDER BY s.student_id;


-- =====================================================
-- END OF PRACTICAL 1.1
-- =====================================================
