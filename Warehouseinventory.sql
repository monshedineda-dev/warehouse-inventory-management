/* =====================================================================
   Project: Warehouse Inventory Replenishment Management System
   Author: Neda Monshedi
   Course: CSCI 503 - Database Concepts
   Database: MySQL (WarehouseInventoryDB)
   Description: Complete schema creation, sample seed data, analytical
                queries, views, indexes, and role-based access control.
   ===================================================================== */

-- 1. Create and select the database
CREATE DATABASE IF NOT EXISTS WarehouseInventoryDB;
USE WarehouseInventoryDB;

-- =====================================================================
-- 2. SCHEMA DEFINITION (TABLES & CONSTRAINTS)
-- =====================================================================

-- Suppliers table: stores supplier contact information.
-- Email must be unique when provided.
CREATE TABLE Suppliers (
    Supplier_ID INT AUTO_INCREMENT PRIMARY KEY,
    Supplier_Name VARCHAR(100) NOT NULL,
    Contact_Person VARCHAR(100),
    Phone_Number VARCHAR(20),
    Email VARCHAR(100) UNIQUE
);

-- Products table: stores product details.
-- Each product belongs to one supplier; Unit_Cost must be non-negative.
CREATE TABLE Products (
    Product_ID INT AUTO_INCREMENT PRIMARY KEY,
    Product_Name VARCHAR(100) NOT NULL,
    Product_Category VARCHAR(50),
    Unit_Cost DECIMAL(10,2) NOT NULL CHECK (Unit_Cost >= 0),
    Supplier_ID INT NOT NULL,
    CONSTRAINT fk_products_supplier
        FOREIGN KEY (Supplier_ID) REFERENCES Suppliers(Supplier_ID)
);

-- Inventory table: stores current stock levels and reorder thresholds.
-- In this schema, each record tracks a product's current stock snapshot.
CREATE TABLE Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Product_ID INT NOT NULL,
    Quantity_On_Hand INT NOT NULL DEFAULT 0 CHECK (Quantity_On_Hand >= 0),
    Last_Updated DATETIME NOT NULL,
    Reorder_Level INT NOT NULL DEFAULT 0 CHECK (Reorder_Level >= 0),
    CONSTRAINT fk_inventory_product
        FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
);

-- Purchase_Orders table: stores purchase order headers placed with suppliers.
-- Order_Status is restricted to approved workflow states.
CREATE TABLE Purchase_Orders (
    Purchase_Order_ID INT AUTO_INCREMENT PRIMARY KEY,
    Supplier_ID INT NOT NULL,
    Order_Date DATE NOT NULL,
    Expected_Delivery_Date DATE NOT NULL,
    Order_Status VARCHAR(20) NOT NULL
        CHECK (Order_Status IN ('Pending', 'Ordered', 'Received', 'Cancelled')),
    CONSTRAINT fk_purchase_orders_supplier
        FOREIGN KEY (Supplier_ID) REFERENCES Suppliers(Supplier_ID)
);

-- Purchase_Order_Details table: line items linking purchase orders to products.
CREATE TABLE Purchase_Order_Details (
    Purchase_Order_Detail_ID INT AUTO_INCREMENT PRIMARY KEY,
    Purchase_Order_ID INT NOT NULL,
    Product_ID INT NOT NULL,
    Quantity_Ordered INT NOT NULL CHECK (Quantity_Ordered > 0),
    Unit_Price DECIMAL(10,2) NOT NULL CHECK (Unit_Price >= 0),
    CONSTRAINT fk_po_details_order
        FOREIGN KEY (Purchase_Order_ID) REFERENCES Purchase_Orders(Purchase_Order_ID),
    CONSTRAINT fk_po_details_product
        FOREIGN KEY (Product_ID) REFERENCES Products(Product_ID)
);

-- =====================================================================
-- 3. SEED DATA
-- =====================================================================

INSERT INTO Suppliers
    (Supplier_ID, Supplier_Name, Contact_Person, Phone_Number, Email)
