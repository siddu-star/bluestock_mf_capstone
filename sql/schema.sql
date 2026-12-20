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

CREATE TABLE stg_nav_history (
    amfi_code BIGINT,
    date DATE,
    nav DECIMAL(18,4)
);

BULK INSERT stg_nav_history
FROM 
'C:\bluestock_mf_capstone\data\processed\02_ nav_history.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);

SELECT
    COUNT(*) AS total_records,
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date
FROM stg_nav_history;

DECLARE @StartDate DATE = (
    SELECT MIN(date) FROM stg_nav_history
);

DECLARE @EndDate DATE = (
    SELECT MAX(date) FROM stg_nav_history
);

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
    d.DateValue,
    DAY(d.DateValue),
    MONTH(d.DateValue),
    DATENAME(MONTH, d.DateValue),
    DATEPART(QUARTER, d.DateValue),
    YEAR(d.DateValue)
FROM DateRange d
WHERE NOT EXISTS (
    SELECT 1
    FROM dim_date dd
    WHERE dd.date_key = d.DateValue
)
OPTION (MAXRECURSION 0);




SELECT COUNT(*) AS missing_dates
FROM stg_nav_history s
LEFT JOIN dim_date d
    ON s.date = d.date_key
WHERE d.date_key IS NULL;


SELECT COUNT(*) AS missing_funds
FROM stg_nav_history s
LEFT JOIN dim_fund f
    ON s.amfi_code = f.amfi_code
WHERE f.amfi_code IS NULL;


SELECT COUNT(*) AS duplicate_records
FROM (
    SELECT amfi_code, date
    FROM stg_nav_history
    GROUP BY amfi_code, date
    HAVING COUNT(*) > 1
) AS duplicates;


INSERT INTO fact_nav (
    amfi_code,
    date_key,
    nav
)
SELECT
    amfi_code,
    date,
    nav
FROM stg_nav_history;


CREATE TABLE stg_transactions (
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
    kyc_status VARCHAR(30)
);



BULK INSERT stg_transactions
FROM 'C:\bluestock_mf_capstone\data\processed\08_investor_transactions.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);


SELECT
    COUNT(*) AS total_records,
    MIN(transaction_date) AS earliest_date,
    MAX(transaction_date) AS latest_date
FROM stg_transactions;


SELECT
    transaction_type,
    COUNT(*) AS total_records
FROM stg_transactions
GROUP BY transaction_type;

SELECT COLUMN_NAME
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME = 'stg_transactions'
ORDER BY ORDINAL_POSITION;


select count(*) from stg_transactions


TRUNCATE TABLE stg_transactions;

BULK INSERT stg_transactions
FROM 'C:\bluestock_mf_capstone\data\processed\08_investor_transactions.xlsx'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);


ALTER TABLE stg_transactions
ALTER COLUMN investor_id VARCHAR(100);

ALTER TABLE fact_transactions
ALTER COLUMN investor_id VARCHAR(100);


TRUNCATE TABLE stg_transactions;

BULK INSERT stg_transactions
FROM 'C:\bluestock_mf_capstone\data\processed\08_investor_transactions.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);

SELECT
    COUNT(*) AS total_records,
    MIN(transaction_date) AS earliest_date,
    MAX(transaction_date) AS latest_date
FROM stg_transactions;


SELECT COUNT(*) AS missing_dates
FROM stg_transactions s
LEFT JOIN dim_date d
    ON s.transaction_date = d.date_key
WHERE d.date_key IS NULL;


SELECT COUNT(*) AS missing_funds
FROM stg_transactions s
LEFT JOIN dim_fund f
    ON s.amfi_code = f.amfi_code
WHERE f.amfi_code IS NULL;


INSERT INTO fact_transactions (
    investor_id,
    transaction_date,
    amfi_code,
    transaction_type,
    amount_inr,
    state,
    city,
    city_tier,
    age_group,
    gender,
    annual_income_lakh,
    payment_mode,
    kyc_status
)
SELECT
    investor_id,
    transaction_date,
    amfi_code,
    transaction_type,
    amount_inr,
    state,
    city,
    city_tier,
    age_group,
    gender,
    annual_income_lakh,
    payment_mode,
    kyc_status
FROM stg_transactions;


SELECT COUNT(*) AS total_records
FROM fact_transactions;


CREATE TABLE stg_performance (
    amfi_code BIGINT,
    scheme_name VARCHAR(255),
    fund_house VARCHAR(100),
    category VARCHAR(50),
    plan_ VARCHAR(50),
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
    aum_crore FLOAT,
    expense_ratio_pct FLOAT,
    morningstar_rating FLOAT,
    risk_grade VARCHAR(50)
);

 SELECT COUNT(*) AS missing_funds
FROM stg_performance s
LEFT JOIN dim_fund f
    ON s.amfi_code = f.amfi_code
WHERE f.amfi_code IS NULL;

INSERT INTO fact_performance (
    amfi_code,
    return_1yr_pct,
    return_3yr_pct,
    return_5yr_pct,
    benchmark_3yr_pct,
    alpha,
    beta,
    sharpe_ratio,
    sortino_ratio,
    std_dev_ann_pct,
    max_drawdown_pct,
    aum_crore,
    expense_ratio_pct,
    morningstar_rating,
    risk_grade
)
SELECT
    amfi_code,
    return_1yr_pct,
    return_3yr_pct,
    return_5yr_pct,
    benchmark_3yr_pct,
    alpha,
    beta,
    sharpe_ratio,
    sortino_ratio,
    std_dev_ann_pct,
    max_drawdown_pct,
    aum_crore,
    expense_ratio_pct,
    morningstar_rating,
    risk_grade
