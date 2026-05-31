# 🤖 AI Assistance Log — Supply Chain Data Analytics Project

## Purpose of This Document

I'm a Data Analyst, and like most analysts working today, I used Generative AI during this project. I'm not hiding that — I'm documenting it, because I think *how* you use AI matters more than whether you use it at all.

This file is a specific, honest record of the moments where I turned to AI for help and the exact prompts I used. What you won't find here is AI making decisions for me. Every call on what to measure, how to structure the data, what the results meant, and what to recommend to the business — that was all mine.

---

## What I Did Myself (No AI)

- Reviewed all 7 raw Excel files and understood the data structure: `F_SALES`, `F_POINT_OF_SALE`, `F_INVENTORY_ADJUSTED`, `D_CUSTOMER`, `D_PRODUCT`, `D_STORE`, `4_5_4_CALENDAR`
- Identified the core business problem: the company had no centralized view of revenue, inventory, or customer behavior across 50+ U.S. stores
- Chose which 11 KPIs to calculate and why each one was relevant to a retail executive
- Designed the Star Schema: 3 fact tables (`sales`, `pos`, `inventory`) connected to 4 dimension tables (`customer`, `product`, `store`, `calendar`)
- Decided the load order to respect foreign key constraints (dimensions first, then fact tables)
- Ran every SQL query in MySQL Workbench, checked the output, and verified it made sense against the raw data
- Interpreted every result — for example, I noticed the 2023 revenue drop of -73.41% was likely a partial-year data issue, not a real business collapse
- Chose all chart types for the Power BI dashboard and arranged the 3-page layout

---

## Phase 0 — Business Problem & Project Planning

Before writing a single line of code, I reviewed all 7 Excel files to understand what data I was working with. I made the decision to build this as an end-to-end project covering Python, MySQL, and Power BI. Once I had a clear picture of the data, I used AI to help structure the business framing.

> **Prompt I used:**
> *"I have a retail supply chain dataset with 7 Excel files: a Sales fact table, a POS (Point of Sale) fact table, an Inventory table, and dimension tables for Customer, Product, Store, and Calendar. The company operates 50+ stores across the US. Help me write a clear, professional business problem statement for a data analytics portfolio project."*

I used the AI output as a starting draft, then rewrote it in my own words after reviewing what the data actually showed.

---

After reviewing the data I had a shortlist of KPIs in mind. I used AI to pressure-test my thinking.

> **Prompt I used:**
> *"Based on a retail supply chain dataset with sales, inventory, customer, product, and store tables, suggest the most important KPIs a retail chain executive would want to track — specifically around revenue performance, inventory health, and customer behavior."*

The AI suggested several — I kept 11 that made sense for this data and dropped ones that couldn't be calculated from my available columns (e.g., customer lifetime value required purchase history that wasn't granular enough).

---

> **Prompt I used:**
> *"Review my list of 11 KPIs and tell me if any are redundant or if I'm missing something important from a business analytics perspective: Total Revenue & Profit Margin, Return Rate, Revenue by Region, Revenue by Product Family, Loyalty vs Non-Loyalty, Monthly Revenue Trend, Top 10 Products, Bottom 10 Products, Inventory Stock-to-Sales Ratio, Revenue per Employee, Customer Segmentation by Type and Age Group."*

AI confirmed the list was solid and suggested adding a Weekend vs Weekday analysis — which I included as an advanced query (Query 5.1 in the SQL file).

---

## Phase 1 — Understanding the Dataset (Python + Pandas)

After loading all 7 Excel files using `pd.read_excel()`, I ran a diagnostic pass on every table. I noticed `F_POINT_OF_SALE.xlsx` had an unusually high row count and suspected duplicates. I knew I needed to deduplicate it, but I wasn't sure of the right strategy for a transactional fact table.

> **Prompt I used:**
> *"I have a retail fact table called F_POINT_OF_SALE with around 700,000 rows. When I run `df.duplicated().sum()` I get a large number of duplicates. What is the safest way to deduplicate a transactional fact table in Pandas — should I drop all duplicates or keep the last occurrence? The table has columns like ORDER_NUMBER, PRODUCT_KEY, SALES_AMOUNT, SALES_QUANTITY, and COST_AMOUNT."*

AI explained the difference between `keep='first'` and `keep=False` and why for a POS table I should keep the first occurrence. I applied that logic and validated the row count after.

---

I also found that several date columns across `F_SALES.xlsx` and `4_5_4_CALENDAR.xlsx` were being loaded as `object` dtype instead of `datetime`, which would break my SQL date functions later.

