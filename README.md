# FoodYum Grocery Store Sales Analysis

## Overview

SQL analysis of a grocery store product catalog using PostgreSQL.

The project focuses on data cleaning, missing-value treatment, product price ranges, and sales-based filtering.

## Dataset

The analysis uses a `products` table containing:

- Product category and brand
- Weight and price
- Average monthly units sold
- Year added to stock
- Stock location

## Analysis

The project includes four tasks:

1. Counting products with a missing `year_added`.
2. Cleaning product data and replacing missing values.
3. Calculating minimum and maximum prices by product type.
4. Selecting meat and dairy products with average monthly sales above 10 units.

## SQL techniques

- Common Table Expressions (CTEs)
- `COALESCE` and `NULLIF`
- Median imputation with `PERCENTILE_CONT`
- Aggregations and grouping
- Conditional filtering
- Data type conversion
- Text cleaning

## Main results

- 170 products had a missing inventory year.
- 1,700 products remained after cleaning.
- 1,700 product IDs were unique.
- 25 brands were replaced with `Unknown`.
- Five product categories were analyzed.
- 698 meat and dairy products exceeded the sales threshold.

## Files

- [foodyum_grocery_catalog_analysis_sql_notebook.ipynb](foodyum_grocery_catalog_analysis_sql_notebook.ipynb) — task descriptions, SQL solutions, and validation checks.

## Tools

- PostgreSQL
- SQL
