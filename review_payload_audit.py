
import pandas as pd

df = pd.read_csv(
    "data/raw/olist_order_reviews_dataset.csv"
)

payload_columns = [
    "review_score",
    "review_comment_title",
    "review_comment_message",
    "review_creation_date",
    "review_answer_timestamp"
]

# Same review_id: compare all fields except order_id
review_groups = (
    df.groupby("review_id")
    .agg(
        rows=("order_id", "size"),
        unique_orders=("order_id", "nunique"),
        payload_variants=(
            payload_columns[0],
            "nunique"
        )
    )
)

# Count distinct complete payloads per review_id
payload_counts = (
    df.groupby("review_id")[payload_columns]
    .apply(lambda x: len(x.drop_duplicates()))
)

review_groups["payload_variants"] = payload_counts

multi_order = review_groups[
    review_groups["unique_orders"] > 1
]

print("\n=== SAME REVIEW ID: PAYLOAD COMPARISON ===")
print("Multi-order review IDs:", len(multi_order))
print(
    "Groups with identical payload:",
    (multi_order["payload_variants"] == 1).sum()
)
print(
    "Groups with different payload:",
    (multi_order["payload_variants"] > 1).sum()
)

print("\n=== PAYLOAD VARIANT DISTRIBUTION ===")
print(multi_order["payload_variants"].value_counts().sort_index())

# Same order: count distinct review payloads
order_payloads = (
    df.groupby("order_id")[payload_columns]
    .apply(lambda x: len(x.drop_duplicates()))
)

multi_review_orders = (
    df.groupby("order_id")["review_id"]
    .nunique()
)

multi_review_orders = multi_review_orders[
    multi_review_orders > 1
]

print("\n=== SAME ORDER: REVIEW COMPARISON ===")
print("Orders with multiple review IDs:", len(multi_review_orders))
print(
    "Orders with identical payloads:",
    (order_payloads.loc[multi_review_orders.index] == 1).sum()
)
print(
    "Orders with different payloads:",
    (order_payloads.loc[multi_review_orders.index] > 1).sum()
)