> **Prompt I used:**
> *"My DATE column in a Pandas DataFrame is showing as object dtype after loading from Excel using pd.read_excel(). The values look like '2019-01-05'. How do I convert this column to a proper datetime format so it loads correctly into MySQL?"*

AI gave me the `pd.to_datetime(df['DATE'])` fix. I applied it across both the `sales` and `calendar` DataFrames.

---

Some column names in the raw Excel files had spaces (e.g., `Loyalty Program`, `Store Region`) which cause errors when used in SQL queries.

> **Prompt I used:**
> *"I'm loading a Pandas DataFrame into MySQL using SQLAlchemy to_sql(). Some of my column names have spaces in them like 'Loyalty Program' and 'Store Region'. How do I rename all columns at once to replace spaces with underscores before loading?"*

I used the one-liner AI provided: `df.columns = df.columns.str.replace(' ', '_')` across all DataFrames before the ETL load.

---

## Phase 2 — ETL Load into MySQL (SQLAlchemy)

When I first tried pushing the fact tables into MySQL, I hit a foreign key constraint error. The `pos` table had `PRODUCT_KEY` values that didn't exist in the `product` dimension table.

> **Prompt I used:**
> *"I'm getting this MySQL error when loading data from Python using SQLAlchemy: IntegrityError: (1452, 'Cannot add or update a child row: a foreign key constraint fails'). I'm trying to load a DataFrame called pos into a table that has a foreign key on PRODUCT_KEY referencing the product table. How do I find which rows are causing this?"*

AI explained the concept of orphan records and suggested using a Pandas anti-join. I then wrote the anti-join to check `pos['PRODUCT_KEY']` against `product['PRODUCT_KEY']` and dropped the unmatched rows before reloading.

---

> **Prompt I used:**
> *"What is the difference between if_exists='replace' and if_exists='append' in pandas to_sql()? Which one should I use if I'm running my ETL script multiple times and I want the table to always reflect the latest cleaned data?"*

This helped me decide to use `if_exists='replace'` for all 7 tables so that rerunning the notebook always produces a clean, consistent database state.

---

After successfully loading all 7 tables, my large JOIN queries between `pos` (700K rows) and `sales` (500K rows) were timing out in MySQL Workbench with `Error Code: 2013`.

> **Prompt I used:**
> *"My MySQL query is joining the pos table (~700,000 rows) with the sales table (~500,000 rows) on ORDER_NUMBER and it keeps timing out with Error Code 2013. The tables were loaded from Python using to_sql() and have no indexes. What indexes should I add to make these JOINs run efficiently?"*

Based on the response, I added indexes on `ORDER_NUMBER`, `PRODUCT_KEY`, `STORE_KEY`, and `CUST_KEY` using `ALTER TABLE`. The queries ran without timeout after that. These are the exact index lines now in `Section 2.5` of `Complete_SQL_Analysis.sql`.

---

## Phase 3 — SQL KPI Queries (MySQL Workbench)

I wrote most of the KPI queries myself once I understood the JOIN pattern between `pos`, `sales`, `product`, `store`, and `customer`. But for a few specific SQL concepts I got stuck on, I used AI.

**KPI 5 — Loyalty Program:** The `Loyalty Program` column in the `customer` table stored values as `1` and `0` integers. I needed to show them as readable labels in the query result.

> **Prompt I used:**
> *"In my MySQL query, I have a column called `Loyalty Program` in the customer table that contains 1 or 0. I want to display it as 'Loyalty Member' and 'Non-Member' in my SELECT output. The column name has a space in it. How do I handle this in MySQL?"*

AI showed me how to use backtick wrapping for the column name and a `CASE WHEN` statement — exactly what you see in KPI 5 of the SQL file:
```sql
CASE WHEN c.`Loyalty Program` = 1 THEN 'Loyalty Member' ELSE 'Non-Member' END
```

---

> **Prompt I used:**
> *"I want to find the Top 10 products by revenue and the Bottom 10 products by revenue. Is it better to write two separate queries with ORDER BY ASC and DESC and LIMIT 10, or can I combine them into a single result using UNION?"*

I ended up writing two separate queries (KPI 7 and KPI 8) because combining them with UNION would have mixed the context and made the output harder to read in Power BI.

---

**Query 5.3 — Store Performance Ranking:** I knew I wanted to rank all 50 stores by revenue, but I hadn't used a Window function in MySQL before.

> **Prompt I used:**
> *"How do I use a Window function in MySQL 8.0 to rank stores by total revenue? I want to show the rank number alongside STORE_NAME, STORE_REGION, STORE_SIZE, and Total_Revenue in a single result set without a subquery."*

I adapted the syntax into the Store Performance ranking query (Query 5.3), which now uses `RANK() OVER (ORDER BY SUM(p.SALES_AMOUNT) DESC)`.

