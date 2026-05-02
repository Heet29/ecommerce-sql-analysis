CREATE DATABASE ecommerce;
USE ecommerce;

CREATE TABLE customers (
    customer_id VARCHAR(50),
    customer_unique_id VARCHAR(50),
    customer_zip_code_prefix INT,
    customer_city VARCHAR(50),
    customer_state VARCHAR(5)
);

CREATE TABLE orders (
    order_id VARCHAR(50),
    customer_id VARCHAR(50),
    order_status VARCHAR(20),
    order_purchase_timestamp VARCHAR(50),
    order_approved_at VARCHAR(50),
    order_delivered_carrier_date VARCHAR(50),
    order_delivered_customer_date VARCHAR(50),
    order_estimated_delivery_date VARCHAR(50)
);

CREATE TABLE order_items (
    order_id VARCHAR(50),
    order_item_id INT,
    product_id VARCHAR(50),
    seller_id VARCHAR(50),
    shipping_limit_date VARCHAR(50),
    price FLOAT,
    freight_value FLOAT
);

CREATE TABLE products (
    product_id VARCHAR(50),
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g FLOAT,
    product_length_cm FLOAT,
    product_height_cm FLOAT,
    product_width_cm FLOAT
);

CREATE TABLE payments (
    order_id VARCHAR(50),
    payment_sequential INT,
    payment_type VARCHAR(50),
    payment_installments INT,
    payment_value FLOAT
);


-- Check for missing values in key columns
-- Why: Missing values can lead to incorrect analysis results
SELECT * 
FROM customers
WHERE customer_city IS NULL 
   OR customer_state IS NULL;


-- Identify duplicate customer_id entries
-- Why: Duplicate records can distort aggregations and insights
SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;


-- Create a cleaned version of the customers table
-- Why: Preserve raw data and perform transformations on a separate table
CREATE TABLE clean_customers AS
SELECT 
    customer_id,
    customer_unique_id,
    customer_zip_code_prefix,
    LOWER(TRIM(customer_city)) AS customer_city,
    UPPER(TRIM(customer_state)) AS customer_state
FROM customers;


-- Check NULL and empty values in all date columns
-- Why: Real-world datasets may contain both NULLs and empty strings as missing values
SELECT *
FROM orders
WHERE order_purchase_timestamp IS NULL 
   OR order_purchase_timestamp = ''

   OR order_approved_at IS NULL 
   OR order_approved_at = ''

   OR order_delivered_carrier_date IS NULL 
   OR order_delivered_carrier_date = ''

   OR order_delivered_customer_date IS NULL 
   OR order_delivered_customer_date = '';



-- Check duplicate orders
-- Why: Duplicate entries analysis distort karte hain
SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;



-- Create cleaned orders table with proper date handling
-- Why: Handle empty strings and avoid conversion errors

CREATE TABLE clean_orders AS
SELECT 
    order_id,
    customer_id,
    -- Standardize order status
    LOWER(TRIM(order_status)) AS order_status,
    -- Convert purchase timestamp safely
    CASE 
        WHEN order_purchase_timestamp = '' THEN NULL
        ELSE STR_TO_DATE(order_purchase_timestamp, '%Y-%m-%d %H:%i:%s')
    END AS order_purchase_timestamp,
    -- Convert delivery date safely
    CASE 
        WHEN order_delivered_customer_date = '' THEN NULL
        ELSE STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s')
    END AS delivered_date
FROM orders;


-- Create cleaned payments table
-- Why: Standardize text fields and remove invalid payment records

CREATE TABLE clean_payments AS
SELECT 
    order_id,
    -- Standardize payment type
    -- Why: Ensure consistent grouping
    LOWER(TRIM(payment_type)) AS payment_type,
    payment_installments,
    -- Keep only valid payment values
    -- Why: Avoid incorrect revenue calculations
    payment_value
FROM payments
WHERE payment_value IS NOT NULL 
  AND payment_value > 0;


-- Create a cleaned products table
-- Why: Standardize category names and keep only relevant fields
CREATE TABLE clean_products AS
SELECT 
    product_id,
    -- Standardize category text
    -- Why: Accurate grouping and aggregation
    LOWER(TRIM(product_category_name)) AS category
FROM products
WHERE product_category_name IS NOT NULL
  AND product_category_name <> '';
  
  
  -- Create a cleaned order_items table
-- Why: Keep only valid price records for accurate sales analysis
CREATE TABLE clean_order_items AS
SELECT 
    order_id,
    product_id,
    seller_id,
    -- Keep only valid prices
    -- Why: Remove zero/invalid entries that distort revenue
    price
FROM order_items
WHERE price IS NOT NULL
  AND price > 0;
  
  




