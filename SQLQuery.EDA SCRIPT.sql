/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'DataWarehouseAnalytics' after checking if it already exists. 
    If the database exists, it is dropped and recreated. Additionally, this script creates a schema called gold
	
WARNING:
    Running this script will drop the entire 'DataWarehouseAnalytics' database if it exists. 
    All data in the database will be permanently deleted. Proceed with caution 
    and ensure you have proper backups before running this script.
*/

USE master;
GO

-- Drop and recreate the 'DataWarehouseAnalytics' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouseAnalytics')
BEGIN
    ALTER DATABASE DataWarehouseAnalytics SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouseAnalytics;
END;
GO

-- Create the 'DataWarehouseAnalytics' database
CREATE DATABASE DataWarehouseAnalytics;
GO

USE DataWarehouseAnalytics;
GO

-- Create Schemas

CREATE SCHEMA gold;
GO

CREATE TABLE gold.dim_customers(
	customer_key int,
	customer_id int,
	customer_number nvarchar(50),
	first_name nvarchar(50),
	last_name nvarchar(50),
	country nvarchar(50),
	marital_status nvarchar(50),
	gender nvarchar(50),
	birthdate date,
	create_date date
);
GO

CREATE TABLE gold.dim_products(
	product_key int ,
	product_id int ,
	product_number nvarchar(50) ,
	product_name nvarchar(50) ,
	category_id nvarchar(50) ,
	category nvarchar(50) ,
	subcategory nvarchar(50) ,
	maintenance nvarchar(50) ,
	cost int,
	product_line nvarchar(50),
	start_date date 
);
GO

CREATE TABLE gold.fact_sales(
	order_number nvarchar(50),
	product_key int,
	customer_key int,
	order_date date,
	shipping_date date,
	due_date date,
	sales_amount int,
	quantity tinyint,
	price int 
);
GO

TRUNCATE TABLE gold.dim_customers;
GO

BULK INSERT gold.dim_customers
FROM 'C:\sql-data-analytics-project\sql-data-analytics-project\flat-files\dim_customers.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	TABLOCK
);
GO

TRUNCATE TABLE gold.dim_products;
GO

BULK INSERT gold.dim_products
FROM 'C:\sql-data-analytics-project\sql-data-analytics-project\flat-files\dim_products.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	TABLOCK
);
GO

TRUNCATE TABLE gold.fact_sales;
GO

BULK INSERT gold.fact_sales
FROM 'C:\sql-data-analytics-project\sql-data-analytics-project\flat-files\fact_sales.csv'
WITH (
	FIRSTROW = 2,
	FIELDTERMINATOR = ',',
	TABLOCK
);
GO

-- DATABASE EXPLORATION

select distinct category from gold.dim_products


select count(*) from gold.dim_products
where category is null

select * from INFORMATION_SCHEMA.TABLES

--  TO EXPLORE all the columns in the table

select * from INFORMATION_SCHEMA.COLUMNS

-- DIMENSIONS EXPLORATION --

-- sql tasks --
-- explore all countries our customers come from
select distinct country from [gold].[dim_customers]

-- we have customers from 6 differnet countries--

-- explore all product categories "the major divisions

select distinct category,subcategory,product_name
from [gold].[dim_products]
order by 1,2 

-- 4 differnt product categories--
-- 36 differnt subcategories--
-- 295 differnt productname

select * from [gold].[dim_products]

-- date exploration--

select * from [gold].[fact_sales]

select distinct year(order_date),month(order_date) as months from [gold].[fact_sales]
order by year(order_date),month(order_date)

-- find the date of the first and last order

select min(order_date) from [gold].[fact_sales]
--2010-12-29--

select max(order_date) from [gold].[fact_sales]
-- 2014-01-28 --
select min(order_date),
    max(order_date),DATEDIFF(month, min(order_date),max(order_date))
    from [gold].[fact_sales]

-- 4 years and 34 months

-- find the youngest and oldest customers--

select min(birthdate) as oldest, max(birthdate) young ,
 DATEDIFF(year,min(birthdate),getdate()) as oldest_customers,
  DATEDIFF(year,max(birthdate),getdate()) as young_customers
 from gold.dim_customers

 -- measures exploration--

 -- find the total sales
 select sum(sales_amount) from [gold].[fact_sales]
 --29356250--
 -- find how many items are sold
 select sum(quantity) as total_quantity from [gold].[fact_sales]

 -- find the average selling price
