/* ==========================================================================
   E-Commerce Database Assignment
   Author : Lokesh
   Engine : MySQL 8.x
   Purpose: Design an e-commerce schema, seed it with realistic data,
            answer all required business questions, and finally normalize
            the model with a dedicated order_items table.
   ========================================================================== */


/* --------------------------------------------------------------------------
   SECTION 1 : Database bootstrap
   -------------------------------------------------------------------------- */

-- Drop and recreate so the script is idempotent (safe to re-run).
DROP DATABASE IF EXISTS ecommerce;
CREATE DATABASE ecommerce
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE ecommerce;


/* --------------------------------------------------------------------------
   SECTION 2 : Core tables
   -------------------------------------------------------------------------- */

-- 2.1  customers :: anyone who can place an order
CREATE TABLE customers (
    id       INT AUTO_INCREMENT PRIMARY KEY,
    name     VARCHAR(120) NOT NULL,
    email    VARCHAR(180) NOT NULL UNIQUE,
    address  VARCHAR(255) NOT NULL
) ENGINE=InnoDB;

-- 2.2  products :: items available in the catalogue
CREATE TABLE products (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(120)   NOT NULL,
    price        DECIMAL(10, 2) NOT NULL CHECK (price >= 0),
    description  TEXT
) ENGINE=InnoDB;

-- 2.3  orders :: header row for every purchase
CREATE TABLE orders (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    customer_id   INT            NOT NULL,
    order_date    DATE           NOT NULL,
    total_amount  DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
) ENGINE=InnoDB;


/* --------------------------------------------------------------------------
   SECTION 3 : Seed data
   -------------------------------------------------------------------------- */

-- 3.1  customers seed
INSERT INTO customers (name, email, address) VALUES
    ('Ishita Menon',    'ishita.menon@mail.com',   'Flat 4B, Indiranagar, Bengaluru'),
    ('Kabir Iyer',      'kabir.iyer@mail.com',     'Sector 21, Noida'),
    ('Ananya Das',      'ananya.das@mail.com',     'Salt Lake, Kolkata'),
    ('Rohan Kapoor',    'rohan.kapoor@mail.com',   'Bandra West, Mumbai'),
    ('Sneha Rao',       'sneha.rao@mail.com',      'Banjara Hills, Hyderabad'),
    ('Arjun Nair',      'arjun.nair@mail.com',     'Fort Kochi, Kochi');

-- 3.2  products seed
INSERT INTO products (name, price, description) VALUES
    ('Product A',  95.00, 'Premium leather wallet with RFID protection'),
    ('Product B', 160.00, 'Noise-cancelling over-ear headphones'),
    ('Product C',  30.00, 'Ceramic coffee mug set (pack of 2)'),
    ('Product D', 220.00, 'Smart fitness watch with GPS'),
    ('Product E',  12.50, 'Gel ink pens, box of 10'),
    ('Product F', 310.00, '27-inch 4K IPS monitor'),
    ('Product G',  68.00, 'Aromatherapy diffuser with 6 essential oils');

-- 3.3  orders seed
-- Dates are relative to CURDATE() so the 30-day query stays relevant forever.
INSERT INTO orders (customer_id, order_date, total_amount) VALUES
    (1, CURDATE() - INTERVAL  3 DAY, 255.00),
    (2, CURDATE() - INTERVAL 12 DAY, 160.00),
    (3, CURDATE() - INTERVAL 28 DAY,  95.00),
    (4, CURDATE() - INTERVAL 40 DAY, 220.00),  -- older than 30 days
    (5, CURDATE() - INTERVAL  7 DAY, 378.00),
    (6, CURDATE() - INTERVAL  1 DAY,  80.50),
    (2, CURDATE() - INTERVAL 55 DAY,  68.00),  -- older than 30 days
    (1, CURDATE() - INTERVAL 15 DAY, 310.00);


/* ==========================================================================
   SECTION 4 : Required queries
   Each query is numbered to match the task list exactly.
   ========================================================================== */

-- Q1  All customers who placed an order in the last 30 days.
--     Uses a subquery with IN for a slightly different style than a join.
SELECT *
FROM customers
WHERE id IN (
    SELECT DISTINCT customer_id
    FROM orders
    WHERE order_date >= CURDATE() - INTERVAL 30 DAY
);


