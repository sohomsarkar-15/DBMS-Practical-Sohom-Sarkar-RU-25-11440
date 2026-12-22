-- Active: 1797915650571@@127.0.0.1@3306@mysql

/*
Name: Sohom Sarkar
Roll Number: RU-25-11440
Unit Number: 2
Question Number: 2.1

Practical Title:
ER Model for a Campus Placement System

Database: MySQL 8.0

OBJECTIVE:
To design an ER model for a campus placement
system and convert it into relational tables.

Entities:
Student, Department, Company, Job,
Application and Interview.
*/

-- ==========================================
-- PART 1: CREATE DEPARTMENT TABLE
-- ==========================================
create DATABASE if not exists Campus_Placement;
use Campus_Placement;
CREATE TABLE if not exists Department (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) UNIQUE NOT NULL
);

-- ==========================================
-- PART 2: CREATE STUDENT TABLE
-- ==========================================

CREATE TABLE if not exists Student (
    student_id INT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    dob DATE NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50),
    state VARCHAR(50),
    dept_id INT NOT NULL,

    CONSTRAINT fk_student_department
    FOREIGN KEY (dept_id)
    REFERENCES Department(dept_id)
);

-- ==========================================
-- PART 3: MULTIVALUED ATTRIBUTE
-- STUDENT PHONE NUMBERS
-- ==========================================

CREATE TABLE if not exists Student_Phone (
    phone_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    phone_number VARCHAR(15) UNIQUE NOT NULL,

    CONSTRAINT fk_phone_student
    FOREIGN KEY (student_id)
    REFERENCES Student(student_id)
    ON DELETE CASCADE
);

-- ==========================================
-- PART 4: CREATE COMPANY TABLE
-- ==========================================

CREATE TABLE if not exists Company (
    company_id INT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);

-- ==========================================
-- PART 5: CREATE JOB TABLE
-- ==========================================

CREATE TABLE if not exists Job (
    job_id INT PRIMARY KEY,
    job_title VARCHAR(100) NOT NULL,
    salary NUMERIC(12,2) CHECK (salary > 0),
    company_id INT NOT NULL,

    CONSTRAINT fk_job_company
    FOREIGN KEY (company_id)
    REFERENCES Company(company_id)
);

-- ==========================================
-- PART 6: CREATE APPLICATION TABLE
-- ASSOCIATIVE ENTITY
-- ==========================================

CREATE TABLE if not exists Application (
    application_id INT PRIMARY KEY,
    student_id INT NOT NULL,
    job_id INT NOT NULL,
    apply_date DATE NOT NULL,
    status VARCHAR(30) DEFAULT 'Applied',

    CONSTRAINT fk_application_student
    FOREIGN KEY (student_id)
    REFERENCES Student(student_id),

    CONSTRAINT fk_application_job
    FOREIGN KEY (job_id)
    REFERENCES Job(job_id),

    CONSTRAINT chk_application_status
    CHECK (status IN
    ('Applied', 'Shortlisted', 'Rejected', 'Selected')),

    CONSTRAINT uq_student_job
    UNIQUE (student_id, job_id)
);

-- ==========================================
-- PART 7: CREATE INTERVIEW TABLE
-- ==========================================

CREATE TABLE if not exists Interview (
    interview_id INT PRIMARY KEY,
    application_id INT NOT NULL,
    interview_date DATE NOT NULL,
    interview_round VARCHAR(50) NOT NULL,
    result VARCHAR(30) DEFAULT 'Pending',

    CONSTRAINT fk_interview_application
    FOREIGN KEY (application_id)
    REFERENCES Application(application_id)
    ON DELETE CASCADE,

    CONSTRAINT chk_interview_result
    CHECK (result IN ('Pending', 'Passed', 'Failed'))
);

-- ==========================================
-- PART 8: INSERT DEPARTMENT DATA
-- ==========================================

INSERT INTO Department VALUES
(1, 'Computer Science'),
(2, 'Mechanical Engineering'),
(3, 'Electrical Engineering');

-- ==========================================
-- PART 9: INSERT STUDENT DATA
-- ==========================================

INSERT INTO Student VALUES
(101, 'Aman', 'Sharma', '2005-04-12',
 'aman@gmail.com', 'Raipur', 'Chhattisgarh', 1),

(102, 'Riya', 'Verma', '2004-08-20',
 'riya@gmail.com', 'Durg', 'Chhattisgarh', 1),

(103, 'Rahul', 'Singh', '2005-01-15',
 'rahul@gmail.com', 'Bhilai', 'Chhattisgarh', 2),

