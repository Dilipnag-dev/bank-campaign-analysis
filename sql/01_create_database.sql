/* 01 - Create the database and its schemas. Run once in SSMS.
   stg = clean copy from Python | dw = star schema | rpt = views and report procedures | etl = load log */
IF DB_ID('BankCampaign') IS NULL CREATE DATABASE BankCampaign;
GO
USE BankCampaign;
GO
IF SCHEMA_ID('stg') IS NULL EXEC('CREATE SCHEMA stg');
IF SCHEMA_ID('dw')  IS NULL EXEC('CREATE SCHEMA dw');
IF SCHEMA_ID('rpt') IS NULL EXEC('CREATE SCHEMA rpt');
IF SCHEMA_ID('etl') IS NULL EXEC('CREATE SCHEMA etl');
GO
