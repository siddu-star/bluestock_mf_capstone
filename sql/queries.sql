select top 5 f.scheme_name, f.fund_house, p.aum_crore
from dim_fund as f
join fact_performance p on f.amfi_code = p.amfi_code
order by p.aum_crore desc;


-- average nav per month

select year(date_key) as nav_year, month(date_key) as nav_month, avg(nav) as average_nav
from fact_nav
group by year(date_key), month(date_key)
order by nav_year, nav_month;


create table stg_sip_inflows (
    month date,
    sip_inflow_crore decimal(18,2),
    active_sip_accounts_crore decimal(18,2),
    new_sip_accounts_lakh decimal(18,2),
    sip_aum_lakh_crore decimal(18,2),
    yoy_growth_pct decimal(10,2)
);

bulk insert stg_sip_inflows
from 'c:\bluestock_mf_capstone\data\processed\04_monthly_sip_inflows.csv'
with (
    firstrow = 2,
    fieldterminator = ',',
    rowterminator = '0x0a',
    tablock,
    codepage = '65001'
);


drop table stg_sip_inflows;

create table stg_sip_inflows (
    month varchar(7),
    sip_inflow_crore decimal(18,2),
    active_sip_accounts_crore decimal(18,2),
    new_sip_accounts_lakh decimal(18,2),
    sip_aum_lakh_crore decimal(18,2),
    yoy_growth_pct decimal(10,2) null
);


-- monthly sip inflow and year-over-year growth

select month, sip_inflow_crore, yoy_growth_pct
from stg_sip_inflows
order by month;


-- number of transactions by state

select state, count(*) as total_transactions, sum(amount_inr) as total_transaction_amount
from fact_transactions
group by state
order by total_transactions desc;


-- funds with expense ratio below 1%

select scheme_name, fund_house, category, expense_ratio_pct
from dim_fund
where expense_ratio_pct < 1
order by expense_ratio_pct;


-- transactions by transaction type

select transaction_type, count(*) as total_transactions, sum(amount_inr) as total_amount
from fact_transactions
group by transaction_type
order by total_transactions desc;


-- top 10 funds by 5-year returns

select top 10 f.scheme_name, f.fund_house, p.return_5yr_pct
from dim_fund f
join fact_performance p on f.amfi_code = p.amfi_code
where p.return_5yr_pct is not null
order by p.return_5yr_pct desc;


-- monthly average nav by fund

select f.scheme_name, year(n.date_key) as nav_year, month(n.date_key) as nav_month, avg(n.nav) as average_nav
from fact_nav n
join dim_fund f on n.amfi_code = f.amfi_code
group by f.scheme_name, year(n.date_key), month(n.date_key)
order by f.scheme_name, nav_year, nav_month;


-- latest aum by fund house

select fund_house, date_key, aum_crore, num_schemes
from fact_aum
where date_key = (select max(date_key) from fact_aum)
order by aum_crore desc;


-- fund performance vs benchmark

select f.scheme_name, f.fund_house, p.return_3yr_pct, p.benchmark_3yr_pct, p.alpha
from dim_fund f
join fact_performance p on f.amfi_code = p.amfi_code
order by p.alpha desc;