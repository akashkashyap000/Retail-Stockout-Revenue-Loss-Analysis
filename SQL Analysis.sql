-- =================================================================================
-- PROJECT: Inventory Optimization & Stockout-Overstock Loss Analysis
-- FILE: 02_sql_analysis.sql
-- STAGE: Core Business Analysis (Segmentation, Window Functions, Root Cause, Ranking)
--
-- Table used: inventory_data (loaded from inventory_data_cleaned.csv)
-- Columns available: date, store_id, product_id, category, region, inventory_level,
-- units_sold, units_ordered, demand_forecast, price, discount, weather_condition,
-- holiday_promotion, competitor_pricing, seasonality, is_stockout, shortfall_units,
-- revenue_lost
-- =================================================================================


-- ---------------------------------------------------------------------------
-- QUERY 1: Overall Health Check
-- Validates the headline number from Python EDA (3.54% stockout rate)
-- ---------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_records,
    ROUND(100.0 * SUM(is_stockout) / COUNT(*), 2) AS stockout_rate_pct,
    ROUND(SUM(revenue_lost)::numeric, 2) AS total_revenue_lost
FROM inventory_data;


-- ---------------------------------------------------------------------------
-- QUERY 2: Category-wise Stockout Rate
-- Validates Insight 1 -- is stockout really uniform across categories?
-- ---------------------------------------------------------------------------
SELECT
    category,
    COUNT(*) AS total_days,
    ROUND(100.0 * SUM(is_stockout) / COUNT(*), 2) AS stockout_pct,
    ROUND(SUM(revenue_lost)::numeric, 2) AS revenue_lost
FROM inventory_data
GROUP BY category
ORDER BY stockout_pct DESC;


-- ---------------------------------------------------------------------------
-- QUERY 3: Region-wise Stockout Rate
-- Segmentation angle Python EDA didn't cover -- new granularity
-- ---------------------------------------------------------------------------
SELECT
    region,
    COUNT(*) AS total_days,
    ROUND(100.0 * SUM(is_stockout) / COUNT(*), 2) AS stockout_pct,
    ROUND(SUM(revenue_lost)::numeric, 2) AS revenue_lost
FROM inventory_data
GROUP BY region
ORDER BY stockout_pct DESC;


-- ---------------------------------------------------------------------------
-- QUERY 4: Category x Region Combined Segmentation
-- Deeper than Python EDA -- checks if uniformity holds even at intersection level
-- ---------------------------------------------------------------------------
SELECT
    category,
    region,
    COUNT(*) AS total_days,
    ROUND(100.0 * SUM(is_stockout) / COUNT(*), 2) AS stockout_pct
FROM inventory_data
GROUP BY category, region
ORDER BY stockout_pct DESC
LIMIT 15;


-- ---------------------------------------------------------------------------
-- QUERY 5: Holiday/Promotion Impact by Category
-- Validates Insight 2 -- and checks if any specific category DOES respond to promos
-- (a pattern that would be invisible in Python's overall-level boxplot)
-- ---------------------------------------------------------------------------
SELECT
    category,
    holiday_promotion,
    ROUND(AVG(units_sold)::numeric, 2) AS avg_units_sold,
    ROUND(100.0 * SUM(is_stockout) / COUNT(*), 2) AS stockout_pct
FROM inventory_data
GROUP BY category, holiday_promotion
ORDER BY category, holiday_promotion;


-- ---------------------------------------------------------------------------
-- QUERY 6: Slow-Moving SKUs -- Window Function (Days-of-Inventory)
-- Overstock/capital-tied-up angle -- Python EDA didn't build this
-- ---------------------------------------------------------------------------
WITH sku_avg AS (
    SELECT
        product_id,
        category,
        AVG(units_sold) OVER (PARTITION BY product_id) AS avg_daily_sales,
        AVG(inventory_level) OVER (PARTITION BY product_id) AS avg_inventory,
        AVG(price) OVER (PARTITION BY product_id) AS avg_price
    FROM inventory_data
)
SELECT DISTINCT
    product_id,
    category,
    ROUND(avg_daily_sales::numeric, 2) AS avg_daily_sales,
    ROUND(avg_inventory::numeric, 2) AS avg_inventory,
    ROUND((avg_inventory / NULLIF(avg_daily_sales, 0))::numeric, 1) AS days_of_inventory,
    ROUND((avg_inventory * avg_price)::numeric, 2) AS capital_tied_up
FROM sku_avg
WHERE avg_inventory / NULLIF(avg_daily_sales, 0) > 30   -- threshold: >30 days stock = slow-moving
ORDER BY days_of_inventory DESC
LIMIT 20;


-- ---------------------------------------------------------------------------
-- QUERY 7: Demand Volatility -- Rolling 7-Day Window (root cause layer)
-- High volatility = unpredictable demand driving stockout; low volatility +
-- high stockout = the reorder point itself is misconfigured
-- ---------------------------------------------------------------------------
SELECT
    product_id,
    date,
    units_sold,
    ROUND(STDDEV(units_sold) OVER (
        PARTITION BY product_id
        ORDER BY date
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    )::numeric, 2) AS demand_volatility_7d
FROM inventory_data
ORDER BY product_id, date
LIMIT 100;   -- remove LIMIT when exporting full result to Power BI


-- ---------------------------------------------------------------------------
-- QUERY 8: Root Cause -- Volatility vs Stockout Rate by Category
-- This is the query that directly answers "WHY" -- ties Insight 1 to a driver
-- ---------------------------------------------------------------------------
WITH volatility AS (
    SELECT
        product_id,
        category,
        STDDEV(units_sold) OVER (PARTITION BY product_id) AS product_volatility
    FROM inventory_data
)
SELECT
    v.category,
    ROUND(AVG(v.product_volatility)::numeric, 2) AS avg_category_volatility,
    ROUND(100.0 * SUM(i.is_stockout) / COUNT(*), 2) AS stockout_pct
FROM inventory_data i
JOIN volatility v ON i.product_id = v.product_id
GROUP BY v.category
ORDER BY stockout_pct DESC;


-- ---------------------------------------------------------------------------
-- QUERY 9: Ranking -- Top 5 Worst SKUs per Region (RANK window function)
-- The specific, actionable list -- not just "which category", but "which SKU"
-- ---------------------------------------------------------------------------
SELECT * FROM (
    SELECT
        region,
        product_id,
        category,
        SUM(is_stockout) AS stockout_count,
        ROUND(SUM(revenue_lost)::numeric, 2) AS revenue_lost,
        RANK() OVER (PARTITION BY region ORDER BY SUM(is_stockout) DESC) AS rnk
    FROM inventory_data
    GROUP BY region, product_id, category
) ranked
WHERE rnk <= 5
ORDER BY region, rnk;