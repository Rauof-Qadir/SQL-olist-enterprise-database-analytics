
import pandas as pd
from pathlib import Path

DATA = Path("data/raw")

def load(filename):
    return pd.read_csv(DATA / filename, dtype=str)

customers = load("olist_customers_dataset.csv")
orders = load("olist_orders_dataset.csv")
items = load("olist_order_items_dataset.csv")
payments = load("olist_order_payments_dataset.csv")
reviews = load("olist_order_reviews_dataset.csv")
products = load("olist_products_dataset.csv")
sellers = load("olist_sellers_dataset.csv")
geo = load("olist_geolocation_dataset.csv")
translations = load("product_category_name_translation.csv")


def audit_fk(child, child_col, parent, parent_col, relationship):
    child_values = set(child[child_col].dropna())
    parent_values = set(parent[parent_col].dropna())

    missing = child_values - parent_values

    print(f"\n{relationship}")
    print("Distinct child values:", len(child_values))
    print("Missing parent references:", len(missing))
    print("Status:", "PASS" if not missing else "FAIL")

    if missing:
        print("Examples:", list(missing)[:10])


print("\n========== FOREIGN KEY AUDIT ==========")

audit_fk(
    orders, "customer_id",
    customers, "customer_id",
    "Orders -> Customers"
)

audit_fk(
    items, "order_id",
    orders, "order_id",
    "Order Items -> Orders"
)

audit_fk(
    items, "product_id",
    products, "product_id",
    "Order Items -> Products"
)

audit_fk(
    items, "seller_id",
    sellers, "seller_id",
    "Order Items -> Sellers"
)

audit_fk(
    payments, "order_id",
    orders, "order_id",
    "Payments -> Orders"
)

audit_fk(
    reviews, "order_id",
    orders, "order_id",
    "Reviews -> Orders"
)

audit_fk(
    products, "product_category_name",
    translations, "product_category_name",
    "Products -> Category Translation"
)

audit_fk(
    customers, "customer_zip_code_prefix",
    geo, "geolocation_zip_code_prefix",
    "Customers -> Geolocation ZIP"
)

audit_fk(
    sellers, "seller_zip_code_prefix",
    geo, "geolocation_zip_code_prefix",
    "Sellers -> Geolocation ZIP"
)

print("\n========== AUDIT COMPLETED ==========")
