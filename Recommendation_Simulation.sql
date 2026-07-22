-- =================================================================================
-- PROJECT: Inventory Optimization & Stockout-Overstock Loss Analysis
-- FILE: 03_recommendation_simulation.sql
-- STAGE: Recommendation (Dynamic Reorder Point) + Simulated Before/After Impact
--
-- BUSINESS LOGIC:
-- Current approach appears to use a static/fixed inventory level per SKU,
-- regardless of how volatile that SKU's demand is. This causes stockouts on
-- volatile, fast-moving SKUs and overstock on stable, slow-moving ones.
--
-- RECOMMENDATION: Set a dynamic reorder point per product using the standard
-- safety-stock formula used in real inventory management:
--
--     Reorder Point = Average Daily Demand + (Z-score x Demand Volatility)
--
-- Z-score = 1.65 corresponds to a ~95% service level (industry-standard
-- starting point -- means we accept stockouts happening only ~5% of the time
-- due to random demand variation, rather than the current ad-hoc approach).
-- =================================================================================


-- ---------------------------------------------------------------------------
-- STEP 1: Calculate per-SKU average demand and volatility (needed for the formula)
-- ---------------------------------------------------------------------------
WITH sku_stats AS (
    SELECT
        product_id,
        category,
        AVG(units_sold) AS avg_daily_demand,
        STDDEV(units_sold) AS demand_volatility
    FROM inventory_data
    GROUP BY product_id, category
),

-- ---------------------------------------------------------------------------
-- STEP 2: Compute the recommended dynamic reorder point per SKU
-- ---------------------------------------------------------------------------
recommended_rop AS (
    SELECT
        product_id,
        category,
        ROUND(avg_daily_demand::numeric, 2) AS avg_daily_demand,
        ROUND(demand_volatility::numeric, 2) AS demand_volatility,
        ROUND((avg_daily_demand + 1.65 * COALESCE(demand_volatility, 0))::numeric, 2) AS recommended_reorder_point
    FROM sku_stats
),

-- ---------------------------------------------------------------------------
-- STEP 3: SIMULATION -- what if inventory had never dropped below the
-- recommended reorder point? (i.e. the new policy acts as a floor)
-- We don't rewrite history, we simulate: effective_inventory = the higher of
-- (actual inventory that day) or (recommended reorder point). This models a
-- policy where the business always replenishes up to at least the ROP.
-- ---------------------------------------------------------------------------
simulation AS (
    SELECT
        i.product_id,
        i.category,
        i.date,
        i.inventory_level AS actual_inventory,
        i.demand_forecast,
        i.units_sold,
        i.price,
        i.is_stockout AS actual_stockout,
        i.revenue_lost AS actual_revenue_lost,
        r.recommended_reorder_point,
        GREATEST(i.inventory_level, r.recommended_reorder_point) AS simulated_inventory,
        CASE
            WHEN GREATEST(i.inventory_level, r.recommended_reorder_point) < i.demand_forecast
            THEN 1 ELSE 0
        END AS simulated_stockout,
        GREATEST(
            (i.demand_forecast - GREATEST(i.inventory_level, r.recommended_reorder_point)),
            0
        ) * i.price AS simulated_revenue_lost
    FROM inventory_data i
    JOIN recommended_rop r ON i.product_id = r.product_id AND i.category = r.category
)

-- ---------------------------------------------------------------------------
-- STEP 4: BEFORE vs AFTER COMPARISON (this is the headline result)
-- ---------------------------------------------------------------------------
SELECT
    COUNT(*) AS total_records,
    ROUND(100.0 * SUM(actual_stockout) / COUNT(*), 2) AS current_stockout_rate_pct,
    ROUND(100.0 * SUM(simulated_stockout) / COUNT(*), 2) AS simulated_stockout_rate_pct,
    ROUND(SUM(actual_revenue_lost)::numeric, 2) AS current_revenue_lost,
    ROUND(SUM(simulated_revenue_lost)::numeric, 2) AS simulated_revenue_lost,
    ROUND((SUM(actual_revenue_lost) - SUM(simulated_revenue_lost))::numeric, 2) AS estimated_savings
FROM simulation;


-- ---------------------------------------------------------------------------
-- STEP 5 (OPTIONAL): Category-wise before/after breakdown -- good for the
-- Power BI "Recommendation Simulator" page
-- ---------------------------------------------------------------------------
-- Re-run using the same CTEs above, just change the final SELECT to:
--
-- SELECT
--     category,
--     ROUND(100.0 * SUM(actual_stockout) / COUNT(*), 2) AS current_stockout_pct,
--     ROUND(100.0 * SUM(simulated_stockout) / COUNT(*), 2) AS simulated_stockout_pct,
--     ROUND(SUM(actual_revenue_lost)::numeric, 2) AS current_revenue_lost,
--     ROUND(SUM(simulated_revenue_lost)::numeric, 2) AS simulated_revenue_lost,
--     ROUND((SUM(actual_revenue_lost) - SUM(simulated_revenue_lost))::numeric, 2) AS estimated_savings
-- FROM simulation
-- GROUP BY category
-- ORDER BY estimated_savings DESC;