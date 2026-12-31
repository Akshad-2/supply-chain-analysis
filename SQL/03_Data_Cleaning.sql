USE project_supply_chain_data;

-- ==========================================
-- PHASE 4: NON-DESTRUCTIVE DATA CLEANING
-- METHOD: COMMON TABLE EXPRESSION (CTE)
-- ==========================================

WITH cleaned_data AS (

    SELECT

        NULLIF(TRIM(`Product type`), '') AS `Product type`,
        NULLIF(TRIM(SKU), '') AS SKU,
        Price,
        Availability,
        `Number of products sold`,
        `Revenue generated`,

        NULLIF(TRIM(`Customer demographics`), '')
            AS `Customer demographics`,

        `Stock levels`,
        `Lead times`,
        `Order quantities`,
        `Shipping times`,

        NULLIF(TRIM(`Shipping carriers`), '')
            AS `Shipping carriers`,

        `Shipping costs`,

        NULLIF(TRIM(`Supplier name`), '')
            AS `Supplier name`,

        NULLIF(TRIM(Location), '') AS Location,
        `Lead time`,
        `Production volumes`,
        `Manufacturing lead time`,
        `Manufacturing costs`,

        NULLIF(TRIM(`Inspection results`), '')
            AS `Inspection results`,

        `Defect rates`,

        NULLIF(TRIM(`Transportation modes`), '')
            AS `Transportation modes`,

        NULLIF(TRIM(Routes), '') AS Routes,
        Costs

    FROM supply_chain_data
)

SELECT
    COUNT(*) AS Total_Clean_Records,
    COUNT(DISTINCT SKU) AS Unique_SKUs,
    COUNT(DISTINCT `Product type`) AS Product_Categories,
    COUNT(DISTINCT `Supplier name`) AS Total_Suppliers
FROM cleaned_data;



USE project_supply_chain_data;

WITH cleaned_data AS (

    SELECT
        NULLIF(TRIM(`Product type`), '') AS `Product type`,
        NULLIF(TRIM(SKU), '') AS SKU,
        Price,
        Availability,
        `Number of products sold`,
        `Revenue generated`,
        NULLIF(TRIM(`Customer demographics`), '')
            AS `Customer demographics`,
        `Stock levels`,
        `Lead times`,
        `Order quantities`,
        `Shipping times`,
        NULLIF(TRIM(`Shipping carriers`), '')
            AS `Shipping carriers`,
        `Shipping costs`,
        NULLIF(TRIM(`Supplier name`), '')
            AS `Supplier name`,
        NULLIF(TRIM(Location), '') AS Location,
        `Lead time`,
        `Production volumes`,
        `Manufacturing lead time`,
        `Manufacturing costs`,
        NULLIF(TRIM(`Inspection results`), '')
            AS `Inspection results`,
        `Defect rates`,
        NULLIF(TRIM(`Transportation modes`), '')
            AS `Transportation modes`,
        NULLIF(TRIM(Routes), '') AS Routes,
        Costs
    FROM supply_chain_data
)

SELECT

    (SELECT COUNT(*) FROM supply_chain_data)
        AS Original_Records,

    COUNT(*) AS Cleaned_Records,

    COUNT(DISTINCT SKU) AS Unique_SKUs,

    COUNT(DISTINCT `Product type`)
        AS Product_Categories,

    COUNT(DISTINCT `Supplier name`)
        AS Total_Suppliers,

    SUM(CASE WHEN `Product type` = '' THEN 1 ELSE 0 END)
        AS Blank_Product_Type,

    SUM(CASE WHEN SKU = '' THEN 1 ELSE 0 END)
        AS Blank_SKU,

    SUM(CASE WHEN `Customer demographics` = '' THEN 1 ELSE 0 END)
        AS Blank_Demographics,

    SUM(CASE WHEN `Shipping carriers` = '' THEN 1 ELSE 0 END)
        AS Blank_Carriers,

    SUM(CASE WHEN `Supplier name` = '' THEN 1 ELSE 0 END)
        AS Blank_Suppliers,

    SUM(CASE WHEN Location = '' THEN 1 ELSE 0 END)
        AS Blank_Locations,

    SUM(CASE WHEN `Inspection results` = '' THEN 1 ELSE 0 END)
        AS Blank_Inspection,

    SUM(CASE WHEN `Transportation modes` = '' THEN 1 ELSE 0 END)
        AS Blank_Transport_Modes,

    SUM(CASE WHEN Routes = '' THEN 1 ELSE 0 END)
        AS Blank_Routes

FROM cleaned_data;