-- Q2  Total amount of all orders placed by each customer.
--     HAVING keeps only customers who actually have orders.
SELECT
    c.id           AS customer_id,
    c.name         AS customer_name,
    SUM(o.total_amount) AS lifetime_total
FROM customers c
JOIN orders o ON o.customer_id = c.id
GROUP BY c.id, c.name
HAVING SUM(o.total_amount) > 0
ORDER BY lifetime_total DESC;


-- Q3  Update the price of Product C to 45.00.
UPDATE products
SET price = 45.00
WHERE name = 'Product C';


-- Q4  Add a new column `discount` to the products table.
--     Stored as a percentage (0.00 to 100.00), defaulting to zero.
ALTER TABLE products
ADD COLUMN discount DECIMAL(5, 2) NOT NULL DEFAULT 0.00 AFTER price;


-- Q5  Top 3 products with the highest price.
SELECT id, name, price
FROM products
ORDER BY price DESC
LIMIT 3;


/* ==========================================================================
   SECTION 5 : Normalization
   Introduce order_items so every order can contain multiple products,
   each with its own quantity and captured unit price. After this step,
   orders.total_amount is derived from order_items, not stored arbitrarily.
   ========================================================================== */

-- 5.1  Create the order_items table
CREATE TABLE order_items (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    order_id    INT            NOT NULL,
    product_id  INT            NOT NULL,
    quantity    INT            NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price  DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id)   REFERENCES orders(id)   ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

-- 5.2  Seed order_items so the remaining queries have real line-item data.
INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
    (1, 1, 1,  95.00),  -- Ishita  -> Product A
    (1, 2, 1, 160.00),  -- Ishita  -> Product B
    (2, 2, 1, 160.00),  -- Kabir   -> Product B
    (3, 1, 1,  95.00),  -- Ananya  -> Product A
    (4, 4, 1, 220.00),  -- Rohan   -> Product D
    (5, 6, 1, 310.00),  -- Sneha   -> Product F
    (5, 7, 1,  68.00),  -- Sneha   -> Product G
    (6, 3, 1,  45.00),  -- Arjun   -> Product C (new price)
    (6, 5, 2,  12.50),  -- Arjun   -> Product E x2
    (6, 7, 1,  10.50),  -- Arjun   -> sample promo line
    (7, 7, 1,  68.00),  -- Kabir   -> Product G
    (8, 6, 1, 310.00);  -- Ishita  -> Product F

-- 5.3  Re-sync orders.total_amount with the sum of its line items so the
--      normalized model is internally consistent.
UPDATE orders o
JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS computed
    FROM order_items
    GROUP BY order_id
) AS totals ON totals.order_id = o.id
SET o.total_amount = totals.computed;


/* ==========================================================================
   SECTION 6 : Remaining queries (run after normalization so product-level
   filters are possible)
   ========================================================================== */

-- Q6  Names of customers who have ordered Product A.
--     Uses EXISTS for a cleaner "is there at least one matching row" check.
SELECT DISTINCT c.name
FROM customers c
WHERE EXISTS (
    SELECT 1
    FROM orders      o
    JOIN order_items oi ON oi.order_id   = o.id
    JOIN products    p  ON p.id          = oi.product_id
    WHERE o.customer_id = c.id
      AND p.name        = 'Product A'
);


-- Q7  Join orders and customers to get the customer name and order date for
--     every order.
SELECT
    o.id           AS order_id,
    c.name         AS customer_name,
    o.order_date,
    o.total_amount
FROM orders    o
INNER JOIN customers c ON c.id = o.customer_id
ORDER BY o.order_date DESC, o.id;


-- Q8  Orders whose total amount is greater than 150.00.
SELECT id, customer_id, order_date, total_amount
FROM orders
WHERE total_amount > 150.00
ORDER BY total_amount DESC;


-- Q9  Average total across all orders.
SELECT
    COUNT(*)                          AS order_count,
    ROUND(AVG(total_amount), 2)       AS average_order_total,
    ROUND(SUM(total_amount), 2)       AS grand_total
FROM orders;


/* ==========================================================================
   End of file
   ========================================================================== */