(104, 'Priya', 'Das', '2004-11-10',
 'priya@gmail.com', 'Raipur', 'Chhattisgarh', 3),

(105, 'Karan', 'Patel', '2005-06-18',
 'karan@gmail.com', 'Durg', 'Chhattisgarh', 1);

-- ==========================================
-- PART 10: INSERT PHONE NUMBERS
-- ==========================================

INSERT INTO Student_Phone VALUES
(1, 101, '9876543210'),
(2, 101, '9876543211'),
(3, 102, '9876543212'),
(4, 103, '9876543213'),
(5, 104, '9876543214'),
(6, 105, '9876543215');

-- ==========================================
-- PART 11: INSERT COMPANY DATA
-- ==========================================

INSERT INTO Company VALUES
(201, 'Google', 'Bangalore'),
(202, 'Microsoft', 'Hyderabad'),
(203, 'TCS', 'Mumbai');

-- ==========================================
-- PART 12: INSERT JOB DATA
-- ==========================================

INSERT INTO Job VALUES
(301, 'Software Developer', 1200000, 201),
(302, 'Web Developer', 800000, 202),
(303, 'Data Analyst', 700000, 203),
(304, 'Java Developer', 900000, 201),
(305, 'Database Developer', 750000, 202);

-- ==========================================
-- PART 13: INSERT APPLICATION DATA
-- ==========================================

INSERT INTO Application VALUES
(401, 101, 301, '2026-12-01', 'Shortlisted'),
(402, 101, 302, '2026-12-02', 'Applied'),
(403, 102, 301, '2026-12-03', 'Selected'),
(404, 103, 303, '2026-12-04', 'Applied'),
(405, 104, 304, '2026-12-05', 'Rejected'),
(406, 105, 305, '2026-12-06', 'Applied');

-- ==========================================
-- PART 14: INSERT INTERVIEW DATA
-- ==========================================

INSERT INTO Interview VALUES
(501, 401, '2026-12-10',
 'Technical Round', 'Passed'),

(502, 401, '2026-12-12',
 'HR Round', 'Pending'),

(503, 403, '2026-12-11',
 'Technical Round', 'Passed'),

(504, 405, '2026-12-13',
 'Technical Round', 'Failed'),

(505, 406, '2026-12-15',
 'Aptitude Round', 'Pending');

-- ==========================================
-- PART 15: DISPLAY ALL TABLES
-- ==========================================

SELECT * FROM Department;
SELECT * FROM Student;
SELECT * FROM Student_Phone;
SELECT * FROM Company;
SELECT * FROM Job;
SELECT * FROM Application;
SELECT * FROM Interview;

-- ==========================================
-- PART 16: STUDENT AND DEPARTMENT DETAILS
-- ==========================================

SELECT
    s.student_id,
    s.first_name || ' ' || s.last_name
        AS student_name,
    s.email,
    d.dept_name
FROM Student s
JOIN Department d
ON s.dept_id = d.dept_id;

-- ==========================================
-- PART 17: COMPANY AND JOB DETAILS
-- ==========================================

SELECT
    c.company_name,
    c.location,
    j.job_title,
    j.salary
FROM Company c
JOIN Job j
ON c.company_id = j.company_id;

-- ==========================================
-- PART 18: STUDENT APPLICATION DETAILS
-- ==========================================

SELECT
    a.application_id,
    s.first_name || ' ' || s.last_name
        AS student_name,
    j.job_title,
    c.company_name,
    a.apply_date,
    a.status
FROM Application a
JOIN Student s
ON a.student_id = s.student_id
JOIN Job j
ON a.job_id = j.job_id
JOIN Company c
ON j.company_id = c.company_id;

-- ==========================================
-- PART 19: INTERVIEW DETAILS
-- ==========================================

SELECT
    i.interview_id,
    a.application_id,
    s.first_name || ' ' || s.last_name
        AS student_name,
    i.interview_round,
    i.interview_date,
    i.result
FROM Interview i
JOIN Application a
ON i.application_id = a.application_id
JOIN Student s
ON a.student_id = s.student_id;

-- ==========================================
-- PART 20: DERIVED ATTRIBUTE - AGE
-- ==========================================

SELECT
    student_id,
    first_name,
    last_name,
    dob,
    TIMESTAMPDIFF(YEAR, dob, CURDATE()) AS age
FROM Student;

-- ==========================================
-- PART 21: MULTIVALUED ATTRIBUTE
-- DISPLAY STUDENT PHONE NUMBERS
-- ==========================================

SELECT
    s.student_id,
    s.first_name,
    p.phone_number
FROM Student s
JOIN Student_Phone p
ON s.student_id = p.student_id
ORDER BY s.student_id;

