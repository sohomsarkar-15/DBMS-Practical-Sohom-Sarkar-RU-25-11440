
-- =========================================================
-- Name          : Sohom Sarkar
-- Roll Number   : RU-25-11440
-- Unit Number   : Unit 3
-- Question      : Q3.2
-- Practical     : Retail Analytics Using Joins, Subqueries
--                 and Aggregates
-- Database      : MySQL 8.0
-- =========================================================


-- =========================================================
-- DATABASE ARCHITECTURE
--
--                    DATABASE USERS
--                         |
--              +----------+----------+
--              |          |          |
--           Admin       Manager    Customer
--              |          |          |
--              +----------+----------+
--                         |
--                   EXTERNAL LEVEL
--                         |
--                  CONCEPTUAL LEVEL
--                         |
--          +--------------+--------------+
--          |              |              |
--       Customer        Orders         Product
--                         |
--                     Order_Item
--                         |
--                   INTERNAL LEVEL
--                         |
--                MySQL Database Storage
--
-- External Level:
-- Users view customer and sales information.
--
-- Conceptual Level:
-- Customer, Product, Orders and Order_Item tables.
--
-- Internal Level:
-- MySQL stores data using database files and indexes.
-- =========================================================


-- STEP 1: CREATE DATABASE

CREATE DATABASE IF NOT EXISTS Retail_Analytics;

USE Retail_Analytics;


-- STEP 2: DROP OLD TABLES

DROP TABLE IF EXISTS Order_Item;
DROP TABLE IF EXISTS Orders;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Customer;


-- STEP 3: CREATE CUSTOMER TABLE

CREATE TABLE Customer (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    city VARCHAR(50) NOT NULL
);


-- STEP 4: CREATE PRODUCT TABLE

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    category VARCHAR(50) NOT NULL,
    price DECIMAL(10,2) NOT NULL CHECK (price > 0)
);


-- STEP 5: CREATE ORDERS TABLE

CREATE TABLE Orders (
    order_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATE NOT NULL,

    FOREIGN KEY (customer_id)
    REFERENCES Customer(customer_id)
);


-- STEP 6: CREATE ORDER_ITEM TABLE

CREATE TABLE Order_Item (
    item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price > 0),

    FOREIGN KEY (order_id)
    REFERENCES Orders(order_id),

    FOREIGN KEY (product_id)
    REFERENCES Product(product_id)
);


-- STEP 7: INSERT CUSTOMER RECORDS

INSERT INTO Customer VALUES
(1, 'Sohom Sarkar', 'sohom@gmail.com', 'Durg'),
(2, 'Aarav Kumar', 'aarav@gmail.com', 'Raipur'),
(3, 'Riya Sharma', 'riya@gmail.com', 'Bhilai'),
(4, 'Ankit Verma', 'ankit@gmail.com', 'Durg'),
(5, 'Priya Singh', 'priya@gmail.com', 'Raipur'),
(6, 'Rahul Das', 'rahul@gmail.com', 'Bhilai');


-- STEP 8: INSERT PRODUCT RECORDS

INSERT INTO Product VALUES
(101, 'Laptop', 'Electronics', 55000),
(102, 'Mobile', 'Electronics', 20000),
(103, 'Headphones', 'Accessories', 2000),
(104, 'Keyboard', 'Accessories', 1500),
(105, 'Chair', 'Furniture', 5000),
(106, 'Table', 'Furniture', 8000),
(107, 'Printer', 'Electronics', 12000);


-- STEP 9: INSERT ORDER RECORDS

INSERT INTO Orders VALUES
(201, 1, '2026-01-10'),
(202, 2, '2026-01-15'),
(203, 3, '2026-02-05'),
(204, 1, '2026-02-20'),
(205, 4, '2026-03-10'),
(206, 5, '2026-03-15'),
(207, 2, '2026-04-05');


-- STEP 10: INSERT ORDER ITEM RECORDS

INSERT INTO Order_Item VALUES
(1, 201, 101, 1, 55000),
(2, 201, 103, 2, 2000),
(3, 202, 102, 1, 20000),
(4, 202, 104, 2, 1500),
(5, 203, 105, 2, 5000),
(6, 203, 106, 1, 8000),
(7, 204, 102, 1, 20000),
(8, 204, 103, 1, 2000),
(9, 205, 101, 1, 55000),
(10, 206, 104, 3, 1500),
(11, 206, 105, 1, 5000),
(12, 207, 106, 2, 8000);


-- =========================================================
-- QUERY 1: CUSTOMER-WISE ORDER TOTALS
-- Uses INNER JOIN, GROUP BY and SUM.
-- =========================================================

SELECT
    Customer.customer_id,
    Customer.customer_name,
    SUM(Order_Item.quantity * Order_Item.unit_price)
    AS total_spending

FROM Customer

INNER JOIN Orders
ON Customer.customer_id = Orders.customer_id

INNER JOIN Order_Item
ON Orders.order_id = Order_Item.order_id

GROUP BY
    Customer.customer_id,
    Customer.customer_name

ORDER BY total_spending DESC;


-- =========================================================
-- QUERY 2: PRODUCTS NEVER ORDERED
-- Uses LEFT JOIN and IS NULL.
-- =========================================================

