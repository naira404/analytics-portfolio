-- Project: TheLook E-commerce Data Analysis
-- Q1: How has sales performance changed over time?
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Notes:
-- 1. order_items is the grain used for item-level sales and returns.
-- 2. COUNT(DISTINCT order_id) counts orders; COUNT(*) counts order-item rows.
-- 3. The annual comparison below uses January-November for every year
--    so that the comparison is based on the same months.
-- 4. sales_after_returns is a simple sales-value proxy after subtracting
--    returned item value; it is not formal accounting net revenue.

-- ------------------------------------------------------------
-- 1. Monthly sales and returns trend
-- ------------------------------------------------------------
SELECT
    DATE_TRUNC(DATE(created_at), MONTH) AS sales_month,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(id) AS total_items,
    ROUND(SUM(sale_price), 2) AS gross_sales,
    COUNTIF(returned_at IS NOT NULL) AS returned_items,
    ROUND(
        SUM(CASE WHEN returned_at IS NOT NULL THEN sale_price ELSE 0 END),
        2
    ) AS returned_value
FROM `bigquery-public-data.thelook_ecommerce.order_items`
GROUP BY sales_month
ORDER BY sales_month;


-- ------------------------------------------------------------
-- 2. Annual sales comparison (January-November only)
-- ------------------------------------------------------------
SELECT
    EXTRACT(YEAR FROM created_at) AS sales_year,
    COUNT(DISTINCT order_id) AS total_orders,
    COUNT(*) AS total_items,
    ROUND(SUM(sale_price), 2) AS gross_sales,
    COUNTIF(returned_at IS NOT NULL) AS returned_items,
    ROUND(
        SUM(CASE WHEN returned_at IS NOT NULL THEN sale_price ELSE 0 END),
        2
    ) AS returned_value,
    ROUND(
        SUM(sale_price)
        - SUM(CASE WHEN returned_at IS NOT NULL THEN sale_price ELSE 0 END),
        2
    ) AS sales_after_returns
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE EXTRACT(MONTH FROM created_at) <= 11
GROUP BY sales_year
ORDER BY sales_year;


-- ------------------------------------------------------------
-- 3. Annual average order value and item return rate
--    January-November only, consistent with the annual comparison.
-- ------------------------------------------------------------
SELECT
    EXTRACT(YEAR FROM created_at) AS sales_year,
    ROUND(
        SAFE_DIVIDE(SUM(sale_price), COUNT(DISTINCT order_id)),
        2
    ) AS average_order_value,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(returned_at IS NOT NULL),
            COUNT(*)
        ) * 100,
        2
    ) AS item_return_rate_percentage
FROM `bigquery-public-data.thelook_ecommerce.order_items`
WHERE EXTRACT(MONTH FROM created_at) <= 11
GROUP BY sales_year
ORDER BY sales_year;
