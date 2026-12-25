/* 07 - Stored procedures used by the SSRS report. */
USE BankCampaign;
GO
CREATE OR ALTER PROCEDURE rpt.usp_list_months
AS
BEGIN
    SET NOCOUNT ON;
    SELECT month_start, month_label FROM dw.dim_month ORDER BY month_start;
END;
GO
CREATE OR ALTER PROCEDURE rpt.usp_list_channels
AS
BEGIN
    SET NOCOUNT ON;
    SELECT -1 AS channel_key, '(All channels)' AS channel
    UNION ALL
    SELECT channel_key, channel FROM dw.dim_channel
    ORDER BY channel_key;
END;
GO
/* Report dataset: results by age band and job for a month range and channel */
CREATE OR ALTER PROCEDURE rpt.usp_campaign_segment_report
    @month_from DATE, @month_to DATE, @channel_key INT = -1
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.age_band, p.age_band_order, p.job,
           COUNT(*) AS customers,
           SUM(f.subscribed) AS sign_ups,
           SUM(f.calls_this_campaign) AS calls_made,
           SUM(CASE WHEN f.calls_this_campaign > 3 THEN 1 ELSE 0 END) AS customers_over_3_calls
    FROM dw.fact_contact f
    JOIN dw.dim_customer_profile p ON p.profile_key = f.profile_key
    WHERE f.month_start BETWEEN @month_from AND @month_to
      AND (@channel_key = -1 OR f.channel_key = @channel_key)
    GROUP BY p.age_band, p.age_band_order, p.job
    ORDER BY p.age_band_order, sign_ups DESC;
END;
GO
