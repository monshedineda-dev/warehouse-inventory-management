# Warehouse Inventory Replenishment Management System

A MySQL relational database project designed for **CSCI 503 - Database Concepts** to manage warehouse suppliers, products, inventory levels, and purchase orders.

## Database Schema

The database (`WarehouseInventoryDB`) consists of 5 normalized tables:
- `Suppliers` — Supplier contact details (unique `Email`)
- `Products` — Product catalog, category, unit cost, and supplier reference
- `Inventory` — Current stock levels, reorder thresholds, and last updated timestamps
- `Purchase_Orders` — Purchase order headers with constrained `Order_Status`
- `Purchase_Order_Details` — Order line items linking purchase orders to products

## Files in This Repository

- `warehouse_inventory.sql` — Schema, seed data, views, indexes, and reporting queries
- `Data Dictionary.docx` — Table and attribute definitions

## Note on Role Management

The role creation/grant statements in `warehouse_inventory.sql` are optional examples and require administrative privileges in MySQL.
