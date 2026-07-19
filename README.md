# AnalystLab-Africa-Internship-Project-Week-3--SQL-and-Data-Queries
Two Dataset were given for sql analysis: Chinook Database and Sales_data_sample.csv

Dataset Source: Chinook - Music Store Database

Database: Chinook

Tool: SQL Server Management Studio.

Author: Ibeh Doris Chinelo | July 2026

INTRODUCTION

The Chinook database simulates a digital music store. It contains data about artists, albums, tracks, customers, invoices, and sales.
This analysis uses SQL to understand customer behavior, sales performance, genre popularity, and revenue trends.

DATA PREPARATION

The database was set up and all 11 tables were previewed: Artist, Album, Track, Customer, Invoice, InvoiceLine, Genre, etc.

Primary keys and foreign key relationships were identified to understand how tables connect.

Basic data checks were done for null values in Customer and Invoice tables.

ANALYSIS METHODS USED

The analysis used SELECT, WHERE, GROUP BY, JOINs, Subqueries, and Window Functions like RANK() and ROW_NUMBER (). This allowed us to find top performers, trends, and "best in group" insights.

BUSINESS QUESTIONS

The analysis was focused on answering the following business questions

 1. Who are our Top Customers by Total Spend? This identifies the customers who have spent the most money in the store. Ranking customers helps target loyalty programs and VIP offers.
    
2.Who are the Top 10 Artists by Revenue? This finds which artists generate the most revenue. 

 3. What are the Top 10 Best Selling Tracks? This shows the most purchased and highest revenue tracks. It helps with marketing, playlists, and inventory decisions.
    
4. What is the Revenue Trend Over Time? This analyzes monthly revenue and running totals. It helps track growth and identify seasonal sales patterns.
   
5. Which Genres are Most Popular by Sales and Revenue? This determines which music genres sell the most tracks and generate the most money. It guides recommendations and purchasing decisions.

6. What is the Average Track Length per Genre? This calculates how long tracks are on average for each genre. It helps understand content preferences and catalog structure.
7. Which Countries Generate the Most Revenue? This groups total invoices and revenue by country. It helps identify key markets for expansion and marketing.

KEY FINDINGS
1.	Customer Value: The Top 5 customers by total spend were ranked using a window function. These customers are the biggest contributors to store revenue.

2.	Artist Performance: Revenue by artist was calculated by joining InvoiceLine, Track, Album, and Artist. Top artists drive the majority of sales.


3.	Track Sales: The top 10 tracks by revenue include songs like "Dazed and Confused" and "The Trooper", each generating 4.95 with 5 units sold. Most top tracks sold 2 units.

4.	Revenue Trend: Monthly revenue was tracked with a running total using SUM() OVER. This shows how sales accumulate month by month.

5.	Genre Dominance: Rock is by far the most popular genre with 835 tracks sold and 826.65 in revenue. Latin, Metal, and Alternative & Punk follow, but with much lower numbers.

6.	Geographic Sales: Revenue was grouped by country with HAVING SUM(Total) > 50. Countries with high invoice totals are the main markets.

7.	Track Length: Average track length per genre was calculated to understand content differences across music categories.


RECOMMENDATIONS

1.	Promote Top Artists and Tracks: Increase visibility for top 10 artists and tracks in store banners and playlists.

2.	Focus on Rock Genre: Allocate more budget to acquire Rock music and related merchandise since it drives most revenue.

3.	Customer Retention: Create a loyalty program for the top 5 spenders to increase repeat purchases.
   
4.	Geographic Marketing: Run targeted campaigns in countries with the highest revenue.

SALES DATASET ANALYSIS REPORT

Dataset Source: Kaggle - Sales Dataset sales_data_sample

Database: Sales

Tool: SQL Server Management Studio.

Author: Ibeh Doris Chinelo | July 2026

INTRODUCTION
This report analyzes the Kaggle Sales Dataset to understand sales performance, customer behavior, and product trends. The dataset contains order details, product lines, customers, countries, and sales amounts. SQL was used to clean, query, and extract insights from the data.

