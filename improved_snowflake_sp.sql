CREATE OR REPLACE PROCEDURE SIT_AUDIT.CFG.USP_DATA_COMP_SQL_SF(P_GROUP_ID STRING DEFAULT NULL, P_PROCESS_DT STRING DEFAULT NULL)
RETURNS STRING
LANGUAGE SQL
EXECUTE AS CALLER
AS
$$
DECLARE
    sql_to_execute VARCHAR;
    batch_filter_condition VARCHAR;
BEGIN
    -- Validate that P_PROCESS_DT is provided
    IF (P_PROCESS_DT IS NULL OR TRIM(P_PROCESS_DT) = '') THEN
        RETURN 'Error: P_PROCESS_DT parameter is required and cannot be NULL or empty.';
    END IF;
    
    -- Determine batch filter condition based on input parameter
    IF (P_GROUP_ID IS NULL OR TRIM(P_GROUP_ID) = '') THEN
        -- Handle case for all active groups - no additional filtering needed
        batch_filter_condition := 'TRUE';
    ELSE
        -- Handle case for specific list of group_ids
        batch_filter_condition := 'GROUP_ID IN (SELECT TRIM(VALUE) FROM TABLE(SPLIT_TO_TABLE(''' || P_GROUP_ID || ''', '',''))';
    END IF;
    
    -- Create SQL for active tables and selected group_ids with dynamic date replacement
    EXECUTE IMMEDIATE '
        CREATE OR REPLACE TEMPORARY TABLE SIT_AUDIT.LOG.TMP_SQL AS
        SELECT
            RTRIM(LISTAGG(final_sql, '' UNION ALL ''), '' UNION ALL '') as sql_to_be_executed
        FROM (
            SELECT
                ''SELECT COUNT(*) as diff, '''''' || TARGET_TABLE || '''''' as target_table,
                CASE WHEN diff > 0 THEN ''''DIFF'''' ELSE ''''NO DIFF'''' END as comparison_status,
                CURRENT_TIMESTAMP as execution_timestamp,
                '''''' || COALESCE(''' || CASE WHEN P_GROUP_ID IS NULL THEN ''NULL'' ELSE '''''''' || P_GROUP_ID || '''''''''' END || ''', GROUP_ID) || '''''' as group_id,
                '''''' || ''' || P_PROCESS_DT || ''' || '''''' as process_dt
                FROM ('' || 
                -- Replace hardcoded dates in the source query with the runtime process date
                REPLACE(
                    REPLACE(
                        REPLACE(
                            REPLACE(SOURCE_MINUS_TARGET_QUERY, ''2025-09-18'', ''' || P_PROCESS_DT || '''),
                            ''2024-09-18'', ''' || P_PROCESS_DT || '''
                        ),
                        ''2023-09-18'', ''' || P_PROCESS_DT || '''
                    ),
                    -- Add more date patterns as needed - this handles common date formats
                    REGEXP_REPLACE(SOURCE_MINUS_TARGET_QUERY, ''[0-9]{4}-[0-9]{2}-[0-9]{2}'', ''' || P_PROCESS_DT || ''')
                ) || 
                '') AS final_sql
            FROM SIT_AUDIT.CFG.ETL_DATA_COMPARISION
            WHERE IS_ACTIVE = TRUE
                AND (' || batch_filter_condition || ')
        );
    ';
    
    -- Build the final INSERT with group_id and process_dt columns included
    SELECT
        'INSERT INTO SIT_AUDIT.LOG.DATA_COMP_SQL_SF(ROW_CNT, TABLE_NAME, STATUS, EXECUTION_TIME, GROUP_ID, PROCESS_DT) ' || sql_to_be_executed
    INTO :sql_to_execute
    FROM SIT_AUDIT.LOG.TMP_SQL;
    
    -- Execute the generated SQL
    EXECUTE IMMEDIATE :sql_to_execute;
    
    -- Return appropriate message based on input
    IF (P_GROUP_ID IS NULL OR TRIM(P_GROUP_ID) = '') THEN
        RETURN 'Onprem vs Snowflake data comparison checks completed for ALL ACTIVE GROUPS with process_dt: ' || P_PROCESS_DT || '.';
    ELSE
        RETURN 'Onprem vs Snowflake data comparison checks completed for group_ids: ' || P_GROUP_ID || ' with process_dt: ' || P_PROCESS_DT || '.';
    END IF;
    
END
$$;