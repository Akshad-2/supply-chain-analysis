USE project_supply_chain_data;

-- =====================================================
-- ADVANCED SUPPLY CHAIN ANALYSIS
-- PHASES 6 TO 13
-- MySQL 8.0+ recommended (CTEs are used in selected steps)
-- Source table: supply_chain_data
-- This script contains SELECT queries only; it does not modify source data.
-- =====================================================


-- =====================================================
-- PHASE 6: PRODUCT PERFORMANCE ANALYSIS
-- =====================================================

-- STEP 6.1: PRODUCT-LEVEL SALES PERFORMANCE
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Price` AS Product_Price,
    `Number of products sold` AS Units_Sold,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    ROUND(`Revenue generated`, 2) AS Reported_Revenue,
    `Stock levels` AS Current_Stock,
    ROUND((`Price` * `Number of products sold`) - `Revenue generated`, 2) AS Revenue_Difference
FROM supply_chain_data
ORDER BY Calculated_Sales_Value DESC;

-- STEP 6.2: TOP 10 PRODUCTS BY CALCULATED SALES VALUE
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Price` AS Product_Price,
    `Number of products sold` AS Units_Sold,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    ROUND(`Revenue generated`, 2) AS Reported_Revenue,
    `Stock levels` AS Current_Stock
FROM supply_chain_data
ORDER BY Calculated_Sales_Value DESC
LIMIT 10;

