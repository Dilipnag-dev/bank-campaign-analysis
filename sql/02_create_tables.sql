/* 02 - Create all tables. Safe to re-run: drops and rebuilds them empty. */
USE BankCampaign;
GO
DROP TABLE IF EXISTS dw.fact_contact;
DROP TABLE IF EXISTS dw.dim_month;
DROP TABLE IF EXISTS dw.dim_customer_profile;
DROP TABLE IF EXISTS dw.dim_channel;
DROP TABLE IF EXISTS dw.dim_previous_outcome;
DROP TABLE IF EXISTS stg.contacts;
DROP TABLE IF EXISTS stg.months;
DROP TABLE IF EXISTS etl.load_log;
GO
/* ---------- staging: loaded by Python ---------- */
CREATE TABLE stg.contacts (
    contact_id INT NOT NULL, month_start DATE NOT NULL, day_of_week VARCHAR(10) NOT NULL,
    age INT NOT NULL, age_band VARCHAR(10) NOT NULL, job VARCHAR(20) NOT NULL, marital VARCHAR(10) NOT NULL,
    education VARCHAR(25) NOT NULL, credit_default VARCHAR(10) NOT NULL, housing_loan VARCHAR(10) NOT NULL,
    personal_loan VARCHAR(10) NOT NULL, channel VARCHAR(10) NOT NULL,
    calls_this_campaign INT NOT NULL, calls_band VARCHAR(5) NOT NULL,
    previous_outcome VARCHAR(20) NOT NULL, previous_contacts INT NOT NULL, days_since_previous INT NULL,
    call_duration_sec INT NOT NULL, subscribed INT NOT NULL);
CREATE TABLE stg.months (
    month_start DATE NOT NULL, euribor3m FLOAT NOT NULL, emp_var_rate FLOAT NOT NULL,
    cons_price_idx FLOAT NOT NULL, cons_conf_idx FLOAT NOT NULL, nr_employed FLOAT NOT NULL);
GO
/* ---------- warehouse: star schema ---------- */
CREATE TABLE dw.dim_month (
    month_start DATE NOT NULL CONSTRAINT pk_dim_month PRIMARY KEY,
    year_no INT NOT NULL, month_no INT NOT NULL, month_name VARCHAR(10) NOT NULL, month_label CHAR(8) NOT NULL,
    euribor3m FLOAT NOT NULL, emp_var_rate FLOAT NOT NULL, cons_price_idx FLOAT NOT NULL,
    cons_conf_idx FLOAT NOT NULL, nr_employed FLOAT NOT NULL);
/* Junk dimension: every distinct combination of customer attributes */
CREATE TABLE dw.dim_customer_profile (
    profile_key INT NOT NULL CONSTRAINT pk_dim_profile PRIMARY KEY,
    age_band VARCHAR(10) NOT NULL, age_band_order INT NOT NULL, job VARCHAR(20) NOT NULL,
    marital VARCHAR(10) NOT NULL, education VARCHAR(25) NOT NULL, credit_default VARCHAR(10) NOT NULL,
    housing_loan VARCHAR(10) NOT NULL, personal_loan VARCHAR(10) NOT NULL);
CREATE TABLE dw.dim_channel (
    channel_key INT NOT NULL CONSTRAINT pk_dim_channel PRIMARY KEY, channel VARCHAR(10) NOT NULL);
CREATE TABLE dw.dim_previous_outcome (
    previous_outcome_key INT NOT NULL CONSTRAINT pk_dim_previous PRIMARY KEY,
    previous_outcome VARCHAR(20) NOT NULL, sort_order INT NOT NULL);
/* Grain: one row per customer contacted in a campaign */
CREATE TABLE dw.fact_contact (
    contact_id INT NOT NULL CONSTRAINT pk_fact_contact PRIMARY KEY,
    month_start DATE NOT NULL CONSTRAINT fk_contact_month REFERENCES dw.dim_month(month_start),
    profile_key INT NOT NULL CONSTRAINT fk_contact_profile REFERENCES dw.dim_customer_profile(profile_key),
    channel_key INT NOT NULL CONSTRAINT fk_contact_channel REFERENCES dw.dim_channel(channel_key),
    previous_outcome_key INT NOT NULL CONSTRAINT fk_contact_previous REFERENCES dw.dim_previous_outcome(previous_outcome_key),
    day_of_week VARCHAR(10) NOT NULL, age INT NOT NULL,
    calls_this_campaign INT NOT NULL, calls_band VARCHAR(5) NOT NULL, calls_band_order INT NOT NULL,
    previous_contacts INT NOT NULL, days_since_previous INT NULL,
    call_duration_sec INT NOT NULL,      /* known only after the call: not used to explain sign-ups */
    subscribed INT NOT NULL);
CREATE INDEX ix_contact_month ON dw.fact_contact (month_start) INCLUDE (subscribed, calls_this_campaign);
GO
CREATE TABLE etl.load_log (
    log_id INT IDENTITY(1,1) CONSTRAINT pk_load_log PRIMARY KEY, batch_id INT NOT NULL,
    table_name VARCHAR(50) NOT NULL, row_count INT NOT NULL,
    loaded_at DATETIME2(0) NOT NULL CONSTRAINT df_load_log DEFAULT SYSDATETIME());
GO
