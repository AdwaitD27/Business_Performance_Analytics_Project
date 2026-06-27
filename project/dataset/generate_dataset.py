import pandas as pd
import numpy as np
import random
from datetime import datetime, timedelta

random.seed(42)
np.random.seed(42)

N_ROWS = 2000

# ---- Reference data (finance/trading themed) ----------------------------
categories_products = {
    "Equities": ["Equity Index Futures", "Single Stock Futures", "ETF Block Trade", "Equity Options"],
    "Fixed Income": ["Govt Bond - 10Y", "Corporate Bond", "Treasury Bill", "Municipal Bond"],
    "FX": ["USD/JPY Spot", "EUR/USD Spot", "GBP/USD Forward", "FX Swap"],
    "Derivatives": ["Interest Rate Swap", "Credit Default Swap", "Equity Swap", "Total Return Swap"],
    "Commodities": ["Gold Futures", "Crude Oil Futures", "Silver Futures", "Natural Gas Futures"],
}

regions = ["APAC", "EMEA", "Americas", "India", "Japan"]
payment_methods = ["Wire Transfer", "SWIFT", "ACH", "Internal Transfer"]

start_date = datetime(2023, 1, 1)
end_date = datetime(2025, 12, 31)
date_range_days = (end_date - start_date).days

rows = []
for i in range(1, N_ROWS + 1):
    order_id = f"TRX{100000 + i}"
    order_date = start_date + timedelta(days=random.randint(0, date_range_days))
    customer_id = f"CL{random.randint(1000, 1150)}"  # ~150 unique clients -> repeat customers
    category = random.choice(list(categories_products.keys()))
    product = random.choice(categories_products[category])
    quantity = random.randint(1, 500)          # lots/contracts/units
    unit_price = round(random.uniform(50, 5000), 2)
    revenue = round(quantity * unit_price, 2)
    region = random.choice(regions)
    payment_method = random.choice(payment_methods)

    rows.append([order_id, order_date.strftime("%Y-%m-%d"), customer_id, product,
                 category, quantity, unit_price, revenue, region, payment_method])

df = pd.DataFrame(rows, columns=[
    "OrderID", "OrderDate", "CustomerID", "Product", "Category",
    "Quantity", "UnitPrice", "Revenue", "Region", "PaymentMethod"
])

# ---- Inject realistic data quality issues --------------------------------

# 1. Nulls in Quantity, UnitPrice, Region, PaymentMethod (~3% each)
for col in ["Quantity", "UnitPrice", "Region", "PaymentMethod"]:
    null_idx = df.sample(frac=0.03, random_state=1).index
    df.loc[null_idx, col] = np.nan

# 2. Wrong Revenue values for ~2% of rows (Quantity*UnitPrice mismatch) -> needs recompute
mismatch_idx = df.sample(frac=0.02, random_state=2).index
df.loc[mismatch_idx, "Revenue"] = df.loc[mismatch_idx, "Revenue"] * 0  # zeroed out, needs fixing

# 3. Negative Quantity (data entry errors) for ~1%
neg_idx = df.sample(frac=0.01, random_state=3).index
df.loc[neg_idx, "Quantity"] = -df.loc[neg_idx, "Quantity"].abs()

# 4. Inconsistent casing/whitespace in Region and PaymentMethod (~2%)
case_idx = df.sample(frac=0.02, random_state=4).index
df.loc[case_idx, "Region"] = df.loc[case_idx, "Region"].astype(str).str.lower() + "  "

# 5. Duplicate rows (~1.5%)
dupes = df.sample(frac=0.015, random_state=5)
df = pd.concat([df, dupes], ignore_index=True)

# 6. Shuffle rows so duplicates aren't all at the bottom (more realistic)
df = df.sample(frac=1, random_state=6).reset_index(drop=True)

df.to_csv("/home/claude/project/dataset/business_performance_data.csv", index=False)
print(f"Generated {len(df)} rows -> business_performance_data.csv")
print(df.isnull().sum())
