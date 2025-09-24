-- answers.sql
-- Deliverable: Complete relational database schema for an E-COMMERCE STORE (MySQL)
-- Contains: CREATE DATABASE, USE, CREATE TABLE statements with keys, constraints, and relationships.
-- Engine: InnoDB (to support foreign keys)
-- Notes: choose a sensible set of tables for typical e-commerce needs:
--        customers, addresses, products, categories, product_categories,
--        suppliers, product_suppliers, inventory, orders, order_items, payments, users (admins)

--------------------------------------------------------
-- Create database and set context
--------------------------------------------------------
CREATE DATABASE IF NOT EXISTS ecommerce_store
  DEFAULT CHARACTER SET = 'utf8mb4'
  DEFAULT COLLATE = 'utf8mb4_general_ci';
USE ecommerce_store;

--------------------------------------------------------
-- Customers: stores customer-level info (One-to-Many with addresses, One-to-Many with orders)
--------------------------------------------------------
CREATE TABLE customers (
    customer_id    INT              NOT NULL AUTO_INCREMENT,
    first_name     VARCHAR(60)      NOT NULL,
    last_name      VARCHAR(60)      NOT NULL,
    email          VARCHAR(255)     NOT NULL UNIQUE,
    phone          VARCHAR(30),
    created_at     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id)
) ENGINE=InnoDB;

