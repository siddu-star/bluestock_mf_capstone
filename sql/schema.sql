    select max(date) from stg_nav_history
);

with daterange as (
    select @startdate as datevalue
    union all
    select dateadd(day, 1, datevalue)
    from daterange
    where datevalue < @enddate
)
insert into dim_date ( date_key, day, month, month_name, quarter, year)
select d.datevalue, day(d.datevalue), month(d.datevalue), datename(month, d.datevalue),datepart(quarter, d.datevalue), year(d.datevalue)from daterange d
where not exists ( select 1 from dim_date dd where dd.date_key = d.datevalue )
option (maxrecursion 0);




select count(*) as missing_dates from stg_nav_history s
left join dim_date d on s.date = d.date_key
where d.date_key is null;


select count(*) as missing_funds from stg_nav_history s
left join dim_fund f on s.amfi_code = f.amfi_code
where f.amfi_code is null;


select count(*) as duplicate_records from (
    select amfi_code, date from stg_nav_history
    group by amfi_code, date
    having count(*) > 1
) as duplicates;


insert into fact_nav ( amfi_code, date_key, nav )
select amfi_code, date, nav from stg_nav_history;


create table stg_transactions (
    investor_id varchar(20),
    transaction_date date,
    amfi_code bigint,
    transaction_type varchar(30),
    amount_inr decimal(18,2),
    state varchar(100),
    city varchar(100),
    city_tier varchar(20),
    age_group varchar(30),
    gender varchar(20),
    annual_income_lakh decimal(10,2),
    payment_mode varchar(50),