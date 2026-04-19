
-- Create database
CREATE DATABASE IF NOT EXISTS retail_db;
USE retail_db;

-- Customers
CREATE TABLE customers2 (
  customer_id INT PRIMARY KEY,
  first_name VARCHAR(50),
  last_name VARCHAR(50),
  phone VARCHAR(20),
  email VARCHAR(100),
 street VARCHAR(100),
  city VARCHAR(50),
  state VARCHAR(50),
 zip_code VARCHAR(10)
);
-- Stores
CREATE TABLE stores2 (
  store_id INT PRIMARY KEY,
  store_name VARCHAR(100),
  phone VARCHAR(20),
  email VARCHAR(100),
  street VARCHAR(100),
  city VARCHAR(50),
  state VARCHAR(50),
  zip_code VARCHAR(10)
);
-- Staffs
CREATE TABLE staffs2 (
  staff_id INT PRIMARY KEY,
  first_name VARCHAR(50),
  last_name VARCHAR(50),
  email VARCHAR(100),
  phone VARCHAR(20),
 active BOOLEAN,
  store_id INT,
  manager_id INT,
  FOREIGN KEY (store_id) REFERENCES stores2(store_id),
  FOREIGN KEY (manager_id) REFERENCES staffs2(staff_id)
);

-- Brands
CREATE TABLE brands2 (
  brand_id INT PRIMARY KEY,
  brand_name VARCHAR(100)
);

-- Categories
CREATE TABLE categories2 (
  category_id INT PRIMARY KEY,
  category_name VARCHAR(100)
);

-- Products2
CREATE TABLE products2 (
  product_id INT PRIMARY KEY,
  product_name VARCHAR(100),
  brand_id INT,
  category_id INT,
  model_year INT,
  list_price DECIMAL(10,2),
brand_name VARCHAR(150),
  category_name VARCHAR(150),
  FOREIGN KEY (brand_id) REFERENCES brands2(brand_id),
  FOREIGN KEY (category_id) REFERENCES categories2(category_id)

);

-- Stocks
CREATE TABLE stocks2 (
  store_id INT,
  product_id INT,
  quantity INT,
  product_name VARCHAR(100),
  store_name VARCHAR(100),
  PRIMARY KEY (store_id, product_id),
  FOREIGN KEY (store_id) REFERENCES stores2(store_id),
  FOREIGN KEY (product_id) REFERENCES products2(product_id)
);


-- Orders
CREATE TABLE orders2 (
  order_id INT PRIMARY KEY,
  customer_id INT,
  order_status VARCHAR(20),
  order_date DATE,
  required_date DATE,
  shipped_date DATE,
  store_id INT,
  staff_id INT,
  order_year INT,
  order_month INT,
  order_day INT,
  staff_first_name VARCHAR(50),
  staff_last_name VARCHAR(50),
  staff_manager_id INT
);

-- Order Items
CREATE TABLE order_items2 (
  order_id INT,
  item_id INT,
  product_id INT,
  quantity INT,
  list_price DECIMAL(10,2),
  discount DECIMAL(5,2),
  PRIMARY KEY (order_id, item_id),
  FOREIGN KEY (order_id) REFERENCES orders2(order_id),
  FOREIGN KEY (product_id) REFERENCES products2(product_id)
);

-- Sales Transactions
CREATE TABLE sales_transactions2 (
  order_id INT,
  item_id INT,
  product_id INT,
  quantity INT,
  unit_price DECIMAL(10,2),
  discount DECIMAL(5,2),
  product_name VARCHAR(100),
  revenue DECIMAL(12,2),
  PRIMARY KEY (order_id, item_id),
  FOREIGN KEY (order_id) REFERENCES orders2(order_id),
  FOREIGN KEY (product_id) REFERENCES products2(product_id)
);

-- View: Store Sales Summary
CREATE VIEW store_sales_summary AS
SELECT s.store_name, s.state, 
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_sales
FROM orders2 o
JOIN order_items2 oi ON o.order_id = oi.order_id
JOIN stores2 s ON o.store_id = s.store_id
GROUP BY s.store_name, s.state;

-- View: Staff Performance
CREATE VIEW staff_performance AS
SELECT sf.staff_id, sf.first_name, sf.last_name,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_revenue
FROM staffs2 sf
JOIN orders2 o ON sf.staff_id = o.staff_id
JOIN order_items2 oi ON o.order_id = oi.order_id
GROUP BY sf.staff_id;

-- Query: Product-wise Sales and Inventory
SELECT p.product_name, 
       SUM(oi.quantity) AS units_sold, 
       st.quantity AS current_stock
FROM order_items2 oi
JOIN products2 p ON oi.product_id = p.product_id
JOIN stocks2 st ON p.product_id = st.product_id
GROUP BY p.product_name, st.quantity
ORDER BY units_sold DESC;

-- Query: Customer Orders and Frequency
SELECT c.first_name, c.last_name, 
       COUNT(o.order_id) AS total_orders,
       SUM(oi.quantity * oi.list_price * (1 - oi.discount)) AS total_spent
FROM customers2 c
JOIN orders2 o ON c.customer_id = o.customer_id
JOIN order_items2 oi ON o.order_id = oi.order_id
GROUP BY c.customer_id
ORDER BY total_spent DESC;

