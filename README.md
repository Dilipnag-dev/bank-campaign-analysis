# Bank Telemarketing Campaign Analysis

**How can a bank get more term-deposit sign-ups from fewer calls?**

An end-to-end analysis of **41,176 customers** contacted in a Portuguese bank's phone campaigns (May 2008 to November 2010): Python data preparation, a SQL Server star schema, a 4-page Power BI report and an SSRS paginated report for the call-centre team.

## Power BI report
![Overview](docs/images/pbi_1_overview.png)
![Call strategy](docs/images/pbi_2_call_strategy.png)
![Who says yes](docs/images/pbi_3_who_says_yes.png)
![Campaign over time](docs/images/pbi_4_over_time.png)

## SSRS paginated report
Age bands open into jobs (drill-down), and the month and channel parameters filter the report.

![SSRS drill-down](docs/images/ssrs_1_drilldown.png)
![SSRS filtered](docs/images/ssrs_2_filtered.png)

## Key findings

| Finding | Evidence |
|---|---|
| Repeat calls lose value fast | Success falls from **13%** on the first call to **4%** after 10+ calls |
| A 3-call limit is the sweet spot | Stopping at 3 calls keeps **88%** of sign-ups and saves **27%** of calls |
| Past responders are the best leads | Customers who said yes before sign up again **65%** of the time, 5.8x the average |
| Calls went to the wrong ages | Ages 30-49 got **67%** of calls but succeed only **9%**; ages 65+ succeed **47%** |
| Mobile beats landline | **14.7%** vs **5.2%** success |
| The campaign changed completely | 2008: 27,682 customers at 4.8%. 2010: 2,058 customers at 52.1% |

![Call limit trade-off](docs/images/call_limit_tradeoff.png)

![Age: success vs calls](docs/images/age_success_vs_calls.png)

## Recommendations
1. **Stop after 3 calls** and use the freed time on new customers.
2. **Call past responders first.**
3. **Rebalance the call list** towards students, under-25s and over-60s.
4. **Prefer mobile numbers** where the bank has them.

## How it works

```mermaid
flowchart LR
  A[UCI bank CSV<br/>41,188 rows] --> B[Python<br/>clean + 11 quality checks]
  B --> C[(SQL Server<br/>staging)]
  C --> D[(Star schema<br/>1 fact, 4 dimensions)]
  D --> E[Views] --> F[Power BI<br/>4 pages, 20 measures]
  D --> G[Stored procedures] --> H[SSRS<br/>call-centre report]
  B --> I[Jupyter<br/>charts + tests]
```

| Layer | Tools |
|---|---|
| Preparation and tests | Python, Pandas, pytest, GitHub Actions |
| Warehouse | SQL Server, T-SQL, star schema (fact + month, customer profile, channel, previous outcome), stored procedures |
| Analysis | SQL (CTEs, window functions: running totals, RANK, LAG), Pandas, SciPy (chi-square), Matplotlib |
| Reporting | Power BI (DAX, Power Query, what-if call-limit table), SSRS paginated report (parameters, drill-down, PDF/Excel export) |

**Why both Power BI and SSRS?** Power BI is for managers who explore and compare. The SSRS report is the fixed weekly list a call-centre manager prints or emails, with exact numbers by age band and job. Both read the same SQL Server warehouse, so the numbers always match.

## Data preparation decisions
- **Year rebuilt from row order.** The file has a month but no year. It is documented as ordered by date, so a new year starts whenever the month number drops. The 3-month Euribor rate in the data falls sharply at the end of 2008, as real rates did, which supports the rebuild.
- **12 exact duplicate rows removed.**
- **Call duration excluded from every explanation.** It is only known after a call ends, so it cannot help choose whom to call.
- **"Unknown" kept as its own category** instead of being guessed.

## Run it
See **[SETUP_GUIDE.md](SETUP_GUIDE.md)**. Short version:
```
pip install -r requirements.txt
python src/pipeline.py --skip-sql     # files only
python src/pipeline.py                # files + SQL Server (run sql/01 to 04 first)
```

## Folders
```
src/        data preparation pipeline   sql/      warehouse, analysis and report procedures
notebooks/  analysis and charts         powerbi/  Power BI project, DAX, theme
ssrs/       paginated report (.rdl)     tests/    business-rule tests
data/raw/   source file (CC BY 4.0)     docs/     images, data dictionary
```

## Limits
- The data shows associations, not causes.
- 2009-10 campaigns were far smaller and possibly targeted differently, so their high success rate isn't directly comparable with 2008.
- Interest rates fell at the same time as success rose; the data cannot separate the two.

## Data source
Bank Marketing dataset (with social/economic context), S. Moro, P. Cortez and P. Rita, UCI Machine Learning Repository, [doi:10.24432/C5K306](https://doi.org/10.24432/C5K306), licensed CC BY 4.0. Paper: *A Data-Driven Approach to Predict the Success of Bank Telemarketing*, Decision Support Systems, 2014.
