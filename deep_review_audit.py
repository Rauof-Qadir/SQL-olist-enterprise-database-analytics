
import pandas as pd

reviews = pd.read_csv(
    "data/raw/olist_order_reviews_dataset.csv"
)

orders = pd.read_csv(
    "data/raw/olist_orders_dataset.csv"
)

# Convert date columns for easier comparison
date_columns = [
    "review_creation_date",
    "review_answer_timestamp"
]

for col in date_columns:
    reviews[col] = pd.to_datetime(
        reviews[col], errors="coerce"
    )

print("\n========== REVIEW ID INVESTIGATION ==========")

# Find review IDs connected to multiple orders
bad_review_ids = (
    reviews.groupby("review_id")["order_id"]
    .nunique()
)

bad_review_ids = bad_review_ids[
    bad_review_ids > 1
].index[:5]

for review_id in bad_review_ids:
    print(f"\nREVIEW ID: {review_id}")

    records = reviews[
        reviews["review_id"] == review_id
    ].sort_values("order_id")

    print(
        records.to_string(index=False)
    )

print("\n========== ORDER ID INVESTIGATION ==========")

# Find orders connected to multiple review IDs
bad_order_ids = (
    reviews.groupby("order_id")["review_id"]
    .nunique()
)

bad_order_ids = bad_order_ids[
    bad_order_ids > 1
].index[:5]

for order_id in bad_order_ids:
    print(f"\nORDER ID: {order_id}")

    records = reviews[
        reviews["order_id"] == order_id
    ].sort_values("review_id")

    print(
        records.to_string(index=False)
    )

print("\n========== ORDER STATUS CROSS-CHECK ==========")

# Check the order status for the investigated orders
investigated_orders = reviews[
    reviews["order_id"].isin(bad_order_ids)
][["order_id"]].drop_duplicates()

result = investigated_orders.merge(
    orders[[
        "order_id",
        "order_status",
        "order_purchase_timestamp",
        "order_delivered_customer_date"
    ]],
    on="order_id",
    how="left",
    indicator=True
)

print(result.to_string(index=False))

print("\n========== REFERENTIAL INTEGRITY ==========")

review_order_ids = set(reviews["order_id"].dropna())
valid_order_ids = set(orders["order_id"].dropna())

orphan_orders = review_order_ids - valid_order_ids

print("Review order IDs:", len(review_order_ids))
print("Orders table IDs:", len(valid_order_ids))
print("Review records referencing missing orders:",
      len(orphan_orders))
