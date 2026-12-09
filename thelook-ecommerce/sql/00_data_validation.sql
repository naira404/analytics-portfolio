-- Project: TheLook E-commerce Data Analysis
-- Data validation checks
-- Dataset: bigquery-public-data.thelook_ecommerce
--
-- Purpose:
-- Validate primary-key uniqueness/non-nullness and check that tested
-- foreign-key values are non-null and match an existing parent record.
--
-- Note:
-- These queries validate the current dataset snapshot. They do not mean
-- BigQuery enforces the relationships as database constraints.

-- ------------------------------------------------------------
-- 1. Primary key uniqueness and NULL checks
-- ------------------------------------------------------------
SELECT
    'users' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT id) AS unique_ids,
    COUNTIF(id IS NULL) AS null_ids
FROM `bigquery-public-data.thelook_ecommerce.users`

UNION ALL

SELECT
    'orders',
    COUNT(*),
    COUNT(DISTINCT order_id),
    COUNTIF(order_id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.orders`

UNION ALL

SELECT
    'order_items',
    COUNT(*),
    COUNT(DISTINCT id),
    COUNTIF(id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.order_items`

UNION ALL

SELECT
    'products',
    COUNT(*),
    COUNT(DISTINCT id),
    COUNTIF(id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.products`

UNION ALL

SELECT
    'inventory_items',
    COUNT(*),
    COUNT(DISTINCT id),
    COUNTIF(id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.inventory_items`;


-- ------------------------------------------------------------
-- 2. Foreign key NULL and unmatched reference checks
-- ------------------------------------------------------------

-- orders.user_id -> users.id
SELECT
    'orders -> users' AS relationship,
    COUNT(*) AS total_rows,
    COUNTIF(o.user_id IS NULL) AS null_foreign_keys,
    COUNTIF(o.user_id IS NOT NULL AND u.id IS NULL) AS unmatched_foreign_keys
FROM `bigquery-public-data.thelook_ecommerce.orders` o
LEFT JOIN `bigquery-public-data.thelook_ecommerce.users` u
    ON o.user_id = u.id

UNION ALL

-- order_items.order_id -> orders.order_id
SELECT
    'order_items -> orders',
    COUNT(*),
    COUNTIF(oi.order_id IS NULL),
    COUNTIF(oi.order_id IS NOT NULL AND o.order_id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.orders` o
    ON oi.order_id = o.order_id

UNION ALL

-- order_items.user_id -> users.id
SELECT
    'order_items -> users',
    COUNT(*),
    COUNTIF(oi.user_id IS NULL),
    COUNTIF(oi.user_id IS NOT NULL AND u.id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.users` u
    ON oi.user_id = u.id

UNION ALL

-- order_items.product_id -> products.id
SELECT
    'order_items -> products',
    COUNT(*),
    COUNTIF(oi.product_id IS NULL),
    COUNTIF(oi.product_id IS NOT NULL AND p.id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.products` p
    ON oi.product_id = p.id

UNION ALL

-- order_items.inventory_item_id -> inventory_items.id
SELECT
    'order_items -> inventory_items',
    COUNT(*),
    COUNTIF(oi.inventory_item_id IS NULL),
    COUNTIF(oi.inventory_item_id IS NOT NULL AND ii.id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
LEFT JOIN `bigquery-public-data.thelook_ecommerce.inventory_items` ii
    ON oi.inventory_item_id = ii.id

UNION ALL

-- inventory_items.product_id -> products.id
SELECT
    'inventory_items -> products',
    COUNT(*),
    COUNTIF(ii.product_id IS NULL),
    COUNTIF(ii.product_id IS NOT NULL AND p.id IS NULL)
FROM `bigquery-public-data.thelook_ecommerce.inventory_items` ii
LEFT JOIN `bigquery-public-data.thelook_ecommerce.products` p
    ON ii.product_id = p.id;


-- ------------------------------------------------------------
-- 3. Customer consistency check
--    Confirm order_items.user_id matches the user on its parent order.
-- ------------------------------------------------------------
SELECT
    COUNT(*) AS total_order_items,
    COUNTIF(o.user_id = oi.user_id) AS matching_users,
    COUNTIF(o.user_id != oi.user_id) AS mismatched_users
FROM `bigquery-public-data.thelook_ecommerce.order_items` oi
JOIN `bigquery-public-data.thelook_ecommerce.orders` o
    ON oi.order_id = o.order_id;
