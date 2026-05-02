use ecommerce;

-- Rank customers based on total spending
-- Why: Identify top-performing customers using window functions
SELECT 
    c.customer_unique_id,
    SUM(p.payment_value) AS total_spent,
    RANK() OVER (ORDER BY SUM(p.payment_value) DESC) AS rnk
FROM clean_customers c
JOIN clean_orders o ON c.customer_id = o.customer_id
JOIN clean_payments p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id;


-- Assign unique rank to customers
-- Why: Avoid ties and create distinct ranking
SELECT 
    c.customer_unique_id,
    SUM(p.payment_value) AS total_spent,
    ROW_NUMBER() OVER (ORDER BY SUM(p.payment_value) DESC) AS row_num
FROM clean_customers c
JOIN clean_orders o ON c.customer_id = o.customer_id
JOIN clean_payments p ON o.order_id = p.order_id
GROUP BY c.customer_unique_id;


-- Dense ranking of product categories
-- Why: Rank categories without skipping numbers in case of ties
SELECT 
    pr.category,
    SUM(oi.price) AS revenue,
    DENSE_RANK() OVER (ORDER BY SUM(oi.price) DESC) AS rnk
FROM clean_order_items oi
JOIN clean_products pr ON oi.product_id = pr.product_id
GROUP BY pr.category;


-- Calculate monthly sales and compare with previous month using CTE
-- Why: Improve readability and structure of complex queries
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        SUM(p.payment_value) AS total_sales
    FROM clean_orders o
    JOIN clean_payments p 
        ON o.order_id = p.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT 
    month,
    total_sales,
    -- Get previous month's sales
    -- Why: Compare current performance with past data
    LAG(total_sales) OVER (ORDER BY month) AS previous_month_sales
FROM monthly_sales;


-- Calculate month-over-month growth using CTE
-- Why: Improve readability and reuse aggregated results cleanly
WITH monthly_sales AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
        SUM(p.payment_value) AS total_sales
    FROM clean_orders o
    JOIN clean_payments p 
        ON o.order_id = p.order_id
    GROUP BY DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m')
)
SELECT 
    month,
    total_sales,
    -- Previous month sales using window function
    -- Why: Compare current performance with previous period
    LAG(total_sales) OVER (ORDER BY month) AS prev_sales,
    -- Growth percentage calculation with safe division
    -- Why: Avoid division by NULL or zero
    CASE 
        WHEN LAG(total_sales) OVER (ORDER BY month) IS NULL THEN NULL
        WHEN LAG(total_sales) OVER (ORDER BY month) = 0 THEN NULL
        ELSE 
            ((total_sales - LAG(total_sales) OVER (ORDER BY month)) 
            / LAG(total_sales) OVER (ORDER BY month)) * 100
    END AS growth_percentage
FROM monthly_sales;


-- Find orders above average value
-- Why: Identify high-value transactions
SELECT *
FROM clean_payments
WHERE payment_value > (
    SELECT AVG(payment_value) FROM clean_payments
);


-- Categorize customers based on total spending using CTE
-- Why: Improve readability and separate aggregation from segmentation logic
WITH customer_spending AS (
    SELECT 
        c.customer_unique_id,
        SUM(p.payment_value) AS total_spent
    FROM clean_customers c
    JOIN clean_orders o 
        ON c.customer_id = o.customer_id
    JOIN clean_payments p 
        ON o.order_id = p.order_id
    GROUP BY c.customer_unique_id
)
SELECT 
    customer_unique_id,
    total_spent,
    -- Segment customers based on spending
    -- Why: Identify high, medium, and low-value customers
    CASE 
        WHEN total_spent > 1000 THEN 'High Value'
        WHEN total_spent BETWEEN 500 AND 1000 THEN 'Medium Value'
        ELSE 'Low Value'
    END AS customer_segment
FROM customer_spending;