-- STEP 6.3: BOTTOM 10 PRODUCTS BY CALCULATED SALES VALUE
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Price` AS Product_Price,
    `Number of products sold` AS Units_Sold,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    ROUND(`Revenue generated`, 2) AS Reported_Revenue,
    `Stock levels` AS Current_Stock
FROM supply_chain_data
ORDER BY Calculated_Sales_Value ASC
LIMIT 10;

-- STEP 6.4: PRODUCT PRICING ANALYSIS
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(MIN(`Price`), 2) AS Minimum_Product_Price,
    ROUND(MAX(`Price`), 2) AS Maximum_Product_Price,
    ROUND(AVG(`Price`), 2) AS Average_Product_Price,
    ROUND(
        SUM(`Price` * `Number of products sold`) /
        NULLIF(SUM(`Number of products sold`), 0),
        2
    ) AS Weighted_Average_Selling_Price,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Calculated_Sales_Value
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Average_Product_Price DESC;

-- STEP 6.5: PRODUCT CATEGORY CONTRIBUTION TO SALES
WITH category_sales AS
(
    SELECT
        TRIM(`Product type`) AS Product_Category,
        COUNT(DISTINCT `SKU`) AS Total_SKUs,
        SUM(`Number of products sold`) AS Total_Units_Sold,
        SUM(`Price` * `Number of products sold`) AS Calculated_Sales_Value,
        SUM(`Revenue generated`) AS Total_Reported_Revenue
    FROM supply_chain_data
    GROUP BY TRIM(`Product type`)
),
overall_sales AS
(
    SELECT
        SUM(`Price` * `Number of products sold`) AS Overall_Calculated_Sales_Value,
        SUM(`Revenue generated`) AS Overall_Reported_Revenue,
        SUM(`Number of products sold`) AS Overall_Units_Sold
    FROM supply_chain_data
)
SELECT
    c.Product_Category,
    c.Total_SKUs,
    c.Total_Units_Sold,
    ROUND(c.Total_Units_Sold * 100.0 / NULLIF(o.Overall_Units_Sold, 0), 2) AS Units_Sold_Contribution_Percentage,
    ROUND(c.Calculated_Sales_Value, 2) AS Calculated_Sales_Value,
    ROUND(c.Calculated_Sales_Value * 100.0 / NULLIF(o.Overall_Calculated_Sales_Value, 0), 2) AS Calculated_Sales_Contribution_Percentage,
    ROUND(c.Total_Reported_Revenue, 2) AS Total_Reported_Revenue,
    ROUND(c.Total_Reported_Revenue * 100.0 / NULLIF(o.Overall_Reported_Revenue, 0), 2) AS Reported_Revenue_Contribution_Percentage
FROM category_sales c
CROSS JOIN overall_sales o
ORDER BY Calculated_Sales_Value DESC;


-- =====================================================
-- PHASE 7: REVENUE ANALYSIS AND RECONCILIATION
-- =====================================================

-- STEP 7.1: OVERALL REVENUE COMPARISON
SELECT
    COUNT(*) AS Total_Records,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Total_Calculated_Sales_Value,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue,
    ROUND(SUM(`Revenue generated`) - SUM(`Price` * `Number of products sold`), 2) AS Total_Revenue_Variance,
    ROUND(ABS(SUM(`Revenue generated`) - SUM(`Price` * `Number of products sold`)), 2) AS Absolute_Revenue_Difference,
    ROUND(
        (SUM(`Revenue generated`) - SUM(`Price` * `Number of products sold`)) * 100.0 /
        NULLIF(SUM(`Price` * `Number of products sold`), 0),
        2
    ) AS Revenue_Variance_Percentage
FROM supply_chain_data;

-- STEP 7.2: SKU-LEVEL REVENUE DISCREPANCY ANALYSIS
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    `Price` AS Product_Price,
    `Number of products sold` AS Units_Sold,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    ROUND(`Revenue generated`, 2) AS Reported_Revenue,
    ROUND(`Revenue generated` - (`Price` * `Number of products sold`), 2) AS Revenue_Variance,
    ROUND(ABS(`Revenue generated` - (`Price` * `Number of products sold`)), 2) AS Absolute_Revenue_Difference,
    CASE
        WHEN ABS(ROUND(`Revenue generated` - (`Price` * `Number of products sold`), 2)) < 0.01 THEN 'Matched'
        ELSE 'Mismatched'
    END AS Reconciliation_Status
FROM supply_chain_data
ORDER BY Absolute_Revenue_Difference DESC;

-- STEP 7.3: HIGHEST REVENUE MISMATCH PRODUCTS
WITH revenue_comparison AS
(
    SELECT
        TRIM(`SKU`) AS SKU,
        TRIM(`Product type`) AS Product_Category,
        `Price` AS Product_Price,
        `Number of products sold` AS Units_Sold,
        ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
        ROUND(`Revenue generated`, 2) AS Reported_Revenue,
        ROUND(`Revenue generated` - (`Price` * `Number of products sold`), 2) AS Revenue_Variance
    FROM supply_chain_data
)
SELECT
    SKU,
    Product_Category,
    Product_Price,
    Units_Sold,
    Calculated_Sales_Value,
    Reported_Revenue,
    Revenue_Variance,
    ABS(Revenue_Variance) AS Absolute_Revenue_Difference
FROM revenue_comparison
ORDER BY Absolute_Revenue_Difference DESC
LIMIT 10;

-- STEP 7.4: REVENUE COMPARISON BY PRODUCT CATEGORY
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Calculated_Sales_Value,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue,
    ROUND(SUM(`Revenue generated`) - SUM(`Price` * `Number of products sold`), 2) AS Revenue_Variance,
    ROUND(AVG(ABS(`Revenue generated` - (`Price` * `Number of products sold`))), 2) AS Average_Absolute_Revenue_Difference,
    SUM(
        CASE
            WHEN ABS(ROUND(`Revenue generated` - (`Price` * `Number of products sold`), 2)) >= 0.01 THEN 1
            ELSE 0
        END
    ) AS Mismatched_Records
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Revenue_Variance ASC;

-- STEP 7.5: REVENUE MISMATCH SUMMARY
WITH revenue_comparison AS
(
    SELECT
        TRIM(`SKU`) AS SKU,
        ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
        ROUND(`Revenue generated`, 2) AS Reported_Revenue,
        ROUND(`Revenue generated` - (`Price` * `Number of products sold`), 2) AS Revenue_Variance
    FROM supply_chain_data
)
SELECT
    CASE
        WHEN ABS(Revenue_Variance) < 0.01 THEN 'Matched'
        ELSE 'Mismatched'
    END AS Reconciliation_Status,
    COUNT(*) AS Total_Records,
    ROUND(SUM(Calculated_Sales_Value), 2) AS Total_Calculated_Sales_Value,
    ROUND(SUM(Reported_Revenue), 2) AS Total_Reported_Revenue,
    ROUND(SUM(Revenue_Variance), 2) AS Total_Revenue_Variance,
    ROUND(AVG(ABS(Revenue_Variance)), 2) AS Average_Absolute_Revenue_Difference,
    ROUND(MAX(ABS(Revenue_Variance)), 2) AS Maximum_Absolute_Revenue_Difference
FROM revenue_comparison
GROUP BY
    CASE
        WHEN ABS(Revenue_Variance) < 0.01 THEN 'Matched'
        ELSE 'Mismatched'
    END
ORDER BY Total_Records DESC;


-- =====================================================
-- PHASE 8: INVENTORY ANALYSIS
-- =====================================================

-- STEP 8.1: OVERALL INVENTORY SUMMARY
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Stock levels`) AS Total_Stock,
    ROUND(AVG(`Stock levels`), 2) AS Average_Stock_Level,
    MIN(`Stock levels`) AS Minimum_Stock_Level,
    MAX(`Stock levels`) AS Maximum_Stock_Level,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    SUM(CASE WHEN `Stock levels` = 0 THEN 1 ELSE 0 END) AS Out_Of_Stock_Products,
    SUM(CASE WHEN `Stock levels` <= 5 THEN 1 ELSE 0 END) AS Very_Low_Stock_Products,
    SUM(CASE WHEN `Stock levels` <= 15 THEN 1 ELSE 0 END) AS Low_Stock_Products
