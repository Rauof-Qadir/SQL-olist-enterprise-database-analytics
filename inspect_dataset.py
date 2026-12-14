
import pandas as pd
from pathlib import Path

data_folder = Path("data/raw")

for file in sorted(data_folder.glob("*.csv")):
    df = pd.read_csv(file, nrows=5)

    print("\n" + "=" * 70)
    print("FILE:", file.name)
    print("COLUMNS:", len(df.columns))
    print("COLUMN NAMES:")

    for column in df.columns:
        print("-", column)

    print("\nSAMPLE DATA:")
    print(df.head(3).to_string(index=False))
