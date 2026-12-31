USE project_supply_chain_data;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT SKU) AS Unique_SKUs,
    COUNT(DISTINCT `Product type`) AS Product_Categories,
    COUNT(DISTINCT `Supplier name`) AS Total_Suppliers
FROM supply_chain_data;

SELECT
    SUM(CASE WHEN `Product type` IS NULL THEN 1 ELSE 0 END) AS Product_Type_Null,
    SUM(CASE WHEN SKU IS NULL THEN 1 ELSE 0 END) AS SKU_Null,
    SUM(CASE WHEN Price IS NULL THEN 1 ELSE 0 END) AS Price_Null,
    SUM(CASE WHEN Availability IS NULL THEN 1 ELSE 0 END) AS Availability_Null,
    SUM(CASE WHEN `Number of products sold` IS NULL THEN 1 ELSE 0 END) AS Units_Sold_Null,
    SUM(CASE WHEN `Revenue generated` IS NULL THEN 1 ELSE 0 END) AS Revenue_Null,
    SUM(CASE WHEN `Customer demographics` IS NULL THEN 1 ELSE 0 END) AS Demographics_Null,
    SUM(CASE WHEN `Stock levels` IS NULL THEN 1 ELSE 0 END) AS Stock_Null,
    SUM(CASE WHEN `Lead times` IS NULL THEN 1 ELSE 0 END) AS Lead_Times_Null,
    SUM(CASE WHEN `Order quantities` IS NULL THEN 1 ELSE 0 END) AS Order_Quantity_Null,
    SUM(CASE WHEN `Shipping times` IS NULL THEN 1 ELSE 0 END) AS Shipping_Time_Null,
    SUM(CASE WHEN `Shipping carriers` IS NULL THEN 1 ELSE 0 END) AS Carrier_Null,
    SUM(CASE WHEN `Shipping costs` IS NULL THEN 1 ELSE 0 END) AS Shipping_Cost_Null,
    SUM(CASE WHEN `Supplier name` IS NULL THEN 1 ELSE 0 END) AS Supplier_Null,
    SUM(CASE WHEN Location IS NULL THEN 1 ELSE 0 END) AS Location_Null,
    SUM(CASE WHEN `Lead time` IS NULL THEN 1 ELSE 0 END) AS Lead_Time_Null,
    SUM(CASE WHEN `Production volumes` IS NULL THEN 1 ELSE 0 END) AS Production_Null,
    SUM(CASE WHEN `Manufacturing lead time` IS NULL THEN 1 ELSE 0 END) AS Manufacturing_Lead_Null,
    SUM(CASE WHEN `Manufacturing costs` IS NULL THEN 1 ELSE 0 END) AS Manufacturing_Cost_Null,
    SUM(CASE WHEN `Inspection results` IS NULL THEN 1 ELSE 0 END) AS Inspection_Null,
    SUM(CASE WHEN `Defect rates` IS NULL THEN 1 ELSE 0 END) AS Defect_Rate_Null,
    SUM(CASE WHEN `Transportation modes` IS NULL THEN 1 ELSE 0 END) AS Transport_Mode_Null,
    SUM(CASE WHEN Routes IS NULL THEN 1 ELSE 0 END) AS Route_Null,
    SUM(CASE WHEN Costs IS NULL THEN 1 ELSE 0 END) AS Costs_Null
FROM supply_chain_data;

SELECT
    SUM(CASE WHEN TRIM(`Product type`) = '' THEN 1 ELSE 0 END) AS Blank_Product_Type,
    SUM(CASE WHEN TRIM(SKU) = '' THEN 1 ELSE 0 END) AS Blank_SKU,
    SUM(CASE WHEN TRIM(`Customer demographics`) = '' THEN 1 ELSE 0 END) AS Blank_Demographics,
    SUM(CASE WHEN TRIM(`Shipping carriers`) = '' THEN 1 ELSE 0 END) AS Blank_Carrier,
    SUM(CASE WHEN TRIM(`Supplier name`) = '' THEN 1 ELSE 0 END) AS Blank_Supplier,
    SUM(CASE WHEN TRIM(Location) = '' THEN 1 ELSE 0 END) AS Blank_Location,
    SUM(CASE WHEN TRIM(`Inspection results`) = '' THEN 1 ELSE 0 END) AS Blank_Inspection,
    SUM(CASE WHEN TRIM(`Transportation modes`) = '' THEN 1 ELSE 0 END) AS Blank_Transport_Mode,
    SUM(CASE WHEN TRIM(Routes) = '' THEN 1 ELSE 0 END) AS Blank_Route
