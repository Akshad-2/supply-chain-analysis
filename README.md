# SUPPLY CHAIN ANALYSIS

**SQL Analytics | Power BI Dashboard | Business Insights**

An end-to-end descriptive analysis of a 100-record supply-chain dataset using MySQL and Power BI. The project examines product sales, revenue, inventory, supplier quality, manufacturing, customer demographics, transportation and shipping performance.

---

## PROJECT OVERVIEW

The objective of this project is to turn the supplied supply-chain records into structured operational insights. MySQL is used for database inspection, data-quality checks, exploratory queries and business analysis. Power BI is used to present selected KPIs, comparisons and interactive dashboard views.

The work is descriptive and diagnostic. It identifies patterns and data issues that merit investigation; it does not establish causal relationships or represent an audited financial statement.

## DATASET SUMMARY

The primary table, `supply_chain_data`, contains **100 records and 24 columns**, with one distinct SKU per record.

| Dataset characteristic | Result |
|---|---:|
| Records | 100 |
| Unique SKUs | 100 |
| Product categories | 3 |
| Suppliers in the main table | 5 |
| Shipping carriers | 3 |
| Transportation modes | 4 |
| Routes | 3 |
| Total units sold | 46,099 |
| Reported revenue | 577,604.82 |
| Total recorded stock | 4,777 |
| Average stock level | 47.77 |
| Average shipping time | 5.75 |
| Average recorded defect-rate value | 2.2772 |

The monetary unit and the business definition of the `Revenue generated` field are not specified in the supplied data. Monetary results are therefore reported in the dataset's unspecified monetary unit.

### MAIN DATA FIELDS

The 24 columns cover:

- **Product and sales:** Product type, SKU, Price, Availability, Number of products sold, Revenue generated.
- **Customer and inventory:** Customer demographics, Stock levels.
- **Procurement and supplier:** Lead times, Order quantities, Supplier name, Location, Lead time.
- **Shipping and logistics:** Shipping times, Shipping carriers, Shipping costs, Transportation modes, Routes, Costs.
- **Manufacturing and quality:** Production volumes, Manufacturing lead time, Manufacturing costs, Inspection results, Defect rates.

A second table, `Supplier_Performance`, contains three records and four columns. Its supplier labels (Supplier A, Supplier B and Supplier C) do not map to Supplier 1–Supplier 5 in the main table. No mapping was supplied, so the tables were not joined or treated as directly comparable.

## TOOLS AND TECHNOLOGIES

- **MySQL Server and MySQL Workbench** — database setup, schema inspection, SQL data profiling, data cleaning checks, EDA and analysis queries.
- **Microsoft Power BI Desktop** — data modelling, DAX measures, calculated columns, KPI cards, charts and slicers.
- **Microsoft Word and PDF** — business analysis documentation.
- **Microsoft PowerPoint** — project presentation.
- **Git and GitHub** — source control and project portfolio publishing.

## PROJECT WORKFLOW

The SQL work is organised into 14 phases:

1. Database setup.
2. Schema inspection.
3. Data profiling and quality review.
4. Query-based data cleaning checks.
5. Exploratory Data Analysis (EDA).
6. Product performance analysis.
7. Revenue analysis and reconciliation.
8. Inventory analysis.
9. Supplier performance analysis.
10. Manufacturing analysis.
11. Logistics and shipping analysis.
12. Customer demographic analysis.
13. Business insights.
14. Final data validation.

The cleaning workflow uses a query-level Common Table Expression (CTE) to trim selected text fields and convert blank strings to `NULL` for analysis. This does not mean the original MySQL table was physically overwritten.

## KEY FINDINGS

### PRODUCT CATEGORY PERFORMANCE

| Category | SKUs | Units sold | Reported revenue |
|---|---:|---:|---:|
| Skincare | 40 | 20,731 | 241,628.16 |
| Haircare | 34 | 13,611 | 174,455.39 |
| Cosmetics | 26 | 11,757 | 161,521.27 |

Skincare accounts for approximately **44.97% of units sold** and has the largest reported revenue among the three categories.

### REVENUE RECONCILIATION

The SQL analysis separately calculated `Price × Number of products sold` and compared it with `Revenue generated`:

