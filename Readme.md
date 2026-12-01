# 🇮🇪 Irish Insurance Market Monitor

**An end-to-end BI project on 8 years of Solvency II data for Ireland's insurance sector (2017–2024).**
Python scrapes and cleans the Central Bank of Ireland's SFCR data, MySQL and SQL turn it into a star schema, and a 6-page Power BI report answers the questions a board or regulator would ask.

**[▶ Open the live dashboard](https://app.powerbi.com/view?r=eyJrIjoiNDEzZmIyMTYtYTNjMy00NTBmLTlhY2UtMTdkMjIzNmEzZmM5IiwidCI6IjZlNGU1NTZmLTQxYTItNDJmOS1hZDUwLTQxODk0ZDcwNzhkZCIsImMiOjEwfQ%3D%3D)** · **[📄 Read the findings report](https://drive.google.com/file/d/1itw7oS6WL1I5JZsjLPqr7s2to1qaKR-i/view?usp=sharing)** ([PDF in repo](docs/Irish_Insurance_Market_Monitor_Findings_Report.pdf))

![Home page](docs/images/home.png)

| 8 years | 214 insurers | 1,435 SFCR filings | 342,017 data points | 177 DAX measures |
|:-:|:-:|:-:|:-:|:-:|

---

## Key findings

| # | Finding | Evidence |
|---|---|---|
| 1 | **The market grew 49%, driven by non-life** | GWP €73.3bn (2017) → €109.1bn (2024). Non-life more than doubled (€25.2bn → €52.3bn), life +18%. |
| 2 | **Ireland is a European hub, not a domestic market** | Ireland is the home country for only 15–20% of premium in the country split. In 2022 the UK (€16.4bn) wrote more through Irish insurers than Ireland (€14.5bn). Reinsurers grew from €16.3bn to €37.4bn. |
| 3 | **Brexit is visible in 2019** | 9 new insurers brought €19.2bn of assets (mostly XL Insurance Company SE). Sector assets jumped from €356bn to €465bn in one year. |
| 4 | **The 2024 "Irish market" drop is a redomiciliation** | Zurich Insurance plc (€7.4bn GWP) moved to Germany in Jan 2024. Irish-market share fell from 32.8% to 25.6%, but like-for-like Irish non-life brands **grew 9%**. |
| 5 | **Underwriting profit rose 7×, from cutting costs** | Non-life combined ratio 97.4% → 91.2%, underwriting result €0.35bn → €2.50bn. The expense ratio fell 9 pts while the loss ratio rose (62.7% → 65.6%). |
| 6 | **Claims inflation in motor and health** | Motor loss ratio 57.8% (2020) → 72.9% (2024), accident & health 70.2% → 86.7%. Assistance (129%), private health (102.7%) and motor TPL (100.0%) lost money in 2024. |
| 7 | **Strong capital, with life cover thinning** | Market SCR coverage 177% (€50.7bn own funds vs €28.7bn SCR). No insurer below 100%, 6 in the 100–130% zone. Life coverage 179% → 162%, non-life 182% → 197%. |
| 8 | **More competition, but niches stay concentrated** | Average non-life HHI 2,621 → 2,157, and highly concentrated lines 7 → 5. Assistance (HHI 7,775, 9 insurers) is the most concentrated line. |

The full analysis, with charts, definitions and limitations, is in the **[findings report](docs/Irish_Insurance_Market_Monitor_Findings_Report.pdf)**.

---

## The dashboard

| Page | Question it answers |
|---|---|
| **Home** | Tile navigation to every page |
| **1 · Market Overview** | How big is the market, how fast is it growing, and who writes it? |
| **2 · Underwriting Performance** | Is the business profitable? Loss, expense and combined ratios by product |
| **3 · Reinsurance** | How much risk is passed to reinsurers, and how much comes back? |
| **4 · Solvency & Capital** | Are insurers safely capitalised? SCR coverage bands and a watch-list |
| **5 · Competition & Geography** | How concentrated is each market, and where is the premium written? |

<table>
<tr><td><img src="docs/images/page1.png" alt="Market Overview"></td><td><img src="docs/images/page2.png" alt="Underwriting Performance"></td></tr>
<tr><td><img src="docs/images/page3.png" alt="Reinsurance"></td><td><img src="docs/images/page4.png" alt="Solvency and Capital"></td></tr>
</table>

**Design:** 1600×900 canvas, light theme with Irish-tricolour accents ([theme JSON](Power%20bi%20Theme/Irish_Insurance_Theme.json)), KPI cards with year-on-year change, synced slicers, bookmark drill-downs and a Home page navigator.

---

## How it works

```
CBI website ──► 01_scraper ──► 02_cleaning ──► 03_db_connector ──► 04_transform ──► Power BI
 (8 files)      requests +      pandas: names,    SQLAlchemy →       13 ordered SQL     23 SQL queries
                BeautifulSoup   dates, numbers,    MySQL `inssource`   files → dims,      → star/snowflake
                                problem flags      + load log          facts & marts      model, 177 measures
```

- **One-click pipeline:** `src/pipeline.ipynb` runs every step with papermill (scrape → clean and load each year → transform) and writes a log folder per run.
- **Re-runnable:** each year is replaced, never duplicated. An `etl_control` table runs the SQL files in step order, and `etl_run_log` records every run.
- **Business rules in data, not code:** the product hierarchy, measures, countries and the Irish-market insurer list live in `config/reference/*.csv`.
- **Secrets stay local:** the database password is read from a `.env` file that is git-ignored.

### Data model

| Layer | Tables |
|---|---|
| Source | `inssource`: 342k cleaned rows (insurer × filing × template cell) |
| Dimensions | `dim_year`, `dim_filing`, `dim_insurer`, `dim_product`, `dim_measure`, `dim_country` |
| Facts | `fact_premium_claims`, `fact_premium_claims_country`, `fact_balance_sheet`, `fact_solvency` |
| Marts | `fact_product_performance`, `fact_insurer_performance`, `fact_market_product` (HHI, insurers writing) |
| Power BI | 7 dimensions + 10 sub-dimensions + 6 numeric-only fact tables (`sql/powerbi/`) |

Solvency II templates used: **S.02.01** balance sheet · **S.05.01** premiums, claims and expenses by line · **S.05.02** by country · **S.23.01** own funds and SCR.

---

## Repository structure

```
config/
  db_setting.ipynb          MySQL connection helpers (reads .env)
  setting.ipynb             CBI web addresses
  reference/*.csv           product hierarchy, measures, countries, insurer segments
src/
  01_scraper.ipynb          downloads new or replaced CBI files
  02_cleaning.ipynb         cleans one year (pandas)
  03_db_connector.ipynb     loads that year into MySQL
  04_transform.ipynb        loads reference data, runs every SQL transform
  pipeline.ipynb            runs the whole pipeline
sql/
  control/                  etl_control and etl_run_log tables
  transform/                13 transform files (dimensions, facts, marts)
  powerbi/                  23 queries Power BI loads (dims, sub-dims, facts)
Power bi Theme/
  Irish_Insurance_Theme.json
Irish Insurance Profile.pbix  the Power BI report
docs/
  Irish_Insurance_Market_Monitor_Findings_Report.pdf
  images/                   dashboard screenshots
```

## Run it yourself

1. Install MySQL 8 and Python 3.10+.
2. `pip install -r requirements.txt`
3. Copy `.env.example` to `.env` and fill in your MySQL details (`DB_PASSWORD=...`).
4. Open `src/pipeline.ipynb` → **Restart** → **Run All**. The first run downloads 2017–2024 and builds every table in about 3 minutes.
5. Open `Irish Insurance Profile.pbix` and refresh against your local database.

## Data notes

- **Source:** [Central Bank of Ireland – SFCR repository](https://www.centralbank.ie/regulation/industry-market-sectors/insurance-reinsurance/solvency-ii/solvency-and-financial-condition-report-repository) (public data).
- S.05.01 is **worldwide** business of Irish-authorised insurers, including EU branches. Use the country split for Ireland-only premium.
- The country split (S.05.02) covers the home country plus the top 5 countries and was published for 2017–2022 only.
- "Irish market" = 18 insurers tagged in `config/reference/insurer_segment.csv`.
- Two insurers filed twice in one year (year-end change); the later filing is used.
- Combined ratio is non-life only. Ratios are premium-weighted.

---

**Author:** Pritesh Acharya · Data & BI Analyst · Power BI · SQL · Python

*Independent personal project, not affiliated with or endorsed by the Central Bank of Ireland.*
