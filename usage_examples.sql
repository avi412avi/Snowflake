-- Usage Examples for the Improved Snowflake Stored Procedure
-- =========================================================

-- Example 1: Run for all active groups with today's date
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF(NULL, '2025-10-09');

-- Example 2: Run for a specific group_id with a specific process date
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GROUP_001', '2025-10-09');

-- Example 3: Run for multiple group_ids (comma-separated) with a specific process date
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GROUP_001,GROUP_002,GROUP_003', '2025-10-09');

-- Example 4: Run for all active groups with current date (using CURRENT_DATE)
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF(NULL, CURRENT_DATE::STRING);

-- Example 5: Run for a specific group with yesterday's date
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GROUP_001', DATEADD(day, -1, CURRENT_DATE)::STRING);

-- Example 6: Run for multiple groups with a formatted date
CALL SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF('GRP_A,GRP_B,GRP_C', TO_CHAR(CURRENT_DATE, 'YYYY-MM-DD'));

-- Note: The procedure now accepts:
-- - P_GROUP_ID: NULL (for all active groups) or comma-separated list of group IDs
-- - P_PROCESS_DT: Any date string in 'YYYY-MM-DD' format or other valid date format