| Measure | Total |
|---|---:|
| Reported revenue | 577,604.82 |
| Calculated price × units-sold value | 2,285,549.97 |
| Difference | 1,707,945.15 |

The calculated value is substantially higher than the reported revenue. The available fields do not explain the difference. Possible business definitions, discounts, timing, units or other adjustments were not supplied; therefore, the two measures should remain separate until the data owner confirms their definitions. The calculated value should not be treated as audited revenue.

### INVENTORY

The supplied inventory analysis identifies:

- Total recorded stock of **4,777 units** and an average stock level of **47.77**.
- **1 SKU** with zero stock (SKU68).
- **12 SKUs** with stock at or below 5 units.
- **24 SKUs** with stock at or below 15 units.
- **98 SKUs** with stock below their recorded units sold.

The stock thresholds are project-defined screening rules, not universal inventory standards. Comparing current stock with recorded units sold is an indicator for review, not proof of a stockout or lost sales over a defined period, because no sales time window is provided.

### QUALITY AND SUPPLIERS

- Inspection outcomes: **23 Pass (23%)**, **36 Fail (36%)** and **41 Pending (41%)**.
- Supplier 4 has **12 failed inspections out of 18 records** and no passed inspections in the supplied supplier grouping.
- Supplier 5 has the highest average recorded defect-rate value in the supplied analysis.
- The overall average recorded defect-rate value is **2.2772**; the unit/definition of this field is not specified.

These observations warrant supplier-level investigation. The small dataset and lack of business definitions limit conclusions about supplier performance.

### MANUFACTURING AND LOGISTICS

- Total recorded production volume: **56,784**.
- Average manufacturing lead time and manufacturing costs were examined by supplier/category in the SQL outputs.
- Across transportation modes, Road has the lowest average shipping time (**4.72**), while Sea has the highest (**7.12**).
- Sea has the lowest average `Shipping costs` value (**4.97**) among the four modes; Air has the highest (**6.02**).
- Units sold by mode: Rail **13,493**, Road **13,120**, Air **10,882**, and Sea **8,604**.

`Shipping costs` and `Costs` are separate source columns and should not be treated as interchangeable.

### CUSTOMER DEMOGRAPHICS

The `Unknown` demographic group contains **31 records** and accounts for **15,211 units sold**. Female records account for 12,801 units, Non-binary for 10,580, and Male for 7,507. The large Unknown group limits demographic interpretation; it should not be silently reassigned to a known category.

## DATA QUALITY AND LIMITATIONS

The supplied validation outputs report:

- 100 records and 100 distinct SKUs, with **0 duplicate SKU records** under the check performed.
- No `NULL` values in the selected fields tested by the validation query.
- No negative values in the selected numeric fields tested.
- The query-based cleaned view retained 100 records and identified no blank values in the selected descriptive fields.

These results describe the checks performed; they do not guarantee that every field is semantically correct. Additional limitations include:

1. The dataset contains only 100 SKU-level records.
2. No transaction date or defined reporting period is supplied, so time-series trends cannot be established.
3. Monetary units and revenue definitions are unspecified.
4. The revenue reconciliation difference remains unexplained.
5. The supplier reference table cannot be mapped reliably to the five suppliers in the main table.
6. Demographic information is Unknown for 31 records.
7. Inventory thresholds are analytical assumptions and should be confirmed with business owners.

## POWER BI DASHBOARD

The Power BI report is organised into four pages:

1. **SUPPLY CHAIN OVERVIEW** — overall KPIs, product-category sales, inspection distribution, reported revenue and customer-demographic sales.
2. **PRODUCT AND INVENTORY ANALYSIS** — stock KPIs, top/bottom products by calculated sales value, lowest-stock products and inventory-risk distribution.
3. **SUPPLIER AND MANUFACTURING ANALYSIS** — supplier production volume, defect-rate comparisons, inspection outcomes and manufacturing lead-time analysis.
4. **LOGISTICS AND SHIPPING ANALYSIS** — carrier and route shipping-cost comparisons, shipping time by mode, recorded costs by mode and units sold by mode.

The report uses DAX measures and a calculated inventory-risk status column. Inventory-risk categories use project-defined thresholds: zero stock, 1–5 units, 6–15 units and above 15 units. Validate the Power BI visual-level aggregations, filters and interactions before relying on the dashboard for decisions.