select avg(price) as total_quantity from [gold].[fact_sales]
 
-- find the total number of orders
select count(distinct order_number)from [gold].[fact_sales]
--27659--

-- find the total number of products
select count(product_name) from gold.dim_products
select count(distinct product_name) from gold.dim_products

 -- find the total number of customers
 select count(customer_id) from gold.dim_customers

 -- find the total number of customers that has placed an order
 select count(distinct customer_key) from gold.fact_sales

-- generate a report that shows all key metrics of the business


 select 'total_sales', sum(sales_amount) as measure_values from [gold].[fact_sales]
 union all
select 'total_quantity',sum(quantity)  from [gold].[fact_sales]
union all
select 'avg selling price',avg(price) as total_quantity from [gold].[fact_sales]
union all
select 'total-orders', count(distinct order_number)from [gold].[fact_sales]
union all
select 'total_products',count(distinct product_name) from gold.dim_products
union all
 select 'total_customers',count(customer_id) from gold.dim_customers
union all
select 'total_order_placed',count(distinct customer_key) from gold.fact_sales

-- MAGNITUDE ANALYSIS--
/* DEFINATION OF MAGNITUDE 
COMPARING THE MEASURE VALUES WITH THE DIMENSIONS VALUES
TO CHECK THE CATEGORY WHICH CATEGORY OR A GROUP IS PERFORMING WELL*/

-- FIND THE TOTAL CUSTOMERS BY COUNTRIES--
 SELECT COUNTRY, COUNT(CUSTOMER_KEY) FROM GOLD.dim_customers
 GROUP BY COUNTRY
 ORDER BY COUNT(CUSTOMER_KEY) DESC

-- FIND THE TOTAL CUSTOMERS BY GENDER--
SELECT GENDER, COUNT(CUSTOMER_KEY) AS TOTAL_CUSTOMERS
  FROM GOLD.dim_customers
GROUP BY GENDER
ORDER BY COUNT(CUSTOMER_KEY) DESC

-- FIND THE TOTAL PRODUCTS BY CATEGORY--

SELECT category,COUNT(PRODUCT_NAME) FROM GOLD.DIM_PRODUCTS
GROUP BY CATEGORY
ORDER BY COUNT(PRODUCT_NAME) DESC

-- WHAT IS THE AVERAGE COSTS IN EACH CATEGORY-
SELECT category,AVG(COST) FROM GOLD.DIM_PRODUCTS
GROUP BY CATEGORY
ORDER BY AVG(COST) DESC
SELECT * FROM GOLD.dim_products

-- WHAT IS THE TOTAL REVENUE GENEARATED FOR EACH CATEGORY?

SELECT * FROM GOLD.dim_customers
SELECT * FROM GOLD.FACT_SALES


SELECT 
P.CATEGORY,
SUM(SALES_AMOUNT) AS TOTAL_REVENUE
FROM GOLD.FACT_SALES S
RIGHT JOIN GOLD.dim_products P
ON P.PRODUCT_KEY = S.PRODUCT_KEY
GROUP BY P.CATEGORY
ORDER BY SUM(SALES_AMOUNT)

-- WHAT IS THE TOTAL REVEUNUE GENRAETED BY EACH CUSTOMERS
select
 c.first_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name
order by total_revenue desc

--ranking analysis

-- whisch 5 products generate the highest revenue?
select top 5
p.product_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f
left join gold.dim_products p
on p.product_key = f.product_key
group by
p.product_name
order by total_revenue desc

-- worst 5 products generate the revenue?

select top 5
p.product_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f
left join gold.dim_products p
on p.product_key = f.product_key
group by
p.product_name
order by total_revenue asc

-- top 10 customers gerenrated high revenue--
select top 10
 c.first_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name
order by total_revenue desc

-- least 5 revnue generated customers
select top 5
 c.first_name,
sum(f.sales_amount) as total_revenue
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name
order by total_revenue 

-- the top 5 customers most order placed
select top 5
 c.first_name,
count(distinct order_number) as total_orders
from gold.fact_sales f
left join gold.dim_customers c
on c.customer_key = f.customer_key
group by
c.customer_key,
c.first_name
order by total_orders desc






