## Step-by-Step Project Flow (Why Each Step Matters)

* **Step 1: Data Source (Synthetic Trading Dataset)**
  I started with a transaction-level CSV containing fields like Order ID, Product, Category, Region, and Revenue. A CSV acts as the source of truth and mimics how data is usually exported from real trading or order management systems before analysis begins. Without a proper data source, there is nothing to analyze or reproduce.

* **Step 2: Data Cleaning (SQL + Python)**
  Real-world data is rarely clean. I deliberately performed cleaning in both SQL and Python by handling null values, duplicates, negative quantities, and inconsistent text formats. This ensures that all KPIs and insights generated later are reliable and not affected by poor data quality.

* **Step 3: SQL Analysis**
  After cleaning, I used SQL to answer business questions directly from the database. I wrote queries using aggregations, joins, subqueries, and window functions like `RANK()` and `LAG()` to analyze top products, customer contribution, regional performance, and growth trends. This demonstrates strong SQL proficiency and an ability to derive insights at the data source itself.

* **Step 4: Python Processing (Pandas)**
  I then used Python and Pandas to perform similar transformations and create summary tables required for reporting. Using `groupby()` and aggregation functions, I generated category-wise, region-wise, and monthly summaries that could be directly consumed by the dashboard. This shows proficiency beyond a single tool and highlights data processing skills.

* **Step 5: KPI Generation**
  Instead of presenting raw transaction data, I defined business-relevant KPIs such as Total Revenue, Total Orders, Average Order Value, and Unique Customers. These KPIs provide a high-level view of business performance and allow stakeholders to quickly understand the health of the business.

* **Step 6: Dashboard Creation (Power BI)**
  I built an interactive dashboard with KPI cards, charts, and slicers so users can analyze data by region, category, and time period without needing technical assistance. The dashboard converts the analysis into a self-service reporting solution suitable for business leaders.

* **Step 7: Business Insights**
  Beyond building charts, I interpreted the numbers to identify meaningful patterns, such as high-performing regions, underperforming categories, growth spikes, and important customers. This step demonstrates analytical thinking and the ability to convert data into actionable insights.

* **Step 8: Recommendations**
  Finally, I converted insights into business recommendations. For example, if a few customers contribute a large percentage of revenue, I would recommend reviewing customer concentration risk. This closes the entire analytics cycle: Data → Analysis → Insights → Business Action.