FROM supply_chain_data;

SELECT
    COUNT(*) AS Total_Records,
    COUNT(DISTINCT SKU) AS Unique_SKUs,
    COUNT(*) - COUNT(DISTINCT SKU) AS Potential_Duplicate_SKUs
FROM supply_chain_data;

SELECT
    SKU,
    COUNT(*) AS Occurrences
FROM supply_chain_data
GROUP BY SKU
HAVING COUNT(*) > 1;


SELECT
    COUNT(*) AS Duplicate_Groups,
    COALESCE(SUM(Occurrences - 1), 0) AS Extra_Duplicate_Rows
FROM (
    SELECT
        COUNT(*) AS Occurrences
    FROM supply_chain_data
    GROUP BY
        `Product type`,
        SKU,
        Price,
        Availability,
        `Number of products sold`,
        `Revenue generated`,
        `Customer demographics`,
        `Stock levels`,
        `Lead times`,
        `Order quantities`,
        `Shipping times`,
        `Shipping carriers`,
        `Shipping costs`,
        `Supplier name`,
        Location,
        `Lead time`,
        `Production volumes`,
        `Manufacturing lead time`,
        `Manufacturing costs`,
        `Inspection results`,
        `Defect rates`,
        `Transportation modes`,
        Routes,
        Costs
    HAVING COUNT(*) > 1
) AS Duplicate_Check;



SELECT
    `Product type`,
    COUNT(*) AS Total_SKUs
FROM supply_chain_data
GROUP BY `Product type`
ORDER BY Total_SKUs DESC;

SELECT
    `Supplier name`,
    COUNT(*) AS Total_SKUs
FROM supply_chain_data
GROUP BY `Supplier name`
ORDER BY Total_SKUs DESC;

SELECT
    `Inspection results`,
    COUNT(*) AS Total_Records
FROM supply_chain_data
GROUP BY `Inspection results`
ORDER BY Total_Records DESC;

SELECT
    `Transportation modes`,
    COUNT(*) AS Total_Records
FROM supply_chain_data
GROUP BY `Transportation modes`
ORDER BY Total_Records DESC;

SELECT
    `Shipping carriers`,
    COUNT(*) AS Total_Records
FROM supply_chain_data
GROUP BY `Shipping carriers`
ORDER BY Total_Records DESC;

SELECT
    'Price' AS Field_Name,
    MIN(Price) AS Minimum_Value,
    MAX(Price) AS Maximum_Value,
    AVG(Price) AS Average_Value,
    SUM(Price < 0) AS Negative_Records
FROM supply_chain_data

UNION ALL

SELECT
    'Revenue generated',
    MIN(`Revenue generated`),
    MAX(`Revenue generated`),
    AVG(`Revenue generated`),
    SUM(`Revenue generated` < 0)
FROM supply_chain_data

UNION ALL

SELECT
    'Stock levels',
    MIN(`Stock levels`),
    MAX(`Stock levels`),
    AVG(`Stock levels`),
    SUM(`Stock levels` < 0)
FROM supply_chain_data

UNION ALL

SELECT
    'Defect rates',
    MIN(`Defect rates`),
    MAX(`Defect rates`),
    AVG(`Defect rates`),
    SUM(`Defect rates` < 0)
FROM supply_chain_data

UNION ALL

SELECT
    'Shipping costs',
    MIN(`Shipping costs`),
    MAX(`Shipping costs`),
    AVG(`Shipping costs`),
    SUM(`Shipping costs` < 0)
FROM supply_chain_data

UNION ALL

SELECT
    'Manufacturing costs',
    MIN(`Manufacturing costs`),
    MAX(`Manufacturing costs`),
    AVG(`Manufacturing costs`),
    SUM(`Manufacturing costs` < 0)
FROM supply_chain_data;
