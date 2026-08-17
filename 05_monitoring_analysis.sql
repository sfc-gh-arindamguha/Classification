-- =============================================================================
-- Snowflake Auto Data Classification: Monitoring & Analysis
-- Schema: AGUHA_DB.CLASSIFICATION
-- =============================================================================
-- Query classification results from ACCOUNT_USAGE views and build
-- governance dashboards for compliance reporting.
-- =============================================================================

-- =============================================================================
-- SECTION 1: Query DATA_CLASSIFICATION_LATEST
-- =============================================================================

-- All classified tables in the account
SELECT 
    DATABASE_NAME,
    SCHEMA_NAME,
    TABLE_NAME,
    STATUS,
    LAST_CLASSIFIED_ON
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST
ORDER BY LAST_CLASSIFIED_ON DESC;

-- Tables classified in the last 30 days
SELECT
    DATABASE_NAME,
    SCHEMA_NAME,
    TABLE_NAME,
    LAST_CLASSIFIED_ON
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST
WHERE LAST_CLASSIFIED_ON >= DATEADD(DAY, -30, CURRENT_TIMESTAMP())
ORDER BY LAST_CLASSIFIED_ON DESC;

-- =============================================================================
-- SECTION 2: Parse Detailed Column Results
-- =============================================================================

-- All HIGH-confidence PII columns across the account
SELECT 
    DATABASE_NAME,
    SCHEMA_NAME,
    TABLE_NAME,
    f.KEY AS column_name,
    f.VALUE:recommendation:semantic_category::STRING AS semantic_category,
    f.VALUE:recommendation:privacy_category::STRING AS privacy_category,
    f.VALUE:recommendation:confidence::STRING AS confidence
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST,
     LATERAL FLATTEN(INPUT => RESULT) f
WHERE f.VALUE:recommendation:confidence::STRING = 'HIGH'
ORDER BY DATABASE_NAME, SCHEMA_NAME, TABLE_NAME, column_name;

-- =============================================================================
-- SECTION 3: Category Distribution Analysis
-- =============================================================================

-- Count of columns by semantic category
SELECT 
    f.VALUE:recommendation:semantic_category::STRING AS semantic_category,
    f.VALUE:recommendation:privacy_category::STRING AS privacy_category,
    COUNT(*) AS column_count
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST,
     LATERAL FLATTEN(INPUT => RESULT) f
WHERE f.VALUE:recommendation:semantic_category IS NOT NULL
GROUP BY semantic_category, privacy_category
ORDER BY column_count DESC;

-- Tables with the most sensitive columns (risk ranking)
SELECT 
    DATABASE_NAME,
    SCHEMA_NAME,
    TABLE_NAME,
    COUNT(*) AS sensitive_column_count,
    LISTAGG(DISTINCT f.VALUE:recommendation:semantic_category::STRING, ', ') 
        WITHIN GROUP (ORDER BY f.VALUE:recommendation:semantic_category::STRING) AS categories
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST,
     LATERAL FLATTEN(INPUT => RESULT) f
WHERE f.VALUE:recommendation:semantic_category IS NOT NULL
GROUP BY DATABASE_NAME, SCHEMA_NAME, TABLE_NAME
ORDER BY sensitive_column_count DESC;

-- =============================================================================
-- SECTION 4: Compliance Reporting
-- =============================================================================

-- GDPR-relevant columns (direct identifiers)
SELECT 
    DATABASE_NAME || '.' || SCHEMA_NAME || '.' || TABLE_NAME AS full_table_name,
    f.KEY AS column_name,
    f.VALUE:recommendation:semantic_category::STRING AS category
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST,
     LATERAL FLATTEN(INPUT => RESULT) f
WHERE f.VALUE:recommendation:privacy_category::STRING = 'IDENTIFIER'
  AND f.VALUE:recommendation:confidence::STRING = 'HIGH'
ORDER BY full_table_name, column_name;

-- PCI-relevant columns (payment data)
SELECT 
    DATABASE_NAME || '.' || SCHEMA_NAME || '.' || TABLE_NAME AS full_table_name,
    f.KEY AS column_name,
    f.VALUE:recommendation:semantic_category::STRING AS category
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST,
     LATERAL FLATTEN(INPUT => RESULT) f
WHERE f.VALUE:recommendation:semantic_category::STRING IN ('PAYMENT_CARD', 'BANK_ACCOUNT', 'IBAN')
ORDER BY full_table_name;

-- =============================================================================
-- SECTION 5: Stale Classification Detection
-- =============================================================================

-- Tables that need re-classification (>30 days old)
SELECT
    DATABASE_NAME,
    SCHEMA_NAME,
    TABLE_NAME,
    LAST_CLASSIFIED_ON,
    DATEDIFF(DAY, LAST_CLASSIFIED_ON, CURRENT_TIMESTAMP()) AS days_since_classification
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST
WHERE DATEDIFF(DAY, LAST_CLASSIFIED_ON, CURRENT_TIMESTAMP()) > 30
ORDER BY days_since_classification DESC;

-- =============================================================================
-- SECTION 6: Governance Dashboard Query
-- =============================================================================

-- Executive summary: classification coverage by database
SELECT
    DATABASE_NAME,
    COUNT(DISTINCT TABLE_ID) AS tables_classified,
    COUNT(DISTINCT 
        CASE WHEN f.VALUE:recommendation:privacy_category::STRING = 'IDENTIFIER' 
        THEN f.KEY END
    ) AS identifier_columns,
    COUNT(DISTINCT 
        CASE WHEN f.VALUE:recommendation:privacy_category::STRING = 'QUASI_IDENTIFIER' 
        THEN f.KEY END
    ) AS quasi_identifier_columns,
    COUNT(DISTINCT 
        CASE WHEN f.VALUE:recommendation:privacy_category::STRING = 'SENSITIVE' 
        THEN f.KEY END
    ) AS sensitive_columns
FROM SNOWFLAKE.ACCOUNT_USAGE.DATA_CLASSIFICATION_LATEST,
     LATERAL FLATTEN(INPUT => RESULT) f
WHERE f.VALUE:recommendation:semantic_category IS NOT NULL
GROUP BY DATABASE_NAME
ORDER BY tables_classified DESC;

-- =============================================================================
-- SECTION 7: Cleanup Script
-- =============================================================================

-- Remove all classification objects (uncomment to execute)
-- DROP SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER IF EXISTS AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER;
-- DROP SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER IF EXISTS AGUHA_DB.CLASSIFICATION.INSURANCE_CLASSIFIER;
-- DROP SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER IF EXISTS AGUHA_DB.CLASSIFICATION.PROJECT_CODE_CLASSIFIER;
-- DROP SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE IF EXISTS AGUHA_DB.CLASSIFICATION.PII_MONITOR;
-- DROP SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE IF EXISTS AGUHA_DB.CLASSIFICATION.PII_MONITOR_WITH_TAGS;
-- DROP TABLE IF EXISTS AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS;
-- DROP TABLE IF EXISTS AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY;
-- DROP TABLE IF EXISTS AGUHA_DB.CLASSIFICATION.MEDICAL_RECORDS;
-- DROP SCHEMA IF EXISTS AGUHA_DB.CLASSIFICATION;
