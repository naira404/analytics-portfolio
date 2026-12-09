-- Project: TheLook E-commerce Data Analysis
-- Q2: Who are the customers, and how do their purchasing patterns differ?
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Notes:
-- 1. Customer-level spending is calculated from order_items.sale_price.
-- 2. COUNT(DISTINCT order_id) counts orders, while SUM(sale_price) sums item values.
-- 3. Repeat Purchase Rate uses customers with at least one order as the denominator.
-- 4. Purchase-interval results are intervals between consecutive orders,
--    not a count of unique customers.

-- ------------------------------------------------------------
-- 1. Customer-level purchasing metrics
--    Includes customers with no orders.
-- ------------------------------------------------------------
SELECT
    u.id AS customer_id,
    COUNT(DISTINCT o.order_id) AS total_orders,
    COALESCE(SUM(oi.sale_price), 0) AS total_spend,
    COALESCE(
        SAFE_DIVIDE(SUM(oi.sale_price), COUNT(DISTINCT o.order_id)),
        0
    ) AS average_order_value
FROM `bigquery-public-data.thelook_ecommerce.users` u
LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` o
    ON u.id = o.user_id
LEFT JOIN `bigquery-public-data.thelook_ecommerce.order_items` oi
    ON o.order_id = oi.order_id
GROUP BY u.id
ORDER BY total_spend DESC;


-- ------------------------------------------------------------
-- 2. Customer segmentation by number of orders
-- ------------------------------------------------------------
WITH customer_orders AS (
    SELECT
        u.id AS customer_id,
        COUNT(DISTINCT o.order_id) AS total_orders
    FROM `bigquery-public-data.thelook_ecommerce.users` u
    LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` o
        ON u.id = o.user_id
    GROUP BY u.id
)
SELECT
    CASE
        WHEN total_orders = 0 THEN 'No Orders'
        WHEN total_orders = 1 THEN 'One-time'
        WHEN total_orders BETWEEN 2 AND 4 THEN 'Occasional'
        ELSE 'Frequent'
    END AS customer_segment,
    COUNT(*) AS number_of_customers
FROM customer_orders
GROUP BY customer_segment
ORDER BY number_of_customers DESC;


-- ------------------------------------------------------------
-- 3. Repeat Purchase Rate
--    Denominator: customers who placed at least one order.
--    Repeat buyers: customers with more than one order.
-- ------------------------------------------------------------
WITH customer_orders AS (
    SELECT
        user_id AS customer_id,
        COUNT(DISTINCT order_id) AS total_orders
    FROM `bigquery-public-data.thelook_ecommerce.orders`
    GROUP BY user_id
)
SELECT
    COUNT(*) AS customers_with_orders,
    COUNTIF(total_orders > 1) AS repeat_customers,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(total_orders > 1),
            COUNT(*)
        ) * 100,
        2
    ) AS repeat_purchase_rate_percentage
FROM customer_orders;


-- ------------------------------------------------------------
-- 4. Time between consecutive purchases
--    Each output row represents an interval between two orders
--    belonging to the same customer.
-- ------------------------------------------------------------
WITH purchase_intervals AS (
    SELECT
        user_id,
        DATE_DIFF(
            DATE(
                LEAD(created_at) OVER (
                    PARTITION BY user_id
                    ORDER BY created_at, order_id
                )
            ),
            DATE(created_at),
            DAY
        ) AS days_between_orders
    FROM `bigquery-public-data.thelook_ecommerce.orders`
    QUALIFY
        COUNT(*) OVER (PARTITION BY user_id) >= 2
        AND LEAD(created_at) OVER (
            PARTITION BY user_id
            ORDER BY created_at, order_id
        ) IS NOT NULL
)
SELECT
    COUNT(*) AS total_purchase_intervals,
    ROUND(AVG(days_between_orders), 2) AS avg_days_between_orders,
    APPROX_QUANTILES(days_between_orders, 100)[OFFSET(50)] AS median_days_between_orders,
    MIN(days_between_orders) AS min_days_between_orders,
    MAX(days_between_orders) AS max_days_between_orders
FROM purchase_intervals;


-- ------------------------------------------------------------
-- 5. Distribution of time between consecutive purchases
-- ------------------------------------------------------------
WITH purchase_intervals AS (
    SELECT
        DATE_DIFF(
            DATE(
                LEAD(created_at) OVER (
                    PARTITION BY user_id
                    ORDER BY created_at, order_id
                )
            ),
            DATE(created_at),
            DAY
        ) AS days_between_orders
    FROM `bigquery-public-data.thelook_ecommerce.orders`
    QUALIFY
        COUNT(*) OVER (PARTITION BY user_id) >= 2
        AND LEAD(created_at) OVER (
            PARTITION BY user_id
            ORDER BY created_at, order_id
        ) IS NOT NULL
)
SELECT
    CASE
        WHEN days_between_orders BETWEEN 0 AND 30 THEN '0-30 days'
        WHEN days_between_orders BETWEEN 31 AND 90 THEN '31-90 days'
        WHEN days_between_orders BETWEEN 91 AND 180 THEN '91-180 days'
        WHEN days_between_orders BETWEEN 181 AND 365 THEN '181-365 days'
        ELSE 'Over 365 days'
    END AS purchase_interval,
    COUNT(*) AS total_intervals,
    ROUND(
        SAFE_DIVIDE(COUNT(*), SUM(COUNT(*)) OVER ()) * 100,
        2
    ) AS percentage_of_intervals
FROM purchase_intervals
GROUP BY purchase_interval
ORDER BY
    CASE purchase_interval
        WHEN '0-30 days' THEN 1
        WHEN '31-90 days' THEN 2
        WHEN '91-180 days' THEN 3
        WHEN '181-365 days' THEN 4
        ELSE 5
    END;
