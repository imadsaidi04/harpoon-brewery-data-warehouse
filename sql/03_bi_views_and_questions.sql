/* 03 - BI views, six business questions and text dashboards
   Run 01 and 02 first. */

USE harpoon_dw;

/* BI Views */
# Sales BI View
CREATE VIEW vw_sales_bi AS
SELECT
    d.year_number,
    d.quarter_number,
    d.month_number,
    d.month_name,
    c.customer_name,
    c.customer_type,
    c.customer_state,
    b.beer_name,
    b.style,
    b.season,
    br.brewery_name,
    e.employee_name AS sales_rep,
    f.transaction_id,
    f.cases_sold,
    f.sales_amount
FROM
    fact_sales f,
    dim_date d,
    dim_customer c,
    dim_beer b,
    dim_brewery br,
    dim_employee e
WHERE
    f.date_key = d.date_key
    AND f.customer_key = c.customer_key
    AND f.beer_key = b.beer_key
    AND f.brewery_key = br.brewery_key
    AND f.employee_key = e.employee_key;

SELECT * FROM vw_sales_bi;

# Brewing BI View
CREATE VIEW vw_brewing_bi AS
SELECT
    d.year_number,
    d.quarter_number,
    d.month_number,
    d.month_name,
    b.beer_name,
    b.style,
    br.brewery_name,
    f.batch_id,
    f.barrels_brewed
FROM
    fact_brewing f,
    dim_date d,
    dim_beer b,
    dim_brewery br
WHERE
    f.date_key = d.date_key
    AND f.beer_key = b.beer_key
    AND f.brewery_key = br.brewery_key;

SELECT * FROM vw_brewing_bi;


/* Our Business Questions */
/* Business Question 1. What were Harpoon's total sales each month? */
# Sales per Month
SELECT
    year_number,
    month_number,
    month_name,
    SUM(cases_sold) AS total_cases_sold,
    SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY year_number, month_number, month_name
ORDER BY year_number, month_number;

/* Business Question 2. Which beers sell the most? */
# Sales per Beer
SELECT
    beer_name,
    style,
    SUM(cases_sold) AS total_cases_sold,
    SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY beer_name, style
ORDER BY total_sales DESC;

# Visual Pivot Table: Beer X Quarter X Sales
SELECT
    beer_name,
    SUM(CASE WHEN quarter_number = 1 THEN sales_amount ELSE 0 END) AS Q1_sales,
    SUM(CASE WHEN quarter_number = 2 THEN sales_amount ELSE 0 END) AS Q2_sales,
    SUM(CASE WHEN quarter_number = 3 THEN sales_amount ELSE 0 END) AS Q3_sales,
    SUM(CASE WHEN quarter_number = 4 THEN sales_amount ELSE 0 END) AS Q4_sales,
    SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY beer_name
ORDER BY total_sales DESC;

/* Business Question 3. Which customers buy the most beer? */
# Sales by Customer
SELECT
    customer_name,
    customer_type,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(cases_sold) AS total_cases_sold,
    SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY customer_name, customer_type
ORDER BY total_sales DESC;

# Sales by Customer Type
SELECT
    customer_type,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(sales_amount) AS total_sales,
    ROUND(SUM(sales_amount) / COUNT(DISTINCT transaction_id), 2) AS avg_sales_per_transaction
FROM vw_sales_bi
GROUP BY customer_type
ORDER BY total_sales DESC;

/* Business Question 4. Does Boston or Windsor sell more? */
# Visual Pivot Table: Brewery X Quarter X Sales
SELECT
    brewery_name,
    SUM(CASE WHEN quarter_number = 1 THEN sales_amount ELSE 0 END) AS Q1_sales,
    SUM(CASE WHEN quarter_number = 2 THEN sales_amount ELSE 0 END) AS Q2_sales,
    SUM(CASE WHEN quarter_number = 3 THEN sales_amount ELSE 0 END) AS Q3_sales,
    SUM(CASE WHEN quarter_number = 4 THEN sales_amount ELSE 0 END) AS Q4_sales,
    SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY brewery_name
ORDER BY total_sales DESC;

/* Business Question 5. Which Sales Rep has the highest sales? */
# Sales by Sales Rep
SELECT
    sales_rep,
    brewery_name,
    COUNT(DISTINCT customer_name) AS accounts,
    COUNT(DISTINCT transaction_id) AS total_transactions,
    SUM(sales_amount) AS total_sales,
    ROUND(SUM(sales_amount) / COUNT(DISTINCT transaction_id), 2) AS avg_sales_per_transaction
FROM vw_sales_bi
GROUP BY sales_rep, brewery_name
ORDER BY total_sales DESC;

/* Business Question 6. How many batches of each beer were brewed, and where? */
# Brewing by Beer and Brewery
SELECT
    beer_name,
    brewery_name,
    COUNT(batch_id) AS total_batches,
    SUM(barrels_brewed) AS total_barrels
FROM vw_brewing_bi
GROUP BY beer_name, brewery_name
ORDER BY beer_name, brewery_name;

# Brewing by Brewery
SELECT
    brewery_name,
    COUNT(batch_id) AS total_batches,
    SUM(barrels_brewed) AS total_barrels
FROM vw_brewing_bi
GROUP BY brewery_name
ORDER BY total_barrels DESC;


/* Dashboards */
CREATE VIEW vw_sales_by_beer AS
SELECT beer_name, SUM(cases_sold) AS total_cases_sold, SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY beer_name;

CREATE VIEW vw_brewing_by_beer AS
SELECT beer_name, COUNT(batch_id) AS total_batches, SUM(barrels_brewed) AS total_barrels
FROM vw_brewing_bi
GROUP BY beer_name;

CREATE VIEW vw_sales_by_month AS
SELECT month_number, month_name, SUM(sales_amount) AS total_sales
FROM vw_sales_bi
GROUP BY month_number, month_name;

CREATE VIEW vw_brewing_by_month AS
SELECT month_number, SUM(barrels_brewed) AS total_barrels
FROM vw_brewing_bi
GROUP BY month_number;

# Dashboard 1: Sales vs. Brewing per Beer (for questions 2 and 6)
SELECT
    s.beer_name,
    s.total_cases_sold,
    s.total_sales,
    b.total_batches,
    b.total_barrels
FROM
    vw_sales_by_beer s,
    vw_brewing_by_beer b
WHERE
    s.beer_name = b.beer_name
ORDER BY
    s.total_sales DESC;

# Dashboard 2: Monthly Sales, each * = $1,000 (for question 1)
SELECT
    month_name AS month,
    total_sales,
    REPEAT('*', ROUND(total_sales / 1000)) AS sales_bar
FROM vw_sales_by_month
ORDER BY month_number;

# Dashboard 3: Monthly Barrels Brewed, each █ = 10 barrels (for question 6)
SELECT
    month_number,
    total_barrels,
    REPEAT('█', ROUND(total_barrels / 10)) AS barrels_bar
FROM vw_brewing_by_month
ORDER BY month_number;

# Dashboard 4: Sales and Brewing by Month (for questions 1 and 6)
SELECT
    s.month_name AS month,
    s.total_sales,
    REPEAT('*', ROUND(s.total_sales / 1000)) AS sales_bar,
    b.total_barrels,
    REPEAT('█', ROUND(b.total_barrels / 10)) AS barrels_bar
FROM
    vw_sales_by_month s,
    vw_brewing_by_month b
WHERE
    s.month_number = b.month_number
ORDER BY
    s.month_number;
