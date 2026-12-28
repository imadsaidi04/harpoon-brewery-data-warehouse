# Harpoon Brewery Sales Data Warehouse (MySQL)

A MySQL project that takes a brewery's sales and brewing records from a day-to-day database into a star schema data warehouse, then uses SQL to answer six business questions.

**Skills shown:** SQL joins, views, `GROUP BY`, `CASE WHEN` pivots, star schema, ETL, checking results

> **About this project:** It began as a team class project at UMass Boston. My part was the BI layer: the views, business questions and dashboards in [`03_bi_views_and_questions.sql`](sql/03_bi_views_and_questions.sql). The other scripts are the team's work and are included so it can run. The SQL follows patterns taught in the course.
>
> **About the data:** The beers and breweries are real. The customers, employees, sales and batches are sample data, so the results below are not Harpoon's real results. This project is not affiliated with Harpoon Brewery.

## The questions and answers

All figures are for the 2025 sample year: 60 transactions, 3,635 cases and **$161,898.05** in sales.

| # | Question | Answer from the data |
|---|---|---|
| 1 | What were total sales each month? | August was highest ($20,508.25), then December ($19,957.69). February was lowest ($6,909.84). |
| 2 | Which beers sell the most? | Harpoon IPA: $45,334.80 from 1,260 cases. UFO White is second at $41,784.03 from only 597 cases, because it costs more per case. |
| 3 | Which customers buy the most? | Farrell Distributing: $41,404.61. The four distributors together make up about 85% of sales. |
| 4 | Does Boston or Windsor sell more? | Windsor, $83,880.85 to $78,017.20. Windsor led in Q1 and Q2, and Boston led in Q3 and Q4. |
| 5 | Which sales rep has the highest sales? | Priya Patel: $42,040.46. Ryan Kelly is only about $200 behind, with the highest average per transaction ($4,184.04). |
| 6 | How many batches were brewed, and where? | 17 batches: 12 in Boston (1,090 barrels) and 5 in Windsor (480 barrels). |

The full output is in [`query_results.txt`](results/query_results.txt).

## Example: sales by brewery and quarter

Each row of `vw_sales_bi` is one beer in one transaction, already joined to its date, customer, beer, brewery and sales rep. That keeps the question itself short. `CASE WHEN` turns the four quarters into columns:

```sql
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
```

| brewery_name | Q1_sales | Q2_sales | Q3_sales | Q4_sales | total_sales |
|---|---:|---:|---:|---:|---:|
| Windsor | 15,785.45 | 33,733.25 | 19,794.26 | 14,567.89 | 83,880.85 |
| Boston | 11,823.75 | 8,582.69 | 31,705.42 | 25,905.34 | 78,017.20 |

## How it works

**1. Operational database.** Seven tables store each sale and each batch once.

![Operational database diagram](diagrams/operational_erd.png)

**2. Data warehouse.** Two fact tables hold the numbers, and five dimension tables describe them.

- `fact_sales`: one row per beer in a transaction
- `fact_brewing`: one row per batch

![Star schema diagram](diagrams/star_schema.png)

**3. BI views and queries.** Two views join each fact table to its dimensions. Sales and brewing are totaled separately before they are joined, so nothing is counted twice.

### Checking the load

| Check | Database | Warehouse |
|---|---:|---:|
| Sales rows | 144 | 144 |
| Batch rows | 17 | 17 |
| Total sales | $161,898.05 | $161,898.05 |

## Run it yourself

You need MySQL 8.0 and MySQL Workbench. Open and run the files in this order:

1. [`sql/01_operational_database.sql`](sql/01_operational_database.sql)
2. [`sql/02_data_warehouse_etl.sql`](sql/02_data_warehouse_etl.sql)
3. [`sql/03_bi_views_and_questions.sql`](sql/03_bi_views_and_questions.sql)

The first script deletes any existing databases named `harpoon_brewery` and `harpoon_dw`. To start over, run all three again from the first.

## Limits

- The sample data covers one year, so it can't show whether a pattern repeats.
- Sales and batches are not linked. Some beers show sales before their first recorded batch, so the data can't measure stock.
- There are no costs in the data, so the results show sales, not profit.