FROM supply_chain_data;

-- STEP 8.2: INVENTORY BY PRODUCT CATEGORY
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Stock levels`) AS Total_Stock,
    ROUND(AVG(`Stock levels`), 2) AS Average_Stock_Level,
    MIN(`Stock levels`) AS Minimum_Stock_Level,
    MAX(`Stock levels`) AS Maximum_Stock_Level,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(
        SUM(`Stock levels`) * 100.0 /
        NULLIF((SELECT SUM(`Stock levels`) FROM supply_chain_data), 0),
        2
    ) AS Stock_Contribution_Percentage
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Total_Stock DESC;

-- STEP 8.3: LOWEST-STOCK PRODUCTS
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    `Stock levels` AS Current_Stock,
    `Number of products sold` AS Units_Sold,
    `Price` AS Product_Price,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    TRIM(`Supplier name`) AS Supplier
FROM supply_chain_data
ORDER BY `Stock levels` ASC, `Number of products sold` DESC
LIMIT 10;

-- STEP 8.4: STOCK VERSUS SALES ANALYSIS
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    `Stock levels` AS Current_Stock,
    `Number of products sold` AS Units_Sold,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    ROUND(`Stock levels` * 100.0 / NULLIF(`Number of products sold`, 0), 2) AS Stock_To_Sales_Ratio_Percentage,
    CASE
        WHEN `Stock levels` = 0 THEN 'Out of Stock'
        WHEN `Stock levels` < `Number of products sold` THEN 'Stock Below Units Sold'
        WHEN `Stock levels` = `Number of products sold` THEN 'Stock Equal to Units Sold'
        ELSE 'Stock Above Units Sold'
    END AS Stock_Sales_Status
FROM supply_chain_data
ORDER BY Stock_To_Sales_Ratio_Percentage ASC, Units_Sold DESC;

-- STEP 8.5: INVENTORY RISK CLASSIFICATION
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Stock levels` AS Current_Stock,
    `Number of products sold` AS Units_Sold,
    CASE
        WHEN `Stock levels` = 0 THEN 'Critical - Out of Stock'
        WHEN `Stock levels` <= 5 THEN 'High Risk'
        WHEN `Stock levels` <= 15 THEN 'Medium Risk'
        ELSE 'Normal'
    END AS Inventory_Risk_Status
FROM supply_chain_data
ORDER BY
    CASE
        WHEN `Stock levels` = 0 THEN 1
        WHEN `Stock levels` <= 5 THEN 2
        WHEN `Stock levels` <= 15 THEN 3
        ELSE 4
    END,
    `Stock levels` ASC,
    `Number of products sold` DESC;


