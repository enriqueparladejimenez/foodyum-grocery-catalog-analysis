-- FoodYum Grocery Catalog Analysis
-- PostgreSQL
-- The following sections contain only SQL.

-- TASK 1: Missing inventory years
SELECT COUNT(*) AS missing_year
FROM products
WHERE year_added IS NULL;

-- CHECK 1
SELECT
    COUNT(*) FILTER (WHERE year_added IS NULL) AS nulls,
    COUNT(*) FILTER (WHERE year_added::text = '') AS empty_strings
FROM products;

-- TASK 2: Clean product data
WITH prepared AS (
    SELECT
        product_id,
        NULLIF(TRIM(product_type), '') AS product_type,
        NULLIF(NULLIF(TRIM(brand), ''), '-') AS brand,
        NULLIF(TRIM(REPLACE(weight::text, 'grams', '')), '')::numeric AS weight,
        NULLIF(TRIM(price::text), '')::numeric AS price,
        average_units_sold,
        NULLIF(TRIM(year_added::text), '')::int AS year_added,
        NULLIF(UPPER(TRIM(stock_location)), '') AS stock_location
    FROM products
),
medians AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY weight) AS median_weight,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price) AS median_price
    FROM prepared
),
clean_data AS (
    SELECT
        product_id,
        COALESCE(product_type, 'Unknown') AS product_type,
        COALESCE(brand, 'Unknown') AS brand,
        ROUND(COALESCE(weight, median_weight)::numeric, 2) AS weight,
        ROUND(COALESCE(price, median_price)::numeric, 2) AS price,
        COALESCE(average_units_sold, 0) AS average_units_sold,
        COALESCE(year_added, 2022) AS year_added,
        COALESCE(stock_location, 'Unknown') AS stock_location
    FROM prepared
    CROSS JOIN medians
)
SELECT *
FROM clean_data;

-- CHECK 2
WITH prepared AS (
    SELECT
        product_id,
        NULLIF(TRIM(product_type), '') AS product_type,
        NULLIF(NULLIF(TRIM(brand), ''), '-') AS brand,
        NULLIF(TRIM(REPLACE(weight::text, 'grams', '')), '')::numeric AS weight,
        NULLIF(TRIM(price::text), '')::numeric AS price,
        average_units_sold,
        NULLIF(TRIM(year_added::text), '')::int AS year_added,
        NULLIF(UPPER(TRIM(stock_location)), '') AS stock_location
    FROM products
),
medians AS (
    SELECT
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY weight) AS median_weight,
        PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price) AS median_price
    FROM prepared
),
clean_data AS (
    SELECT
        product_id,
        COALESCE(product_type, 'Unknown') AS product_type,
        COALESCE(brand, 'Unknown') AS brand,
        ROUND(COALESCE(weight, median_weight)::numeric, 2) AS weight,
        ROUND(COALESCE(price, median_price)::numeric, 2) AS price,
        COALESCE(average_units_sold, 0) AS average_units_sold,
        COALESCE(year_added, 2022) AS year_added,
        COALESCE(stock_location, 'Unknown') AS stock_location
    FROM prepared
    CROSS JOIN medians
)
SELECT
    COUNT(*) AS clean_rows,
    COUNT(DISTINCT product_id) AS distinct_ids,
    COUNT(*) FILTER (WHERE brand = 'Unknown') AS unknown_brands,
    COUNT(DISTINCT brand) AS distinct_brands
FROM clean_data;

-- TASK 3: Price range by product type
WITH prepared AS (
    SELECT
        NULLIF(TRIM(product_type), '') AS product_type,
        NULLIF(TRIM(price::text), '')::numeric AS price
    FROM products
),
medians AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price) AS median_price
    FROM prepared
),
clean AS (
    SELECT
        COALESCE(product_type, 'Unknown') AS product_type,
        ROUND(COALESCE(price, median_price)::numeric, 2) AS price
    FROM prepared
    CROSS JOIN medians
)
SELECT
    product_type,
    MIN(price) AS min_price,
    MAX(price) AS max_price
FROM clean
GROUP BY product_type;

-- CHECK 3
SELECT
    COUNT(DISTINCT product_type) AS categories,
    COUNT(*) FILTER (WHERE product_type IS NULL OR TRIM(product_type) = '') AS missing_types,
    COUNT(*) FILTER (WHERE price IS NULL) AS missing_prices
FROM products;

-- TASK 4: Meat and dairy products above the sales threshold
WITH prepared AS (
    SELECT
        product_id,
        NULLIF(TRIM(product_type), '') AS product_type,
        NULLIF(TRIM(price::text), '')::numeric AS price,
        average_units_sold
    FROM products
),
medians AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY price) AS median_price
    FROM prepared
),
clean AS (
    SELECT
        product_id,
        COALESCE(product_type, 'Unknown') AS product_type,
        ROUND(COALESCE(price, median_price)::numeric, 2) AS price,
        COALESCE(average_units_sold, 0) AS average_units_sold
    FROM prepared
    CROSS JOIN medians
)
SELECT
    product_id,
    price,
    average_units_sold
FROM clean
WHERE product_type IN ('Meat', 'Dairy')
  AND average_units_sold > 10;

-- CHECK 4
SELECT COUNT(*) AS missing_price_in_selected_products
FROM products
WHERE product_type IN ('Meat', 'Dairy')
  AND average_units_sold > 10
  AND price IS NULL;