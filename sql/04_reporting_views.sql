/* 04 - Views that Power BI reads. */
USE BankCampaign;
GO
CREATE OR ALTER VIEW rpt.dim_month AS
SELECT month_start, year_no, month_no, month_name, month_label, euribor3m, emp_var_rate, cons_conf_idx
FROM dw.dim_month;
GO
CREATE OR ALTER VIEW rpt.dim_customer_profile AS
SELECT profile_key, age_band, age_band_order, job, marital, education, credit_default, housing_loan, personal_loan
FROM dw.dim_customer_profile;
GO
CREATE OR ALTER VIEW rpt.dim_channel AS
SELECT channel_key, channel FROM dw.dim_channel;
GO
CREATE OR ALTER VIEW rpt.dim_previous_outcome AS
SELECT previous_outcome_key, previous_outcome, sort_order FROM dw.dim_previous_outcome;
GO
CREATE OR ALTER VIEW rpt.fact_contact AS
SELECT contact_id, month_start, profile_key, channel_key, previous_outcome_key, day_of_week,
       CASE day_of_week WHEN 'Monday' THEN 1 WHEN 'Tuesday' THEN 2 WHEN 'Wednesday' THEN 3
                        WHEN 'Thursday' THEN 4 ELSE 5 END AS day_order,
       age, calls_this_campaign, calls_band, calls_band_order, subscribed
FROM dw.fact_contact;
GO