---

**Query 5.5 — Year-over-Year Revenue Growth:** When I first ran the YoY query, the 2019 row returned `NULL` for `YoY_Growth_Pct` because there was no 2018 data to compare against.

> **Prompt I used:**
> *"My Year-over-Year revenue growth query uses a self-join on YEAR and YEAR + 1. The first year in my dataset (2019) is returning NULL for the growth percentage because there is no previous year. How do I handle this NULL gracefully — should I use COALESCE or IFNULL, or is there a better approach?"*

AI explained that for a baseline year, NULL is actually the correct and honest representation. It also confirmed that `LEFT JOIN` on `prev.YEAR = curr.YEAR + 1` was already the right approach. I kept the NULL for 2019 as-is and documented it in the Business Analysis Report as "— (Baseline)".

---

> **Prompt I used:**
> *"What is the difference between a CTE (WITH clause) and a subquery in MySQL? When would you use one over the other for readability and performance?"*

I used CTEs for the more complex queries like KPI 9 (Inventory Health / Stock-to-Sales Ratio) and Query 5.5 (YoY Growth) because the logic was easier to follow step-by-step.

---

## Phase 4 — Power BI & DAX

After connecting Power BI to `supply_chain_db` via the MySQL connector, the `DATE` column in the `sales` table was being recognized as a text field instead of a date, preventing the calendar hierarchy from forming.

> **Prompt I used:**
> *"In Power BI, after connecting to MySQL, my DATE column is showing as a text data type and there is no date hierarchy forming. The column was originally a datetime in MySQL. How do I fix this in Power Query so Power BI recognizes it as a proper date?"*

AI walked me through right-clicking the column in Power Query → `Change Type` → `Date`. The calendar hierarchy (Year, Quarter, Month, Day) appeared immediately after.

---

> **Prompt I used:**
> *"Explain the difference between 'Single' and 'Both' cross-filter direction in a Power BI relationship. When is it dangerous to use 'Both' in a star schema?"*

This helped me decide to keep all relationships as `Single` direction in my model, which prevents circular dependency issues when multiple fact tables are connected to the same dimension.

---

The `Loyalty Program` column was displaying as `1` and `0` in the donut chart on the Insight page.

> **Prompt I used:**
> *"In Power BI, my Loyalty Program column from MySQL shows as 1 and 0 in my donut chart legend. I want it to say 'Member' and 'Non-Member'. Should I fix this in Power Query using a conditional column, or write a DAX SWITCH measure?"*

I chose the Power Query approach — added a conditional column: `if [Loyalty Program] = 1 then "Member" else "Non-Member"`. This kept the data model clean without adding an extra DAX measure.

---

For the **YoY Revenue Growth DAX measure**, I needed a more complex formula involving `CALCULATE` and `SAMEPERIODLASTYEAR`.

> **Prompt I used:**
> *"Write a DAX measure for Year-over-Year Revenue Growth % in Power BI. I have a measure called [Total Revenue] already defined. I need the formula to use CALCULATE and SAMEPERIODLASTYEAR and handle divide-by-zero safely using DIVIDE. My date column is in the sales table."*

I took the formula AI gave me, replaced the placeholder table and column names with my actual ones (`sales[DATE]`), and cross-checked the output against my SQL Query 5.5 results to confirm they matched.

---

> **Prompt I used:**
> *"In Power BI, how do I add a Top N filter to a bar chart so it only shows the Top 10 Products by Revenue? I can see the Filters pane but I can't find the Top N option."*

AI explained that Top N filtering lives inside the Filters pane at the visual level — I had been looking in the wrong dropdown. Once I found it, I applied Top N filters to both the Top 10 Products bar chart on the Insight page.

---

## Phase 5 — Documentation & Portfolio

I wrote all the content for the README, Case Study, and Business Analysis Report myself. I used AI to review structure and language quality.

> **Prompt I used:**
> *"Review my README and make it more professional. It should clearly explain the business problem, the full tech stack, the project architecture, and the key findings. It should also be structured for GitHub so a recruiter can quickly understand the project."*

I used the AI feedback to restructure the README into clearly labelled sections with a table of contents, badges, architecture diagram, and KPI table. The content itself — the findings, numbers, and recommendations — I wrote based on my own SQL results.


---

## My Takeaway

Every time I used AI on this project, I had already:
1. Encountered the real problem in my actual data
2. Known enough about the topic to describe it precisely
3. Verified the AI's answer against my own environment before trusting it

AI made me faster at the parts that would have just cost time — like finding the right syntax for a Window function or debugging a constraint error. The analysis, the architecture, and the conclusions were mine.
