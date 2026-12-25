/* 05 - Data-quality checks on the finished warehouse. Every row should say PASS. */
USE BankCampaign;
GO
WITH checks AS (
    SELECT 1 AS check_no, 'Every staged contact reached the fact table' AS check_name,
           ABS((SELECT COUNT(*) FROM stg.contacts) - (SELECT COUNT(*) FROM dw.fact_contact)) AS failed_rows
    UNION ALL
    SELECT 2, 'Sign-ups match staging',
           ABS((SELECT SUM(subscribed) FROM stg.contacts) - (SELECT SUM(subscribed) FROM dw.fact_contact))
    UNION ALL
    SELECT 3, 'Each profile combination appears once',
           (SELECT COUNT(*) FROM (SELECT age_band, job, marital, education, credit_default, housing_loan, personal_loan
                                  FROM dw.dim_customer_profile
                                  GROUP BY age_band, job, marital, education, credit_default, housing_loan, personal_loan
                                  HAVING COUNT(*) > 1) d)
    UNION ALL
    SELECT 4, 'Calls band agrees with calls',
           (SELECT COUNT(*) FROM dw.fact_contact
            WHERE calls_band_order <> CASE WHEN calls_this_campaign >= 10 THEN 10 ELSE calls_this_campaign END)
    UNION ALL
    SELECT 5, 'New customers have no previous contact date',
           (SELECT COUNT(*) FROM dw.fact_contact f JOIN dw.dim_previous_outcome p ON p.previous_outcome_key = f.previous_outcome_key
            WHERE p.previous_outcome = 'New customer' AND f.days_since_previous IS NOT NULL)
    UNION ALL
    SELECT 6, 'Every month in the fact has economic data',
           (SELECT COUNT(*) FROM dw.fact_contact f LEFT JOIN dw.dim_month m ON m.month_start = f.month_start
            WHERE m.month_start IS NULL)
)
SELECT check_no, check_name, failed_rows, CASE WHEN failed_rows = 0 THEN 'PASS' ELSE 'FAIL' END AS result
FROM checks
ORDER BY check_no;
GO