-- =====================================================
-- PHASE 9: SUPPLIER PERFORMANCE ANALYSIS
-- =====================================================

-- STEP 9.1: OVERALL SUPPLIER PERFORMANCE
SELECT
    TRIM(`Supplier name`) AS Supplier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Calculated_Sales_Value,
    ROUND(AVG(`Stock levels`), 2) AS Average_Stock_Level,
    ROUND(AVG(`Lead times`), 2) AS Average_Lead_Time,
    ROUND(AVG(`Defect rates`), 4) AS Average_Defect_Rate
FROM supply_chain_data
GROUP BY TRIM(`Supplier name`)
ORDER BY Total_Units_Sold DESC;

-- STEP 9.2: SUPPLIER-WISE SALES AND REVENUE COMPARISON
SELECT
    TRIM(`Supplier name`) AS Supplier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(AVG(`Price`), 2) AS Average_Product_Price,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Calculated_Sales_Value,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue,
    ROUND(SUM(`Revenue generated`) - SUM(`Price` * `Number of products sold`), 2) AS Revenue_Variance,
    ROUND(AVG(`Stock levels`), 2) AS Average_Stock_Level
FROM supply_chain_data
GROUP BY TRIM(`Supplier name`)
ORDER BY Calculated_Sales_Value DESC;

-- STEP 9.3: SUPPLIER LEAD-TIME ANALYSIS
SELECT
    TRIM(`Supplier name`) AS Supplier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Lead times`), 2) AS Average_Lead_Times,
    MIN(`Lead times`) AS Minimum_Lead_Times,
    MAX(`Lead times`) AS Maximum_Lead_Times,
    ROUND(AVG(`Lead time`), 2) AS Average_Lead_Time,
    MIN(`Lead time`) AS Minimum_Lead_Time,
    MAX(`Lead time`) AS Maximum_Lead_Time,
    ROUND(AVG(`Manufacturing lead time`), 2) AS Average_Manufacturing_Lead_Time
FROM supply_chain_data
GROUP BY TRIM(`Supplier name`)
ORDER BY Average_Lead_Times DESC;

-- STEP 9.4: SUPPLIER INSPECTION PERFORMANCE
SELECT
    TRIM(`Supplier name`) AS Supplier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(CASE WHEN TRIM(`Inspection results`) = 'Pass' THEN 1 ELSE 0 END) AS Passed_Inspections,
    SUM(CASE WHEN TRIM(`Inspection results`) = 'Fail' THEN 1 ELSE 0 END) AS Failed_Inspections,
    SUM(CASE WHEN TRIM(`Inspection results`) = 'Pending' THEN 1 ELSE 0 END) AS Pending_Inspections,
    ROUND(
        SUM(CASE WHEN TRIM(`Inspection results`) = 'Pass' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS Pass_Percentage,
    ROUND(
        SUM(CASE WHEN TRIM(`Inspection results`) = 'Fail' THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS Fail_Percentage
FROM supply_chain_data
GROUP BY TRIM(`Supplier name`)
ORDER BY Failed_Inspections DESC;

-- STEP 9.5: SUPPLIER DEFECT-RATE ANALYSIS
SELECT
    TRIM(`Supplier name`) AS Supplier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Defect rates`), 4) AS Average_Defect_Rate,
    ROUND(MIN(`Defect rates`), 4) AS Minimum_Defect_Rate,
    ROUND(MAX(`Defect rates`), 4) AS Maximum_Defect_Rate,
    SUM(CASE WHEN `Defect rates` >= 3 THEN 1 ELSE 0 END) AS Records_With_Defect_Rate_At_Least_3,
    ROUND(AVG(`Manufacturing costs`), 2) AS Average_Manufacturing_Cost,
    ROUND(AVG(`Production volumes`), 2) AS Average_Production_Volume
FROM supply_chain_data
GROUP BY TRIM(`Supplier name`)
ORDER BY Average_Defect_Rate DESC;


