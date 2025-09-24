# 🛒 E-commerce Store Database

##  Project Overview
This project implements a **relational database management system** (RDBMS) for an **E-commerce Store** using **MySQL**.  
The database is designed following best practices of **database normalization** to ensure efficiency, integrity, and scalability.  

It includes all essential entities for managing customers, products, inventory, orders, payments, and staff users.  

---

##  Features
- Well-structured relational schema  
- Proper constraints: `PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `NOT NULL`, `CHECK`  
- Relationships supported:
  - **One-to-Many**: Customers → Orders, Orders → OrderItems, Customers → Addresses  
  - **Many-to-Many**: Products ↔ Categories, Products ↔ Suppliers  
  - **One-to-One**: Products ↔ Inventory (one inventory record per product)  
- Referential integrity with `ON DELETE` and `ON UPDATE` actions  
- Indexes for better query performance  

---

##  Database Schema

### 1. Customers & Addresses
- **customers**: stores customer details.  
- **addresses**: multiple addresses per customer (billing, shipping).  

### 2. Products & Suppliers
- **products**: product catalog with SKU, price, and description.  
- **categories**: product grouping (supports parent-child categories).  
- **product_categories**: join table for many-to-many product-category mapping.  
- **suppliers**: supplier details.  
- **product_suppliers**: join table for many-to-many product-supplier mapping.  
- **inventory**: tracks stock levels per product.  

### 3. Orders & Payments
- **orders**: order header, linked to customers and addresses.  
- **order_items**: order details (products, quantities, prices).  
- **payments**: records payments made for each order.  

### 4. Users (Admins/Staff)
- **users**: admin/staff accounts for store management.  

---

##  Key Constraints & Rules
- `customers.email` is **UNIQUE** → no duplicate accounts with same email.  
- `products.sku` is **UNIQUE** → each product has a unique stock code.  
- Composite primary keys in:
  - `order_items (order_id, product_id)` → avoids duplicate product lines in the same order.  
  - `product_categories (product_id, category_id)` and `product_suppliers (product_id, supplier_id)`.  
- **ON DELETE / ON UPDATE** rules:
  - Deleting a customer → cascades their addresses.  
  - Deleting a product → cascades inventory, category mappings, and supplier mappings.  
  - Historical order records remain intact (`RESTRICT` on deleting products linked to orders).  

---

##  How to Use
1. Open MySQL Workbench (or your SQL client).  
2. Run the script file:  
   ```sql
   SOURCE answers.sql;
3. Database ecommerce_store will be created with all tables and constraints.
4. You can then insert sample data and run queries for practice.

## Example Use Cases

  - Add a new product with its supplier and category.
  - Place an order with multiple products and record its payment.
  - Track stock levels in the inventory table.
  - Query all orders of a customer including order items and payments.

## Notes

  - SKU (Stock Keeping Unit): a unique identifier for each product used for internal tracking.
  - Passwords in the users table should be stored as hashed values in a real system.
