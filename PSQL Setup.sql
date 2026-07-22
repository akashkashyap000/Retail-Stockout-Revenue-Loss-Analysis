-- =================================================================================
-- PROJECT: Inventory Optimization & Stockout-Overstock Loss Analysis
-- FILE: 01_postgres_setup.sql
-- STAGE: Database setup + loading the CLEANED data (output of Cleaning_EDA.ipynb)
-- =================================================================================

-- ---------------------------------------------------------------------------
-- STEP 1: Create database (run once, outside a transaction, in psql or pgAdmin)
-- ---------------------------------------------------------------------------
-- CREATE DATABASE supply_chain_db;
-- Then connect to it before running everything below.

-- ---------------------------------------------------------------------------
-- STEP 2: Create table matching the CLEANED csv schema
-- (18 columns -- matches df.shape after feature engineering in your notebook)
-- ---------------------------------------------------------------------------
DROP TABLE IF EXISTS inventory_data;

CREATE TABLE inventory_data (
    date DATE,
    store_id VARCHAR(20),
    product_id VARCHAR(20),
    category VARCHAR(50),
    region VARCHAR(50),
    inventory_level INT,
    units_sold INT,
    units_ordered INT,
    demand_forecast NUMERIC(10,2),
    price NUMERIC(10,2),
    discount NUMERIC(5,2),
    weather_condition VARCHAR(30),
    holiday_promotion INT,
    competitor_pricing NUMERIC(10,2),
    seasonality VARCHAR(20),
    is_stockout INT,
    shortfall_units NUMERIC(10,2),
    revenue_lost NUMERIC(12,2)
);

-- ---------------------------------------------------------------------------
-- STEP 3: Load the CLEANED csv from your D drive
-- Notes:
--   1. Use forward slashes even on Windows (Postgres requires this in the path)
--   2. The Postgres SERVER process needs read access to the file. If COPY
--      throws a permission error, use \copy instead (works from psql client,
--      reads the file from YOUR machine, no server-side permission needed)
-- ---------------------------------------------------------------------------

-- Option A: Server-side COPY (run inside pgAdmin Query Tool or psql)
COPY inventory_data
FROM 'D:inventory_data_cleaned.csv'
DELIMITER ','
CSV HEADER;

-- Option B: Client-side \copy (use this instead if Option A gives a
-- "permission denied" error -- run this directly in the psql terminal,
-- NOT inside pgAdmin's Query Tool, since \copy is a psql-only command)
-- \copy inventory_data FROM 'D:/Data Analysis/Final Project for resume/2-3YRS Projects/inventory_data_cleaned.csv' DELIMITER ',' CSV HEADER;

-- ---------------------------------------------------------------------------
-- STEP 4: Sanity check after load
-- ---------------------------------------------------------------------------
SELECT COUNT(*) AS total_rows FROM inventory_data;   -- should show 73100 (or your cleaned row count)
SELECT * FROM inventory_data LIMIT 5;