FROM stg_performance;


CREATE TABLE stg_aum (
    date DATE,
    fund_house VARCHAR(100),
    aum_lakh_crore DECIMAL(18,4),
    aum_crore DECIMAL(18,2),
    num_schemes INT
);
"C:\bluestock_mf_capstone\data\processed\03_aum_by_fund_house.csv"

BULK INSERT stg_aum
FROM 'C:\bluestock_mf_capstone\data\processed\03_aum_by_fund_house.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);

SELECT
    COUNT(*) AS total_records,
    MIN(date) AS earliest_date,
    MAX(date) AS latest_date
FROM stg_aum;



SELECT COUNT(*) AS missing_dates
FROM (
    SELECT DISTINCT date
    FROM stg_aum
) a
LEFT JOIN dim_date d
    ON a.date = d.date_key
WHERE d.date_key IS NULL;


SELECT date, fund_house, COUNT(*) AS duplicate_count
FROM stg_aum
GROUP BY date, fund_house
HAVING COUNT(*) > 1;

INSERT INTO fact_aum (
    date_key,
    fund_house,
    aum_lakh_crore,
    aum_crore,
    num_schemes
)
SELECT
    date,
    fund_house,
    aum_lakh_crore,
    aum_crore,
    num_schemes
FROM stg_aum;

select count(*) from fact_nav



TRUNCATE TABLE stg_nav_history;
DELETE FROM fact_nav;


BULK INSERT stg_nav_history
FROM 'C:\bluestock_mf_capstone\data\processed\02_nav_history.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);

SELECT
    (SELECT COUNT(*)
     FROM stg_nav_history s
     LEFT JOIN dim_date d ON s.date = d.date_key
     WHERE d.date_key IS NULL) AS missing_dates,

    (SELECT COUNT(*)
     FROM stg_nav_history s
     LEFT JOIN dim_fund f ON s.amfi_code = f.amfi_code
     WHERE f.amfi_code IS NULL) AS missing_funds;


     INSERT INTO fact_nav (amfi_code, date_key, nav)
SELECT amfi_code, date, nav
FROM stg_nav_history;

USE bluestock;

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE'
ORDER BY TABLE_NAME;

USE bluestock_mf_capstone;
GO

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_NAME IN (
    'dim_date',
    'dim_fund',
    'fact_aum',
    'fact_nav',
    'fact_performance',
    'fact_transactions'
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;



CREATE TABLE dbo.fact_sip_inflows (
    month DATE PRIMARY KEY,
    sip_inflow_crore DECIMAL(18,2),
    active_sip_accounts_crore DECIMAL(18,2),
    new_sip_accounts_lakh DECIMAL(18,2),
    sip_aum_lakh_crore DECIMAL(18,2),
    yoy_growth_pct DECIMAL(10,2)
);
GO

INSERT INTO dbo.fact_sip_inflows (
    month,
    sip_inflow_crore,
    active_sip_accounts_crore,
    new_sip_accounts_lakh,
    sip_aum_lakh_crore,
    yoy_growth_pct
)
SELECT
    TRY_CONVERT(DATE, month + '-01'),
    sip_inflow_crore,
    active_sip_accounts_crore,
    new_sip_accounts_lakh,
    sip_aum_lakh_crore,
    yoy_growth_pct
FROM dbo.stg_sip_inflows;
GO

SELECT * FROM dbo.fact_sip_inflows
ORDER BY month;


SELECT
    COUNT(*) AS total_rows,
    MIN(month) AS first_month,
    MAX(month) AS last_month
FROM dbo.fact_sip_inflows;




CREATE TABLE dbo.fact_benchmark_indices (
    date DATE NOT NULL,
    index_name VARCHAR(100) NOT NULL,
    close_value DECIMAL(18,4) NOT NULL,
    CONSTRAINT PK_fact_benchmark_indices
        PRIMARY KEY (date, index_name)
);



BULK INSERT dbo.fact_benchmark_indices
FROM 'C:\bluestock_mf_capstone\data\processed\10_benchmark_indices.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    TABLOCK
);


SELECT COUNT(*) AS total_rows
FROM dbo.fact_benchmark_indices;

SELECT TOP 10 *
FROM dbo.fact_benchmark_indices
ORDER BY date;



CREATE TABLE dbo.stg_benchmark_indices (
    date DATE,
    index_name VARCHAR(100),
    close_value DECIMAL(18,4)
);


BULK INSERT dbo.stg_benchmark_indices
FROM 'C:\bluestock_mf_capstone\data\processed\10_benchmark_indices.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK
);
GO

SELECT COUNT(*) AS total_rows
FROM dbo.stg_benchmark_indices;


INSERT INTO dbo.fact_benchmark_indices (
    date,
    index_name,
    close_value
)
SELECT
    TRY_CONVERT(DATE, date),
    index_name,
    close_value
FROM dbo.stg_benchmark_indices;
GO

SELECT COUNT(*) AS total_rows
FROM dbo.fact_benchmark_indices;


DROP TABLE IF EXISTS
    dbo.stg_aum,
    dbo.stg_nav_history,
    dbo.stg_performance,
    dbo.stg_sip_inflows,
    dbo.stg_transactions,
    dbo.stg_benchmark_indices;


    SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'dbo'
ORDER BY TABLE_NAME;