-- =====================================================
-- PHASE 10: MANUFACTURING ANALYSIS
-- =====================================================

-- STEP 10.1: OVERALL MANUFACTURING SUMMARY
SELECT
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Production volumes`) AS Total_Production_Volume,
    ROUND(AVG(`Production volumes`), 2) AS Average_Production_Volume,
    MIN(`Production volumes`) AS Minimum_Production_Volume,
    MAX(`Production volumes`) AS Maximum_Production_Volume,
    ROUND(AVG(`Manufacturing costs`), 2) AS Average_Manufacturing_Cost,
    MIN(`Manufacturing costs`) AS Minimum_Manufacturing_Cost,
    MAX(`Manufacturing costs`) AS Maximum_Manufacturing_Cost,
    ROUND(AVG(`Manufacturing lead time`), 2) AS Average_Manufacturing_Lead_Time,
    MIN(`Manufacturing lead time`) AS Minimum_Manufacturing_Lead_Time,
    MAX(`Manufacturing lead time`) AS Maximum_Manufacturing_Lead_Time,
    ROUND(AVG(`Defect rates`), 4) AS Average_Defect_Rate
FROM supply_chain_data;

-- STEP 10.2: PRODUCTION VOLUME BY PRODUCT CATEGORY
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Production volumes`) AS Total_Production_Volume,
    ROUND(AVG(`Production volumes`), 2) AS Average_Production_Volume,
    MIN(`Production volumes`) AS Minimum_Production_Volume,
    MAX(`Production volumes`) AS Maximum_Production_Volume,
    ROUND(
        SUM(`Production volumes`) * 100.0 /
        NULLIF((SELECT SUM(`Production volumes`) FROM supply_chain_data), 0),
        2
    ) AS Production_Contribution_Percentage
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Total_Production_Volume DESC;

-- STEP 10.3: MANUFACTURING COST ANALYSIS
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Manufacturing costs`), 2) AS Average_Manufacturing_Cost,
    ROUND(MIN(`Manufacturing costs`), 2) AS Minimum_Manufacturing_Cost,
    ROUND(MAX(`Manufacturing costs`), 2) AS Maximum_Manufacturing_Cost,
    ROUND(SUM(`Manufacturing costs`), 2) AS Sum_Recorded_Manufacturing_Cost,
    SUM(`Production volumes`) AS Total_Production_Volume
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Average_Manufacturing_Cost DESC;

-- STEP 10.4: MANUFACTURING LEAD-TIME ANALYSIS
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Manufacturing lead time`), 2) AS Average_Manufacturing_Lead_Time,
    MIN(`Manufacturing lead time`) AS Minimum_Manufacturing_Lead_Time,
    MAX(`Manufacturing lead time`) AS Maximum_Manufacturing_Lead_Time,
    SUM(`Production volumes`) AS Total_Production_Volume
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Average_Manufacturing_Lead_Time DESC;

-- STEP 10.5: PRODUCTION AND DEFECT-RATE COMPARISON
SELECT
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Production volumes`) AS Total_Production_Volume,
    ROUND(AVG(`Defect rates`), 4) AS Average_Defect_Rate,
    ROUND(MIN(`Defect rates`), 4) AS Minimum_Defect_Rate,
    ROUND(MAX(`Defect rates`), 4) AS Maximum_Defect_Rate,
    ROUND(AVG(`Production volumes`), 2) AS Average_Production_Volume
FROM supply_chain_data
GROUP BY TRIM(`Product type`)
ORDER BY Average_Defect_Rate DESC;


-- =====================================================
-- PHASE 11: LOGISTICS ANALYSIS
-- =====================================================

-- STEP 11.1: OVERALL LOGISTICS SUMMARY
SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Shipping times`), 2) AS Average_Shipping_Time,
    MIN(`Shipping times`) AS Minimum_Shipping_Time,
    MAX(`Shipping times`) AS Maximum_Shipping_Time,
    ROUND(AVG(`Shipping costs`), 2) AS Average_Shipping_Cost,
    ROUND(AVG(`Costs`), 2) AS Average_Recorded_Transportation_Cost,
    COUNT(DISTINCT `Shipping carriers`) AS Total_Shipping_Carriers,
    COUNT(DISTINCT `Transportation modes`) AS Total_Transportation_Modes,
    COUNT(DISTINCT `Routes`) AS Total_Routes
