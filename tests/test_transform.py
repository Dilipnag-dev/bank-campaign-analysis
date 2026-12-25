"""Unit tests for the business rules. Run with:  pytest"""
import sys
from pathlib import Path

import pandas as pd

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
from transform import calls_band, clean_contacts, rebuild_year  # noqa: E402


def test_year_increases_when_month_goes_back():
    months = pd.Series(["may", "may", "nov", "dec", "mar", "apr", "nov", "mar"])
    assert list(rebuild_year(months, 2008)) == [2008, 2008, 2008, 2008, 2009, 2009, 2009, 2010]


def test_calls_band_caps_at_ten():
    assert list(calls_band(pd.Series([1, 9, 10, 56]))) == ["1", "9", "10+", "10+"]


def _raw(rows):
    cols = ["age", "job", "marital", "education", "default", "housing", "loan", "contact", "month",
            "day_of_week", "duration", "campaign", "pdays", "previous", "poutcome", "emp.var.rate",
            "cons.price.idx", "cons.conf.idx", "euribor3m", "nr.employed", "y"]
    return pd.DataFrame(rows, columns=cols)


ROW = [56, "admin.", "married", "basic.4y", "no", "no", "no", "telephone", "may", "mon", 261, 1, 999, 0,
       "nonexistent", 1.1, 93.994, -36.4, 4.857, 5191.0, "no"]


def test_duplicates_removed_and_labels_tidied():
    yes = ROW[:20] + ["yes"]
    yes[12] = 6
    yes[14] = "success"
    c = clean_contacts(_raw([ROW, ROW, yes]))
    assert len(c) == 2
    first = c.iloc[0]
    assert (first["job"], first["education"], first["channel"], first["age_band"]) == \
        ("Admin", "Basic (4 years)", "Landline", "55-59")
    assert pd.isna(first["days_since_previous"]) and first["previous_outcome"] == "New customer"
    second = c.iloc[1]
    assert (second["subscribed"], second["days_since_previous"], second["previous_outcome"]) == \
        (1, 6, "Said yes before")