## BUSINESS RECOMMENDATIONS

1. **Reconcile revenue definitions first.** Confirm the meaning, time basis, currency and adjustments behind `Revenue generated` before using calculated sales value for financial reporting.
2. **Review critical and low-stock SKUs.** Validate SKU68 and the other low-stock items against replenishment rules, lead times and demand periods before changing purchasing levels.
3. **Investigate supplier quality.** Review Supplier 4's failed/pending inspection records and Supplier 5's defect-rate results; confirm sample sizes and inspection criteria before supplier action.
4. **Review shipping mode trade-offs.** Compare delivery-time and cost measures together. Road is fastest on average in this sample, while Sea has the lowest average shipping-cost value; service requirements and route context should also be considered.
5. **Improve data completeness and definitions.** Clarify the Unknown demographic classification and document the units and definitions of revenue, costs, defect rates, availability and lead-time fields.

## REPOSITORY STRUCTURE

Use the following structure for the GitHub repository. Adjust filenames to match the files actually included:

```text
supply-chain-analysis/
├── data/
│   └── supply_chain_data.csv
├── sql/
│   ├── Exploratory Data Analysis.sql
│   ├── Advanced Supply Chain Analysis.sql
│   └── Final Data Validation.sql
├── results/
│   ├── database setup.txt
│   ├── schema inspection.txt
│   ├── data profiling and quality.txt
│   ├── data cleaning.txt
│   ├── exploratory data analysis.txt
│   ├── Advanced supply chain result.txt
│   └── final data validation.txt
├── powerbi/
│   └── Supply_Chain_Analysis_Dashboard.pbix
├── reports/
│   ├── Supply_Chain_Business_Analysis_Report.docx
│   └── Supply_Chain_Business_Analysis_Report.pdf
├── presentation/
│   ├── Supply_Chain_Analysis_Presentation.pptx
│   └── Supply_Chain_Analysis_Presentation.pdf
├── screenshots/
│   ├── Page1_Overview.png
│   ├── Page2_Inventory.png
│   ├── Page3_Supplier.png
│   └── Page4_Logistics.png
└── README.md
```

Do not commit credentials, passwords or private connection strings. Check file sizes before pushing large PBIX, PPTX or PDF files. If the dataset is restricted or not permitted for public redistribution, omit it from the public repository and document how an authorised reviewer can obtain it.

## HOW TO REPRODUCE THE ANALYSIS

1. Install MySQL Server and MySQL Workbench.
2. Create/select the `project_supply_chain_data` database.
3. Import the authorised `supply_chain_data.csv` file into a table named `supply_chain_data` with the expected 24-column schema.
4. Open and execute the SQL scripts in order: EDA, Advanced Supply Chain Analysis, then Final Data Validation. The database setup, schema inspection, profiling and cleaning scripts/results should also be retained as part of the project record where available.
5. Open `Supply_Chain_Analysis_Dashboard.pbix` in Power BI Desktop. Install the compatible MySQL connector if a live MySQL connection is required; otherwise use the imported model already saved in the PBIX.
6. Review the Word/PDF business report and PowerPoint presentation alongside the dashboard.

## PROJECT DELIVERABLES

- SQL scripts covering database preparation, profiling, cleaning, EDA, advanced analysis and validation.
- MySQL query-result text exports.
- Power BI dashboard (`.pbix`).
- Business analysis report (`.docx` and `.pdf`).
- Project presentation (`.pptx` and `.pdf`).

## CONCLUSION

The project provides a structured descriptive review of product, inventory, supplier, manufacturing, demographic and logistics data. The strongest next steps are to reconcile the revenue field, validate inventory thresholds, investigate supplier quality exceptions and improve data definitions. These actions will make subsequent reporting more reliable and useful for operational decision-making.

---

**THEME:** Modern Corporate – Teal & Navy  
**NAVY TEAL:** `#173F3B` · **TEAL:** `#13A89E` · **AMBER:** `#F4A62A` · **CORAL:** `#E76F51` · **LIGHT GREY:** `#F3F6F8` · **DARK SLATE:** `#24323D`
