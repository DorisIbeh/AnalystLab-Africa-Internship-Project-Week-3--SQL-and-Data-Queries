-- ============================================================
-- AnalystLab Africa Data Analytics Internship — Batch C 2026
-- Week 3: SQL & Data Querying
-- Prepared by: Ibeh Doris Chinelo 
-- July 2026
-- ============================================================

-- ============================================================
-- DATASET 1: CHINOOK DATABASE (Music Store)
-- ============================================================

--1. DATABASE SETUP
USE Chinook
GO


--Preview all the table

SELECT * FROM Album;
SELECT * FROM Artist;
SELECT * FROM Customer;
SELECT * FROM Employee;
SELECT * FROM Genre;
SELECT * FROM Invoice;
SELECT * FROM InvoiceLine;
SELECT * FROM MediaType;
SELECT * FROM Playlist;
SELECT * FROM PlaylistTrack
SELECT * FROM Track;

--Identify all table with their Primary Keys

SELECT 
    tc.TABLE_NAME, 
    kcu.COLUMN_NAME AS PrimaryKey
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY tc.TABLE_NAME;

-- See how tables are related

SELECT 
    fk.name AS FK_Name,
    tp.name AS ParentTable,
    cp.name AS ParentColumn,
    tr.name AS RefTable,
    cr.name AS RefColumn
FROM sys.foreign_keys fk
INNER JOIN sys.tables tp ON fk.parent_object_id = tp.object_id
INNER JOIN sys.tables tr ON fk.referenced_object_id = tr.object_id
INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
INNER JOIN sys.columns cp ON fkc.parent_object_id = cp.object_id AND fkc.parent_column_id = cp.column_id
INNER JOIN sys.columns cr ON fkc.referenced_object_id = cr.object_id AND fkc.referenced_column_id = cr.column_id
ORDER BY ParentTable;

--2. CORE SQL QUERIES

--Select/ Where /Order by
SELECT * FROM Customer
WHERE Country = 'USA';

--Tracks longer than 5 minutes (300,000 ms)
SELECT TrackId, Name, Milliseconds 
FROM  track
WHERE Milliseconds > 300000
ORDER BY  Milliseconds Desc;


--Null Values in Invoice & Customer Tables

SELECT CustomerId, Company, State, Fax
FROM Customer
WHERE Company IS NULL AND Fax IS NULL;

--Group by/ Having/ Data Aggregation

-- Total revenue per Country
SELECT c.Country, COUNT(i.InvoiceId) AS TotalInvoices, SUM(i.Total) AS Revenue
FROM Customer c
JOIN Invoice i ON c.CustomerId = i.CustomerId
GROUP BY c.Country
HAVING SUM(i.Total) > 50
ORDER BY Revenue DESC;

-- Average track length per Genre
SELECT g.Name AS Genre, COUNT(t.TrackId) AS TotalTracks, AVG(t.Milliseconds)/1000 AS AvgSeconds
FROM Genre g
JOIN Track t ON g.GenreId = t.GenreId
GROUP BY g.Name
ORDER BY TotalTracks DESC;

--3. ADVANCED SQL CONCEPT

--Inner Join

SELECT FirstName, LastName, Total
FROM Customer 
INNER JOIN Invoice
ON Customer.CustomerId = Invoice.CustomerId;

--Top 10 Artist by Revenue
SELECT TOP 10
    ar.Name AS Artist,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS Revenue
FROM InvoiceLine il
INNER JOIN Track  t  ON il.TrackId = t.TrackId
INNER JOIN Album  al ON t.AlbumId  = al.AlbumId
INNER JOIN Artist ar ON al.ArtistId = ar.ArtistId
GROUP BY ar.Name
ORDER BY Revenue DESC;

-- Left Join
-----All artists and their album count
SELECT ar.Name AS Artist, COUNT(al.AlbumId) AS AlbumCount
FROM Artist ar
LEFT JOIN Album al ON ar.ArtistId = al.ArtistId
GROUP BY ar.Name
ORDER BY AlbumCount DESC;

--Right Join

--Show all Invoices, including customer details

SELECT * FROM invoice;
SELECT * FROM customer;

SELECT
	customer.FirstName AS customerFirstName,
    customer.LastName AS customerLastName,
    customer.Country AS customerCountry,
    invoice.Total AS invoiceTotal,
	invoice.InvoiceDate AS  invoiceDate
    FROM Customer
    RIGHT JOIN invoice ON customer.CustomerId = invoice.CustomerId
    ORDER BY invoiceDate DESC;

 -- Subqeury
 ---Tracks more expensive than average track price

SELECT Name, UnitPrice
FROM Track
WHERE UnitPrice > (SELECT AVG(UnitPrice) FROM Track)
ORDER BY UnitPrice DESC;

