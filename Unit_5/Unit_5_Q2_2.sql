
/*
Name          : Sohom Sarkar
ERP ID        : RU-25-11440
Unit Number   : 5
Question      : 5.2
Practical Title: Automated Audit Trail Using Triggers
Database      : PostgreSQL 18
*/

/*
========================================================
                 SYSTEM ARCHITECTURE
========================================================

        ADMIN / INVENTORY MANAGER
                   |
                   v
             PRODUCT TABLE
                   |
          UPDATE / DELETE
                   |
                   v
             postgreSQL TRIGGERS
              /          \
             v            v
      AFTER UPDATE    AFTER DELETE
             \            /
              v          v
              PRODUCT_AUDIT
                   |
                   v
          AUDIT HISTORY RECORDS

       DATABASE SECURITY AND ROLES
       ---------------------------
       Administrator       -> Full access
       Inventory Manager   -> Product management
       Read-only Auditor   -> View-only access

========================================================
*/

-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS Product_Audit_System;

USE Product_Audit_System;


-- STEP 2: CREATE PRODUCT TABLE

DROP TABLE IF EXISTS Product_Audit;
DROP TABLE IF EXISTS Product;

CREATE TABLE Product (
    Product_ID INT PRIMARY KEY,
    Product_Name VARCHAR(100) NOT NULL,
    Stock INT NOT NULL CHECK (Stock >= 0),
    Price DECIMAL(10,2) NOT NULL CHECK (Price > 0)
);


-- STEP 3: CREATE PRODUCT AUDIT TABLE

CREATE TABLE Product_Audit (
    Audit_ID INT AUTO_INCREMENT PRIMARY KEY,
    Product_ID INT NOT NULL,
    Product_Name VARCHAR(100) NOT NULL,
    Operation_Type VARCHAR(20) NOT NULL,
    Old_Stock INT,
    New_Stock INT,
    Old_Price DECIMAL(10,2),
    New_Price DECIMAL(10,2),
    Changed_At TIMESTAMP NOT NULL,
    Changed_By VARCHAR(288) NOT NULL
);


-- STEP 4: INSERT SAMPLE PRODUCTS

INSERT INTO Product
(Product_ID, Product_Name, Stock, Price)
VALUES
(101, 'Laptop', 20, 55000.00),
(102, 'Keyboard', 50, 1200.00),
(103, 'Mouse', 40, 650.00),
(104, 'Monitor', 15, 12500.00),
(105, 'Printer', 10, 8500.00);


-- STEP 5: CREATE UPDATE TRIGGER

DELIMITER //

CREATE TRIGGER After_Product_Update
AFTER UPDATE ON Product
FOR EACH ROW
BEGIN

    IF OLD.Stock <> NEW.Stock
       OR OLD.Price <> NEW.Price THEN

        INSERT INTO Product_Audit
        (
            Product_ID,
            Product_Name,
            Operation_Type,
            Old_Stock,
            New_Stock,
            Old_Price,
            New_Price,
            Changed_At,
            Changed_By
        )
        VALUES
        (
            OLD.Product_ID,
            OLD.Product_Name,
            'UPDATE',
            OLD.Stock,
            NEW.Stock,
            OLD.Price,
            NEW.Price,
            CURRENT_TIMESTAMP,
            USER()
        );

    END IF;

END//


-- STEP 6: CREATE DELETE TRIGGER

CREATE TRIGGER After_Product_Delete
AFTER DELETE ON Product
FOR EACH ROW
BEGIN

    INSERT INTO Product_Audit
    (
        Product_ID,
        Product_Name,
        Operation_Type,
        Old_Stock,
        New_Stock,
        Old_Price,
        New_Price,
        Changed_At,
        Changed_By
    )
    VALUES
    (
        OLD.Product_ID,
        OLD.Product_Name,
        'DELETE',
        OLD.Stock,
        NULL,
        OLD.Price,
        NULL,
        CURRENT_TIMESTAMP,
        USER()
    );

END//

DELIMITER ;


-- STEP 7: DISPLAY ORIGINAL PRODUCT RECORDS

SELECT * FROM Product;


-- STEP 8: UPDATE PRODUCT STOCK

UPDATE Product
SET Stock = 30
WHERE Product_ID = 101;


-- STEP 9: UPDATE PRODUCT PRICE

UPDATE Product
SET Price = 1400.00
WHERE Product_ID = 102;


-- STEP 10: UPDATE STOCK AND PRICE

UPDATE Product
SET Stock = 25,
    Price = 700.00
WHERE Product_ID = 103;


-- STEP 11: DELETE A PRODUCT

DELETE FROM Product
WHERE Product_ID = 104;


-- STEP 12: VERIFY UPDATED PRODUCT TABLE

SELECT * FROM Product;


-- STEP 13: DISPLAY AUTOMATIC AUDIT RECORDS

SELECT
    Audit_ID,
    Product_ID,
    Product_Name,
    Operation_Type,
    Old_Stock,
    New_Stock,
    Old_Price,
    New_Price,
    Changed_At,
    Changed_By
FROM Product_Audit
ORDER BY Audit_ID;


-- STEP 14: CREATE DATABASE ROLES

CREATE ROLE IF NOT EXISTS
    'administrator_role',
    'inventory_manager_role',
    'readonly_auditor_role';


-- STEP 15: ADMINISTRATOR PERMISSIONS

GRANT ALL PRIVILEGES
ON Product_Audit_System.*
TO 'administrator_role';


-- STEP 16: INVENTORY MANAGER PERMISSIONS

GRANT SELECT, INSERT, UPDATE
ON Product_Audit_System.Product
TO 'inventory_manager_role';


-- STEP 17: READ-ONLY AUDITOR PERMISSIONS

GRANT SELECT
ON Product_Audit_System.Product
TO 'readonly_auditor_role';

GRANT SELECT
ON Product_Audit_System.Product_Audit
TO 'readonly_auditor_role';


-- STEP 18: DISPLAY ROLE PERMISSIONS

SHOW GRANTS FOR 'administrator_role';

SHOW GRANTS FOR 'inventory_manager_role';

SHOW GRANTS FOR 'readonly_auditor_role';


-- STEP 19: VERIFY AUDIT RECORD COUNT

SELECT COUNT(*) AS Total_Audit_Records
FROM Product_Audit;


-- STEP 20: VERIFY OPERATION TYPES

SELECT
    Operation_Type,
    COUNT(*) AS Total_Operations
FROM Product_Audit
GROUP BY Operation_Type;


-- STEP 21: VERIFY AUDIT HISTORY

SELECT *
FROM Product_Audit
ORDER BY Changed_At;
