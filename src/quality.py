"""Data-quality gate. The pipeline stops if any rule fails."""
import pandas as pd


def run_checks(t: dict[str, pd.DataFrame], raw: pd.DataFrame) -> pd.DataFrame:
    c, m = t["contacts"], t["months"]
    rules = [
        ("contact_id is unique", c["contact_id"].duplicated().sum()),
        ("contacts = unique source rows", abs(len(c) - len(raw.drop_duplicates()))),
        ("subscribed is 0 or 1", (~c["subscribed"].isin([0, 1])).sum()),
        ("at least one call per contact", (c["calls_this_campaign"] < 1).sum()),
        ("age between 17 and 120", (~c["age"].between(17, 120)).sum()),
        ("every contact has an age band", c["age_band"].isin(["nan", ""]).sum()),
        ("channel is Mobile or Landline", (~c["channel"].isin(["Mobile", "Landline"])).sum()),
        ("previous outcome is known", c["previous_outcome"].isna().sum()),
        ("months run from May 2008 to Nov 2010",
         int(not (c["month_start"].min() == pd.Timestamp("2008-05-01")
                  and c["month_start"].max() == pd.Timestamp("2010-11-01")))),
        ("every contact month has economic data", (~c["month_start"].isin(m["month_start"])).sum()),
        ("one row per month", m["month_start"].duplicated().sum()),
    ]
    report = pd.DataFrame(rules, columns=["rule", "failed_rows"])
    report["result"] = report["failed_rows"].map(lambda n: "PASS" if n == 0 else "FAIL")
    return report
