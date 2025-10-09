-- Examples of Dynamic Date Replacement in Stored Procedure
-- ========================================================

-- Example of how the date replacement works:

-- BEFORE (in ETL_DATA_COMPARISION.SOURCE_MINUS_TARGET_QUERY):
-- "SELECT * FROM table1 WHERE process_date = '2025-09-18' 
--  MINUS 
--  SELECT * FROM table2 WHERE process_date = '2025-09-18'"

-- AFTER (when calling SP with P_PROCESS_DT = '2025-10-09'):
-- "SELECT * FROM table1 WHERE process_date = '2025-10-09' 
--  MINUS 
--  SELECT * FROM table2 WHERE process_date = '2025-10-09'"

-- Usage Examples:

-- 1. Replace hardcoded '2025-09-18' with current date for all groups
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF(NULL, '2025-10-09');

-- 2. Replace hardcoded dates with specific date for specific group
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GROUP_001', '2025-10-09');

-- 3. Use current date dynamically
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GROUP_001', CURRENT_DATE::STRING);

-- 4. Use yesterday's date
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GROUP_001', DATEADD(day, -1, CURRENT_DATE)::STRING);

-- The stored procedure will automatically:
-- 1. Find any date pattern in format YYYY-MM-DD in the source_minus_target_query
-- 2. Replace ALL occurrences with the P_PROCESS_DT value
-- 3. Execute the modified query with the new date

-- Example transformation:
-- Original query in ETL_DATA_COMPARISION table:
-- "SELECT col1, col2 FROM source_table WHERE date_col = '2025-09-18' AND status = 'ACTIVE'
--  MINUS
--  SELECT col1, col2 FROM target_table WHERE date_col = '2025-09-18' AND status = 'ACTIVE'"

-- After calling SP with P_PROCESS_DT = '2025-10-09':
-- "SELECT col1, col2 FROM source_table WHERE date_col = '2025-10-09' AND status = 'ACTIVE'
--  MINUS
--  SELECT col1, col2 FROM target_table WHERE date_col = '2025-10-09' AND status = 'ACTIVE'"

-- Note: The REGEXP_REPLACE function with pattern '[0-9]{4}-[0-9]{2}-[0-9]{2}' will match:
-- - 2025-09-18
-- - 2024-12-31  
-- - 2023-01-01
-- - Any date in YYYY-MM-DD format