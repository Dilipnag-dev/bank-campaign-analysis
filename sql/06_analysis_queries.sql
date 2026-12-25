/* 06 - Business questions answered in SQL.
   Run one block at a time, or the whole file (one result grid per question).
   Call duration is never used here: it is only known after the call ends. */
USE BankCampaign;
GO
/* Q1. How did the campaigns perform overall? */
SELECT COUNT(*)                                AS customers_contacted,
       SUM(subscribed)                         AS sign_ups,
       ROUND(100.0 * AVG(1.0 * subscribed), 2) AS success_pct,
       SUM(calls_this_campaign)                AS calls_made,
       ROUND(100.0 * SUM(subscribed) / SUM(calls_this_campaign), 2) AS sign_ups_per_100_calls
FROM rpt.fact_contact;
GO
/* Q2. Does calling the same customer again pay off? */
SELECT calls_band, COUNT(*) AS customers, SUM(subscribed) AS sign_ups,
       ROUND(100.0 * AVG(1.0 * subscribed), 1) AS success_pct
FROM rpt.fact_contact
GROUP BY calls_band, calls_band_order
ORDER BY calls_band_order;
GO
/* Q3. If we stopped after N calls, what would we keep and save? (running totals) */
WITH by_calls AS (
    SELECT calls_this_campaign AS calls, COUNT(*) AS customers, SUM(subscribed) AS sign_ups
    FROM rpt.fact_contact
    GROUP BY calls_this_campaign
), totals AS (
    SELECT SUM(sign_ups) AS all_sign_ups, SUM(1.0 * calls * customers) AS all_calls FROM by_calls
), limits AS (
    SELECT TOP (10) ROW_NUMBER() OVER (ORDER BY calls) AS call_limit FROM by_calls
)
SELECT l.call_limit,
       ROUND(100.0 * SUM(CASE WHEN b.calls <= l.call_limit THEN b.sign_ups ELSE 0 END) / MAX(t.all_sign_ups), 1) AS sign_ups_kept_pct,
       ROUND(100.0 * SUM(CASE WHEN b.calls > l.call_limit THEN (b.calls - l.call_limit) * b.customers ELSE 0 END) / MAX(t.all_calls), 1) AS calls_saved_pct
FROM limits l CROSS JOIN by_calls b CROSS JOIN totals t
GROUP BY l.call_limit
ORDER BY l.call_limit;
GO
/* Q4. Are past responders better leads? */
SELECT p.previous_outcome, COUNT(*) AS customers, ROUND(100.0 * AVG(1.0 * f.subscribed), 1) AS success_pct,
       ROUND(AVG(1.0 * f.subscribed) / (SELECT AVG(1.0 * subscribed) FROM rpt.fact_contact), 1) AS times_average
FROM rpt.fact_contact f
JOIN rpt.dim_previous_outcome p ON p.previous_outcome_key = f.previous_outcome_key
GROUP BY p.previous_outcome, p.sort_order
ORDER BY p.sort_order;
GO
/* Q5. Mobile or landline? */
SELECT c.channel, COUNT(*) AS customers, ROUND(100.0 * AVG(1.0 * f.subscribed), 1) AS success_pct
FROM rpt.fact_contact f
JOIN rpt.dim_channel c ON c.channel_key = f.channel_key
GROUP BY c.channel
ORDER BY success_pct DESC;
GO
/* Q6. Which age groups say yes, and where do the calls go? */
SELECT p.age_band, COUNT(*) AS customers,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_contacts,
       ROUND(100.0 * AVG(1.0 * f.subscribed), 1) AS success_pct
FROM rpt.fact_contact f
JOIN rpt.dim_customer_profile p ON p.profile_key = f.profile_key
GROUP BY p.age_band, p.age_band_order
ORDER BY p.age_band_order;
GO
/* Q7. Best and worst segments: job x age band, 100+ customers (RANK) */
WITH seg AS (
    SELECT p.job, p.age_band, COUNT(*) AS customers, AVG(1.0 * f.subscribed) AS rate
    FROM rpt.fact_contact f
    JOIN rpt.dim_customer_profile p ON p.profile_key = f.profile_key
    GROUP BY p.job, p.age_band
    HAVING COUNT(*) >= 100
)
SELECT job, age_band, customers, ROUND(100 * rate, 1) AS success_pct,
       RANK() OVER (ORDER BY rate DESC) AS best_rank
FROM seg
ORDER BY best_rank;
GO
/* Q8. Month by month: calls, success rate and the interest rate (LAG) */
SELECT m.month_label, COUNT(*) AS customers, ROUND(100.0 * AVG(1.0 * f.subscribed), 1) AS success_pct,
       ROUND(100.0 * AVG(1.0 * f.subscribed) - LAG(100.0 * AVG(1.0 * f.subscribed)) OVER (ORDER BY m.month_start), 1) AS change_pts,
       m.euribor3m
FROM rpt.fact_contact f
JOIN rpt.dim_month m ON m.month_start = f.month_start
GROUP BY m.month_start, m.month_label, m.euribor3m
ORDER BY m.month_start;
GO
