use ecommerce;

-- Total revenue
-- Why: Overall business performance
SELECT SUM(payment_value) AS total_revenue
FROM clean_payments;


-- Monthly revenue trend
-- Why: Growth & seasonality analysis
SELECT 
    DATE_FORMAT(order_purchase_timestamp, '%Y-%m') AS month,
    SUM(p.payment_value) AS revenue
FROM clean_orders o
JOIN clean_payments p 
    ON o.order_id = p.order_id
GROUP BY month
ORDER BY month;


-- Top customers by spending
-- Why: Identify high-value customers
SELECT 
    c.customer_unique_id,
    SUM(p.payment_value) AS total_spent
FROM clean_customers c
JOIN clean_orders o ON c.customer_id = o.customer_id
JOIN clean_payments p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id
ORDER BY total_spent DESC
LIMIT 10;


-- Customer distribution by state
-- Why: Identify high-performing regions
SELECT 
    customer_state,
    COUNT(DISTINCT customer_unique_id) AS customers
FROM clean_customers
GROUP BY customer_state
ORDER BY customers DESC;


-- Top categories by sales
-- Why: Identify revenue-driving products
SELECT 
    pr.category,
    SUM(oi.price) AS total_sales
FROM clean_order_items oi
JOIN clean_products pr ON oi.product_id = pr.product_id
GROUP BY pr.category
ORDER BY total_sales DESC
LIMIT 10;


-- Delivery time (days)
-- Why: Measure logistics performance
SELECT 
    order_id,
    DATEDIFF(delivered_date, order_purchase_timestamp) AS delivery_days
FROM clean_orders
WHERE delivered_date IS NOT NULL;


-- Late deliveries
-- Why: Customer satisfaction impact
SELECT 
    COUNT(*) AS late_orders
FROM orders
WHERE STR_TO_DATE(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s') 
    > STR_TO_DATE(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s');
    

-- Calculate Average Order Value
-- Why: Understand how much revenue each order generates on average
SELECT 
    SUM(p.payment_value) / COUNT(DISTINCT o.order_id) AS avg_order_value
FROM clean_orders o
JOIN clean_payments p 
    ON o.order_id = p.order_id;


-- Analyze payment method usage
-- Why: Understand customer payment preferences
SELECT 
    payment_type,
    COUNT(*) AS usage_count
FROM clean_payments
GROUP BY payment_type
ORDER BY usage_count DESC;


-- Calculate percentage contribution of each category
-- Why: Identify dominant categories in revenue
SELECT 
    pr.category,
    SUM(oi.price) AS revenue,
    (SUM(oi.price) * 100.0 / (SELECT SUM(price) FROM clean_order_items)) AS percentage
FROM clean_order_items oi
JOIN clean_products pr 
    ON oi.product_id = pr.product_id
GROUP BY pr.category
ORDER BY revenue DESC;


-- Cancellation rate
-- Why: Measure failed orders
SELECT 
    COUNT(*) AS total_orders,
    SUM(order_status = 'canceled') AS canceled_orders,
    (SUM(order_status = 'canceled') * 100.0 / COUNT(*)) AS cancellation_rate
FROM clean_orders;


-- Customer retention rate
-- Why: Measure repeat customer behavior
WITH customer_orders AS (
    SELECT 
        c.customer_unique_id,
        COUNT(o.order_id) AS total_orders
    FROM clean_customers c
    JOIN clean_orders o 
        ON c.customer_id = o.customer_id
    GROUP BY c.customer_unique_id
)
SELECT 
    COUNT(*) AS total_customers,
    SUM(total_orders > 1) AS repeat_customers,
    (SUM(total_orders > 1) * 100.0 / COUNT(*)) AS retention_rate
FROM customer_orders;



