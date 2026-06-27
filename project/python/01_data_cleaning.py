import pandas as pd

# 1. Read the CSV
df = pd.read_csv("../dataset/business_performance_data.csv")
print("Initial shape:", df.shape)

# 2. Check null values
print("\nNull values per column:")
print(df.isnull().sum())

# 3. Drop rows with nulls in critical columns (Quantity, UnitPrice, Region, PaymentMethod)
df = df.dropna(subset=["Quantity", "UnitPrice", "Region", "PaymentMethod"])

# 4. Fix negative Quantity (data entry errors -> take absolute value)
df["Quantity"] = df["Quantity"].abs()

# 5. Standardize Region text (remove whitespace, fix casing)
df["Region"] = df["Region"].str.strip().str.upper()

# 6. Recompute Revenue (don't trust the raw column — recalculate it)
df["Revenue"] = (df["Quantity"] * df["UnitPrice"]).round(2)

# 7. Remove duplicate OrderIDs, keep first occurrence
df = df.drop_duplicates(subset=["OrderID"], keep="first")

# 8. Convert OrderDate to a real datetime column
df["OrderDate"] = pd.to_datetime(df["OrderDate"])

# 9. Create new helper columns for later analysis
df["OrderMonth"] = df["OrderDate"].dt.to_period("M").astype(str)
df["OrderYear"] = df["OrderDate"].dt.year

df["DealTier"] = df["Revenue"].apply(
    lambda x: "Large Deal" if x >= 500000 else ("Mid-size Deal" if x >= 100000 else "Small Deal")
)

# 10. Final check
print("\nFinal shape after cleaning:", df.shape)
print("Remaining nulls:", df.isnull().sum().sum())

# 11. Export the cleaned data for Python analysis + Power BI
df.to_csv("../dataset/business_performance_data_clean.csv", index=False)
print("\nSaved cleaned file -> business_performance_data_clean.csv")