FROM supply_chain_data;

-- STEP 11.2: SHIPPING CARRIER COMPARISON
SELECT
    TRIM(`Shipping carriers`) AS Shipping_Carrier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(AVG(`Shipping times`), 2) AS Average_Shipping_Time,
    ROUND(MIN(`Shipping times`), 2) AS Minimum_Shipping_Time,
    ROUND(MAX(`Shipping times`), 2) AS Maximum_Shipping_Time,
    ROUND(AVG(`Shipping costs`), 2) AS Average_Shipping_Cost,
    ROUND(SUM(`Shipping costs`), 2) AS Sum_Recorded_Shipping_Cost
FROM supply_chain_data
GROUP BY TRIM(`Shipping carriers`)
ORDER BY Average_Shipping_Time ASC;

-- STEP 11.3: TRANSPORTATION MODE COMPARISON
SELECT
    TRIM(`Transportation modes`) AS Transportation_Mode,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(AVG(`Shipping times`), 2) AS Average_Shipping_Time,
    ROUND(AVG(`Shipping costs`), 2) AS Average_Shipping_Cost,
    ROUND(MIN(`Shipping times`), 2) AS Minimum_Shipping_Time,
    ROUND(MAX(`Shipping times`), 2) AS Maximum_Shipping_Time,
    ROUND(SUM(`Shipping costs`), 2) AS Sum_Recorded_Shipping_Cost
FROM supply_chain_data
GROUP BY TRIM(`Transportation modes`)
ORDER BY Average_Shipping_Time ASC;

-- STEP 11.4: ROUTE-WISE LOGISTICS ANALYSIS
SELECT
    TRIM(`Routes`) AS Route,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(AVG(`Shipping times`), 2) AS Average_Shipping_Time,
    ROUND(AVG(`Shipping costs`), 2) AS Average_Shipping_Cost,
    MIN(`Shipping times`) AS Minimum_Shipping_Time,
    MAX(`Shipping times`) AS Maximum_Shipping_Time,
    ROUND(SUM(`Shipping costs`), 2) AS Sum_Recorded_Shipping_Cost
FROM supply_chain_data
GROUP BY TRIM(`Routes`)
ORDER BY Average_Shipping_Cost ASC;

