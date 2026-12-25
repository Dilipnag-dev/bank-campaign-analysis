"""TRANSFORM: clean the raw file into tables ready for SQL Server."""
import numpy as np
import pandas as pd

from config import FIRST_YEAR

MONTHS = ["jan", "feb", "mar", "apr", "may", "jun", "jul", "aug", "sep", "oct", "nov", "dec"]
DAYS = {"mon": "Monday", "tue": "Tuesday", "wed": "Wednesday", "thu": "Thursday", "fri": "Friday"}
JOBS = {"admin.": "Admin", "blue-collar": "Blue-collar", "self-employed": "Self-employed"}
EDUCATION = {"basic.4y": "Basic (4 years)", "basic.6y": "Basic (6 years)", "basic.9y": "Basic (9 years)",
             "high.school": "High school", "professional.course": "Professional course",
             "university.degree": "University degree", "illiterate": "Illiterate", "unknown": "Unknown"}
PREVIOUS = {"nonexistent": "New customer", "failure": "Said no before", "success": "Said yes before"}
AGE_BINS = [16, 24, 29, 34, 39, 44, 49, 54, 59, 64, 120]
AGE_LABELS = ["18-24", "25-29", "30-34", "35-39", "40-44", "45-49", "50-54", "55-59", "60-64", "65+"]


def rebuild_year(months: pd.Series, first_year: int = FIRST_YEAR) -> np.ndarray:
    """The file has month but no year. It is ordered by date, so a new year starts
    each time the month number goes down (for example Dec -> Mar)."""
    number = months.map({m: i for i, m in enumerate(MONTHS, 1)}).to_numpy()
    new_year = np.r_[0, (np.diff(number) < 0).astype(int)]
    return first_year + np.cumsum(new_year)


def calls_band(calls: pd.Series) -> pd.Series:
    return np.where(calls >= 10, "10+", calls.astype(str))


def tidy(value: pd.Series, mapping: dict | None = None) -> pd.Series:
    mapping = mapping or {}
    return value.map(lambda v: mapping.get(v, str(v).replace("-", " ").capitalize() if v != "unknown" else "Unknown"))


def clean_contacts(raw: pd.DataFrame) -> pd.DataFrame:
    df = raw.copy()
    df["contact_id"] = np.arange(1, len(df) + 1)            # position in the source file
    df["year"] = rebuild_year(df["month"])
    df["month_no"] = df["month"].map({m: i for i, m in enumerate(MONTHS, 1)})
    df = df.drop_duplicates(subset=[c for c in raw.columns]).copy()   # 12 exact duplicate rows
    return pd.DataFrame({
        "contact_id": df["contact_id"],
        "month_start": pd.to_datetime(dict(year=df["year"], month=df["month_no"], day=1)),
        "day_of_week": df["day_of_week"].map(DAYS),
        "age": df["age"],
        "age_band": pd.cut(df["age"], AGE_BINS, labels=AGE_LABELS).astype(str),
        "job": tidy(df["job"], JOBS),
        "marital": tidy(df["marital"]),
        "education": tidy(df["education"], EDUCATION),
        "credit_default": tidy(df["default"]),
        "housing_loan": tidy(df["housing"]),
        "personal_loan": tidy(df["loan"]),
        "channel": df["contact"].map({"cellular": "Mobile", "telephone": "Landline"}),
        "calls_this_campaign": df["campaign"],
        "calls_band": calls_band(df["campaign"]),
        "previous_outcome": df["poutcome"].map(PREVIOUS),
        "previous_contacts": df["previous"],
        "days_since_previous": df["pdays"].where(df["pdays"] != 999),   # 999 = never contacted
        "call_duration_sec": df["duration"],   # known only after the call: never used to explain a yes
        "subscribed": (df["y"] == "yes").astype(int),
        "euribor3m": df["euribor3m"], "emp_var_rate": df["emp.var.rate"],
        "cons_price_idx": df["cons.price.idx"], "cons_conf_idx": df["cons.conf.idx"],
        "nr_employed": df["nr.employed"],
    }).reset_index(drop=True)


def monthly_context(contacts: pd.DataFrame) -> pd.DataFrame:
    """One row per campaign month with the economic indicators (averaged)."""
    econ = ["euribor3m", "emp_var_rate", "cons_price_idx", "cons_conf_idx", "nr_employed"]
    return contacts.groupby("month_start", as_index=False)[econ].mean().round({c: 3 for c in econ})


def transform_all(raw: pd.DataFrame) -> dict[str, pd.DataFrame]:
    contacts = clean_contacts(raw)
    econ = ["euribor3m", "emp_var_rate", "cons_price_idx", "cons_conf_idx", "nr_employed"]
    return {"contacts": contacts.drop(columns=econ), "months": monthly_context(contacts)}