VALUES
    (1, 'ABC Supply', 'John Smith', '4195551001', 'abc@email.com'),
    (2, 'Global Products', 'Mary Jones', '4195551002', 'global@email.com'),
    (3, 'Best Wholesale', 'David Brown', '4195551003', 'best@email.com'),
    (4, 'Prime Suppliers', 'Sarah Wilson', '4195551004', 'prime@email.com'),
    (5, 'Central Wholesale', 'Michael Davis', '4195551005', 'central@email.com'),
    (6, 'Quality Goods', 'Linda Miller', '4195551006', 'quality@email.com'),
    (7, 'First Choice Supply', 'Robert Taylor', '4195551007', 'first@email.com'),
    (8, 'United Distributors', 'Jennifer White', '4195551008', 'united@email.com'),
    (9, 'Reliable Products', 'James Martin', '4195551009', 'reliable@email.com'),
    (10, 'North Star Supply', 'Patricia Moore', '4195551010', 'northstar@email.com');

INSERT INTO Products
    (Product_ID, Product_Name, Product_Category, Unit_Cost, Supplier_ID)
VALUES
    (1, 'Laptop', 'Electronics', 750.00, 1),
    (2, 'Keyboard', 'Electronics', 25.00, 1),
    (3, 'Mouse', 'Electronics', 15.00, 2),
    (4, 'Office Chair', 'Furniture', 120.00, 3),
    (5, 'Office Desk', 'Furniture', 250.00, 3),
    (6, 'Printer', 'Electronics', 180.00, 4),
    (7, 'Notebook', 'Office Supplies', 3.50, 5),
    (8, 'Pen Set', 'Office Supplies', 8.00, 5),
    (9, 'Monitor', 'Electronics', 220.00, 6),
    (10, 'Bookshelf', 'Furniture', 95.00, 7),
    (11, 'Desk Lamp', 'Furniture', 30.00, 8),
    (12, 'USB Drive', 'Electronics', 12.00, 9),
    (13, 'Printer Paper', 'Office Supplies', 6.00, 10),
    (14, 'Webcam', 'Electronics', 45.00, 2);

INSERT INTO Inventory
    (Inventory_ID, Product_ID, Quantity_On_Hand, Last_Updated, Reorder_Level)
VALUES
    (1, 1, 25, '2026-11-28 09:00:00', 10),
    (2, 2, 80, '2026-11-28 09:05:00', 20),
    (3, 3, 15, '2026-11-28 09:10:00', 20),
    (4, 4, 12, '2026-11-28 09:15:00', 5),
    (5, 5, 8, '2026-11-28 09:20:00', 10),
    (6, 6, 30, '2026-11-28 09:25:00', 10),
    (7, 7, 150, '2026-11-28 09:30:00', 50),
    (8, 8, 40, '2026-11-28 09:35:00', 25),
    (9, 9, 18, '2026-11-28 09:40:00', 10),
    (10, 10, 6, '2026-11-28 09:45:00', 8),
    (11, 11, 22, '2026-11-28 09:50:00', 10),
    (12, 12, 100, '2026-11-28 09:55:00', 30),
    (13, 13, 200, '2026-11-28 10:00:00', 50),
    (14, 14, 9, '2026-11-28 10:05:00', 10);

INSERT INTO Purchase_Orders
    (Purchase_Order_ID, Supplier_ID, Order_Date, Expected_Delivery_Date, Order_Status)
VALUES
    (1, 1, '2026-11-01', '2026-11-10', 'Received'),
    (2, 2, '2026-11-03', '2026-11-12', 'Received'),
    (3, 3, '2026-11-05', '2026-11-15', 'Ordered'),
    (4, 4, '2026-11-07', '2026-11-17', 'Pending'),
    (5, 5, '2026-11-09', '2026-11-19', 'Received'),
    (6, 6, '2026-11-11', '2026-11-21', 'Ordered'),
    (7, 7, '2026-11-13', '2026-11-23', 'Pending'),
    (8, 8, '2026-11-15', '2026-11-25', 'Received'),
    (9, 9, '2026-11-17', '2026-11-27', 'Cancelled'),
    (10, 10, '2026-11-19', '2026-11-29', 'Pending');

INSERT INTO Purchase_Order_Details
    (Purchase_Order_Detail_ID, Purchase_Order_ID, Product_ID, Quantity_Ordered, Unit_Price)