-- STEP 11.5: SHIPPING COST AND TRANSPORTATION COST ANALYSIS
SELECT
    TRIM(`Transportation modes`) AS Transportation_Mode,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Shipping costs`), 2) AS Average_Shipping_Cost,
    ROUND(MIN(`Shipping costs`), 2) AS Minimum_Shipping_Cost,
    ROUND(MAX(`Shipping costs`), 2) AS Maximum_Shipping_Cost,
    ROUND(SUM(`Shipping costs`), 2) AS Sum_Recorded_Shipping_Cost,
    ROUND(AVG(`Costs`), 2) AS Average_Recorded_Cost,
    ROUND(MIN(`Costs`), 2) AS Minimum_Recorded_Cost,
    ROUND(MAX(`Costs`), 2) AS Maximum_Recorded_Cost,
    ROUND(SUM(`Costs`), 2) AS Sum_Recorded_Cost
FROM supply_chain_data
GROUP BY TRIM(`Transportation modes`)
ORDER BY Average_Shipping_Cost ASC;


-- =====================================================
-- PHASE 12: CUSTOMER AND DEMOGRAPHIC ANALYSIS
-- =====================================================

-- STEP 12.1: OVERALL CUSTOMER DEMOGRAPHIC SUMMARY
SELECT
    TRIM(`Customer demographics`) AS Customer_Demographic,
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(AVG(`Price`), 2) AS Average_Product_Price,
    ROUND(AVG(`Revenue generated`), 2) AS Average_Reported_Revenue,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue
FROM supply_chain_data
GROUP BY TRIM(`Customer demographics`)
ORDER BY Total_Units_Sold DESC;

-- STEP 12.2: SALES PERFORMANCE BY CUSTOMER DEMOGRAPHICS
SELECT
    TRIM(`Customer demographics`) AS Customer_Demographic,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Calculated_Sales_Value,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue,
    ROUND(AVG(`Price`), 2) AS Average_Product_Price,
    ROUND(AVG(`Number of products sold`), 2) AS Average_Units_Sold_Per_SKU
FROM supply_chain_data
GROUP BY TRIM(`Customer demographics`)
ORDER BY Total_Units_Sold DESC;

-- STEP 12.3: PRODUCT CATEGORY PREFERENCE BY DEMOGRAPHICS
SELECT
    TRIM(`Customer demographics`) AS Customer_Demographic,
    TRIM(`Product type`) AS Product_Category,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    SUM(`Number of products sold`) AS Total_Units_Sold,
    ROUND(AVG(`Price`), 2) AS Average_Product_Price,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue
FROM supply_chain_data
GROUP BY TRIM(`Customer demographics`), TRIM(`Product type`)
ORDER BY Customer_Demographic, Total_Units_Sold DESC;

-- STEP 12.4: PRICING AND REVENUE COMPARISON BY DEMOGRAPHICS
SELECT
    TRIM(`Customer demographics`) AS Customer_Demographic,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Price`), 2) AS Average_Product_Price,
    ROUND(MIN(`Price`), 2) AS Minimum_Product_Price,
    ROUND(MAX(`Price`), 2) AS Maximum_Product_Price,
    ROUND(SUM(`Price` * `Number of products sold`), 2) AS Calculated_Sales_Value,
    ROUND(SUM(`Revenue generated`), 2) AS Total_Reported_Revenue
FROM supply_chain_data
GROUP BY TRIM(`Customer demographics`)
ORDER BY Calculated_Sales_Value DESC;

-- STEP 12.5: DEMOGRAPHIC CONTRIBUTION TO OVERALL SALES
WITH demographic_sales AS
(
    SELECT
        TRIM(`Customer demographics`) AS Customer_Demographic,
        SUM(`Number of products sold`) AS Total_Units_Sold,
        SUM(`Revenue generated`) AS Total_Reported_Revenue
    FROM supply_chain_data
    GROUP BY TRIM(`Customer demographics`)
),
overall_sales AS
(
    SELECT
        SUM(`Number of products sold`) AS Overall_Units_Sold,
        SUM(`Revenue generated`) AS Overall_Reported_Revenue
    FROM supply_chain_data
)
SELECT
    d.Customer_Demographic,
    d.Total_Units_Sold,
    ROUND(d.Total_Units_Sold * 100.0 / NULLIF(o.Overall_Units_Sold, 0), 2) AS Units_Sold_Contribution_Percentage,
    ROUND(d.Total_Reported_Revenue, 2) AS Total_Reported_Revenue,
    ROUND(d.Total_Reported_Revenue * 100.0 / NULLIF(o.Overall_Reported_Revenue, 0), 2) AS Reported_Revenue_Contribution_Percentage
FROM demographic_sales d
CROSS JOIN overall_sales o
ORDER BY Units_Sold_Contribution_Percentage DESC;


-- =====================================================
-- PHASE 13: FINAL BUSINESS INSIGHTS AND RECOMMENDATIONS
-- =====================================================

-- STEP 13.1: IDENTIFY HIGH-PERFORMING PRODUCTS
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Price` AS Product_Price,
    `Number of products sold` AS Units_Sold,
    ROUND(`Price` * `Number of products sold`, 2) AS Calculated_Sales_Value,
    ROUND(`Revenue generated`, 2) AS Reported_Revenue,
    `Stock levels` AS Current_Stock
FROM supply_chain_data
ORDER BY Calculated_Sales_Value DESC, Units_Sold DESC
LIMIT 10;

-- STEP 13.2: IDENTIFY INVENTORY RISK PRODUCTS
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Stock levels` AS Current_Stock,
    `Number of products sold` AS Units_Sold,
    CASE
        WHEN `Stock levels` = 0 THEN 'Critical - Out of Stock'
        WHEN `Stock levels` <= 5 THEN 'High Risk'
        WHEN `Stock levels` <= 15 THEN 'Medium Risk'
        ELSE 'Normal'
    END AS Inventory_Risk_Status
