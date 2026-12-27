CREATE DATABASE chocolate_sales;

USE chocolate_sales;
CREATE TABLE sales (
     order_id VARCHAR(20) PRIMARY KEY,
    order_date DATE,
    product_id VARCHAR(10),
    store_id VARCHAR(10),
    customer_id VARCHAR(10),
    quantity INT,
    unit_price DECIMAL(10,2),
    discount DECIMAL(5,2),
    revenue DECIMAL(12,2),
    cost DECIMAL(12,2),
    profit DECIMAL(12,2)
);
CREATE TABLE products (
    product_id VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100),
    brand VARCHAR(50),
    category VARCHAR(50),
    cocoa_percent INT,
    weight_g INT
);
CREATE TABLE stores (
    store_id VARCHAR(10) PRIMARY KEY,
    store_name VARCHAR(100),
    city VARCHAR(50),
    country VARCHAR(50),
    store_type VARCHAR(50)
);
CREATE TABLE customers (
    customer_id VARCHAR(10) PRIMARY KEY,
    age INT,
    gender VARCHAR(20),
    loyalty_member TINYINT,
    join_date DATE
    
);
CREATE TABLE calendar (
    date DATE PRIMARY KEY,
    year INT,
    month INT,
    day INT,
    week INT,
    day_of_week INT
);
SHOW TABLES;
show create table sales;
desc chocolate_sales.sales;
desc sales;
select * from sales;
select * from stores;
delete from customers;
 set sql_safe_updates=0;
select * from customers;
select * from sales;
select * from calendar;
select * from products;

-- total sales
SELECT SUM(revenue) AS total_revenue FROM sales;
-- count of total orders
SELECT COUNT(*) AS total_orders FROM sales;
-- average profit
SELECT AVG(profit) AS average_profit FROM sales;
-- highest revenue
SELECT MAX(revenue) AS highest_revenue FROM sales;
-- lowest revenue
SELECT min(revenue) AS lowest_revenue FROM sales;
-- multiple aggrigate fuctions
SELECT
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    SUM(revenue) AS total_revenue,
    SUM(profit) AS total_profit,
    AVG(revenue) AS average_revenue,
    MAX(revenue) AS highest_revenue,
    MIN(revenue) AS lowest_revenue
FROM sales;

-- total sales by product brand
SELECT p.brand, SUM(s.revenue) AS total_revenue,SUM(s.profit) AS total_profit FROM sales s INNER JOIN products p ON s.product_id = p.product_id GROUP BY p.brand ORDER BY total_revenue DESC;
-- sales  by contry
SELECT st.country, SUM(s.revenue) AS total_revenue FROM sales s INNER JOIN stores st ON s.store_id = st.store_id GROUP BY st.country ORDER BY total_revenue DESC;
-- sales by product category
SELECT p.category, SUM(s.revenue) AS total_revenue FROM sales s INNER JOIN products p ON s.product_id = p.product_id GROUP BY p.category ORDER BY total_revenue DESC;
-- monthly sales analysis
SELECT cal.year, cal.month, SUM(s.revenue) AS monthly_revenue FROM sales s INNER JOIN calendar cal ON s.order_date = cal.date GROUP BY cal.year, cal.month ORDER BY cal.year, cal.month;
-- Find products with a price higher than the average price
SELECT * FROM sales WHERE unit_price > (SELECT AVG(unit_price)FROM sales);
-- Find products with above-average revenue
SELECT p.product_id, p.product_name,SUM(s.revenue) AS total_revenue FROM sales s INNER JOIN products p ON s.product_id = p.product_id GROUP BY p.product_id, p.product_name HAVING SUM(s.revenue) > ( SELECT AVG(total_revenue)FROM (SELECT SUM(revenue) AS total_revenue FROM sales GROUP BY product_id) AS product_sales) ORDER BY total_revenue DESC;
-- Find the highest revenue store
SELECT store_id, SUM(revenue) AS total_revenue FROM sales GROUP BY store_id HAVING SUM(revenue) = ( SELECT MAX(total_revenue) FROM ( SELECT SUM(revenue) AS total_revenue FROM sales GROUP BY store_id) AS store_sales);
-- Find customers who generated above-average total revenue
SELECT customer_id, SUM(revenue) AS total_revenue FROM sales GROUP BY customer_id HAVING SUM(revenue) > ( SELECT AVG(total_revenue) FROM ( SELECT SUM(revenue) AS total_revenue FROM sales GROUP BY customer_id ) AS customer_sales);
-- INNER JOIN connects Sales and Products.
-- p.product_name displays the chocolate product name.
-- GROUP BY includes both product ID and product name.
-- HAVING filters products whose total revenue is above the average product revenue

-- Find Top 10 Products by Profit 
WITH product_profit AS (SELECT product_id,SUM(profit) AS total_profit FROM sales GROUP BY product_id) SELECT p.product_name,pp.total_profit FROM product_profit pp JOIN products p ON pp.product_id = p.product_id ORDER BY pp.total_profit DESC LIMIT 10;
-- Rank products based on revenue.
SELECT p.product_name, SUM(s.revenue) AS total_revenue, ROW_NUMBER() OVER (ORDER BY SUM(s.revenue) DESC) AS row_num FROM sales s JOIN products p ON s.product_id = p.product_id GROUP BY p.product_id, p.product_name;
-- Find total orders, quantity, revenue, cost and profit.
SELECT
    COUNT(*) AS total_orders,
    SUM(quantity) AS total_quantity,
    SUM(revenue) AS total_revenue,
    SUM(cost) AS total_cost,
    SUM(profit) AS total_profit
FROM sales;
-- find the product highest quantity sold
SELECT p.product_name, p.brand, SUM(s.quantity) AS total_quantity FROM sales s JOIN products p ON s.product_id = p.product_id GROUP BY p.product_id, p.product_name, p.brand ORDER BY total_quantity DESC LIMIT 10;
-- find which contry generated highest revenue
SELECT st.country, SUM(s.revenue) AS total_revenue, SUM(s.profit) AS total_profit FROM sales s JOIN stores st ON s.store_id = st.store_id GROUP BY st.country ORDER BY total_revenue DESC;
-- Find the top 10 customers based on total spending.
SELECT customer_id, COUNT(*) AS total_orders, SUM(quantity) AS total_quantity, SUM(revenue) AS total_spending FROM sales GROUP BY customer_id ORDER BY total_spending DESC LIMIT 10;

--   INSIGHTS
--  Product Performance: Identify the best-selling and highest-revenue chocolate products.
--  Brand Analysis: Compare different brands based on total sales and profit.
--  Country-wise Sales: Find which countries generate the highest revenue.
--  Store Performance: Identify the top-performing stores based on revenue and profit.
--  Monthly Sales Trends: Analyse monthly sales patterns and identify high-performing months.
--  Profitability Analysis: Compare revenue, cost, and profit to understand business performance