--WINDOW FUNCTION: RANK 

--Top 5 Customers by Total Spend
SELECT CustomerId, Customer, TotalSpend, SpendRank
FROM (
    SELECT
        c.CustomerId,
        c.FirstName + ' ' + c.LastName AS Customer,
        ROUND(SUM(i.Total), 2) AS TotalSpend,
        RANK() OVER (ORDER BY SUM(i.Total) DESC) AS SpendRank
    FROM Customer c
    JOIN Invoice i ON c.CustomerId = i.CustomerId
    GROUP BY c.CustomerId, c.FirstName, c.LastName
) AS Ranked
WHERE SpendRank <= 5;

--WINDOW FUNCTION: ROW NUMBER, PARTTITION BY
--Monthly Revenue with a Running Total
SELECT
    Year, Month, MonthlyRevenue,
    ROUND(SUM(MonthlyRevenue) OVER (ORDER BY Year, Month), 2) AS RunningTotal
FROM (
    SELECT
        YEAR(InvoiceDate)  AS Year,
        MONTH(InvoiceDate) AS Month,
        ROUND(SUM(Total), 2) AS MonthlyRevenue
    FROM Invoice
    GROUP BY YEAR(InvoiceDate), MONTH(InvoiceDate)
) AS Monthly
ORDER BY Year, Month;

--WINDOW FUNCTION: RANK, PARTITION BY

--Best Selling Track per Genre
SELECT Genre, TrackName, Revenue, Rnk
FROM (
    SELECT
        g.Name AS Genre,
        t.Name AS TrackName,
        ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS Revenue,
        ROW_NUMBER() OVER (PARTITION BY g.Name ORDER BY SUM(il.UnitPrice * il.Quantity) DESC) AS Rnk
    FROM InvoiceLine il
    JOIN Track t ON il.TrackId = t.TrackId
    JOIN Genre g ON t.GenreId = g.GenreId
    GROUP BY g.Name, t.Name
) AS RankedTracks
WHERE Rnk = 1
ORDER BY Revenue DESC;

--4. BUSINESS PROBLEM SOLVING

----Top performing products: Best Selling Tracks by Revenue

SELECT TOP 10
    t.Name AS Track,
    ROUND(SUM(il.UnitPrice * il.Quantity), 2) AS Revenue,
    SUM(il.Quantity) AS UnitsSold
FROM InvoiceLine il
JOIN Track t ON il.TrackId = t.TrackId
GROUP BY t.Name
ORDER BY Revenue DESC;

---- Revenue trends over time

SELECT YEAR(InvoiceDate) AS Year, MONTH(InvoiceDate) AS Month, SUM(Total) AS MonthlyRevenue
FROM Invoice
GROUP BY YEAR(InvoiceDate), MONTH(InvoiceDate)
ORDER BY Year, Month;

---- Customer purchasing behavior

SELECT TOP 5 g.Name AS Genre, COUNT(il.InvoiceLineId) AS TracksSold, SUM(il.UnitPrice * il.Quantity) AS Revenue
FROM Genre g
JOIN Track t ON g.GenreId = t.GenreId
JOIN InvoiceLine il ON t.TrackId = il.TrackId
GROUP BY g.Name
ORDER BY Revenue DESC;


-- ============================================================
-- DATASET 2: SALES DATASET (AdventureWorks/Kaggle)
-- ============================================================

--1. DATABASE SETUP

USE Sales
GO
--  Add numeric column

ALTER TABLE sales_data_sample ADD SALES_NUM DECIMAL(18,2);

--  Convert text to number

UPDATE sales_data_sample 
SET SALES_NUM = CAST(REPLACE(SALES, ',', '') AS DECIMAL(18,2));

--  Add indexes for speed

CREATE INDEX IX_Sales_ProductLine ON sales_data_sample(PRODUCTLINE);
CREATE INDEX IX_Sales_Country ON sales_data_sample(COUNTRY);
CREATE INDEX IX_Sales_YearMonth ON sales_data_sample(YEAR_ID, MONTH_ID);

--SHOW TABLES;

SELECT COUNT(*) AS TotalRows FROM sales_data_sample;
SELECT TOP 5 * FROM sales_data_sample


--Identify all table with their Primary Keys

SELECT 
    tc.TABLE_NAME, 
    kcu.COLUMN_NAME AS PrimaryKey
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS tc
JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE kcu
    ON tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
ORDER BY tc.TABLE_NAME;

-- Get key columns only

SELECT ORDERNUMBER, QUANTITYORDERED, PRICEEACH, SALES, ORDERDATE, STATUS, PRODUCTLINE, CUSTOMERNAME, COUNTRY
FROM sales_data_sample;


-- See how tables are related

