-- Project: TheLook E-commerce Data Analysis
-- Q3: Which product categories generate the highest sales, and how do
-- category-level sales volume and selling prices differ?
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Notes:
-- 1. order_items is the grain used for item-level sales.
-- 2. Revenue is calculated as SUM(sale_price); it is not profit.
-- 3. Category is taken from the products table.
-- 4. No order status or return exclusion is applied in this query, so the
--    result represents recorded order-item sales across all statuses.

-- ------------------------------------------------------------
-- 1. Sales performance by product category
-- ------------------------------------------------------------
SELECT
    p.category,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    COUNT(oi.id) AS total_items_sold,
    COUNT(DISTINCT oi.product_id) AS unique_products_sold,
    ROUND(SUM(oi.sale_price), 2) AS total_revenue,
    ROUND(AVG(oi.sale_price), 2) AS avg_selling_price
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.products` p
    ON oi.product_id = p.id
GROUP BY p.category
ORDER BY total_revenue DESC;


-- ------------------------------------------------------------
-- 2. Profit and margin by category
--    Cost is taken from the inventory item linked to each order item.
--    Interpret this as a recorded item-level gross profit estimate;
--    review order statuses and returns before treating it as realized profit.
-- ------------------------------------------------------------
SELECT
    p.category,
    COUNT(oi.id) AS total_items_sold,
    ROUND(SUM(oi.sale_price), 2) AS total_revenue,
    ROUND(SUM(ii.cost), 2) AS total_cost,
    ROUND(SUM(oi.sale_price - ii.cost), 2) AS gross_profit_estimate,
    ROUND(
        SAFE_DIVIDE(
            SUM(oi.sale_price - ii.cost),
            SUM(oi.sale_price)
        ) * 100,
        2
    ) AS gross_margin_percentage
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.products` p
    ON oi.product_id = p.id
JOIN `bigquery-public-data.thelook_ecommerce.inventory_items` ii
    ON oi.inventory_item_id = ii.id
GROUP BY p.category
ORDER BY gross_profit_estimate DESC;


-- ------------------------------------------------------------
-- 3. Return activity by product category
-- ------------------------------------------------------------
SELECT
    p.category,
    COUNT(oi.id) AS total_items_sold,
    COUNTIF(oi.returned_at IS NOT NULL) AS returned_items,
    ROUND(
        SAFE_DIVIDE(
            COUNTIF(oi.returned_at IS NOT NULL),
            COUNT(oi.id)
        ) * 100,
        2
    ) AS item_return_rate_percentage,
    ROUND(
        SUM(
            CASE
                WHEN oi.returned_at IS NOT NULL THEN oi.sale_price
                ELSE 0
            END
        ),
        2
    ) AS returned_value
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.products` p
    ON oi.product_id = p.id
GROUP BY p.category
ORDER BY item_return_rate_percentage DESC;


-- ------------------------------------------------------------
-- 4. Top 10 products by recorded sales revenue
-- ------------------------------------------------------------
SELECT
    p.id AS product_id,
    p.name AS product_name,
    p.brand,
    p.category,
    COUNT(oi.id) AS total_items_sold,
    ROUND(SUM(oi.sale_price), 2) AS total_revenue,
    ROUND(AVG(oi.sale_price), 2) AS avg_selling_price
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.products` p
    ON oi.product_id = p.id
GROUP BY
    p.id,
    p.name,
    p.brand,
    p.category
ORDER BY total_revenue DESC
LIMIT 10;
