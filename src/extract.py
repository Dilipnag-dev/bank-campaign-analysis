"""EXTRACT: read the raw bank campaign file and confirm it is complete."""
import pandas as pd

from config import EXPECTED_ROWS, RAW_FILE

COLUMNS = ["age", "job", "marital", "education", "default", "housing", "loan", "contact", "month",
           "day_of_week", "duration", "campaign", "pdays", "previous", "poutcome", "emp.var.rate",
           "cons.price.idx", "cons.conf.idx", "euribor3m", "nr.employed", "y"]


def read_raw() -> pd.DataFrame:
    df = pd.read_csv(RAW_FILE, sep=";")
    if list(df.columns) != COLUMNS:
        raise ValueError(f"Unexpected columns: {list(df.columns)}")
    if len(df) != EXPECTED_ROWS:
        raise ValueError(f"Expected {EXPECTED_ROWS:,} rows, found {len(df):,}")
    return df