SELECT 
    fk.name AS FK_Name,
    tp.name AS ParentTable,
    cp.name AS ParentColumn,
    tr.name AS RefTable,
    cr.name AS RefColumn
FROM sys.foreign_keys fk
INNER JOIN sys.tables tp ON fk.parent_object_id = tp.object_id
INNER JOIN sys.tables tr ON fk.referenced_object_id = tr.object_id
INNER JOIN sys.foreign_key_columns fkc ON fk.object_id = fkc.constraint_object_id
INNER JOIN sys.columns cp ON fkc.parent_object_id = cp.object_id AND fkc.parent_column_id = cp.column_id
INNER JOIN sys.columns cr ON fkc.referenced_object_id = cr.object_id AND fkc.referenced_column_id = cr.column_id
ORDER BY ParentTable;

--2. CORE SQL QUERIES

--Select/ Where /Order by


-- Get orders where sales amount is greater than $5000

SELECT ORDERNUMBER, CUSTOMERNAME, SALES, COUNTRY
FROM sales_data_sample
WHERE SALES_NUM > 5000;

-- 1. Top 10 highest revenue orders in 2005

SELECT TOP 10 ORDERDATE, CUSTOMERNAME, PRODUCTLINE, SALES_NUM AS Revenue
FROM sales_data_sample
WHERE YEAR_ID = 2005
ORDER BY SALES_NUM DESC;

-- 2. Total revenue by Product Line

SELECT PRODUCTLINE, 
       COUNT(*) AS TotalOrders, 
       ROUND(SUM(SALES_NUM), 2) AS Revenue,
       ROUND(AVG(SALES_NUM), 2) AS AvgOrderValue
FROM sales_data_sample
GROUP BY PRODUCTLINE
ORDER BY Revenue DESC;

-- 3. Countries with revenue > 1,000,000

SELECT COUNTRY, ROUND(SUM(SALES_NUM), 2) AS Revenue
FROM sales_data_sample
GROUP BY COUNTRY
HAVING SUM(SALES_NUM) > 1000000
ORDER BY Revenue DESC;

--SUBQUERIES 

--  Orders with sales above overall average
SELECT ORDERNUMBER, CUSTOMERNAME, PRODUCTLINE, SALES_NUM
FROM sales_data_sample
WHERE SALES_NUM > (SELECT AVG(SALES_NUM) FROM sales_data_sample)
ORDER BY SALES_NUM DESC;

--3. ADVANCED SQL CONCEPT

--INNER JOIN

--Show each order with the average sales for its PRODUCTLINE
-- Only shows productlines that exist in both

SELECT 
    s.ORDERNUMBER,
    s.CUSTOMERNAME,
    s.PRODUCTLINE,
    s.SALES_NUM AS OrderRevenue,
    ROUND(p.AvgProductRevenue, 2) AS AvgForProductLine
FROM sales_data_sample s
INNER JOIN (
    SELECT PRODUCTLINE, AVG(SALES_NUM) AS AvgProductRevenue
    FROM sales_data_sample
    GROUP BY PRODUCTLINE
) p ON s.PRODUCTLINE = p.PRODUCTLINE
ORDER BY s.PRODUCTLINE, s.SALES_NUM DESC;



--LEFT JOIN

-- List all PRODUCTLINES and their total revenue
-- And show the  #1 customer for that productline. 

SELECT 
    p.PRODUCTLINE,
    ROUND(p.TotalRevenue, 2) AS TotalRevenue,
    c.TopCustomer,
    ROUND(c.CustomerRevenue, 2) AS TopCustomerRevenue
FROM (
    SELECT PRODUCTLINE, SUM(SALES_NUM) AS TotalRevenue
    FROM sales_data_sample
    GROUP BY PRODUCTLINE
) p
LEFT JOIN (
    SELECT * FROM (
        SELECT PRODUCTLINE, CUSTOMERNAME AS TopCustomer, SUM(SALES_NUM) AS CustomerRevenue,
               ROW_NUMBER() OVER(PARTITION BY PRODUCTLINE ORDER BY SUM(SALES_NUM) DESC) AS Rnk
        FROM sales_data_sample
        GROUP BY PRODUCTLINE, CUSTOMERNAME
    ) t WHERE Rnk = 1
) c ON p.PRODUCTLINE = c.PRODUCTLINE
ORDER BY p.TotalRevenue DESC;

--RIGHT JOIN

-- List all COUNTRIES and their revenue
-- and show the productline that made most money there

SELECT 
    co.COUNTRY,
    ROUND(co.CountryRevenue, 2) AS CountryRevenue,
    pr.PRODUCTLINE AS TopProductLine,  -- fixed name here
    ROUND(pr.ProductRevenue, 2) AS ProductRevenue
