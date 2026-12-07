-- =====================================================================
-- E-Commerce Customer Churn Analysis (MySQL)
-- Module End Assignment 2
-- =====================================================================
-- BEFORE YOU START:
--   1. Run E-Commerce_Customer_churn_db.sql first (creates the ecomm
--      database and the customer_churn table with 5630 rows).
--   2. Then run PART 1 and PART 2 below ONLY ONCE. Running them a
--      second time gives errors. To reset, re-run the data file.
--   3. Run PART 1 and PART 2 with Ctrl+A then the Execute (lightning)
--      button. Run each PART 3 query on its own (Ctrl+Enter).
-- =====================================================================

USE ecomm;
SET SQL_SAFE_UPDATES = 0;

-- =====================================================================
-- PART 1: DATA CLEANING
-- =====================================================================

-- 1.1 Impute MEAN (rounded) for WarehouseToHome, HourSpendOnApp,
--     OrderAmountHikeFromlastYear, DaySinceLastOrder
--     (means: 16, 3, 16, 5)
SELECT ROUND(AVG(WarehouseToHome))             AS wh,
       ROUND(AVG(HourSpendOnApp))              AS hrs,
       ROUND(AVG(OrderAmountHikeFromlastYear)) AS hike,
       ROUND(AVG(DaySinceLastOrder))           AS days
FROM customer_churn;

UPDATE customer_churn SET WarehouseToHome             = 16 WHERE WarehouseToHome IS NULL;
UPDATE customer_churn SET HourSpendOnApp              = 3  WHERE HourSpendOnApp IS NULL;
UPDATE customer_churn SET OrderAmountHikeFromlastYear = 16 WHERE OrderAmountHikeFromlastYear IS NULL;
UPDATE customer_churn SET DaySinceLastOrder           = 5  WHERE DaySinceLastOrder IS NULL;

-- 1.2 Impute MODE for Tenure, CouponUsed, OrderCount (modes: 1, 1, 2)
SELECT Tenure, COUNT(*) FROM customer_churn WHERE Tenure IS NOT NULL
GROUP BY Tenure ORDER BY COUNT(*) DESC LIMIT 1;

SELECT CouponUsed, COUNT(*) FROM customer_churn WHERE CouponUsed IS NOT NULL
GROUP BY CouponUsed ORDER BY COUNT(*) DESC LIMIT 1;

SELECT OrderCount, COUNT(*) FROM customer_churn WHERE OrderCount IS NOT NULL
GROUP BY OrderCount ORDER BY COUNT(*) DESC LIMIT 1;

UPDATE customer_churn SET Tenure     = 1 WHERE Tenure     IS NULL;
UPDATE customer_churn SET CouponUsed = 1 WHERE CouponUsed IS NULL;
UPDATE customer_churn SET OrderCount = 2 WHERE OrderCount IS NULL;

-- 1.3 Handle outliers: delete rows where WarehouseToHome > 100 (2 rows)
DELETE FROM customer_churn WHERE WarehouseToHome > 100;

-- 1.4 Fix inconsistencies
UPDATE customer_churn SET PreferredLoginDevice = 'Mobile Phone'     WHERE PreferredLoginDevice = 'Phone';
UPDATE customer_churn SET PreferedOrderCat     = 'Mobile Phone'     WHERE PreferedOrderCat     = 'Mobile';
UPDATE customer_churn SET PreferredPaymentMode = 'Cash on Delivery' WHERE PreferredPaymentMode = 'COD';
UPDATE customer_churn SET PreferredPaymentMode = 'Credit Card'      WHERE PreferredPaymentMode = 'CC';

-- =====================================================================
-- PART 2: DATA TRANSFORMATION
-- =====================================================================

-- 2.1 Rename columns
ALTER TABLE customer_churn RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;
ALTER TABLE customer_churn RENAME COLUMN HourSpendOnApp   TO HoursSpentOnApp;

-- 2.2 Create new columns
ALTER TABLE customer_churn ADD COLUMN ComplaintReceived VARCHAR(3);
ALTER TABLE customer_churn ADD COLUMN ChurnStatus VARCHAR(10);

UPDATE customer_churn SET ComplaintReceived = CASE WHEN Complain = 1 THEN 'Yes' ELSE 'No' END;
UPDATE customer_churn SET ChurnStatus       = CASE WHEN Churn = 1    THEN 'Churned' ELSE 'Active' END;

-- 2.3 Drop old columns
ALTER TABLE customer_churn DROP COLUMN Churn;
ALTER TABLE customer_churn DROP COLUMN Complain;

-- Check (expect 5628 rows)
SELECT COUNT(*) FROM customer_churn;
SELECT * FROM customer_churn LIMIT 5;

-- =====================================================================
-- PART 3: DATA EXPLORATION AND ANALYSIS
-- =====================================================================

-- Q1. Count of churned and active customers
SELECT ChurnStatus, COUNT(*) AS Total
FROM customer_churn
GROUP BY ChurnStatus;