FROM supply_chain_data
WHERE `Stock levels` <= 15
ORDER BY `Stock levels` ASC, `Number of products sold` DESC;

-- STEP 13.3: IDENTIFY SUPPLIER PERFORMANCE ISSUES
SELECT
    TRIM(`Supplier name`) AS Supplier,
    COUNT(DISTINCT `SKU`) AS Total_SKUs,
    ROUND(AVG(`Lead times`), 2) AS Average_Supplier_Lead_Time,
    ROUND(AVG(`Defect rates`), 4) AS Average_Defect_Rate,
    SUM(CASE WHEN TRIM(`Inspection results`) = 'Fail' THEN 1 ELSE 0 END) AS Failed_Inspections,
    SUM(CASE WHEN TRIM(`Inspection results`) = 'Pass' THEN 1 ELSE 0 END) AS Passed_Inspections,
    SUM(CASE WHEN TRIM(`Inspection results`) = 'Pending' THEN 1 ELSE 0 END) AS Pending_Inspections
FROM supply_chain_data
GROUP BY TRIM(`Supplier name`)
ORDER BY Failed_Inspections DESC, Average_Defect_Rate DESC;

-- STEP 13.4: IDENTIFY MANUFACTURING AND QUALITY ISSUES
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Supplier name`) AS Supplier,
    `Production volumes` AS Production_Volume,
    `Manufacturing lead time` AS Manufacturing_Lead_Time,
    ROUND(`Manufacturing costs`, 2) AS Manufacturing_Cost,
    ROUND(`Defect rates`, 4) AS Defect_Rate,
    TRIM(`Inspection results`) AS Inspection_Result,
    CASE
        WHEN TRIM(`Inspection results`) = 'Fail' AND `Defect rates` >= 3 THEN 'High Quality Concern'
        WHEN TRIM(`Inspection results`) = 'Fail' THEN 'Failed Inspection'
        WHEN `Defect rates` >= 3 THEN 'High Recorded Defect Rate'
        WHEN `Manufacturing lead time` >= 20 THEN 'Long Manufacturing Lead Time'
        ELSE 'Normal'
    END AS Manufacturing_Issue
FROM supply_chain_data
WHERE
    TRIM(`Inspection results`) = 'Fail'
    OR `Defect rates` >= 3
    OR `Manufacturing lead time` >= 20
ORDER BY `Defect rates` DESC, `Manufacturing lead time` DESC;

-- STEP 13.5: IDENTIFY LOGISTICS COST AND DELIVERY ISSUES
SELECT
    TRIM(`SKU`) AS SKU,
    TRIM(`Product type`) AS Product_Category,
    TRIM(`Shipping carriers`) AS Shipping_Carrier,
    TRIM(`Transportation modes`) AS Transportation_Mode,
    TRIM(`Routes`) AS Route,
    `Shipping times` AS Shipping_Time,
    ROUND(`Shipping costs`, 2) AS Shipping_Cost,
    ROUND(`Costs`, 2) AS Recorded_Cost,
    CASE
        WHEN `Shipping times` >= 8 AND `Shipping costs` >= 7 THEN 'High Delivery and Cost Concern'
        WHEN `Shipping times` >= 8 THEN 'Long Shipping Time'
        WHEN `Shipping costs` >= 7 THEN 'High Shipping Cost'
        ELSE 'Normal'
    END AS Logistics_Issue
FROM supply_chain_data
WHERE `Shipping times` >= 8 OR `Shipping costs` >= 7
ORDER BY `Shipping costs` DESC, `Shipping times` DESC;


-- =====================================================
-- END OF ADVANCED SUPPLY CHAIN ANALYSIS: PHASES 6-13
-- Total: 8 phases, 40 analysis queries
-- =====================================================
