

SELECT TOP 5
    f.scheme_name,
    f.fund_house,
    p.aum_crore
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
ORDER BY p.aum_crore DESC;



-- 2. Average NAV per Month

SELECT
    YEAR(date_key) AS nav_year,
    MONTH(date_key) AS nav_month,
    AVG(nav) AS average_nav
FROM fact_nav
GROUP BY
    YEAR(date_key),
    MONTH(date_key)
ORDER BY
    nav_year,
    nav_month;


    CREATE TABLE stg_sip_inflows (
    month DATE,
    sip_inflow_crore DECIMAL(18,2),
    active_sip_accounts_crore DECIMAL(18,2),
    new_sip_accounts_lakh DECIMAL(18,2),
    sip_aum_lakh_crore DECIMAL(18,2),
    yoy_growth_pct DECIMAL(10,2)
);
BULK INSERT stg_sip_inflows
FROM 'C:\bluestock_mf_capstone\data\processed\04_monthly_sip_inflows.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '0x0a',
    TABLOCK,
    CODEPAGE = '65001'
);



DROP TABLE stg_sip_inflows;

CREATE TABLE stg_sip_inflows (
    month VARCHAR(7),
    sip_inflow_crore DECIMAL(18,2),
    active_sip_accounts_crore DECIMAL(18,2),
    new_sip_accounts_lakh DECIMAL(18,2),
    sip_aum_lakh_crore DECIMAL(18,2),
    yoy_growth_pct DECIMAL(10,2) NULL
);


-- 3. Monthly SIP Inflow and Year-over-Year Growth

SELECT
    month,
    sip_inflow_crore,
    yoy_growth_pct
FROM stg_sip_inflows
ORDER BY month;

-- 4. Number of Transactions by State

SELECT
    state,
    COUNT(*) AS total_transactions,
    SUM(amount_inr) AS total_transaction_amount
FROM fact_transactions
GROUP BY state
ORDER BY total_transactions DESC;


-- 5. Funds with Expense Ratio Below 1%

SELECT
    scheme_name,
    fund_house,
    category,
    expense_ratio_pct
FROM dim_fund
WHERE expense_ratio_pct < 1
ORDER BY expense_ratio_pct ;

-- 6. Transactions by Transaction Type

SELECT
    transaction_type,
    COUNT(*) AS total_transactions,
    SUM(amount_inr) AS total_amount
FROM fact_transactions
GROUP BY transaction_type
ORDER BY total_transactions DESC;

-- 7. Top 10 Funds by 5-Year Returns

SELECT TOP 10
    f.scheme_name,
    f.fund_house,
    p.return_5yr_pct
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
WHERE p.return_5yr_pct IS NOT NULL
ORDER BY p.return_5yr_pct DESC;


-- 8. Monthly Average NAV by Fund

SELECT
    f.scheme_name,
    YEAR(n.date_key) AS nav_year,
    MONTH(n.date_key) AS nav_month,
    AVG(n.nav) AS average_nav
FROM fact_nav n
JOIN dim_fund f
    ON n.amfi_code = f.amfi_code
GROUP BY
    f.scheme_name,
    YEAR(n.date_key),
    MONTH(n.date_key)
ORDER BY
    f.scheme_name,
    nav_year,
    nav_month;

    -- 9. Latest AUM by Fund House

SELECT
    fund_house,
    date_key,
    aum_crore,
    num_schemes
FROM fact_aum
WHERE date_key = (
    SELECT MAX(date_key)
    FROM fact_aum
)
ORDER BY aum_crore DESC;

-- 10. Fund Performance vs Benchmark

SELECT
    f.scheme_name,
    f.fund_house,
    p.return_3yr_pct,
    p.benchmark_3yr_pct,
    p.alpha
FROM dim_fund f
JOIN fact_performance p
    ON f.amfi_code = p.amfi_code
ORDER BY p.alpha DESC;