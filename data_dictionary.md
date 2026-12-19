
# Bluestock Mutual Fund Analytics
## Data Dictionary

This document contains details about the tables used in my Mutual Fund Analytics project. It explains what each table stores, the columns available in it, and what those columns represent.

## 1. dim_fund

This table contains the basic details of all mutual fund schemes used in the project. It includes information such as scheme name, fund house, category, benchmark and expense ratio.

**Source file:** `01_fund_master.csv`

| Column | Data Type | Description |
|---|---|---|
| amfi_code | BIGINT | Unique code assigned to each mutual fund scheme |
| fund_house | VARCHAR(100) | Name of the mutual fund company |
| scheme_name | VARCHAR(255) | Name of the mutual fund scheme |
| category | VARCHAR(50) | Main category of the fund |
| sub_category | VARCHAR(100) | More specific category of the fund |
| plan | VARCHAR(50) | Type of scheme plan |
| launch_date | DATE | Date when the scheme was launched |
| benchmark | VARCHAR(255) | Index used to compare fund performance |
| expense_ratio_pct | FLOAT | Annual expense ratio of the fund |
| exit_load_pct | FLOAT | Exit load charged when units are redeemed |
| min_sip_amount | BIGINT | Minimum amount required to start a SIP |
| min_lumpsum_amount | BIGINT | Minimum lump-sum investment amount |
| fund_manager | VARCHAR(150) | Name of the fund manager |
| risk_category | VARCHAR(50) | Risk level of the scheme |
| sebi_category_code | VARCHAR(20) | SEBI category code |

**Primary Key:** `amfi_code`

## 2. dim_date

I created this table to store calendar information. It helps in analysing data by day, month, quarter and year.

**Source:** Generated using SQL from the date ranges in the datasets.

| Column | Data Type | Description |
|---|---|---|
| date_key | DATE | Unique date |
| day | INT | Day of the month |
| month | INT | Month number |
| month_name | VARCHAR(20) | Name of the month |
| quarter | INT | Quarter of the year |
| year | INT | Calendar year |

**Primary Key:** `date_key`

## 3. fact_nav

This table stores the historical Net Asset Value (NAV) of mutual fund schemes. It helps track how the NAV of a fund changes over time.

**Source file:** `02_nav_history.csv`

| Column | Data Type | Description |
|---|---|---|
| amfi_code | BIGINT | Identifies the mutual fund scheme |
| date_key | DATE | Date on which the NAV was recorded |
| nav | DECIMAL(18,4) | Net Asset Value of the scheme |

**Primary Key:** `amfi_code + date_key`

**Foreign Keys:** `amfi_code` references `dim_fund`, and `date_key` references `dim_date`.

## 4. fact_transactions

This table contains investor transaction details. It includes the type of transaction, investment amount and some basic investor information.

**Source file:** `08_investor_transactions.csv`

| Column | Data Type | Description |
|---|---|---|
| transaction_id | BIGINT | Unique ID generated for each transaction |
| investor_id | VARCHAR(100) | ID of the investor |
| transaction_date | DATE | Date of the transaction |
| amfi_code | BIGINT | Mutual fund scheme code |
| transaction_type | VARCHAR(30) | Type of transaction, such as SIP, Lumpsum or Redemption |
| amount_inr | DECIMAL(18,2) | Transaction amount in Indian rupees |
| state | VARCHAR(100) | Investor's state |
| city | VARCHAR(100) | Investor's city |
| city_tier | VARCHAR(20) | Tier classification of the city |
| age_group | VARCHAR(30) | Age group of the investor |
| gender | VARCHAR(20) | Gender of the investor |
| annual_income_lakh | DECIMAL(10,2) | Annual income in lakhs |
| payment_mode | VARCHAR(50) | Mode used for payment |
| kyc_status | VARCHAR(30) | KYC verification status |

**Primary Key:** `transaction_id`

**Foreign Keys:** `amfi_code` references `dim_fund`, and `transaction_date` references `dim_date`.

## 5. fact_performance

This table stores the performance details of mutual fund schemes. It includes returns for different periods along with risk-related measures.

**Source file:** `07_scheme_performance.csv`

| Column | Data Type | Description |
|---|---|---|
| amfi_code | BIGINT | Mutual fund scheme code |
| return_1yr_pct | FLOAT | Return generated over one year |
| return_3yr_pct | FLOAT | Return generated over three years |
| return_5yr_pct | FLOAT | Return generated over five years |
| benchmark_3yr_pct | FLOAT | Benchmark return over three years |
| alpha | FLOAT | Measure of return compared with the expected return |
| beta | FLOAT | Indicates how the fund moves compared to the market |
| sharpe_ratio | FLOAT | Measures return in relation to overall risk |
| sortino_ratio | FLOAT | Measures return in relation to downside risk |
| std_dev_ann_pct | FLOAT | Annualised standard deviation |
| max_drawdown_pct | FLOAT | Largest decline in fund value |
| aum_crore | BIGINT | Assets under management in crores |
| expense_ratio_pct | FLOAT | Expense ratio of the scheme |
| morningstar_rating | INT | Morningstar rating |
| risk_grade | VARCHAR(50) | Risk grade assigned to the scheme |

**Primary Key:** `amfi_code`

**Foreign Key:** `amfi_code` references `dim_fund`.

## 6. fact_aum

This table stores the Assets Under Management (AUM) details of different fund houses. It helps compare their AUM over different reporting dates.

**Source file:** `03_aum_by_fund_house.csv`

| Column | Data Type | Description |
|---|---|---|
| date_key | DATE | Date of the AUM report |
| fund_house | VARCHAR(100) | Name of the fund house |
| aum_lakh_crore | DECIMAL(18,4) | AUM measured in lakh crore |
| aum_crore | DECIMAL(18,2) | AUM measured in crore |
| num_schemes | INT | Number of schemes managed by the fund house |

**Primary Key:** `date_key + fund_house`

**Foreign Key:** `date_key` references `dim_date`.

## Source Files

The following CSV files are used in the database tables:

| CSV File | Purpose |
|---|---|
| 01_fund_master.csv | Mutual fund scheme details |
| 02_nav_history.csv | Historical NAV information |
| 03_aum_by_fund_house.csv | AUM details by fund house |
| 07_scheme_performance.csv | Fund returns and performance details |
| 08_investor_transactions.csv | Investor transaction information |

The other processed CSV files are also retained in the project for use in further analysis.
