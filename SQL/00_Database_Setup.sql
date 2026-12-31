SHOW DATABASES;
USE project_supply_chain_data;

SELECT DATABASE() AS Current_Database;
SHOW TABLES;
SELECT
    COUNT(*) AS Total_Records
FROM supply_chain_data;
SELECT
    COUNT(*) AS Total_Records
FROM Supplier_Performance;
