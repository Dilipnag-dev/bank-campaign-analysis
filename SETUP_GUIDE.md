# Setup guide: what to open, what to paste, what you should see

The data file is already inside the project (`data/raw`), so there's nothing to download.

## Which file goes where
| File or folder | Open it in | What you do |
|---|---|---|
| `src/pipeline.py` | VS Code terminal | Run one command |
| `sql/01` to `sql/04` | SSMS | Open, press **F5** |
| `sql/05` to `sql/07` | SSMS | Open, press **F5** |
| `notebooks/01_bank_campaign_analysis.ipynb` | VS Code | Run All |
| `powerbi/BankCampaign.pbip` | Power BI Desktop | Double-click, then Refresh |
| `ssrs/Campaign_Segment_Report.rdl` | Power BI Report Builder | Open, then Run |
| Whole folder | GitHub | Commands in Step 9 |

---

## Step 1. Put the folder in place
Extract the zip to `C:\Projects`, giving `C:\Projects\bank-campaign-analysis`.

## Step 2. Run the pipeline without the database
1. VS Code: **File > Open Folder** > `C:\Projects\bank-campaign-analysis`. If you see **Restricted Mode**, click it, then **Trust**.
2. **Terminal > New Terminal**, then paste:
```
python -m pip install -r requirements.txt
python src/pipeline.py --skip-sql
```
**You should see:** `41,188 rows read`, `contacts 41,176 rows`, `months 26 rows`, then 11 checks that all say **PASS**.

## Step 3. Create the database in SSMS
Connect to **DEEPU\SQLEXPRESS** with **Trust server certificate** ticked. Open each file and press **F5**, in this order:
`01_create_database.sql`, `02_create_tables.sql`, `03_load_warehouse_procedure.sql`, `04_reporting_views.sql`.

## Step 4. Load the data
```
python src/pipeline.py
```
**You should see** these counts at the end:

| Table | Rows |
|---|---|
| dw.dim_month | 26 |
| dw.dim_customer_profile | 5980 |
| dw.dim_channel | 2 |
| dw.dim_previous_outcome | 3 |
| dw.fact_contact | 41176 |

## Step 5. Check and explore in SSMS
1. `05_data_quality_checks.sql` → **F5**. All 6 rows should say **PASS**.
2. `06_analysis_queries.sql` → **F5**. Eight result grids appear. Check:
   - **Q1:** 41176 customers, 4639 sign-ups, success 11.27
   - **Q3** (call limit): row 3 shows **88.0** kept and **26.5** saved
   - **Q4:** "Said yes before" at **65.1**
3. `07_ssrs_report_procedures.sql` → **F5**.

## Step 6. Open the Power BI report
1. Double-click `powerbi\BankCampaign.pbip`, then click **Refresh**.
2. Choose **Windows > Use my current credentials > Connect**, and click **OK** on any encryption warning.
3. Check page 1 with both slicers on **All**:

| Card | Expected |
|---|---|
| Customers Contacted | 41,176 |
| Sign-ups | 4,639 |
| Success Rate | 11.3% |
| Calls Made | 105,735 |
| Sign-ups per 100 Calls | 4.4 |

4. Check the titles:
   - Page 1: "Customers who said yes before: 65% say yes again, vs 9% of new customers" and "Mobile calls succeed 15% of the time, landlines 5%"
   - Page 2: cards **2.6** and **18.5%**; "Success falls from 13% on the first call to 4% after 10+ calls"; "Stopping at 3 calls keeps 88% of sign-ups and saves 27% of calls"
   - Page 3: "Ages 65+ say yes 47%, ages 30-49 only 9%" and "...yet ages 30-49 received 67% of all calls"
   - Page 4: "Success rate rose from 5% in 2008 to 52% in 2010"
5. **Ctrl + S**, then **File > Save as > .pbix** into the `powerbi` folder.

### Optional: add the job x age heatmap as page 5
1. Click **+** at the bottom to add a page, and name it `Segments`.
2. Click the **Matrix** visual. Drag **Profile > Job** to **Rows**, **Profile > Age Band** to **Columns** and **_Measures > Success Rate** to **Values**.
3. Format visual (paintbrush) > **Cell elements** > turn **Background color** on > **fx** > Format style **Gradient**, lowest value white, highest value dark blue.
4. Title it: `Who says yes: job x age`.

## Step 7. Screenshots for GitHub
Save one screenshot per Power BI page in `docs\images`: `page1_overview.png`, `page2_call_strategy.png`, `page3_who_says_yes.png`, `page4_over_time.png`. Then replace the README line starting `> Power BI screenshots go here` with:
```markdown
![Overview](docs/images/page1_overview.png)
```

## Step 8. Run the SSRS report
1. Open **Power BI Report Builder** (install it free if you didn't for the courier project).
2. **File > Open** > `ssrs\Campaign_Segment_Report.rdl` > **Run**.
3. **You should see**, for May 2008 to Nov 2010 and all channels:
   **41,176 customers contacted | 4,639 sign-ups | success rate 11.3% | 19% of customers called 4+ times**
4. Click **+** next to an age band to see results by job.
5. Change **Channel** to **Mobile** and click **View Report**.
6. **Export > PDF**, and save it in `docs` as proof.

If your server isn't DEEPU\SQLEXPRESS: **Data Sources** > right-click **BankCampaign** > **Data Source Properties**.

## Step 9. Put it on GitHub
1. github.com > **New repository** > `bank-campaign-analysis`, **Public**, no README > **Create**.
2. In the VS Code terminal:
```
git init
git add .
git status
```
Check: `data/raw/bank-additional-full.csv` **is** in the list (it's licensed CC BY 4.0, and the README credits it), and **no** files from `data/processed`.
```
git commit -m "Bank telemarketing campaign analysis: SQL Server, Power BI, SSRS"
git branch -M main
git remote add origin https://github.com/Dilipnag-dev/bank-campaign-analysis.git
git push -u origin main
```
3. Check the **Actions** tab for the green tick, then pin the repo.

## Common errors
| Message | Fix |
|---|---|
| `Cannot open database "BankCampaign"` | Run `sql/01` to `sql/04` first |
| `server was not found` | Fix `SERVER` in `src\config.py` |
| SSRS: `Could not find stored procedure` | Run `sql/07_ssrs_report_procedures.sql` |
| A Power BI chart shows an error | Screenshot it and send it to me |
