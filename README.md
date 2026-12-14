# Sales Data Warehouse - SQL Exploratory Data Analysis

An end-to-end exploratory data analysis (EDA) of a sales data warehouse, done entirely in **Microsoft SQL Server** with T-SQL. The project loads three CSV files into a star schema, checks the data, and then answers business questions about customers, products and revenue.

**Full report:** [SQL_EDA_Project_Report.pdf](SQL_EDA_Project_Report.pdf)

## Tools used

- Microsoft SQL Server and SQL Server Management Studio (SSMS)
- T-SQL: joins, aggregate functions, `GROUP BY`, `UNION ALL`, `INFORMATION_SCHEMA`, date functions
- BULK INSERT for loading the CSV files

## Data model

The data follows a simple star schema in a `gold` schema:

| Table | Type | What one row represents |
|---|---|---|
| `gold.dim_customers` | Dimension | One customer (name, country, gender, marital status, birthdate) |
| `gold.dim_products` | Dimension | One product (category, subcategory, cost, product line) |
| `gold.fact_sales` | Fact | One product line within an order (dates, sales amount, quantity, price) |

## What the analysis covers

1. **Database exploration** - listing tables and columns, and checking that keys, amounts and duplicates are consistent.
2. **Dimension exploration** - countries, product categories, subcategories and products.
3. **Date exploration** - first and last order date, the time span of the data, and the age range of customers.
4. **Measures exploration** - total sales, quantity, average price, orders, products and customers in one summary report.
5. **Magnitude analysis** - customers by country and gender, products and average cost by category, revenue by category.
6. **Ranking analysis** - top and bottom products by revenue, top and bottom customers, and the most frequent buyers.

## Key findings

- Total sales are **29,356,250** across **27,659 orders** and **18,484 customers**.
- **Bikes generate 96.5% of revenue.** Road Bikes alone bring in about half (49.5%).
- The **top five products are all Mountain-200 bikes** and together make up 22.7% of revenue.
- **Australia earns about double the revenue per customer** of the United States (about 2,523 vs 1,225), even though the US has more than twice as many customers.
- **62.9% of customers placed only one order**, and the median customer spent only about 272, so customer retention is a clear opportunity.
- **2013 was the strongest year** by far. 2010 and 2014 contain only a few weeks of data.

### Charts

![Revenue by product category](images/rev_cat.png)
![Top and bottom products](images/top_bottom.png)
![Revenue by order year](images/rev_year.png)
![Revenue by country](images/country_rev.png)

## Data quality notes

- 337 customers have the country recorded as `n/a`, and 15 have the gender recorded as `n/a`.
- 7 products (pedals) have no category or subcategory.
- 19 order lines have no order date.
- All Components products (127) have no sales, which is worth checking in the source data.

## Repository structure

```
sql-sales-eda-project/
├── README.md
├── SQL_EDA_Project_Report.pdf     # full report with findings and recommendations
├── scripts/
│   └── SQL_EDA_Script.sql         # database setup, data loading and all analysis queries
└── images/                        # charts used in this README
```

## How to run it

1. Download the three CSV files (`dim_customers.csv`, `dim_products.csv`, `fact_sales.csv`) from the data source credited below.
2. Open `scripts/SQL_EDA_Script.sql` in SSMS.
3. In the three `BULK INSERT` commands, change the file path to the folder where you saved the CSV files.
4. Run the setup part of the script. **It drops and recreates the `DataWarehouseAnalytics` database**, so do not run it on a database you want to keep.
5. Run the analysis queries one section at a time and compare your results with the report.

## Data source

The data comes from a SQL data analytics course dataset (the `gold` layer of a sales data warehouse). Credit to the original author and course.

## Author

**Adepu Roshan** - B.Com (Computer Application) graduate focused on data analysis with SQL, Python and Excel.
