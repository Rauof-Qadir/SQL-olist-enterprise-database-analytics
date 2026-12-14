
import pandas as pd

df = pd.read_csv(
    "data/raw/olist_order_reviews_dataset.csv"
)

# 1. Review ID groups
review_groups = (
    df.groupby("review_id")
    .agg(
        rows=("order_id", "size"),
        unique_orders=("order_id", "nunique"),
        unique_scores=("review_score", "nunique")
    )
    .reset_index()
)

duplicate_reviews = review_groups[
    review_groups["rows"] > 1
]

print("DUPLICATE REVIEW GROUPS:",
      len(duplicate_reviews))

print("\nREVIEW GROUP PATTERNS:")
print(
    duplicate_reviews.groupby(
        ["rows", "unique_orders", "unique_scores"]
    ).size()
)

# 2. Order ID groups
order_groups = (
    df.groupby("order_id")
    .agg(
        rows=("review_id", "size"),
        unique_reviews=("review_id", "nunique"),
        unique_scores=("review_score", "nunique")
    )
    .reset_index()
)

duplicate_orders = order_groups[
    order_groups["rows"] > 1
]

print("\nDUPLICATE ORDER GROUPS:",
      len(duplicate_orders))

print("\nORDER GROUP PATTERNS:")
print(
    duplicate_orders.groupby(
        ["rows", "unique_reviews", "unique_scores"]
    ).size()
)

# 3. Exact duplicate review records
print("\nEXACT DUPLICATE ROWS:")
print(df.duplicated().sum())

# 4. Review ID with conflicting scores
conflicts = duplicate_reviews[
    duplicate_reviews["unique_scores"] > 1
]

print("\nREVIEW IDS WITH CONFLICTING SCORES:")
print(conflicts.to_string(index=False))
