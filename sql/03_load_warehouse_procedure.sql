/* 03 - Procedure that rebuilds the star schema from staging.
   Python calls it for you. All-or-nothing: an error rolls everything back. */
USE BankCampaign;
GO
CREATE OR ALTER PROCEDURE etl.usp_load_warehouse
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        DELETE FROM dw.fact_contact;
        DELETE FROM dw.dim_month;
        DELETE FROM dw.dim_customer_profile;
        DELETE FROM dw.dim_channel;
        DELETE FROM dw.dim_previous_outcome;

        /* ---- month, with the economic indicators ---- */
        INSERT INTO dw.dim_month (month_start, year_no, month_no, month_name, month_label,
                                  euribor3m, emp_var_rate, cons_price_idx, cons_conf_idx, nr_employed)
        SELECT month_start, YEAR(month_start), MONTH(month_start), DATENAME(MONTH, month_start),
               CONCAT(LEFT(DATENAME(MONTH, month_start), 3), ' ', YEAR(month_start)),
               euribor3m, emp_var_rate, cons_price_idx, cons_conf_idx, nr_employed
        FROM stg.months;

        /* ---- customer profile (junk dimension) ---- */
        INSERT INTO dw.dim_customer_profile (profile_key, age_band, age_band_order, job, marital, education,
                                             credit_default, housing_loan, personal_loan)
        SELECT ROW_NUMBER() OVER (ORDER BY age_band, job, marital, education, credit_default, housing_loan, personal_loan),
               age_band,
               CASE age_band WHEN '18-24' THEN 1 WHEN '25-29' THEN 2 WHEN '30-34' THEN 3 WHEN '35-39' THEN 4
                             WHEN '40-44' THEN 5 WHEN '45-49' THEN 6 WHEN '50-54' THEN 7 WHEN '55-59' THEN 8
                             WHEN '60-64' THEN 9 ELSE 10 END,
               job, marital, education, credit_default, housing_loan, personal_loan
        FROM (SELECT DISTINCT age_band, job, marital, education, credit_default, housing_loan, personal_loan
              FROM stg.contacts) p;

        INSERT INTO dw.dim_channel (channel_key, channel)
        VALUES (1, 'Mobile'), (2, 'Landline');

        INSERT INTO dw.dim_previous_outcome (previous_outcome_key, previous_outcome, sort_order)
        VALUES (1, 'New customer', 1), (2, 'Said no before', 2), (3, 'Said yes before', 3);

        /* ---- fact ---- */
        INSERT INTO dw.fact_contact (contact_id, month_start, profile_key, channel_key, previous_outcome_key,
               day_of_week, age, calls_this_campaign, calls_band, calls_band_order,
               previous_contacts, days_since_previous, call_duration_sec, subscribed)
        SELECT c.contact_id, c.month_start, p.profile_key, ch.channel_key, po.previous_outcome_key,
               c.day_of_week, c.age, c.calls_this_campaign, c.calls_band,
               CASE WHEN c.calls_this_campaign >= 10 THEN 10 ELSE c.calls_this_campaign END,
               c.previous_contacts, c.days_since_previous, c.call_duration_sec, c.subscribed
        FROM stg.contacts c
        JOIN dw.dim_customer_profile p
          ON p.age_band = c.age_band AND p.job = c.job AND p.marital = c.marital AND p.education = c.education
         AND p.credit_default = c.credit_default AND p.housing_loan = c.housing_loan AND p.personal_loan = c.personal_loan
        JOIN dw.dim_channel ch          ON ch.channel = c.channel
        JOIN dw.dim_previous_outcome po ON po.previous_outcome = c.previous_outcome;

        /* ---- log what was loaded ---- */
        DECLARE @batch INT = (SELECT COALESCE(MAX(batch_id), 0) + 1 FROM etl.load_log);
        INSERT INTO etl.load_log (batch_id, table_name, row_count)
        SELECT @batch, 'dw.dim_month', COUNT(*) FROM dw.dim_month                     UNION ALL
        SELECT @batch, 'dw.dim_customer_profile', COUNT(*) FROM dw.dim_customer_profile UNION ALL
        SELECT @batch, 'dw.dim_channel', COUNT(*) FROM dw.dim_channel                 UNION ALL
        SELECT @batch, 'dw.dim_previous_outcome', COUNT(*) FROM dw.dim_previous_outcome UNION ALL
        SELECT @batch, 'dw.fact_contact', COUNT(*) FROM dw.fact_contact;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END;
GO
