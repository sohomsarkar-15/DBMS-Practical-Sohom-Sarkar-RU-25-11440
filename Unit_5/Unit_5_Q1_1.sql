
/*
=========================================================
Name       : Sohom Sarkar
ERP ID     : RU-25-11440
Unit       : 5
Question   : 5.1
Title      : Stored Procedure and Function Toolkit
Database   : PostgreSQL 18
=========================================================

ARCHITECTURE:

             PostgreSQL Client
                  |
                  v
             SQL Database
                  |
          +-------+-------+
          |               |
          v               v
     Stored Procedure   Function
          |               |
          v               v
     CRUD Operations   Calculation
          |               |
          +-------+-------+
                  |
                  v
             Result Output
*/

-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS Student_Toolkit;
USE Student_Toolkit;

-- STEP 2: CREATE TABLE

DROP TABLE IF EXISTS Students;

CREATE TABLE Students (
    Student_ID INT PRIMARY KEY,
    Student_Name VARCHAR(50) NOT NULL,
    Department VARCHAR(50) NOT NULL,
    Marks INT NOT NULL
);

-- STEP 3: INSERT SAMPLE RECORDS

INSERT INTO Students VALUES
(101, 'Aman', 'CSE', 85),
(102, 'Riya', 'IT', 72),
(103, 'Rahul', 'CSE', 91),
(104, 'Priya', 'ECE', 65),
(105, 'Karan', 'IT', 48);

-- STEP 4: DISPLAY ALL STUDENTS

SELECT * FROM Students;

-- STEP 5: CREATE STORED PROCEDURE
-- Procedure to display all student records

DELIMITER //

CREATE PROCEDURE GetAllStudents()
BEGIN
    SELECT * FROM Students;
END //

DELIMITER ;

-- CALL PROCEDURE

CALL GetAllStudents();

-- STEP 6: CREATE PROCEDURE WITH INPUT PARAMETER
-- Display students from a particular department

DELIMITER //

CREATE PROCEDURE GetStudentsByDepartment(
    IN dept_name VARCHAR(50)
)
BEGIN
    SELECT
        Student_ID,
        Student_Name,
        Department,
        Marks
    FROM Students
    WHERE Department = dept_name;
END //

DELIMITER ;

-- CALL PROCEDURE

CALL GetStudentsByDepartment('CSE');

-- STEP 7: CREATE PROCEDURE TO INSERT RECORD

DELIMITER //

CREATE PROCEDURE AddStudent(
    IN p_id INT,
    IN p_name VARCHAR(50),
    IN p_department VARCHAR(50),
    IN p_marks INT
)
BEGIN
    INSERT INTO Students
    VALUES (p_id, p_name, p_department, p_marks);
END //

DELIMITER ;

-- CALL INSERT PROCEDURE

CALL AddStudent(106, 'Neha', 'CSE', 88);

SELECT * FROM Students;

-- STEP 8: CREATE PROCEDURE TO UPDATE MARKS

DELIMITER //

CREATE PROCEDURE UpdateStudentMarks(
    IN p_id INT,
    IN p_marks INT
)
BEGIN
    UPDATE Students
    SET Marks = p_marks
    WHERE Student_ID = p_id;
END //

DELIMITER ;

-- CALL UPDATE PROCEDURE

CALL UpdateStudentMarks(102, 80);

SELECT * FROM Students;

-- STEP 9: CREATE FUNCTION TO CALCULATE GRADE

DELIMITER //

CREATE FUNCTION CalculateGrade(
    marks INT
)
RETURNS VARCHAR(10)
DETERMINISTIC
BEGIN
    DECLARE grade VARCHAR(10);

    IF marks >= 90 THEN
        SET grade = 'A+';
    ELSEIF marks >= 80 THEN
        SET grade = 'A';
    ELSEIF marks >= 70 THEN
        SET grade = 'B';
    ELSEIF marks >= 60 THEN
        SET grade = 'C';
    ELSEIF marks >= 50 THEN
        SET grade = 'D';
    ELSE
        SET grade = 'F';
    END IF;

    RETURN grade;
END //

DELIMITER ;

-- CALL FUNCTION

SELECT
    Student_ID,
    Student_Name,
    Marks,
    CalculateGrade(Marks) AS Grade
FROM Students;

-- STEP 10: CREATE FUNCTION TO CALCULATE PERCENTAGE

DELIMITER //

CREATE FUNCTION CalculatePercentage(
    obtained_marks INT,
    total_marks INT
)
RETURNS DECIMAL(5,2)
DETERMINISTIC
BEGIN
    RETURN (obtained_marks * 100.0) / total_marks;
END //

DELIMITER ;

-- CALL PERCENTAGE FUNCTION

SELECT
    Student_Name,
    Marks,
    CalculatePercentage(Marks, 100) AS Percentage
FROM Students;

-- STEP 11: CREATE PROCEDURE TO DELETE RECORD

DELIMITER //

CREATE PROCEDURE DeleteStudent(
    IN p_id INT
)
BEGIN
    DELETE FROM Students
    WHERE Student_ID = p_id;
END //

DELIMITER ;

-- CALL DELETE PROCEDURE

CALL DeleteStudent(105);

-- STEP 12: DISPLAY FINAL RECORDS

SELECT
    Student_ID,
    Student_Name,
    Department,
    Marks,
    CalculateGrade(Marks) AS Grade
FROM Students
ORDER BY Student_ID;

-- STEP 13: VIEW STORED PROCEDURES AND FUNCTIONS

SHOW PROCEDURE STATUS
WHERE Db = 'Student_Toolkit';

SHOW FUNCTION STATUS
WHERE Db = 'Student_Toolkit';
