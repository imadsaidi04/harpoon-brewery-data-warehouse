/* 02 - Data warehouse (harpoon_dw)
   Star schema: 2 fact tables and 5 dimension tables, loaded from
   harpoon_brewery. Run 01 first. The last query compares the two databases. */

CREATE DATABASE harpoon_dw;
USE harpoon_dw;

/* Dimension tables */
CREATE TABLE dim_date (
    date_key INT,
    full_date DATE NOT NULL,
    year_number INT,
    quarter_number INT,
    month_number INT,
    month_name VARCHAR(20),
    day_number INT,
    PRIMARY KEY (date_key)
);

CREATE TABLE dim_customer (
    customer_key INT AUTO_INCREMENT,
    customer_id VARCHAR(10) NOT NULL,
    customer_name VARCHAR(50),
    customer_type VARCHAR(20),
    customer_state CHAR(2),             /* kept for regional analysis; city removed (never used) */
    PRIMARY KEY (customer_key)
);

CREATE TABLE dim_beer (
    beer_key INT AUTO_INCREMENT,
    beer_id VARCHAR(10) NOT NULL,
    beer_name VARCHAR(30),
    style VARCHAR(40),
    season VARCHAR(10),
    price_per_case DECIMAL(8,2),
    PRIMARY KEY (beer_key)
);

CREATE TABLE dim_brewery (
    brewery_key INT AUTO_INCREMENT,
    brewery_id VARCHAR(10) NOT NULL,
    brewery_name VARCHAR(20),           /* city/state removed: the name already says Boston or Windsor */
    PRIMARY KEY (brewery_key)
);

CREATE TABLE dim_employee (
    employee_key INT AUTO_INCREMENT,
    employee_id VARCHAR(10) NOT NULL,
    employee_name VARCHAR(41),          /* first + last name, built in the ETL */
    job_title VARCHAR(30),
    PRIMARY KEY (employee_key)
);

/* Fact tables */
CREATE TABLE fact_sales (
    sales_key INT AUTO_INCREMENT,
    date_key INT NOT NULL,
    customer_key INT NOT NULL,
    beer_key INT NOT NULL,
    brewery_key INT NOT NULL,
    employee_key INT NOT NULL,

    transaction_id VARCHAR(10),
    cases_sold INT,
    sales_amount DECIMAL(12,2),

    PRIMARY KEY (sales_key),
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (customer_key) REFERENCES dim_customer(customer_key),
    FOREIGN KEY (beer_key) REFERENCES dim_beer(beer_key),
    FOREIGN KEY (brewery_key) REFERENCES dim_brewery(brewery_key),
    FOREIGN KEY (employee_key) REFERENCES dim_employee(employee_key)
);

CREATE TABLE fact_brewing (
    brewing_key INT AUTO_INCREMENT,
    date_key INT NOT NULL,
    beer_key INT NOT NULL,
    brewery_key INT NOT NULL,

    batch_id VARCHAR(10),
    barrels_brewed INT,

    PRIMARY KEY (brewing_key),
    FOREIGN KEY (date_key) REFERENCES dim_date(date_key),
    FOREIGN KEY (beer_key) REFERENCES dim_beer(beer_key),
    FOREIGN KEY (brewery_key) REFERENCES dim_brewery(brewery_key)
);


/* ETL */
/* loads dim_date */
INSERT INTO dim_date (date_key, full_date, year_number, quarter_number, month_number, month_name, day_number)
SELECT DISTINCT
    DATE_FORMAT(transaction_date, '%Y%m%d') + 0 AS date_key,
    transaction_date AS full_date,
    YEAR(transaction_date),
    QUARTER(transaction_date),
    MONTH(transaction_date),
    MONTHNAME(transaction_date),
    DAY(transaction_date)
FROM harpoon_brewery.Transaction

UNION

