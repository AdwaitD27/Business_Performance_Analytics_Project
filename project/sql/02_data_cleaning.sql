USE business_performance_db;

-- 1. data checks 
SELECT
    SUM(Quantity IS NULL)        AS null_quantity,
    SUM(UnitPrice IS NULL)       AS null_unitprice,
    SUM(Region IS NULL)          AS null_region,
    SUM(PaymentMethod IS NULL)   AS null_payment,
    SUM(Quantity < 0)            AS negative_quantity,
    SUM(Revenue = 0)             AS zero_revenue
FROM transactions_raw;

-- 2. finding duplicate orderids (same transaction loaded twice)
SELECT OrderID, COUNT(*) AS cnt
FROM transactions_raw
GROUP BY OrderID
HAVING COUNT(*) > 1;

-- 3. cleaning the table / building new one!
DROP TABLE IF EXISTS transactions_clean;
CREATE TABLE transactions_clean AS
SELECT
    OrderID,
    STR_TO_DATE(OrderDate, '%Y-%m-%d')                          AS OrderDate,
    CustomerID,
    Product,
    Category,
    ABS(Quantity)                                                AS Quantity,
    UnitPrice,
    ROUND(ABS(Quantity) * UnitPrice, 2)                          AS Revenue,
    INITCAP_REGION.RegionClean                                  AS Region,
    PaymentMethod
FROM (
    SELECT *,
           UPPER(TRIM(Region)) AS RegionClean
    FROM transactions_raw
) AS INITCAP_REGION
WHERE Quantity IS NOT NULL
  AND UnitPrice IS NOT NULL
  AND Region IS NOT NULL
  AND PaymentMethod IS NOT NULL
  AND OrderID IS NOT NULL;

-- 4. removing dup order ids and keeping only first occurence of each // demonstrating window functions!
SET SQL_SAFE_UPDATES = 0;

DELETE FROM transactions_clean
WHERE OrderID IN (
    SELECT OrderID FROM (
        SELECT OrderID,
               ROW_NUMBER() OVER (PARTITION BY OrderID ORDER BY OrderDate) AS rn
        FROM transactions_clean
    ) ranked
    WHERE rn > 1
);

-- 5. checks after data cleaning!
SELECT COUNT(*) AS clean_row_count,
       SUM(Revenue = 0) AS zero_revenue_remaining,
       SUM(Quantity < 0) AS negative_qty_remaining
FROM transactions_clean;

-- 6. adding a pk for the table and indexing.....
ALTER TABLE transactions_clean
    ADD PRIMARY KEY (OrderID),
    ADD INDEX idx_orderdate (OrderDate),
    ADD INDEX idx_region (Region),
    ADD INDEX idx_category (Category);
