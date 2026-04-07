--to check the table name
SELECT name FROM sqlite_master WHERE type='table';

--to view the first 10 row of the data, column nama and data types
SELECT * FROM superstore
LIMIT 10;

--to check column clearly, for space in column names
PRAGMA table_info(superstore);

--calculate total sales
SELECT SUM(Sales) AS total_sales
FROM superstore;

--calculate total profit
SELECT SUM(Profit) AS total_profit
FROM superstore;

--Sales by Region
SELECT Region, SUM(Sales) AS total_sales --calculates total sales per region
FROM superstore
GROUP BY Region --groups rows by each region
ORDER BY total_sales DESC; --sort from highest to lowest sales

--calculate sales by Category
--insight which category makes the most money?
SELECT Category, SUM(Sales) AS total_sales --calculates total sales per category
FROM superstore
GROUP BY Category --groups rows by each category
ORDER BY total_sales DESC; --sort from highest to lowest sales

--calculate sales by Segment
--insight which group spends more
SELECT Segment, SUM(Sales) AS total_sales --calculates total sales per segment
FROM superstore
GROUP BY Segment --groups rows by each segment
ORDER BY total_sales DESC; --sort from highest to lowest sales

--calculate Profit by Category
--A category can have high sales but low profit
SELECT Category, SUM(Profit) AS total_profit --calculates total profit per category
FROM superstore
GROUP BY Category --groups rows by each category
ORDER BY total_profit DESC; --sort from highest to lowest sales

--calculate average discount by category
--Why profit might be low and which category relies heavily on discounts
SELECT Category, AVG(Discount) AS avg_discount -- calculate average discount per category
FROM superstore
GROUP BY Category -- group data by category
ORDER BY avg_discount DESC; -- rank categories from highest to lowest average discount

--Profit by Region and Segment
--Shows which segment in which region drives most profit
SELECT Region, Segment, SUM(Profit) AS total_profit
FROM superstore
GROUP BY Region, Segment
ORDER BY total_profit DESC;

--Top 10 Customers
SELECT "Customer Name", SUM(Sales) AS total_sales
FROM superstore
GROUP BY "Customer Name" --Groups sales by each customer
ORDER BY total_sales DESC --Sorts from highest to lowest
LIMIT 10; --Shows only top 10

--Top 10 Products
SELECT "Product Name", SUM(Sales) AS total_sales
FROM superstore
GROUP BY "Product Name"
ORDER BY total_sales DESC
LIMIT 10;

--Orders with Negative Profit (LOSS)
SELECT *
FROM superstore
WHERE Profit < 0 -- show highest discounts first
LIMIT 10; --first ten

--High Discount Orders
--“High discounts reduce profit”
SELECT "Product Name", Sales, Profit, Discount
FROM superstore
WHERE Discount > 0.3 -- filter for high discount (>30%)
ORDER BY Discount DESC; -- show highest discounts first

--combine both
--Which customers/orders are causing losses due to high discounts?
SELECT "Customer Name", Sales, Profit, Discount
FROM superstore
WHERE Discount > 0.3 AND Profit < 0
ORDER BY Discount DESC;

--Time-Based Analysis
--to check date format
SELECT "Ship Mode", "Order Date", "Ship Date"
FROM superstore
WHERE "Ship Mode" = 'Standard Class'
LIMIT 10;

-- Monthly Sales and Profit Trend (handles MM/DD/YYYY text dates)
-- (SUBSTR)Extracts year (last 4 chars) and month (chars after first '/')
-- (CAST(... AS INTEGER))converts to integer for proper grouping

SELECT
    CAST(SUBSTR("Order Date", -4) AS INTEGER) AS Order_Year,           -- last 4 chars → year
    CAST(SUBSTR("Order Date", 1, INSTR("Order Date", '/') - 1) AS INTEGER) AS Order_Month,  -- month = characters before first '/'
    SUM(Sales) AS total_sales,
    SUM(Profit) AS total_profit
FROM superstore
GROUP BY Order_Year, Order_Month
ORDER BY Order_Year, Order_Month;

--Shipping Performance
-- Avg Shipping Days by Ship Mode (MM/DD/YYYY)
SELECT 
    "Ship Mode",
    AVG(
        julianday(
            SUBSTR("Ship Date", 7, 4) || '-' ||  -- year
            SUBSTR("Ship Date", 1, 2) || '-' ||  -- month
            SUBSTR("Ship Date", 4, 2)             -- day
        ) 
        - 
        julianday(
            SUBSTR("Order Date", 7, 4) || '-' ||
            SUBSTR("Order Date", 1, 2) || '-' ||
            SUBSTR("Order Date", 4, 2)
        )
    ) AS avg_shipping_days
FROM superstore
GROUP BY "Ship Mode"
ORDER BY avg_shipping_days;