SELECT
    Product.product_id,
    Product.product_name,
    Product.category

FROM Product

LEFT JOIN Order_Item
ON Product.product_id = Order_Item.product_id

WHERE Order_Item.product_id IS NULL;


-- =========================================================
-- QUERY 3: HIGHEST-VALUE ORDER
-- Uses GROUP BY and ORDER BY.
-- =========================================================

SELECT
    Orders.order_id,
    Customer.customer_name,

    SUM(Order_Item.quantity * Order_Item.unit_price)
    AS order_total

FROM Orders

INNER JOIN Customer
ON Orders.customer_id = Customer.customer_id

INNER JOIN Order_Item
ON Orders.order_id = Order_Item.order_id

GROUP BY
    Orders.order_id,
    Customer.customer_name

ORDER BY order_total DESC

LIMIT 1;


-- =========================================================
-- QUERY 4: MONTHLY REVENUE
-- Uses MONTH, YEAR and GROUP BY.
-- =========================================================

SELECT
    YEAR(Orders.order_date) AS sales_year,

    MONTH(Orders.order_date) AS sales_month,

    SUM(Order_Item.quantity * Order_Item.unit_price)
    AS monthly_revenue

FROM Orders

INNER JOIN Order_Item
ON Orders.order_id = Order_Item.order_id

GROUP BY
    YEAR(Orders.order_date),
    MONTH(Orders.order_date)

ORDER BY
    sales_year,
    sales_month;


-- =========================================================
-- QUERY 5: CATEGORY-WISE SALES
-- Uses JOIN, GROUP BY and HAVING.
-- =========================================================

SELECT
    Product.category,

    SUM(Order_Item.quantity) AS total_quantity_sold,

    SUM(Order_Item.quantity * Order_Item.unit_price)
    AS category_revenue

FROM Product

INNER JOIN Order_Item
ON Product.product_id = Order_Item.product_id

GROUP BY Product.category

HAVING SUM(Order_Item.quantity) > 0

ORDER BY category_revenue DESC;


-- =========================================================
-- QUERY 6: CUSTOMERS SPENDING ABOVE AVERAGE
-- Uses a non-correlated subquery.
-- =========================================================

SELECT
    Customer.customer_id,
    Customer.customer_name,
    Customer.city,

    SUM(Order_Item.quantity * Order_Item.unit_price)
    AS total_spending

FROM Customer

INNER JOIN Orders
ON Customer.customer_id = Orders.customer_id

INNER JOIN Order_Item
ON Orders.order_id = Order_Item.order_id

GROUP BY
    Customer.customer_id,
    Customer.customer_name,
    Customer.city

HAVING SUM(Order_Item.quantity * Order_Item.unit_price)
>
(
    SELECT AVG(customer_total)

    FROM
    (
        SELECT
            SUM(oi.quantity * oi.unit_price)
            AS customer_total

        FROM Orders o

        INNER JOIN Order_Item oi
        ON o.order_id = oi.order_id

        GROUP BY o.customer_id
    ) AS Average_Spending
);


-- =========================================================
-- QUERY 7: CORRELATED SUBQUERY
-- FIND PRODUCTS WHOSE PRICE IS ABOVE THEIR CATEGORY AVERAGE
-- =========================================================

SELECT
    p.product_id,
    p.product_name,
    p.category,
    p.price

FROM Product p

WHERE p.price >
(
    SELECT AVG(p2.price)

    FROM Product p2

    WHERE p2.category = p.category
);


-- =========================================================
-- QUERY 8: DISPLAY ORDER DETAILS USING INNER JOIN
-- =========================================================

SELECT
    Orders.order_id,
    Customer.customer_name,
    Orders.order_date,
    Product.product_name,
    Order_Item.quantity,
    Order_Item.unit_price,

    (Order_Item.quantity * Order_Item.unit_price)
    AS item_total

FROM Orders

INNER JOIN Customer
ON Orders.customer_id = Customer.customer_id

INNER JOIN Order_Item
ON Orders.order_id = Order_Item.order_id

INNER JOIN Product
ON Order_Item.product_id = Product.product_id

ORDER BY Orders.order_id;


-- =========================================================
-- QUERY 9: CUSTOMERS WITH MORE THAN ONE ORDER
-- Uses GROUP BY and HAVING.
-- =========================================================

SELECT
    Customer.customer_name,
    COUNT(Orders.order_id) AS total_orders

FROM Customer

INNER JOIN Orders
ON Customer.customer_id = Orders.customer_id

GROUP BY
    Customer.customer_id,
    Customer.customer_name

HAVING COUNT(Orders.order_id) > 1;


-- =========================================================
-- QUERY 10: FINAL TABLE RECORD COUNTS
-- =========================================================

SELECT 'Customer' AS table_name, COUNT(*) AS total_records
FROM Customer

UNION ALL

SELECT 'Product', COUNT(*) FROM Product

UNION ALL

SELECT 'Orders', COUNT(*) FROM Orders

UNION ALL

SELECT 'Order_Item', COUNT(*) FROM Order_Item;


-- END OF UNIT 3 QUESTION 3.2
