import pandas as pd

df = pd.read_csv("business_performance_data_clean.csv")

# ---- Headline KPIs (used as Power BI KPI cards) --------------------------
total_revenue = df["Revenue"].sum()
total_orders = df["OrderID"].nunique()
avg_order_value = round(df["Revenue"].mean(), 2)
unique_customers = df["CustomerID"].nunique()

print("=== HEADLINE KPIs ===")
print(f"Total Revenue        : {total_revenue:,.2f}")
print(f"Total Orders         : {total_orders}")
print(f"Average Order Value  : {avg_order_value:,.2f}")
print(f"Unique Customers     : {unique_customers}")

kpi_summary = pd.DataFrame([{
    "TotalRevenue": total_revenue,
    "TotalOrders": total_orders,
    "AvgOrderValue": avg_order_value,
    "UniqueCustomers": unique_customers
}])
kpi_summary.to_csv("../dataset/kpi_summary.csv", index=False)

# ---- Category-wise performance -------------------------------------------
category_summary = (
    df.groupby("Category")["Revenue"]
    .agg(TotalRevenue="sum", OrderCount="count", AvgRevenue="mean")
    .sort_values("TotalRevenue", ascending=False)
    .reset_index()
)
category_summary.to_csv("../dataset/category_summary.csv", index=False)

# ---- Region-wise performance ----------------------------------------------
region_summary = (
    df.groupby("Region")["Revenue"]
    .sum()
    .sort_values(ascending=False)
    .reset_index()
    .rename(columns={"Revenue": "TotalRevenue"})
)
region_summary.to_csv("../dataset/region_summary.csv", index=False)

# ---- Monthly revenue trend --------------------------------------------------
monthly_trend = (
    df.groupby("OrderMonth")["Revenue"]
    .sum()
    .reset_index()
    .rename(columns={"Revenue": "MonthlyRevenue"})
    .sort_values("OrderMonth")
)
monthly_trend.to_csv("../dataset/monthly_trend.csv", index=False)

# ---- Top 10 customers by revenue -------------------------------------------
top_customers = (
    df.groupby("CustomerID")["Revenue"]
    .sum()
    .sort_values(ascending=False)
    .head(10)
    .reset_index()
    .rename(columns={"Revenue": "TotalRevenue"})
)
top_customers.to_csv("../dataset/top_customers.csv", index=False)

# ---- Top 10 products by revenue --------------------------------------------
top_products = (
    df.groupby("Product")["Revenue"]
    .sum()
    .sort_values(ascending=False)
    .head(10)
    .reset_index()
    .rename(columns={"Revenue": "TotalRevenue"})
)
top_products.to_csv("../dataset/top_products.csv", index=False)

print("\nAll summary tables exported to /dataset folder:")
print(" - kpi_summary.csv")
print(" - category_summary.csv")
print(" - region_summary.csv")
print(" - monthly_trend.csv")
print(" - top_customers.csv")
print(" - top_products.csv")
