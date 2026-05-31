# 📦 Supply Chain Data Analytics — End-to-End Project

![Python](https://img.shields.io/badge/Python-3.10-blue?logo=python&logoColor=white)
![MySQL](https://img.shields.io/badge/MySQL-8.0-4479A1?logo=mysql&logoColor=white)
![Power BI](https://img.shields.io/badge/Power%20BI-Desktop-F2C811?logo=powerbi&logoColor=black)
![Gen AI](https://img.shields.io/badge/Generative%20AI-Assisted-8A2BE2?logo=openai&logoColor=white)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)


> **A complete, production-grade data analytics project** that takes raw retail supply chain data from Excel files, cleans and engineers it through Python (Pandas), loads it into a MySQL relational database for analytical querying, and delivers an interactive Power BI dashboard for executive decision-making.

---

## 📋 Table of Contents

- [Project Overview](#-project-overview)
- [Business Problem](#-business-problem)
- [Tech Stack](#-tech-stack)
- [Dataset Description](#-dataset-description)
- [Project Architecture](#-project-architecture)
- [Key Performance Indicators (KPIs)](#-key-performance-indicators-kpis)
- [Repository Structure](#-repository-structure)
- [Setup & Installation](#-setup--installation)
- [Key Findings & Insights](#-key-findings--insights)
- [Power BI Dashboard](#-power-bi-dashboard)
- [Author](#-author)

---

## 🎯 Project Overview

This project simulates a real-world data analyst role within a multi-store retail company operating across the United States. The company sells products through both online and in-store channels and needs a unified analytics solution to monitor sales performance, track inventory health, and understand customer purchasing behavior.

**The project follows the complete data analytics lifecycle:**

```
Raw Excel Data → Python (Clean & Transform) → MySQL (Query & Analyze) → Power BI (Visualize)
```

---

## 💼 Business Problem

> The management team lacks a centralized, interactive view of sales and inventory data across all stores, products, and regions. Without this visibility, the company risks losing revenue from underperforming stores, running out of stock on popular products, wasting money on excess inventory, and missing growth opportunities.

### Key Risks Addressed
| Risk | Impact |
|------|--------|
| **Revenue Blind Spots** | Underperforming stores/products go unnoticed for months |
| **Stockouts** | Customers leave empty-handed, losing sales |
| **Excess Inventory** | Slow-moving products waste warehouse space and capital |
| **Missed Growth** | No data-driven insight into where to invest next |

---

## 🛠 Tech Stack

| Tool | Purpose |
|------|---------|
| **Python 3.10** | Data cleaning, transformation, and loading (ETL) |
| **Pandas** | DataFrame operations, deduplication, type casting |
| **SQLAlchemy + PyMySQL** | Python-to-MySQL database connection |
| **MySQL 8.0** | Relational database for structured querying |
| **MySQL Workbench** | SQL IDE for writing and testing analytical queries |
| **Power BI Desktop** | Interactive dashboard and data visualization |
| **Jupyter Notebook** | Iterative Python development and documentation |
| **Generative AI** | Code debugging, syntax generation, and logic validation |

---

## 📊 Dataset Description

The dataset contains **7 Excel files** representing a star schema of retail operations:

### Dimension Tables (Descriptive)
| File | Records | Description |
|------|---------|-------------|
| `D_CUSTOMER.xlsx` | ~7,500 | Customer demographics — name, location, age, gender, loyalty status |
| `D_PRODUCT.xlsx` | ~500 | Product catalog — name, type, family, product line, SKU, price |
| `D_STORE.xlsx` | ~50 | Store details — location, size, employees, rent, online ordering flag |
| `4_5_4_CALENDAR.xlsx` | ~1,800 | Retail fiscal calendar — year, quarter, period, week |

### Fact Tables (Transactional)
| File | Records | Description |
|------|---------|-------------|
| `F_SALES.xlsx` | ~500,000 | Transaction records — order ID, customer, store, date, purchase method |
| `F_POINT_OF_SALE.xlsx` | ~700,000 | Line items — order ID, product, quantity, sales amount, cost amount |
| `F_INVENTORY_ADJUSTED.xlsx` | ~500 | Current stock snapshot — product, quantity on hand, cost |

**Total data processed:** ~60+ MB across 1.2 million+ records

---

## 🏗 Project Architecture

```
┌─────────────────────────────────────────────────────────────────────┐
│                        DATA SOURCES                                 │
│   Excel Files: Sales, POS, Customer, Product, Store, Calendar,     │
│                Inventory                                            │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   PYTHON (ETL PIPELINE)                              │
│   • Load 7 Excel files with Pandas                                  │
│   • Data profiling: nulls, duplicates, outliers, dtypes             │
│   • Clean: deduplication, type casting, standardization             │
│   • Export cleaned DataFrames to MySQL via SQLAlchemy                │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   MySQL DATABASE                                    │
│   • Star Schema: 3 fact + 4 dimension tables                        │
│   • Indexed foreign keys for performance                            │
│   • 11 KPI queries + 5 advanced analytical queries                  │
│   • Data verification & exploration queries                         │
└──────────────────────────┬──────────────────────────────────────────┘
                           │
                           ▼
┌─────────────────────────────────────────────────────────────────────┐
│                   POWER BI DASHBOARD                                 │
│   • Connected to MySQL (or Excel import)                            │
│   • 3-page interactive dashboard                                    │
│   • DAX measures for dynamic KPIs                                   │
│   • Cross-filtering, drill-through, and slicers                     │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 📈 Key Performance Indicators (KPIs)

| # | KPI | SQL Query | Business Question |
|---|-----|-----------|-------------------|
| 1 | **Total Revenue, Cost & Profit Margin** | KPI 1 | What is our overall financial health? |
| 2 | **Return Rate** | KPI 2 | How many transactions are returns vs purchases? |
| 3 | **Revenue by Store Region** | KPI 3 | Which regions generate the most revenue? |
| 4 | **Revenue by Product Family** | KPI 4 | Which product categories drive sales? |
| 5 | **Loyalty vs Non-Loyalty Revenue** | KPI 5 | Do loyalty members spend more? |
| 6 | **Monthly Revenue Trend** | KPI 6 | What are the seasonal sales patterns? |
| 7 | **Top 10 Products by Revenue** | KPI 7 | Which individual products are best sellers? |
| 8 | **Bottom 10 Products** | KPI 8 | Which products are underperforming? |
| 9 | **Inventory Health (Stock-to-Sales)** | KPI 9 | Are we overstocked or understocked? |
| 10 | **Revenue per Employee** | KPI 10 | Which stores are most efficient? |
| 11 | **Customer Segmentation** | KPI 11 | How do different demographics spend? |

### Advanced Analytics
- Weekend vs Weekday Revenue Comparison
- Top 5 Customers by Total Spend
- Store Performance Ranking (using `RANK()`)
- Product Profitability Analysis (Highest Margin Products)
- Year-over-Year Revenue Growth

---

## 📂 Repository Structure

```
Supply-Chain-Data-Analytics/
│
├── 📄 README.md                              ← You are here
│
├── 📄 AI_Prompts_Used.md                      ← Detailed log of AI assistance
│
├── 📁 data/                                   ← Raw Excel datasets
│   ├── 4_5_4_CALENDAR.xlsx
│   ├── D_CUSTOMER.xlsx
│   ├── D_PRODUCT.xlsx
│   ├── D_STORE.xlsx
│   ├── F_SALES.xlsx
│   ├── F_POINT_OF_SALE.xlsx
│   └── F_INVENTORY_ADJUSTED.xlsx
│
├── 📁 python/                                 ← Python ETL & Analysis
│   └── Complete_Supply_Chain_Analysis.ipynb
│
├── 📁 sql/                                    ← SQL Queries & Analysis
│   └── Complete_SQL_Analysis.sql
│
├── 📁 powerbi/                                ← Power BI Dashboard
│   ├── Supply_Chain_Dashboard.pbix            ← Dashboard file (if available)
│   └── PowerBI_Dashboard_Guide.txt            ← Step-by-step build guide
│
├── 📁 docs/                                   ← Documentation & Case Study
│   ├── Case_Study.md                          ← Full case study write-up
│   ├── Business_Problem_Definition.md         ← Problem statement & scope
└── └── Business_Analysis_Report.md            ← Findings & recommendations

```

---

## ⚙ Setup & Installation

### Prerequisites
- Python 3.10+
- MySQL Server 8.0+
- Power BI Desktop (Windows)
- Jupyter Notebook

### Step 1: Clone the Repository
```bash
git clone https://github.com/YOUR_USERNAME/Supply-Chain-Data-Analytics.git
cd Supply-Chain-Data-Analytics
```

### Step 2: Install Python Dependencies
```bash
pip install pandas openpyxl sqlalchemy pymysql matplotlib seaborn
```

### Step 3: Run the Python Notebook
Open `python/Complete_Supply_Chain_Analysis.ipynb` in Jupyter Notebook. Run all cells to:
- Load and clean the 7 Excel datasets
- Perform exploratory data analysis
- Export cleaned tables to MySQL (`supply_chain_db`)

### Step 4: Run SQL Analysis
Open `sql/Complete_SQL_Analysis.sql` in MySQL Workbench.
- Execute the indexing commands first (Section 2.5)
- Run each KPI query to validate results

### Step 5: Build Power BI Dashboard
Open Power BI Desktop and follow the step-by-step instructions in `powerbi/PowerBI_Dashboard_Guide.txt` to:
- Connect to MySQL (or import Excel files directly)
- Set up the Star Schema data model
- Create DAX measures
- Build the 3-page interactive dashboard

---

## 🔍 Key Findings & Insights

### Sales Performance
- **Total Revenue:** $300M+ across 5 years (2019–2023)
- **Profit Margin:** Consistent ~39% gross margin across all product families
- **YoY Growth:** Strong growth from 2019–2022, with a decline in 2023 (partial year data)

### Customer Behavior
- **Loyalty Program:** Loyalty members generate significantly higher average order values
- **Purchase Method:** Relatively even split between online and in-store channels
- **Top Demographics:** Specific age groups and customer types drive disproportionate revenue

### Inventory Health
- Several products show high stock-to-sales ratios (potential overstock)
- Some high-demand products have low inventory, risking stockouts

### Store Efficiency
- Revenue per employee varies significantly across stores, highlighting optimization opportunities
- Regional performance differences suggest targeted marketing could improve underperforming areas

---

## 📊 Power BI Dashboard

The interactive dashboard is organized into 3 pages:

| Page | Purpose | Key Visuals |
|------|---------|-------------|
| **Executive Overview** | High-level business metrics | KPI cards, revenue trend line, regional map, product family breakdown |
| **Product & Customer** | Deep-dive into products and demographics | Top 10 products, loyalty analysis, age group segmentation |
| **Store Performance** | Store-level operational metrics | Store ranking table, regional comparison, size vs revenue scatter |

### 🖥️ Page 1 — Executive Overview
![Executive Overview](https://github.com/krishnaprasadc-1810/Supply-Chain-Data-Analytics-End-to-End-Project/blob/8c796a72847749d16505d1ff96b5201a4d7b60ce/Project%20Data/screenshot/Overview.png)

### 🔍 Page 2 — Insight (Product & Customer)
![Insight Dashboard](https://github.com/krishnaprasadc-1810/Supply-Chain-Data-Analytics-End-to-End-Project/blob/8c796a72847749d16505d1ff96b5201a4d7b60ce/Project%20Data/screenshot/Insight.png)

### 🏪 Page 3 — Store Performance
![Store Performance](https://github.com/krishnaprasadc-1810/Supply-Chain-Data-Analytics-End-to-End-Project/blob/8c796a72847749d16505d1ff96b5201a4d7b60ce/Project%20Data/screenshot/Performance.png)

> 💡 **Note:** The `.pbix` file requires Power BI Desktop to open. 


## 👤 Author

**Krishna Prasad C** — Data Analyst

- This project demonstrates proficiency in the complete data analytics stack:
  - **Python** for data engineering and ETL
  - **SQL** for relational querying and business analytics
  - **Power BI** for interactive data visualization
  - **Generative AI** for accelerated problem solving and code optimization
  - **Business Acumen** for translating data into actionable insights

> 🤖 **Note on AI Usage:** I utilized Generative AI as a productivity tool during this project to troubleshoot syntax, validate logic, and accelerate repetitive tasks. For a full breakdown of what I built myself versus how AI assisted me, please refer to the `AI_Prompts_Used.md` file.

---



⭐ **If you found this project helpful, please consider giving it a star!**

