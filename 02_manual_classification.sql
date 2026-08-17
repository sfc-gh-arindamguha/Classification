-- =============================================================================
-- Snowflake Auto Data Classification: Manual Classification
-- Schema: AGUHA_DB.CLASSIFICATION
-- =============================================================================
-- SYSTEM$CLASSIFY is the core function for manual (on-demand) classification.
-- It analyzes column data and identifies PII, financial, and sensitive data.
-- 
-- CRITICAL RULES:
--   1. Always use CALL, never SELECT
--   2. Second argument is EITHER a profile string OR options object (never both)
--   3. There is NO 3-argument form
-- =============================================================================

USE SCHEMA AGUHA_DB.CLASSIFICATION;

-- =============================================================================
-- SECTION 1: Basic Classification (Snowflake defaults)
-- =============================================================================

-- Classify with default settings
CALL SYSTEM$CLASSIFY('AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS', null);

-- Classify with specific sample count
CALL SYSTEM$CLASSIFY('AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS', {'sample_count': 1000});

-- Classify and auto-apply tags to columns
CALL SYSTEM$CLASSIFY('AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS', {'auto_tag': true});

-- =============================================================================
-- SECTION 2: Retrieving Classification Results
-- =============================================================================

-- Method 1: SYSTEM$GET_CLASSIFICATION_RESULT (immediate, per-table)
SELECT SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS');

-- Method 2: Parse into readable columns using FLATTEN
SELECT 
    f.key AS column_name,
    f.value:recommendation:semantic_category::VARCHAR AS semantic_category,
    f.value:recommendation:privacy_category::VARCHAR AS privacy_category,
    f.value:recommendation:confidence::VARCHAR AS confidence
FROM TABLE(FLATTEN(
    INPUT => PARSE_JSON(
        SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS')
    ):classification_result
)) f
ORDER BY column_name;

-- =============================================================================
-- SECTION 3: Classification Results — CUSTOMER_RECORDS
-- =============================================================================
-- Expected output (verified):
-- 
-- | COLUMN_NAME      | SEMANTIC_CATEGORY      | PRIVACY_CATEGORY  | CONFIDENCE |
-- |------------------|------------------------|-------------------|------------|
-- | CITY             | CITY                   | QUASI_IDENTIFIER  | HIGH       |
-- | DATE_OF_BIRTH    | DATE_OF_BIRTH          | QUASI_IDENTIFIER  | HIGH       |
-- | EMAIL            | EMAIL                  | IDENTIFIER        | HIGH       |
-- | FIRST_NAME       | NAME                   | IDENTIFIER        | HIGH       |
-- | LAST_NAME        | NAME                   | IDENTIFIER        | HIGH       |
-- | PHONE_NUMBER     | PHONE_NUMBER           | IDENTIFIER        | HIGH       |
-- | SSN              | NATIONAL_IDENTIFIER    | IDENTIFIER        | HIGH       |
-- | STATE            | ADMINISTRATIVE_AREA_1  | QUASI_IDENTIFIER  | HIGH       |
-- | STREET_ADDRESS   | STREET_ADDRESS         | IDENTIFIER        | HIGH       |
-- | ZIP_CODE         | POSTAL_CODE            | QUASI_IDENTIFIER  | HIGH       |
--
-- NOT detected: CUSTOMER_ID, CREDIT_CARD_NUMBER, ACCOUNT_BALANCE, SIGNUP_DATE

-- =============================================================================
-- SECTION 4: Classify All Three Tables
-- =============================================================================

-- Employee Directory
CALL SYSTEM$CLASSIFY('AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY', {'auto_tag': false});

SELECT 
    f.key AS column_name,
    f.value:recommendation:semantic_category::VARCHAR AS semantic_category,
    f.value:recommendation:privacy_category::VARCHAR AS privacy_category,
    f.value:recommendation:confidence::VARCHAR AS confidence
FROM TABLE(FLATTEN(
    INPUT => PARSE_JSON(
        SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY')
    ):classification_result
)) f
WHERE f.value:recommendation:semantic_category IS NOT NULL
ORDER BY column_name;

-- Expected: BANK_ACCOUNT_NUMBER(BANK_ACCOUNT), EMERGENCY_CONTACT_PHONE(PHONE_NUMBER),
--           FULL_NAME(NAME), MOBILE_PHONE(PHONE_NUMBER), PERSONAL_EMAIL(EMAIL),
--           SALARY(SALARY/SENSITIVE), TAX_ID(NATIONAL_IDENTIFIER), WORK_EMAIL(EMAIL)

-- Medical Records
CALL SYSTEM$CLASSIFY('AGUHA_DB.CLASSIFICATION.MEDICAL_RECORDS', {'auto_tag': false});

SELECT 
    f.key AS column_name,
    f.value:recommendation:semantic_category::VARCHAR AS semantic_category,
    f.value:recommendation:privacy_category::VARCHAR AS privacy_category,
    f.value:recommendation:confidence::VARCHAR AS confidence
FROM TABLE(FLATTEN(
    INPUT => PARSE_JSON(
        SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.MEDICAL_RECORDS')
    ):classification_result
)) f
WHERE f.value:recommendation:semantic_category IS NOT NULL
ORDER BY column_name;

-- Expected: DATE_OF_BIRTH, EMAIL, GENDER, PATIENT_NAME(NAME), PHONE(PHONE_NUMBER), SSN(NATIONAL_IDENTIFIER)

-- =============================================================================
-- SECTION 5: Summary Query — All Tables Combined
-- =============================================================================

-- Count sensitive columns per table
WITH all_results AS (
    SELECT 'CUSTOMER_RECORDS' AS table_name,
        f.key AS column_name,
        f.value:recommendation:semantic_category::VARCHAR AS category
    FROM TABLE(FLATTEN(INPUT => PARSE_JSON(
        SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS')
    ):classification_result)) f
    WHERE f.value:recommendation:semantic_category IS NOT NULL
    
    UNION ALL
    
    SELECT 'EMPLOYEE_DIRECTORY',
        f.key,
        f.value:recommendation:semantic_category::VARCHAR
    FROM TABLE(FLATTEN(INPUT => PARSE_JSON(
        SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY')
    ):classification_result)) f
    WHERE f.value:recommendation:semantic_category IS NOT NULL
    
    UNION ALL
    
    SELECT 'MEDICAL_RECORDS',
        f.key,
        f.value:recommendation:semantic_category::VARCHAR
    FROM TABLE(FLATTEN(INPUT => PARSE_JSON(
        SYSTEM$GET_CLASSIFICATION_RESULT('AGUHA_DB.CLASSIFICATION.MEDICAL_RECORDS')
    ):classification_result)) f
    WHERE f.value:recommendation:semantic_category IS NOT NULL
)
SELECT 
    table_name,
    COUNT(*) AS sensitive_columns,
    LISTAGG(DISTINCT category, ', ') WITHIN GROUP (ORDER BY category) AS categories_found
FROM all_results
GROUP BY table_name
ORDER BY sensitive_columns DESC;