-- Q2. Average tenure and total cashback of churned customers
SELECT AVG(Tenure) AS AvgTenure, SUM(CashbackAmount) AS TotalCashback
FROM customer_churn
WHERE ChurnStatus = 'Churned';

-- Q3. Percentage of churned customers who complained
SELECT ROUND(SUM(ComplaintReceived = 'Yes') * 100 / COUNT(*), 2) AS Percentage
FROM customer_churn
WHERE ChurnStatus = 'Churned';

-- Q4. City tier with the most churned customers whose preferred
--     order category is Laptop & Accessory
SELECT CityTier, COUNT(*) AS Total
FROM customer_churn
WHERE ChurnStatus = 'Churned' AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY Total DESC
LIMIT 1;

-- Q5. Most preferred payment mode among active customers
SELECT PreferredPaymentMode, COUNT(*) AS Total
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY Total DESC
LIMIT 1;

-- Q6. Total order amount hike for single customers who prefer mobile phones
SELECT SUM(OrderAmountHikeFromlastYear) AS TotalHike
FROM customer_churn
WHERE MaritalStatus = 'Single' AND PreferredOrderCat = 'Mobile Phone';

-- Q7. Average number of devices registered for UPI users
SELECT AVG(NumberOfDeviceRegistered) AS AvgDevices
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';

-- Q8. City tier with the highest number of customers
SELECT CityTier, COUNT(*) AS Total
FROM customer_churn
GROUP BY CityTier
ORDER BY Total DESC
LIMIT 1;

-- Q9. Gender that used the highest number of coupons
SELECT Gender, SUM(CouponUsed) AS TotalCoupons
FROM customer_churn
GROUP BY Gender
ORDER BY TotalCoupons DESC
LIMIT 1;

-- Q10. Number of customers and maximum hours on the app per order category
SELECT PreferredOrderCat, COUNT(*) AS Customers, MAX(HoursSpentOnApp) AS MaxHours
FROM customer_churn
GROUP BY PreferredOrderCat;

-- Q11. Total order count for credit card customers with the maximum
--      satisfaction score
SELECT SUM(OrderCount) AS TotalOrders
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
  AND SatisfactionScore = (SELECT MAX(SatisfactionScore) FROM customer_churn);

-- Q12. Average satisfaction score of customers who complained
SELECT AVG(SatisfactionScore) AS AvgScore
FROM customer_churn
WHERE ComplaintReceived = 'Yes';

-- Q13. Preferred order categories of customers who used more than 5 coupons
SELECT DISTINCT PreferredOrderCat
FROM customer_churn
WHERE CouponUsed > 5;

-- Q14. Top 3 preferred order categories with the highest average cashback
SELECT PreferredOrderCat, AVG(CashbackAmount) AS AvgCashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY AvgCashback DESC
LIMIT 3;

-- Q15. Payment modes with average tenure of 10 months and more than 500 orders
--      (ROUND used because no mode has an average of exactly 10.000)
SELECT PreferredPaymentMode, AVG(Tenure) AS AvgTenure, SUM(OrderCount) AS TotalOrders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING ROUND(AVG(Tenure)) = 10 AND SUM(OrderCount) > 500;

-- Q16. Distance categories with churn status breakdown
SELECT
  CASE
    WHEN WarehouseToHome <= 5  THEN 'Very Close Distance'
    WHEN WarehouseToHome <= 10 THEN 'Close Distance'
    WHEN WarehouseToHome <= 15 THEN 'Moderate Distance'
    ELSE 'Far Distance'
  END AS DistanceCategory,
  ChurnStatus,
  COUNT(*) AS Total
FROM customer_churn
GROUP BY DistanceCategory, ChurnStatus
ORDER BY DistanceCategory;

-- Q17. Married customers in City Tier-1 with order count above the average
SELECT *
FROM customer_churn
WHERE MaritalStatus = 'Married'
  AND CityTier = 1
  AND OrderCount > (SELECT AVG(OrderCount) FROM customer_churn);

-- Q18a. Create customer_returns table and insert data
CREATE TABLE customer_returns (
    ReturnID     INT PRIMARY KEY,
    CustomerID   INT,
    ReturnDate   DATE,
    RefundAmount INT
);

INSERT INTO customer_returns VALUES
(1001, 50022, '2023-01-01', 2130),
(1002, 50316, '2023-01-23', 2000),
(1003, 51099, '2023-02-14', 2290),
(1004, 52321, '2023-03-08', 2510),
(1005, 52928, '2023-03-20', 3000),
(1006, 53749, '2023-04-17', 1740),
(1007, 54206, '2023-04-21', 3250),
(1008, 54838, '2023-04-30', 1990);

SELECT * FROM customer_returns;

-- Q18b. Return details with customer details for churned customers
--       who have made complaints
SELECT r.ReturnID, r.ReturnDate, r.RefundAmount, c.*
FROM customer_returns r
JOIN customer_churn c ON r.CustomerID = c.CustomerID
WHERE c.ChurnStatus = 'Churned'
  AND c.ComplaintReceived = 'Yes';