SELECT DISTINCT
    DATE_FORMAT(brew_date, '%Y%m%d') + 0 AS date_key,
    brew_date AS full_date,
    YEAR(brew_date),
    QUARTER(brew_date),
    MONTH(brew_date),
    MONTHNAME(brew_date),
    DAY(brew_date)
FROM harpoon_brewery.Batch;

SELECT * FROM dim_date;

/* loads dim_customer */
INSERT INTO dim_customer (customer_id, customer_name, customer_type, customer_state)
SELECT customer_id, customer_name, customer_type, state
FROM harpoon_brewery.Customer;

SELECT * FROM dim_customer;

/* loads dim_beer */
INSERT INTO dim_beer (beer_id, beer_name, style, season, price_per_case)
SELECT beer_id, beer_name, style, season, price_per_case
FROM harpoon_brewery.Beer;

SELECT * FROM dim_beer;

/* loads dim_brewery */
INSERT INTO dim_brewery (brewery_id, brewery_name)
SELECT brewery_id, brewery_name
FROM harpoon_brewery.Brewery;

SELECT * FROM dim_brewery;

/* loads dim_employee (transformation: two name columns -> one) */
INSERT INTO dim_employee (employee_id, employee_name, job_title)
SELECT employee_id, CONCAT(first_name, ' ', last_name), job_title
FROM harpoon_brewery.Employee;

SELECT * FROM dim_employee;

/* loads fact_sales: one row per Orders row */
INSERT INTO fact_sales (
    date_key, customer_key, beer_key, brewery_key, employee_key,
    transaction_id, cases_sold, sales_amount
)
SELECT
    dd.date_key,
    dc.customer_key,
    db.beer_key,
    dbr.brewery_key,
    de.employee_key,

    t.transaction_id,
    o.quantity AS cases_sold,
    o.quantity * db.price_per_case AS sales_amount
FROM
    harpoon_brewery.Orders o,
    harpoon_brewery.Transaction t,
    harpoon_brewery.Customer cu,       /* the rep is looked up through the customer */
    dim_date dd,
    dim_customer dc,
    dim_beer db,
    dim_brewery dbr,
    dim_employee de
WHERE
    o.transaction_id = t.transaction_id
    AND t.transaction_date = dd.full_date
    AND t.customer_id = dc.customer_id
    AND o.beer_id = db.beer_id
    AND t.brewery_id = dbr.brewery_id
    AND t.customer_id = cu.customer_id
    AND cu.sales_rep_id = de.employee_id;

SELECT * FROM fact_sales;

/* loads fact_brewing: one row per batch */
INSERT INTO fact_brewing (
    date_key, beer_key, brewery_key, batch_id, barrels_brewed
)
SELECT
    dd.date_key,
    db.beer_key,
    dbr.brewery_key,
    ba.batch_id,
    ba.barrels
FROM
    harpoon_brewery.Batch ba,
    dim_date dd,
    dim_beer db,
    dim_brewery dbr
WHERE
    ba.brew_date = dd.full_date
    AND ba.beer_id = db.beer_id
    AND ba.brewery_id = dbr.brewery_id;

SELECT * FROM fact_brewing;

/* Verify warehouse matches database */
SELECT 'Sales rows' AS check_item,
       (SELECT COUNT(*) FROM harpoon_brewery.Orders) AS operational_db,
       (SELECT COUNT(*) FROM harpoon_dw.fact_sales) AS data_warehouse
UNION ALL
SELECT 'Batch rows',
       (SELECT COUNT(*) FROM harpoon_brewery.Batch),
       (SELECT COUNT(*) FROM harpoon_dw.fact_brewing)
UNION ALL
SELECT 'Total sales ($)',
       (SELECT SUM(O.quantity * B.price_per_case)
        FROM harpoon_brewery.Orders O, harpoon_brewery.Beer B
        WHERE O.beer_id = B.beer_id),
       (SELECT SUM(sales_amount) FROM harpoon_dw.fact_sales);
