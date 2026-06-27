CREATE DATABASE IF NOT EXISTS business_performance_db;
USE business_performance_db;

DROP TABLE IF EXISTS transactions_raw;

CREATE TABLE transactions_raw (
    OrderID         VARCHAR(20),
    OrderDate       VARCHAR(20),   -- we keep this as VARCHAR currently and cast to date after cleaning
    CustomerID      VARCHAR(20),
    Product         VARCHAR(100),
    Category        VARCHAR(50),
    Quantity        DECIMAL(12,2),
    UnitPrice       DECIMAL(12,2),
    Revenue         DECIMAL(14,2),
    Region          VARCHAR(50),
    PaymentMethod   VARCHAR(50)
);

-- checking the row count 
SELECT COUNT(*) AS rows_loaded FROM transactions_raw;
