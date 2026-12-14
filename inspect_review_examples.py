
import pandas as pd

df = pd.read_csv(
    "data/raw/olist_order_reviews_dataset.csv"
)

# Same review ID linked to multiple orders
review_anomalies = (
    df.groupby("review_id")
    .filter(lambda x: x["order_id"].nunique() > 1)
)

print("\n=== SAME REVIEW ID, MULTIPLE ORDERS ===")
print(
    review_anomalies[
        ["review_id", "order_id", "review_score"]
    ].head(15).to_string(index=False)
)

# Same order linked to multiple review IDs
order_anomalies = (
    df.groupby("order_id")
    .filter(lambda x: x["review_id"].nunique() > 1)
)

print("\n=== SAME ORDER, MULTIPLE REVIEW IDS ===")
print(
    order_anomalies[
        ["order_id", "review_id", "review_score"]
    ].head(15).to_string(index=False)
)
