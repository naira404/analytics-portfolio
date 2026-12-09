# TheLook E-commerce Data Analysis

## Project Overview

This project analyzes the public **TheLook E-commerce** dataset in Google BigQuery using SQL. The goal is to explore sales performance, customer purchasing behavior, and product/category performance through business-focused questions.

## Dataset

- **Source:** `bigquery-public-data.thelook_ecommerce`
- **Platform:** Google BigQuery
- **Tables used:** `users`, `orders`, `order_items`, `products`, and `inventory_items`

## Data Model

The Entity Relationship Diagram (ERD) describes the relationships between the five tables used in the analysis.

> ERD image: `erd.png` (add the exported diagram to this project folder).

## Data Validation

The validation queries are available in [00_data_validation.sql](sql/00_data_validation.sql).

Checks include:
- Primary key uniqueness and NULL values.
- Foreign key NULL values and unmatched references.
- Consistency between `order_items.user_id` and the customer linked to the corresponding order.

In the validation snapshot used during the analysis, all tested primary keys were unique and non-NULL, and all tested foreign-key values matched existing parent records. The customer consistency check is included in the SQL file and should be run to verify its result in the current dataset snapshot.

## Business Questions & Analysis

### Q1. How has sales performance changed over time?

SQL file: [q1_sales_and_returns.sql](sql/q1_sales_and_returns.sql)

The analysis includes monthly and annual sales trends, order and item volumes, returned item counts/value, average order value (AOV), and item return rate.

**Key findings from the analysis snapshot:**
- January–November 2026 recorded approximately **86.6% more orders** and **86.1% higher gross sales** than January–November 2025.
- Gross sales were higher in every month of January–November 2026 compared with the same month in 2025.
- AOV remained broadly stable, moving from approximately **85.62** in 2025 to **85.38** in 2026.
- The annual item return rate remained around **9%–11%**.

**Interpretation:** The increase in sales appears to be primarily associated with higher order volume rather than a higher average order value. The sharp acceleration in 2026 should be investigated further; the observed trend alone does not explain its cause.

### Q2. Who are the customers, and how do their purchasing patterns differ?

SQL file: [q2_customer_behavior.sql](sql/q2_customer_behavior.sql)

The analysis includes customer-level order/spend metrics, order-count segmentation, repeat purchase rate, and time between consecutive purchases.

**Key findings from the analysis snapshot:**
- The dataset contained **100,000 users**.
- **79,991** customers had placed at least one order.
- **29,957** customers had placed more than one order.
- The repeat purchase rate was approximately **37.45%**, calculated among customers who had placed at least one order.
- Across **45,121 purchase intervals**, the median time between consecutive orders was **229 days**, while the average was approximately **376.45 days**.
- The largest interval group was **over 365 days** (approximately **36.67%** of intervals).

**Interpretation:** Repeat purchasing exists, but many observed intervals between orders are long. Purchase intervals represent pairs of consecutive orders, not unique customers; one customer may contribute multiple intervals. Repeat purchase rate is an indicator of repeat behavior, not proof of customer loyalty.

### Q3. Which product categories generate the highest sales, and how do category-level sales differ?

SQL file: [q3_category_performance.sql](sql/q3_category_performance.sql)

The analysis includes revenue, order/item volume, average selling price, estimated gross profit/margin using inventory cost, return activity by category, and top products by recorded revenue.

**Key findings from the category revenue analysis snapshot:**
- **Outerwear & Coats** ranked first in recorded revenue (approximately **1.35M**).
- **Jeans** ranked second (approximately **1.26M**) and had more orders and items than Outerwear & Coats.
- **Intimates** recorded the highest item volume (approximately **13,426 items**) but did not generate the highest revenue.
- **Socks & Hosiery** had the lowest average selling price among the listed categories (approximately **16.50**).

**Interpretation:** High sales volume does not necessarily mean the highest revenue; average selling price also matters. Revenue is not profit. The gross profit query is an estimate based on recorded item sale prices and linked inventory costs; order statuses and returns must be reviewed before interpreting it as realized profit.

## Repository Structure

```text
thelook-ecommerce/
├── README.md
├── erd.png
└── sql/
    ├── 00_data_validation.sql
    ├── q1_sales_and_returns.sql
    ├── q2_customer_behavior.sql
    └── q3_category_performance.sql
```

## Tools

- Google BigQuery
- SQL
- dbdiagram.io
- GitHub

## Notes & Limitations

- TheLook dataset is a public sample dataset; observed patterns should not automatically be generalized to a real retailer.
- The dataset may change over time. Counts and metrics can differ when queries are rerun.
- Annual comparisons in Q1 use January–November for every year to keep the comparison periods consistent.
- `sales_after_returns` is a simple subtraction of returned item value from recorded sales value, not formal accounting net revenue.
- Customer repeat purchase behavior does not, by itself, measure customer loyalty.
- Category revenue is not profit; profit estimates require careful treatment of costs, statuses, and returns.