-- ==========================================
-- PART 22: COUNT APPLICATIONS PER STUDENT
-- ==========================================

SELECT
    s.student_id,
    s.first_name,
    COUNT(a.application_id) AS total_applications
FROM Student s
LEFT JOIN Application a
ON s.student_id = a.student_id
GROUP BY s.student_id, s.first_name
ORDER BY s.student_id;

-- ==========================================
-- PART 23: COUNT JOBS PER COMPANY
-- ==========================================

SELECT
    c.company_name,
    COUNT(j.job_id) AS total_jobs
FROM Company c
LEFT JOIN Job j
ON c.company_id = j.company_id
GROUP BY c.company_id, c.company_name;

-- ==========================================
-- PART 24: DISPLAY SELECTED STUDENTS
-- ==========================================

SELECT
    s.first_name,
    s.last_name,
    c.company_name,
    j.job_title
FROM Application a
JOIN Student s
ON a.student_id = s.student_id
JOIN Job j
ON a.job_id = j.job_id
JOIN Company c
ON j.company_id = c.company_id
WHERE a.status = 'Selected';

-- ==========================================
-- PART 25: TOTAL RECORD COUNTS
-- ==========================================

SELECT COUNT(*) AS total_departments
FROM Department;

SELECT COUNT(*) AS total_students
FROM Student;

SELECT COUNT(*) AS total_phone_numbers
FROM Student_Phone;

SELECT COUNT(*) AS total_companies
FROM Company;

SELECT COUNT(*) AS total_jobs
FROM Job;

SELECT COUNT(*) AS total_applications
FROM Application;

SELECT COUNT(*) AS total_interviews
FROM Interview;






/*
====================================================
PART 0: ER ARCHITECTURE / DATABASE DESIGN
====================================================

CAMPUS PLACEMENT SYSTEM

                 DEPARTMENT
                 -----------
                 Dept_ID (PK)
                 Dept_Name
                      |
                    1 : N
                      |
                   STUDENT
                   -------
                   Student_ID (PK)
                   First_Name
                   Last_Name
                   DOB
                   Email
                   Dept_ID (FK)
                      |
                    1 : N
                      |
                 APPLICATION
                 -----------
                 Application_ID (PK)
                 Student_ID (FK)
                 Job_ID (FK)
                 Apply_Date
                 Status
                      |
                    N : 1
                      |
                     JOB
                     ---
                     Job_ID (PK)
                     Job_Title
                     Salary
                     Company_ID (FK)
                      |
                    N : 1
                      |
                   COMPANY
                   -------
                   Company_ID (PK)
                   Company_Name
                   Location

                 APPLICATION
                      |
                    1 : N
                      |
                  INTERVIEW
                  ---------
                  Interview_ID (PK)
                  Application_ID (FK)
                  Interview_Date
                  Interview_Round
                  Result

                   STUDENT
                      |
                    1 : N
                      |
                STUDENT_PHONE
                -------------
                Phone_ID (PK)
                Student_ID (FK)
                Phone_Number


RELATIONSHIP SUMMARY:

1. Department has many Students (1:N).
2. Company offers many Jobs (1:N).
3. Student applies for many Jobs.
4. Job receives applications from many Students.
5. Application resolves Student-Job M:N relationship.
6. Application can have multiple Interviews (1:N).
7. Student can have multiple Phone Numbers (1:N).

ATTRIBUTE CLASSIFICATION:

KEY:
Student_ID, Dept_ID, Company_ID, Job_ID,
Application_ID, Interview_ID.

COMPOSITE:
Student_Name = First_Name + Last_Name.
Address = City + State.

MULTIVALUED:
Student Phone Number.

DERIVED:
Age calculated from Date of Birth.

====================================================
RELATIONAL SCHEMA MAPPING
====================================================

DEPARTMENT(
    Dept_ID PK,
    Dept_Name
)

STUDENT(
    Student_ID PK,
    First_Name,
    Last_Name,
    DOB,
    Email,
    City,
    State,
    Dept_ID FK
)

STUDENT_PHONE(
    Phone_ID PK,
    Student_ID FK,
    Phone_Number
)

COMPANY(
    Company_ID PK,
    Company_Name,
    Location
)

JOB(
    Job_ID PK,
    Job_Title,
    Salary,
    Company_ID FK
)

APPLICATION(
    Application_ID PK,
    Student_ID FK,
    Job_ID FK,
    Apply_Date,
    Status
)

INTERVIEW(
    Interview_ID PK,
    Application_ID FK,
    Interview_Date,
    Interview_Round,
    Result
)

====================================================
END OF ER ARCHITECTURE
====================================================
*/