--------------------------------------------------------
-- Addresses: allows multiple addresses per customer (One-to-Many)
--------------------------------------------------------
CREATE TABLE addresses (
    address_id     INT              NOT NULL AUTO_INCREMENT,
    customer_id    INT              NOT NULL,
    address_line1  VARCHAR(255)     NOT NULL,
    address_line2  VARCHAR(255),
    city           VARCHAR(100)     NOT NULL,
    postal_code    VARCHAR(30),
    country        VARCHAR(100)     NOT NULL,
    is_billing     TINYINT(1)       NOT NULL DEFAULT 0,
    is_shipping    TINYINT(1)       NOT NULL DEFAULT 0,
    PRIMARY KEY (address_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Suppliers: product suppliers (One-to-Many via product_suppliers M:N)
--------------------------------------------------------
CREATE TABLE suppliers (
    supplier_id    INT              NOT NULL AUTO_INCREMENT,
    name           VARCHAR(150)     NOT NULL,
    contact_name   VARCHAR(100),
    phone          VARCHAR(30),
    email          VARCHAR(255),
    created_at     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (supplier_id)
) ENGINE=InnoDB;

--------------------------------------------------------
-- Categories: product categorization (hierarchical via parent_category_id)
-- One-to-Many for parent-child categories
--------------------------------------------------------
CREATE TABLE categories (
    category_id    INT              NOT NULL AUTO_INCREMENT,
    name           VARCHAR(100)     NOT NULL UNIQUE,
    description    TEXT,
    parent_category_id INT,
    PRIMARY KEY (category_id),
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Products: product master (One-to-Many with inventory, M:N with categories and suppliers)
--------------------------------------------------------
CREATE TABLE products (
    product_id     INT              NOT NULL AUTO_INCREMENT,
    sku            VARCHAR(64)      NOT NULL UNIQUE,
    name           VARCHAR(255)     NOT NULL,
    description    TEXT,
    price          DECIMAL(12,2)    NOT NULL CHECK (price >= 0),
    weight_kg      DECIMAL(8,3),
    created_at     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (product_id)
) ENGINE=InnoDB;

--------------------------------------------------------
-- product_categories: join table for products <-> categories (Many-to-Many)
--------------------------------------------------------
CREATE TABLE product_categories (
    product_id     INT              NOT NULL,
    category_id    INT              NOT NULL,
    PRIMARY KEY (product_id, category_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- product_suppliers: join table for products <-> suppliers (Many-to-Many)
--------------------------------------------------------
CREATE TABLE product_suppliers (
    product_id     INT              NOT NULL,
    supplier_id    INT              NOT NULL,
    supplier_sku   VARCHAR(128),
    supply_price   DECIMAL(12,2)    CHECK (supply_price >= 0),
    PRIMARY KEY (product_id, supplier_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Inventory: keep track of stock per product (One-to-One / One-to-Many depending on design)
-- Here we assume one inventory row per product (simple model)
--------------------------------------------------------
CREATE TABLE inventory (
    product_id     INT              NOT NULL,
    quantity_in_stock INT           NOT NULL DEFAULT 0,
    safety_stock   INT              NOT NULL DEFAULT 0,
    last_restocked DATETIME,
    PRIMARY KEY (product_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Orders: order header (One-to-Many with order_items). Each order linked to a customer and shipping/billing address.
--------------------------------------------------------
CREATE TABLE orders (
    order_id       INT              NOT NULL AUTO_INCREMENT,
    customer_id    INT              NOT NULL,
    order_date     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status         ENUM('pending','processing','shipped','delivered','cancelled') NOT NULL DEFAULT 'pending',
    billing_address_id  INT,
    shipping_address_id INT,
    total_amount   DECIMAL(12,2)    NOT NULL DEFAULT 0.00,
    PRIMARY KEY (order_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE,
    FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE,
    FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id)
      ON DELETE SET NULL
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Order Items: junction of orders <-> products (Many-to-Many with payload)
-- Composite PK (order_id, product_id) ensures uniqueness and supports 2NF/3NF
--------------------------------------------------------
CREATE TABLE order_items (
    order_id       INT              NOT NULL,
    product_id     INT              NOT NULL,
    quantity       INT              NOT NULL CHECK (quantity > 0),
    unit_price     DECIMAL(12,2)    NOT NULL CHECK (unit_price >= 0),
    discount       DECIMAL(5,2)     NOT NULL DEFAULT 0.00, -- percent
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(product_id)
      ON DELETE RESTRICT
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Payments: one order may have many payments (e.g., partial payments) -> One-to-Many
--------------------------------------------------------
CREATE TABLE payments (
    payment_id     INT              NOT NULL AUTO_INCREMENT,
    order_id       INT              NOT NULL,
    payment_date   DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    amount         DECIMAL(12,2)    NOT NULL CHECK (amount >= 0),
    payment_method ENUM('card','bank_transfer','paypal','gift_card') NOT NULL,
    transaction_ref VARCHAR(255),
    PRIMARY KEY (payment_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
      ON DELETE CASCADE
      ON UPDATE CASCADE
) ENGINE=InnoDB;

--------------------------------------------------------
-- Users: admin/staff accounts (authentication)
-- Note: password stored here is assumed hashed by application; don't store plaintext in practice.
--------------------------------------------------------
CREATE TABLE users (
    user_id        INT              NOT NULL AUTO_INCREMENT,
    username       VARCHAR(100)     NOT NULL UNIQUE,
    password_hash  VARCHAR(255)     NOT NULL,
    email          VARCHAR(255)     NOT NULL UNIQUE,
    full_name      VARCHAR(150),
    role           ENUM('admin','manager','staff') NOT NULL DEFAULT 'staff',
    is_active      TINYINT(1)       NOT NULL DEFAULT 1,
    created_at     DATETIME         NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (user_id)
) ENGINE=InnoDB;

--------------------------------------------------------
-- Helpful indexes (optional but recommended for performance)
--------------------------------------------------------
CREATE INDEX idx_products_name ON products(name);
CREATE INDEX idx_orders_customer ON orders(customer_id);
CREATE INDEX idx_orderitems_product ON order_items(product_id);

--------------------------------------------------------
-- Integrity / Example constraints notes:
-- - customers.email is UNIQUE to prevent duplicate customer accounts with same email.
-- - products.sku (Stock Keeping Unit) is UNIQUE to enforce a stable product identifier.
-- - order_items uses composite PK (order_id, product_id) to avoid duplicate product lines per order.
-- - product_categories and product_suppliers model many-to-many relationships.
-- - ON DELETE / ON UPDATE actions chosen to protect important data:
--     * Deleting a customer cascades addresses and (optionally) orders are restricted.
--     * Deleting a product cascades related inventory, product_categories, product_suppliers, and order_item deletion is RESTRICTED by design to preserve historical orders.
--------------------------------------------------------

-- End of schema
