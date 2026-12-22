
/*
=========================================================
Name       : Sohom Sarkar
Roll Number: RU-25-11440
Unit       : 4
Question   : 4.2
Title      : Normalization Case Study - 1NF to BCNF
Database   : MySQL 8.0
=========================================================

ARCHITECTURE:

                ORIGINAL ORDER_RECORD
                         |
                         v
                       1NF
             (Atomic values, no repeating groups)
                         |
                         v
                       2NF
             Remove partial dependencies
                         |
                         v
                       3NF
             Remove transitive dependencies
                         |
                         v
                       BCNF
             Every determinant is a candidate key

FINAL DATABASE DESIGN:

       CUSTOMERS          PRODUCTS
           |                  |
           v                  v
         ORDERS ------ ORDER_DETAILS
*/

-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS Order_Normalization;
USE Order_Normalization;

-- STEP 2: CREATE ORIGINAL TABLE (1NF)

DROP TABLE IF EXISTS Order_Record;

CREATE TABLE Order_Record (
    Order_ID INT,
    Order_Date DATE,
    Customer_ID INT,
    Customer_Name VARCHAR(50),
    Customer_City VARCHAR(50),
    Product_ID INT,
    Product_Name VARCHAR(50),
    Unit_Price DECIMAL(10,2),
    Quantity INT,

    PRIMARY KEY (Order_ID, Product_ID)
);

-- STEP 3: INSERT SAMPLE DATA

INSERT INTO Order_Record VALUES
(1001, '2026-01-10', 1, 'Aman', 'Raipur',
 501, 'Laptop', 55000, 1),

(1001, '2026-01-10', 1, 'Aman', 'Raipur',
 502, 'Mouse', 800, 2),

(1002, '2026-01-12', 1, 'Aman', 'Raipur',
 501, 'Laptop', 55000, 1),

(1003, '2026-02-05', 2, 'Riya', 'Bilaspur',
 503, 'Keyboard', 1500, 2),

(1003, '2026-02-05', 2, 'Riya', 'Bilaspur',
 502, 'Mouse', 800, 1);

SELECT * FROM Order_Record;

-- STEP 4: FUNCTIONAL DEPENDENCIES

/*
Order_ID -> Order_Date, Customer_ID

Customer_ID -> Customer_Name, Customer_City

Product_ID -> Product_Name, Unit_Price

(Order_ID, Product_ID) -> Quantity

Candidate Key = (Order_ID, Product_ID)
*/

-- STEP 5: IDENTIFY ANOMALIES

-- UPDATE ANOMALY:
-- Customer name is repeated in multiple rows.
-- Updating customer name requires multiple row updates.

-- INSERTION ANOMALY:
-- A new product cannot be inserted independently
-- without an Order_ID in the original table.

-- DELETION ANOMALY:
-- Deleting the only order containing a product
-- can also delete the product's information.

-- STEP 6: 2NF
-- Remove partial dependencies by creating separate tables.

DROP TABLE IF EXISTS Order_Details;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Products;
DROP TABLE IF EXISTS Customers;

CREATE TABLE Customers (
    Customer_ID INT PRIMARY KEY,
    Customer_Name VARCHAR(50) NOT NULL,
    Customer_City VARCHAR(50) NOT NULL
);

CREATE TABLE Products (
    Product_ID INT PRIMARY KEY,
    Product_Name VARCHAR(50) NOT NULL,
    Unit_Price DECIMAL(10,2) NOT NULL
);

CREATE TABLE Orders (
    Order_ID INT PRIMARY KEY,
    Order_Date DATE NOT NULL,
    Customer_ID INT NOT NULL,

    FOREIGN KEY (Customer_ID)
    REFERENCES Customers(Customer_ID)
);

CREATE TABLE Order_Details (
    Order_ID INT,
    Product_ID INT,
    Quantity INT NOT NULL,

    PRIMARY KEY (Order_ID, Product_ID),

    FOREIGN KEY (Order_ID)
    REFERENCES Orders(Order_ID),

    FOREIGN KEY (Product_ID)
    REFERENCES Products(Product_ID)
);

-- STEP 7: INSERT NORMALIZED DATA

INSERT INTO Customers VALUES
(1, 'Aman', 'Raipur'),
(2, 'Riya', 'Bilaspur');

INSERT INTO Products VALUES
(501, 'Laptop', 55000),
(502, 'Mouse', 800),
(503, 'Keyboard', 1500);

INSERT INTO Orders VALUES
(1001, '2026-01-10', 1),
(1002, '2026-01-12', 1),
(1003, '2026-02-05', 2);

INSERT INTO Order_Details VALUES
(1001, 501, 1),
(1001, 502, 2),
(1002, 501, 1),
(1003, 503, 2),
(1003, 502, 1);

-- STEP 8: DISPLAY NORMALIZED TABLES

SELECT * FROM Customers;
SELECT * FROM Products;
SELECT * FROM Orders;
SELECT * FROM Order_Details;

-- STEP 9: DISPLAY COMPLETE ORDER INFORMATION
-- JOIN ALL FOUR TABLES

SELECT
    O.Order_ID,
    O.Order_Date,
    C.Customer_Name,
    C.Customer_City,
    P.Product_Name,
    P.Unit_Price,
    OD.Quantity,
    (P.Unit_Price * OD.Quantity) AS Total_Amount

FROM Orders O

INNER JOIN Customers C
ON O.Customer_ID = C.Customer_ID

INNER JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID

INNER JOIN Products P
ON OD.Product_ID = P.Product_ID

ORDER BY O.Order_ID;

-- STEP 10: CHECK ORDER-WISE TOTAL

SELECT
    O.Order_ID,
    C.Customer_Name,
    SUM(P.Unit_Price * OD.Quantity) AS Order_Total

FROM Orders O

JOIN Customers C
ON O.Customer_ID = C.Customer_ID

JOIN Order_Details OD
ON O.Order_ID = OD.Order_ID

JOIN Products P
ON OD.Product_ID = P.Product_ID

GROUP BY O.Order_ID, C.Customer_Name;

-- STEP 11: CHECK TABLE KEYS

SHOW KEYS FROM Customers;
SHOW KEYS FROM Products;
SHOW KEYS FROM Orders;
SHOW KEYS FROM Order_Details;