VALUES
    (1, 1, 1, 10, 750.00),
    (2, 1, 2, 30, 25.00),
    (3, 2, 3, 50, 15.00),
    (4, 2, 12, 40, 12.00),
    (5, 3, 4, 8, 120.00),
    (6, 3, 5, 5, 250.00),
    (7, 4, 6, 12, 180.00),
    (8, 4, 9, 10, 220.00),
    (9, 5, 7, 100, 3.50),
    (10, 5, 8, 60, 8.00),
    (11, 6, 10, 15, 95.00),
    (12, 6, 11, 20, 30.00),
    (13, 7, 13, 80, 6.00),
    (14, 7, 8, 40, 8.00),
    (15, 8, 14, 15, 45.00),
    (16, 8, 3, 25, 15.00),
    (17, 9, 2, 20, 25.00),
    (18, 9, 12, 30, 12.00),
    (19, 10, 1, 5, 750.00),
    (20, 10, 6, 8, 180.00);

-- =====================================================================
-- 4. VIEWS
-- =====================================================================

-- Uses LEFT JOIN so products without an inventory record remain visible.
CREATE OR REPLACE VIEW vw_Product_Inventory AS
SELECT
    p.Product_ID,
    p.Product_Name,
    p.Product_Category,
    p.Unit_Cost,
    i.Quantity_On_Hand,
    i.Reorder_Level
FROM Products p
LEFT JOIN Inventory i
    ON p.Product_ID = i.Product_ID;

CREATE OR REPLACE VIEW vw_Purchase_Order_Suppliers AS
SELECT
    po.Purchase_Order_ID,
    s.Supplier_Name,
    po.Order_Date,
    po.Order_Status
FROM Purchase_Orders po
INNER JOIN Suppliers s
    ON po.Supplier_ID = s.Supplier_ID;

-- =====================================================================
-- 5. INDEXES
-- =====================================================================

CREATE INDEX idx_products_name
    ON Products(Product_Name);

CREATE INDEX idx_products_category
    ON Products(Product_Category, Unit_Cost);

CREATE INDEX idx_inventory_quantity
    ON Inventory(Quantity_On_Hand);

-- =====================================================================
-- 6. SAMPLE REPORTING QUERIES
-- =====================================================================

-- Distinct product categories
SELECT DISTINCT Product_Category
FROM Products;

-- Products costing more than $50, sorted highest to lowest
SELECT Product_Name, Unit_Cost
FROM Products
WHERE Unit_Cost > 50
ORDER BY Unit_Cost DESC;

-- Category summary (categories with more than one product)
SELECT
    Product_Category,
    COUNT(*) AS Total_Products,
    AVG(Unit_Cost) AS Average_Cost
FROM Products
GROUP BY Product_Category
HAVING COUNT(*) > 1;

-- Products with stock at or below reorder level
SELECT *
FROM vw_Product_Inventory
WHERE Quantity_On_Hand <= Reorder_Level
   OR Quantity_On_Hand IS NULL;

-- Products containing the letter 'o'
SELECT Product_ID, Product_Name
FROM Products
WHERE Product_Name LIKE '%o%';

-- Electronics or Furniture products
SELECT Product_Name, Product_Category
FROM Products
WHERE Product_Category IN ('Electronics', 'Furniture');

-- Products priced between $10 and $100
SELECT Product_Name, Unit_Cost
FROM Products
WHERE Unit_Cost BETWEEN 10 AND 100;

-- Products costing more than at least one Furniture product
SELECT Product_Name AS Product, Unit_Cost AS Price
FROM Products
WHERE Unit_Cost > ANY (
    SELECT Unit_Cost FROM Products WHERE Product_Category = 'Furniture'
);

-- Products costing more than all Furniture products
SELECT Product_Name AS Product, Unit_Cost AS Price
FROM Products
WHERE Unit_Cost > ALL (
    SELECT Unit_Cost FROM Products WHERE Product_Category = 'Furniture'
);

-- Electronics or Furniture products costing at least $20
SELECT Product_Name, Product_Category, Unit_Cost
FROM Products
WHERE (Product_Category = 'Electronics' OR Product_Category = 'Furniture')
  AND NOT (Unit_Cost < 20);

-- =====================================================================
-- 7. ACCESS CONTROL (OPTIONAL / EXAMPLE)
-- =====================================================================

-- Example role creation and read-only access for inventory managers
CREATE ROLE IF NOT EXISTS 'inventory_manager';
GRANT SELECT ON WarehouseInventoryDB.Products TO 'inventory_manager';
