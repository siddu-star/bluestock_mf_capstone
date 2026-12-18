create database bluestock;
use bluestock;

CREATE TABLE dim_fund (
    amfi_code BIGINT PRIMARY KEY,
    fund_house VARCHAR(100),
    scheme_name VARCHAR(255),
    category VARCHAR(50),
    sub_category VARCHAR(100),
    plan_ VARCHAR(50),
    launch_date DATE,
    benchmark VARCHAR(255),
    expense_ratio_pct FLOAT,
    exit_load_pct FLOAT,
    min_sip_amount BIGINT,
    min_lumpsum_amount BIGINT,
    fund_manager VARCHAR(150),
    risk_category VARCHAR(50),
    sebi_category_code VARCHAR(20)
);

CREATE TABLE fact_nav_history (
    amfi_code BIGINT,
    nav_date DATE,
    nav DECIMAL(18, 4),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code)
);

CREATE TABLE fact_investor_transactions (
    transaction_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    investor_id VARCHAR(20),
    transaction_date DATE,
    amfi_code BIGINT,
    transaction_type VARCHAR(30),
    amount_inr DECIMAL(18,2),
    state VARCHAR(100),
    city VARCHAR(100),
    city_tier VARCHAR(20),
    age_group VARCHAR(30),
    gender VARCHAR(20),
    annual_income_lakh DECIMAL(10,2),
    payment_mode VARCHAR(50),
    kyc_status VARCHAR(30),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code)
);

CREATE TABLE fact_scheme_performance (
    amfi_code BIGINT PRIMARY KEY,
    return_1yr_pct FLOAT,
    return_3yr_pct FLOAT,
    return_5yr_pct FLOAT,
    benchmark_3yr_pct FLOAT,
    alpha FLOAT,
    beta FLOAT,
    sharpe_ratio FLOAT,
    sortino_ratio FLOAT,
    std_dev_ann_pct FLOAT,
    max_drawdown_pct FLOAT,
    aum_crore BIGINT,
    expense_ratio_pct FLOAT,
    morningstar_rating INT,
    risk_grade VARCHAR(50),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code)
);

CREATE TABLE fact_portfolio_holdings (
    holding_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    amfi_code BIGINT,
    stock_symbol VARCHAR(30),
    stock_name VARCHAR(150),
    sector VARCHAR(100),
    weight_pct DECIMAL(10,4),
    market_value_cr DECIMAL(18,2),
    current_price_inr DECIMAL(18,2),
    portfolio_date DATE,

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code)
);



DROP TABLE IF EXISTS fact_portfolio_holdings;
DROP TABLE IF EXISTS fact_aum;
DROP TABLE IF EXISTS fact_performance;
DROP TABLE IF EXISTS fact_transactions;
DROP TABLE IF EXISTS fact_nav;
DROP TABLE IF EXISTS fact_scheme_performance;
DROP TABLE IF EXISTS fact_investor_transactions;
DROP TABLE IF EXISTS fact_nav_history;
DROP TABLE IF EXISTS dim_date;
DROP TABLE IF EXISTS dim_fund;


CREATE TABLE dim_fund (
    amfi_code BIGINT PRIMARY KEY,
    fund_house VARCHAR(100),
    scheme_name VARCHAR(255),
    category VARCHAR(50),
    sub_category VARCHAR(100),
    plaan VARCHAR(50),
    launch_date DATE,
    benchmark VARCHAR(255),
    expense_ratio_pct FLOAT,
    exit_load_pct FLOAT,
    min_sip_amount BIGINT,
    min_lumpsum_amount BIGINT,
    fund_manager VARCHAR(150),
    risk_category VARCHAR(50),
    sebi_category_code VARCHAR(20)
);






CREATE TABLE fact_nav (
    amfi_code BIGINT,
    date_key DATE,
    nav DECIMAL(18,4),

    PRIMARY KEY (amfi_code, date_key),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    FOREIGN KEY (date_key)
        REFERENCES dim_date(date_key)
);
GO




CREATE TABLE fact_transactions (
    transaction_id BIGINT IDENTITY(1,1) PRIMARY KEY,
    investor_id VARCHAR(20),
    transaction_date DATE,
    amfi_code BIGINT,
    transaction_type VARCHAR(30),
    amount_inr DECIMAL(18,2),
    state VARCHAR(100),
    city VARCHAR(100),
    city_tier VARCHAR(20),
    age_group VARCHAR(30),
    gender VARCHAR(20),
    annual_income_lakh DECIMAL(10,2),
    payment_mode VARCHAR(50),
    kyc_status VARCHAR(30),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    FOREIGN KEY (transaction_date)
        REFERENCES dim_date(date_key)
);





CREATE TABLE fact_performance (
    amfi_code BIGINT PRIMARY KEY,
    return_1yr_pct FLOAT,
    return_3yr_pct FLOAT,
    return_5yr_pct FLOAT,
    benchmark_3yr_pct FLOAT,
    alpha FLOAT,
    beta FLOAT,
    sharpe_ratio FLOAT,
    sortino_ratio FLOAT,
    std_dev_ann_pct FLOAT,
    max_drawdown_pct FLOAT,
    aum_crore BIGINT,
    expense_ratio_pct FLOAT,
    morningstar_rating INT,
    risk_grade VARCHAR(50),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code)
);




CREATE TABLE fact_aum (
    date_key DATE,
    fund_house VARCHAR(100),
    aum_lakh_crore DECIMAL(18,4),
    aum_crore DECIMAL(18,2),
    num_schemes INT,

    PRIMARY KEY (date_key, fund_house),

    FOREIGN KEY (date_key)
        REFERENCES dim_date(date_key)
);

CREATE TABLE fact_nav (
    amfi_code BIGINT,
    date_key DATE,
    nav DECIMAL(18,4),

    PRIMARY KEY (amfi_code, date_key),

    FOREIGN KEY (amfi_code)
        REFERENCES dim_fund(amfi_code),

    FOREIGN KEY (date_key)
        REFERENCES dim_date(date_key)
);


BULK INSERT dbo.dim_fund
FROM 'C:\bluestock_mf_capstone\data\processed\01_fund_master.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);

SELECT * 
FROM dim_fund;




DECLARE @StartDate DATE = '2024-01-01';
DECLARE @EndDate DATE = '2025-12-31';

WITH DateRange AS (
    SELECT @StartDate AS DateValue

    UNION ALL

    SELECT DATEADD(DAY, 1, DateValue)
    FROM DateRange
    WHERE DateValue < @EndDate
)
INSERT INTO dim_date (
    date_key, day, month, month_name, quarter, year
)
SELECT
    DateValue,
    DAY(DateValue),
    MONTH(DateValue),
    DATENAME(MONTH, DateValue),
    DATEPART(QUARTER, DateValue),
    YEAR(DateValue)
FROM DateRange
OPTION (MAXRECURSION 0);





SELECT COUNT(*) AS total_dates
FROM dim_date;