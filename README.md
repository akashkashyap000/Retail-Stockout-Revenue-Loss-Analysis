# Retail Stockout & Revenue Loss Analysis

Stockouts in this retail dataset are infrequent, so they are easy to ignore. This project puts a rupee figure on them, shows where the loss sits, and tests whether a better reorder policy would have prevented most of it.

**Tools:** PostgreSQL, Python (pandas, numpy, matplotlib), Power BI

![Dashboard](assets/dashboard.png)

## Business problem

When a store runs out of a SKU, the sale is lost, but the loss never appears in a report. Without a number it is hard to argue for a change in inventory policy. This analysis answers three questions:

- How much revenue is lost to stockouts?
- Which regions and product categories are hit hardest?
- Would a different reorder policy cut that loss in a meaningful way?

## Key findings

- Stockouts cost about **Rs. 9.52 lakh** (Rs. 951.72K) in lost revenue across 73,100+ inventory records, at a stockout rate of **3.54%**.
- The loss is **spread out, not concentrated**. By region it ranges from 23.5% of the total (South) to 26.2% (North), and the stockout rate is roughly 3.5% to 3.7% in every category, with Groceries slightly highest.
- The individual losses are small. The ten worst SKU and region combinations had one stockout each, about Rs. 1,600 apiece, and together make up under 2% of the total. The loss comes from many small events, not from a few problem products.
- Units sold are fairly steady across quarters (roughly 2.46M to 2.52M), so this is not a one-quarter spike.
- Replacing the static reorder point with a dynamic one based on demand volatility cuts the simulated stockout rate from **3.54% to 0.71%**, and the rate falls in every category.
- The estimated recovery is **Rs. 7.65 lakh** (Rs. 764.95K), about 80% of the lost revenue.

## Approach

1. **Cleaning.** Fixed inconsistencies in `retail_store_inventory.csv` and saved the result as `inventory_data_cleaned.csv`.
2. **SQL analysis.** Created the schema with `PSQL Setup.sql`, then used `SQL Analysis.sql` to calculate stockout counts and revenue lost by region, product and category.
3. **Exploratory analysis.** In `Cleaning+EDA.ipynb`, checked the pattern behind the numbers.
4. **Reorder simulation.** `Recommendation_Simulation.sql` compares the current static reorder policy with a dynamic, volatility-based one and measures the stockout rate under each.
5. **Dashboard.** `Supplychain_Dashboard.pbix` brings it together: KPI cards, quarterly units sold, stockout rate by category, revenue lost by region, current vs simulated stockout rate, and the ten worst SKUs.

## Recommendation

Because the loss comes from many small stockouts across all regions and categories, a fix aimed at a few SKUs would not recover much. The better move is a policy change: replace fixed reorder points with demand-based ones across the range.

## Limitations

- The Rs. 7.65 lakh is a **simulated** recovery on historical data, not a measured result. It assumes the past demand pattern continues.
- The comparison is limited to the stockout rate and revenue. It does not weigh any extra stock the new policy would require.

## Repository structure

```
assets/dashboard.png              dashboard screenshot
retail_store_inventory.csv        raw data
inventory_data_cleaned.csv        cleaned data
PSQL Setup.sql                    database and table setup
SQL Analysis.sql                  stockout and revenue-loss queries
Cleaning+EDA.ipynb                cleaning and exploratory analysis
Recommendation_Simulation.sql     reorder-point simulation
Supplychain_Dashboard.pbix        Power BI dashboard
README.md
```

## How to run

1. Load `retail_store_inventory.csv` into PostgreSQL using `PSQL Setup.sql`.
2. Run `SQL Analysis.sql` for the stockout and revenue-loss figures.
3. Open `Cleaning+EDA.ipynb` to repeat the cleaning and EDA.
4. Run `Recommendation_Simulation.sql` to compare the two reorder policies.
5. Open `Supplychain_Dashboard.pbix` in Power BI Desktop.

## Author

Akash Kashyap
[GitHub](https://github.com/akashkashyap000)
