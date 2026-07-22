# 📦 Retail Stockout & Revenue Loss Analysis

An end-to-end analytics project that identifies stockout patterns across regions and product categories, quantifies their revenue impact, and simulates a data-driven reorder strategy — built using **PostgreSQL, Python (EDA), and Power BI**.

---

## 🧭 Project Overview (STAR Method)

### 🔴 Situation
Retail stores frequently run out of stock on certain SKUs. On the surface, these stockouts look infrequent and low-priority — but their true cost to revenue was never quantified, making it hard for decision-makers to justify investing in a better inventory policy.

### 🎯 Task
Analyze historical inventory and sales data to:
- Quantify how much revenue is actually lost due to stockouts
- Identify which regions and product categories are most affected
- Test whether a smarter reorder policy could meaningfully reduce this loss

### ⚙️ Action
1. **Data Cleaning** — Cleaned and prepared raw data (`retail_store_inventory.csv` → `inventory_data_cleaned.csv`) to remove inconsistencies before analysis.
2. **SQL Analysis** — Set up the database schema (`PSQL Setup.sql`) and wrote analytical queries (`SQL Analysis.sql`) to compute stockout counts and revenue lost by region, product, and category.
3. **Python EDA** — Explored the cleaned dataset (`Cleaning+EDA.ipynb`) using pandas/matplotlib to surface patterns — notably that stockout *frequency* was low, but revenue *impact* per stockout event was high.
4. **Reorder Simulation** — Built a reorder-point simulation (`Recommendation_Simulation.sql`) comparing the current static reorder policy against a dynamic, volatility-based model.
5. **Dashboard** — Designed an interactive Power BI dashboard (`Supplychain_Dashboard.pbix`) with KPI cards, trend charts, category/region breakdowns, and a detail table — styled consistently for executive presentation.

### 📈 Result
- Quantified total revenue lost to stockouts at **≈ ₹9.51 Lakh**
- Found that low-frequency stockouts on high-value SKUs disproportionately drive revenue loss
- Simulation showed a dynamic, volatility-based reorder policy reduces stockout rate from **3.54% to 0.71%**, recovering an estimated **₹7.65 Lakh** in revenue

---

## 🖼️ Dashboard Preview

*(Add your final dashboard screenshot here, e.g. `assets/dashboard_screenshot.png`)*

---

## 🛠️ Tech Stack

| Layer            | Tools Used                          |
|-------------------|--------------------------------------|
| Data Cleaning     | Python (pandas)                      |
| Data Extraction   | PostgreSQL (SQL)                     |
| EDA & Simulation  | Python (pandas, numpy, matplotlib)   |
| Visualization     | Power BI                             |

---

## 📁 Repository Structure

```
├── retail_store_inventory.csv        # Raw dataset
├── inventory_data_cleaned.csv        # Cleaned dataset
├── PSQL Setup.sql                    # Database/schema setup
├── SQL Analysis.sql                  # Core stockout & revenue queries
├── Cleaning+EDA.ipynb                # Python data cleaning & EDA
├── Recommendation_Simulation.sql     # Reorder-point strategy simulation
├── Supplychain_Dashboard.pbix        # Power BI dashboard
└── README.md
```

---

## 🚀 How to Reproduce

1. Load `retail_store_inventory.csv` into PostgreSQL using `PSQL Setup.sql`.
2. Run `SQL Analysis.sql` to generate stockout and revenue-lost aggregates.
3. Open `Cleaning+EDA.ipynb` to reproduce the cleaning steps and exploratory analysis.
4. Run `Recommendation_Simulation.sql` to compare the current vs. dynamic reorder policy.
5. Open `Supplychain_Dashboard.pbix` in Power BI Desktop to explore the interactive dashboard.

---

## 📌 Author

**Akash Kashyap**
[GitHub: akashkashyap000](https://github.com/akashkashyap000)
