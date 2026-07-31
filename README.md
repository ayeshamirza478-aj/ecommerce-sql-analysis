# E-commerce Sales & Customer Performance Analysis
![E-commerce Dashboard](Ecommerce_dashboard_screenshot.png)

## 📊 Project Overview
This project analyzes Brazilian e-commerce transaction data using SQL Server to uncover revenue trends, product category performance, geographic sales distribution, and operational bottlenecks. The goal is to translate raw transactional data into actionable business strategies.

## 🛠️ Tools & Skills Used
* **Database:** SQL Server (SSMS)
* **Skills:** Data Cleaning, CTEs, Window Functions (LAG), JOINS, Aggregate Functions, Business Intelligence

## 🧹 Data Cleaning & Preparation
Raw data was scattered across 6 different tables with inconsistent formatting. A consolidated view (`sales_fct`) was created with the following cleaning steps:
* **Data Type Conversion:** Used `TRY_CAST` to convert messy timestamps into clean `DATE` formats.
* **Handling Missing Data:** Used `COALESCE` to translate Portuguese category names to English, falling back to Portuguese if the translation was missing.
* **Feature Engineering:** Created an `order_month` column using `DATEFROMPARTS` for monthly trend analysis. Calculated `total_item_value` (Price + Freight). 
* **Business Logic:** Created a `delayed_flag` using `CASE WHEN` to identify orders delivered later than the estimated date.
* **Filtering:** Isolated only `delivered` orders to ensure accurate revenue calculations.

## 🔍 Key Business Insights

1. **Revenue & Scale:** The business generated **$20.3M** in revenue across ~96K delivered orders, with an Average Order Value (AOV) of ~$160.
2. **Seasonality:** Revenue peaks heavily in **November**, indicating strong Black Friday promotional impact. Business should increase inventory and marketing spend in Q4.
3. **Category Performance:** **bed_bath_table** is the top revenue-driving category. Marketing budgets should prioritize home goods.
4. **Geographic Concentration:** **SP (São Paulo)** dominates in total revenue and order volume, highlighting it as the primary market for localized promotions and premium delivery options.
5. **Logistics Bottleneck:** **10.41% of orders are delayed** (delivered past the estimated date). This is a significant operational risk that requires supply chain review.
6. **Retention Risk:** The repeat customer rate is very low (most customers buy only once). The business needs a loyalty program or post-purchase email campaigns to drive repeat purchases.

## 💡 Strategic Recommendations
* **Operations:** Investigate the 10.4% delay rate by state and seller to identify specific bottlenecks in the supply chain.
* **Marketing:** Shift ad spend towards November and the bed_bath_table category for maximum ROI.
* **Customer Success:** Implement a retention strategy for one-time buyers, as the current business model relies heavily on new customer acquisition rather than repeat business.

## 📂 Repository Structure
* `01_database_setup.sql` - Table creation and data import steps.
* `02_data_cleaning_view.sql` - Creation of the `sales_fct` view.
* `03_kpi_analysis.sql` - Queries for overall KPIs, trends, and growth.
* `04_category_geo_analysis.sql` - Queries for category and state performance.
* `05_customer_ops_analysis.sql` - Queries for repeat customers and delayed orders.