FROM (
    SELECT PRODUCTLINE, 
           COUNTRY, 
           SUM(SALES_NUM) AS ProductRevenue,
           ROW_NUMBER() OVER(PARTITION BY COUNTRY ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY PRODUCTLINE, COUNTRY
) pr
RIGHT JOIN (
    SELECT COUNTRY, SUM(SALES_NUM) AS CountryRevenue
    FROM sales_data_sample
    GROUP BY COUNTRY
) co ON pr.COUNTRY = co.COUNTRY AND pr.Rnk = 1
ORDER BY co.CountryRevenue DESC; 

-- WINDOW FUNCTIONS

--RANK

--  Best Selling Product per ProductLine - Top 1

SELECT * FROM (
    SELECT PRODUCTLINE, PRODUCTCODE, 
           ROUND(SUM(SALES_NUM), 2) AS Revenue,
           ROW_NUMBER() OVER(PARTITION BY PRODUCTLINE ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY PRODUCTLINE, PRODUCTCODE
) t 
WHERE Rnk = 1
ORDER BY Revenue DESC;

--PARTITION 

-- Best Selling ProductLine per Year

SELECT * FROM (
    SELECT YEAR_ID, PRODUCTLINE, ROUND(SUM(SALES_NUM), 2) AS Revenue,
           ROW_NUMBER() OVER(PARTITION BY YEAR_ID ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY YEAR_ID, PRODUCTLINE
) t WHERE Rnk = 1
ORDER BY YEAR_ID;

--  Top Customer per Country

SELECT * FROM (
    SELECT COUNTRY, CUSTOMERNAME, ROUND(SUM(SALES_NUM), 2) AS Revenue,
           RANK() OVER(PARTITION BY COUNTRY ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY COUNTRY, CUSTOMERNAME
) t WHERE Rnk = 1
ORDER BY Revenue DESC;

--  Running Total Revenue by Year and Month

SELECT YEAR_ID, MONTH_ID, 
       ROUND(SUM(SALES_NUM), 2) AS MonthlyRevenue,
       ROUND(SUM(SUM(SALES_NUM)) OVER(PARTITION BY YEAR_ID ORDER BY MONTH_ID), 2) AS RunningTotal
FROM sales_data_sample
GROUP BY YEAR_ID, MONTH_ID
ORDER BY YEAR_ID, MONTH_ID;

--4: BUSINESS PROBLEM SOLVING


-- Top 10 Customers by Revenue
SELECT TOP 10 CUSTOMERNAME, COUNTRY, 
       ROUND(SUM(SALES_NUM), 2) AS TotalSpent, 
       COUNT(DISTINCT ORDERNUMBER) AS TotalOrders
FROM sales_data_sample
GROUP BY CUSTOMERNAME, COUNTRY
ORDER BY TotalSpent DESC;

-- Yearly Revenue Trend

SELECT YEAR_ID, ROUND(SUM(SALES_NUM), 2) AS YearlyRevenue
FROM sales_data_sample
GROUP BY YEAR_ID
ORDER BY YEAR_ID;

-- Best month each year

SELECT * FROM (
    SELECT YEAR_ID, MONTH_ID, ROUND(SUM(SALES_NUM), 2) AS Revenue,
           RANK() OVER(PARTITION BY YEAR_ID ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY YEAR_ID, MONTH_ID
) t WHERE Rnk = 1
ORDER BY YEAR_ID;


-- Most popular ProductLine by Country

SELECT * FROM (
    SELECT COUNTRY, PRODUCTLINE, ROUND(SUM(SALES_NUM), 2) AS Revenue,
           RANK() OVER(PARTITION BY COUNTRY ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY COUNTRY, PRODUCTLINE
) t WHERE Rnk = 1
ORDER BY Revenue DESC;

-- Best Selling ProductLine per Year

SELECT * FROM (
    SELECT YEAR_ID, PRODUCTLINE, ROUND(SUM(SALES_NUM), 2) AS Revenue,
           ROW_NUMBER() OVER(PARTITION BY YEAR_ID ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY YEAR_ID, PRODUCTLINE
) t WHERE Rnk = 1
ORDER BY YEAR_ID;

-- Most popular ProductLine per Customer
SELECT * FROM (
    SELECT 
        CUSTOMERNAME,
        PRODUCTLINE,
        COUNT(*) AS TimesBought,
        ROUND(SUM(SALES_NUM), 2) AS Revenue,
        ROW_NUMBER() OVER(PARTITION BY CUSTOMERNAME ORDER BY SUM(SALES_NUM) DESC) AS Rnk
    FROM sales_data_sample
    GROUP BY CUSTOMERNAME, PRODUCTLINE
) t 
WHERE Rnk = 1
ORDER BY Revenue DESC;
