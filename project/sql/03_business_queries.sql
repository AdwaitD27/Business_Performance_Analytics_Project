USE business_performance_db;

-- Q1. top 10 selling produts by tot-revenue 
SELECT Product, SUM(Revenue) AS total_revenue, SUM(Quantity) AS total_units
FROM transactions_clean
GROUP BY Product
ORDER BY total_revenue DESC
LIMIT 10;

-- Q2. top 10 customers by tot-revenue
SELECT CustomerID, SUM(Revenue) AS total_revenue, COUNT(*) AS total_orders
FROM transactions_clean
GROUP BY CustomerID
ORDER BY total_revenue DESC
LIMIT 10;

-- Q3. monthly revenue pattern observed / trend (DATE_FORMAT + GROUP BY)
SELECT DATE_FORMAT(OrderDate, '%Y-%m') AS month, SUM(Revenue) AS monthly_revenue
FROM transactions_clean
GROUP BY month
ORDER BY month;

-- Q4. catg-wise (grouping) performance --> revenue, orders, avg order value
SELECT Category,
       SUM(Revenue) AS total_revenue,
       COUNT(*) AS order_count,
       ROUND(AVG(Revenue), 2) AS avg_order_value
FROM transactions_clean
GROUP BY Category
ORDER BY total_revenue DESC;

-- Q5. region-wise revenue contribution
SELECT Region, SUM(Revenue) AS total_revenue,
       ROUND(100 * SUM(Revenue) / (SELECT SUM(Revenue) FROM transactions_clean), 2) AS pct_of_total
FROM transactions_clean
GROUP BY Region
ORDER BY total_revenue DESC;

-- Q6. avg order value // min revenue (smallest order) // max revenue (largest order) // 
SELECT ROUND(AVG(Revenue), 2) AS avg_order_value,
       MIN(Revenue) AS smallest_order,
       MAX(Revenue) AS largest_order
FROM transactions_clean;

-- Q7. categories/regions that only qualify above a certain revenue (problem stmt involving 'having')
SELECT Category, Region, SUM(Revenue) AS revenue
FROM transactions_clean
GROUP BY Category, Region
HAVING SUM(Revenue) > 500000
ORDER BY revenue DESC;

-- Q8. highest growth month 
SELECT month, monthly_revenue,
       prev_month_revenue,
       ROUND(100 * (monthly_revenue - prev_month_revenue) / prev_month_revenue, 2) AS pct_growth
FROM (
    SELECT month, monthly_revenue,
           LAG(monthly_revenue) OVER (ORDER BY month) AS prev_month_revenue
    FROM (
        SELECT DATE_FORMAT(OrderDate, '%Y-%m') AS month, SUM(Revenue) AS monthly_revenue
        FROM transactions_clean
        GROUP BY month
    ) monthly
) growth
WHERE prev_month_revenue IS NOT NULL
ORDER BY pct_growth DESC
LIMIT 5;

-- window functions!
-- Q9. Customer ranking by revenue — RANK(), DENSE_RANK(), ROW_NUMBER() side by side
SELECT CustomerID,
       SUM(Revenue) AS total_revenue,
       ROW_NUMBER() OVER (ORDER BY SUM(Revenue) DESC) AS row_num,
       RANK()       OVER (ORDER BY SUM(Revenue) DESC) AS rank_with_gaps,
       DENSE_RANK() OVER (ORDER BY SUM(Revenue) DESC) AS dense_rank_no_gaps
FROM transactions_clean
GROUP BY CustomerID
ORDER BY total_revenue DESC
LIMIT 15;

--  case statement
-- Q10: group or bucket every order into certain tier or category!
SELECT OrderID, Revenue,
       CASE
           WHEN Revenue >= 500000 THEN 'Large Deal'
           WHEN Revenue >= 100000 THEN 'Mid-size Deal'
           ELSE 'Small Deal'
       END AS deal_tier
FROM transactions_clean
ORDER BY Revenue DESC
LIMIT 20;

-- Q11. revenue contribution by deal catg (case stmt + group by)
SELECT
    CASE
        WHEN Revenue >= 500000 THEN 'Large Deal'
        WHEN Revenue >= 100000 THEN 'Mid-size Deal'
        ELSE 'Small Deal'
    END AS deal_tier,
    COUNT(*) AS num_orders,
    SUM(Revenue) AS total_revenue
FROM transactions_clean
GROUP BY deal_tier
ORDER BY total_revenue DESC;

-- window fn
-- Q12. top product per region (window function partitioned by region)
SELECT Region, Product, total_revenue, rnk
FROM (
    SELECT Region, Product, SUM(Revenue) AS total_revenue,
           RANK() OVER (PARTITION BY Region ORDER BY SUM(Revenue) DESC) AS rnk
    FROM transactions_clean
    GROUP BY Region, Product
) ranked
WHERE rnk = 1;

-- subquery
-- Q13. Customers who placed orders ABOVE the overall average order value (subquery in WHERE)
SELECT OrderID, CustomerID, Revenue
FROM transactions_clean
WHERE Revenue > (SELECT AVG(Revenue) FROM transactions_clean)
ORDER BY Revenue DESC
LIMIT 15;

-- Q14. year over year comparison [date functions (YEAR, MONTH)]
SELECT YEAR(OrderDate) AS yr, MONTH(OrderDate) AS mth, SUM(Revenue) AS revenue
FROM transactions_clean
GROUP BY yr, mth
ORDER BY yr, mth;

