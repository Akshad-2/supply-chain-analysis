USE project_supply_chain_data;
DESCRIBE supply_chain_data;
DESCRIBE Supplier_Performance;
SELECT
    TABLE_NAME,
    COUNT(*) AS Total_Columns
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'project_supply_chain_data'
  AND TABLE_NAME IN (
      'supply_chain_data',
      'Supplier_Performance'
  )
GROUP BY TABLE_NAME;
SELECT *
FROM supply_chain_data
LIMIT 10;
SELECT *
FROM Supplier_Performance;
SHOW CREATE TABLE supply_chain_data;
SHOW CREATE TABLE Supplier_Performance;
