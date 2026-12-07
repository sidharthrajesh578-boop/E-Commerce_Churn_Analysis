# E-Commerce_Churn_Analysis
1. Objective

This project analyses customer churn in an e-commerce business using SQL. The aim is to find which customer attributes are linked to churn, such as tenure, payment mode, satisfaction, complaints and distance from the warehouse. The findings can then support targeted retention strategies.

2. Dataset

The dataset has 5,630 customer records in the table customer_churn (database ecomm), with 20 attributes. They include tenure, preferred login device, city tier, warehouse distance, payment mode, gender, hours spent on the app, devices registered, preferred order category, satisfaction score, marital status, complaints, order amount hike, coupons used, order count, days since last order and cashback amount.

3. Data Cleaning
Missing values (mean, rounded): WarehouseToHome (16), HourSpendOnApp (3), OrderAmountHikeFromlastYear (16) and DaySinceLastOrder (5).
Missing values (mode): Tenure (1), CouponUsed (1) and OrderCount (2).
Outliers: 2 rows with WarehouseToHome above 100 were deleted, leaving 5,628 rows.
Inconsistencies:
"Phone" in PreferredLoginDevice and "Mobile" in the order category were changed to "Mobile Phone".
"COD" was changed to "Cash on Delivery" and "CC" to "Credit Card".
4. Data Transformation
Renamed PreferedOrderCat to PreferredOrderCat and HourSpendOnApp to HoursSpentOnApp.
Created ComplaintReceived (Yes/No) from Complain, and ChurnStatus (Churned/Active) from Churn.
Dropped the original Churn and Complain columns.
5. Key Findings
Area	Result
Churned vs active	948 churned, 4,680 active (about 16.8% churn rate)
Churned customers	Average tenure of about 3.2 months, with a total cashback of 152,030
Complaints	About 53.6% of churned customers had complained
Laptop & Accessory churn	City Tier 3 had the most churned customers (150)
Payment mode (active)	Debit Card is the most preferred (1,956 customers)
Single, mobile phone preference	Total order amount hike of 12,177
UPI users	Average of about 3.7 registered devices
Largest city tier	Tier 1, with 3,666 customers
Coupon usage	Male customers used more coupons (5,629 vs 4,034 for female)
Credit card, top satisfaction score	1,122 total orders
Satisfaction after complaint	Average score of about 3.0
Highest average cashback	Others (about 304), Grocery (about 266), Fashion (about 210)
Tenure and orders	Credit Card, Debit Card and E wallet users have an average tenure of about 10 months, with over 500 orders each
Distance and churn	Churn is higher for far customers (about 21%) than for close (about 13.5%) or moderate (about 14.3%) ones
Married, Tier-1 customers	576 have an order count above the overall average
Returns	3 of the 8 returned customers are both churned and complained
6. Insights and Recommendations
Complaints matter. More than half of churned customers had complained, so faster complaint resolution and follow-up could reduce churn.
New customers are at risk. Churned customers had a short average tenure, which points to a need for stronger onboarding and early-stage offers.
Distance is linked to churn. Customers far from the warehouse churn more, so improving delivery speed and reliability in those areas may help.
Tier 3 laptop buyers need attention. They are the largest group of churned Laptop & Accessory customers.
Target the right customers. Married, Tier-1 customers with above-average orders (576) are a good group for loyalty programmes.
