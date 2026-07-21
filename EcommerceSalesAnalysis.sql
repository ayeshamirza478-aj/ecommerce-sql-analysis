Create DATABASE ecommerce_analysis;
use ecommerce_analysis;
GO
ALTER TABLE dbo.olist_orders_dataset RENAME TO Orders;


--check table list
SELECT dbo.olist_orders_dataset
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';
SELECT TOP 5 * FROM dbo.olist_orders_dataset;

SELECT TOP 5 * FROM olist_orders_dataset;
SELECT TOP 10 *FROM dbo.olist_orders_dataset;
SELECT COUNT(*) AS row_count
FROM dbo.olist_orders_dataset;
EXEC sp_help 'dbo.olist_orders_dataset';

-- To find all the rows from all the columns we have used union query to find out
SELECT 'olist_orders_dataset' AS table_name, COUNT(*) AS row_count FROM dbo.olist_orders_dataset
UNION ALL
SELECT 'olist_order_items_dataset', COUNT(*) FROM dbo.olist_order_items_dataset
UNION ALL
SELECT 'olist_customers_dataset', COUNT(*) FROM dbo.olist_customers_dataset
UNION ALL
SELECT 'olist_products_dataset', COUNT(*) FROM dbo.olist_products_dataset
UNION ALL
SELECT 'product_category_name_translation', COUNT(*) FROM dbo.product_category_name_translation
UNION ALL
SELECT 'olist_order_payments_dataset', COUNT(*) FROM dbo.olist_order_payments_dataset;

--we are created VIEW to combine all the tables into one clean , ready to analyze virtual table
CREATE OR ALTER VIEW dbo.sales_fct AS
SELECT
    o.order_id,
    c.customer_unique_id,
    c.customer_city,
    c.customer_state,
    oi.order_item_id,
    oi.product_id,
    oi.seller_id,
    COALESCE(t.product_category_name_english, p.product_category_name) AS product_category,
    o.order_status,
    TRY_CAST(o.order_purchase_timestamp AS date) AS order_date,
    DATEFROMPARTS(
        YEAR(TRY_CAST(o.order_purchase_timestamp AS date)),
        MONTH(TRY_CAST(o.order_purchase_timestamp AS date)),
        1
    ) AS order_month,
    TRY_CAST(oi.price AS decimal(10,2)) AS price,
    TRY_CAST(oi.freight_value AS decimal(10,2)) AS freight_value,
    TRY_CAST(oi.price + oi.freight_value AS decimal(10,2)) AS total_item_value,
    TRY_CAST(o.order_estimated_delivery_date AS date) AS estimated_delivery_date,
    TRY_CAST(o.order_delivered_customer_date AS date) AS delivered_date,
    CASE
        WHEN TRY_CAST(o.order_delivered_customer_date AS date) IS NOT NULL
         AND TRY_CAST(o.order_estimated_delivery_date AS date) IS NOT NULL
         AND TRY_CAST(o.order_delivered_customer_date AS date) > TRY_CAST(o.order_estimated_delivery_date AS date)
        THEN 1 
        ELSE 0
    END AS delayed_flag
FROM dbo.olist_orders_dataset o
JOIN dbo.olist_order_items_dataset oi ON o.order_id = oi.order_id
JOIN dbo.olist_customers_dataset c ON o.customer_id = c.customer_id
LEFT JOIN dbo.olist_products_dataset p ON oi.product_id = p.product_id
LEFT JOIN dbo.product_category_name_translation t ON p.product_category_name = t.product_category_name
WHERE o.order_status = 'delivered';

SELECT TOP 10 * FROM dbo.sales_fct;

--1.This tells the executive team how the business is performing overall.
WITH order_summary AS (
    SELECT
        order_id,
        customer_unique_id,
        SUM(total_item_value) AS order_value
    FROM dbo.sales_fct
    GROUP BY order_id, customer_unique_id
)
SELECT
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(DISTINCT customer_unique_id) AS total_customers,
    SUM(order_value) AS total_revenue,
    AVG(order_value) AS avg_order_value
FROM order_summary;

--2.This tells the company if they are growing, shrinking, or if there are seasonal spikes (like Black Friday).
SELECT
    order_month,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(total_item_value) AS revenue
FROM dbo.sales_fct
GROUP BY order_month
ORDER BY order_month;

--3.This tells the inventory and marketing teams where to focus their budget.
SELECT TOP 10
    product_category,
    COUNT(DISTINCT order_id) AS orders,
    SUM(total_item_value) AS revenue,
    AVG(price) AS avg_item_price
FROM dbo.sales_fct
GROUP BY product_category
ORDER BY revenue DESC;

--4.This tells the company if people buy once and leave, or if they keep coming back. E-commerce companies die without repeat customers.
WITH customer_orders AS (
    SELECT
        customer_unique_id,
        COUNT(DISTINCT order_id) AS order_count
    FROM dbo.sales_fct
    GROUP BY customer_unique_id
)
SELECT
    COUNT(*) AS total_customers,
    SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) AS repeat_customers,
    CAST(
        100.0 * SUM(CASE WHEN order_count > 1 THEN 1 ELSE 0 END) / COUNT(*) 
        AS DECIMAL(10,2)
    ) AS repeat_customer_rate_pct
FROM customer_orders;

--5.This tells the logistics team if they are keeping their promises to customers.
SELECT
    COUNT(DISTINCT order_id) AS total_delivered_orders,
    AVG(DATEDIFF(day, order_date, delivered_date)) AS avg_delivery_days,
    SUM(delayed_flag) AS delayed_orders,
    CAST(
        100.0 * SUM(delayed_flag) / COUNT(DISTINCT order_id) 
        AS DECIMAL(10,2)
    ) AS delayed_order_pct
FROM dbo.sales_fct
WHERE delivered_date IS NOT NULL;

--6.Month-over-Month (MoM) Revenue Growth
WITH monthly_sales AS (
    SELECT
        order_month,
        SUM(total_item_value) AS revenue
    FROM dbo.sales_fct
    GROUP BY order_month
)
SELECT
    order_month,
    revenue AS current_month_revenue,
    LAG(revenue) OVER (ORDER BY order_month) AS previous_month_revenue,
    CAST(
        (revenue - LAG(revenue) OVER (ORDER BY order_month)) / LAG(revenue) OVER (ORDER BY order_month) * 100.0
        AS DECIMAL(10,2)
    ) AS mon_growth_pct
FROM monthly_sales
ORDER BY order_month;

--7.This tells the marketing team where their most valuable customers live so they can target their ads.
SELECT TOP 10
    customer_state,
    COUNT(DISTINCT order_id) AS total_orders,
    SUM(total_item_value) AS total_revenue,
    SUM(total_item_value) / COUNT(DISTINCT order_id) AS avg_order_value
FROM dbo.sales_fct
GROUP BY customer_state
ORDER BY total_revenue DESC;