DATA PREPARATION

Before analysis, the dataset was prepared for accurate calculations.

Data Type Fix: A new column SALES_NUM was created because SALES was stored as text. Values were converted from text to DECIMAL (18,2).

Performance: Indexes were added on PRODUCTLINE, COUNTRY, and YEAR_ID, MONTH_ID to speed up queries.

Data Validation: Total row count was checked and sample records were previewed. Table relationships and primary keys were also identified.

ANALYSIS APPROACH
A. Basic Sales Analysis Used SELECT, WHERE, GROUP BY, ORDER BY, AGGREGATES.

*High Value Orders: Orders with sales greater than $5000.

*Top 10 Orders in 2005: Identified highest revenue orders for that year.

*Revenue by Product Line: Calculated total orders, total revenue, and average order value for each product line.

*Top Revenue Countries: Listed countries generating more than 1,000,000 in revenue.

B. Comparison with Subqueries and Joins

Above Average Orders: Found orders with sales above the overall average using a subquery.

INNER JOIN: Compared each order to the average sales of its product line.

LEFT JOIN / RIGHT JOIN: Linked product lines to top customers and countries to top products.

C. Window Functions for Ranking

Window functions were used to find "best in group" without losing detail.

*Best Selling Product per Product Line: Top product in each category.

*Best Selling Product Line per Year: Product line with highest revenue each year.

*Top Customer per Country: Highest spending customer in each country.

*Running Total Revenue: Monthly and yearly revenue growth tracking.

BUSINESS QUESTIONS

1.	Who are our Top 10 Customers by Revenue? To identify the customers who generate the highest total sales and how many orders they placed.

2.	What is the Yearly Revenue Trend? To understand how total revenue changed from year to year between 2003 and 2005.


3.	What is the Best Month for Sales Each Year? To find out which specific month generated the highest revenue in each year, so we can plan for seasonal demand.

4.	What is the Most Popular Product Line by Country? To determine which product line sells the most in each country and understand regional preferences.

5.	What is the Best Selling Product Line per Year? To track which product category performed best in each year and see if customer demand shifted over time.


6.	What is the Most Popular Product Line per Customer? To know each customer's favorite product line based on total spending, for personalized marketing and recommendations.

KEY FINDINGS

1. Customer Concentration: Euro Shopping Channel is the top customer with over 3.6M in revenue. Six out of the top 10 customers are from the USA, showing heavy reliance on the US market.

2. Yearly Revenue Trend: Revenue grew from 17.5M in 2003 to 23.6M in 2004. However, it dropped sharply to 8.9M in 2005, which is a 62% decrease and needs investigation.

3. Monthly Trend: November was the best month in 2003 and 2004. In 2005, May became the peak month. Q4 historically drives the most revenue.

4. Product Dominance: Classic Cars is the best-selling product line in every country analyzed and in every year from 2003 to 2005. No other product line came close.

5. Customer Preference: All of the top 11 customers prefer Classic Cars as their most purchased product line. Euro Shopping Channel alone purchased Classic Cars 530 times.

KEY BUSINESS INSIGHTS

1.	The business depends heavily on a small group of large customers.

2.	Revenue is driven almost entirely by one product line: Classic Cars.

3.	Sales are highly seasonal, with November being critical for annual targets.

4.	The sharp decline in 2005 signals a potential risk that must be addressed.

5.	Customer behavior is consistent — top customers repeatedly buy Classic Cars.

RECOMMENDATIONS

1.	Customer Retention: Build loyalty programs and dedicated account managers for the top 10 customers.
2.	
3.	Product Focus: Increase inventory, marketing, and supplier contracts for Classic Cars.

4.	Seasonal Planning: Launch major promotions in October and November to maximize Q4 revenue.

5.	Investigate Decline: Conduct a deeper analysis into why 2005 revenue dropped to prevent further loss.

6.	Targeted Marketing: Use customer-level product preference data to send personalized offers for Classic Cars.



