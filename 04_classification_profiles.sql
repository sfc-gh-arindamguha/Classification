-- =============================================================================
-- Snowflake Auto Data Classification: Classification Profiles & Auto-Classification
-- Schema: AGUHA_DB.CLASSIFICATION
-- =============================================================================
-- Classification Profiles define HOW and WHEN automatic classification runs.
-- Once attached to a database, Snowflake continuously monitors for new/changed 
-- tables and classifies them automatically.
-- =============================================================================

USE SCHEMA AGUHA_DB.CLASSIFICATION;

-- =============================================================================
-- SECTION 1: Create Classification Profile
-- =============================================================================

CREATE OR REPLACE SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE 
    AGUHA_DB.CLASSIFICATION.PII_MONITOR(
    {
        'minimum_object_age_for_classification_days': 1,
        'maximum_classification_validity_days': 30,
        'auto_tag': FALSE
    }
);

-- Verify creation
SELECT AGUHA_DB.CLASSIFICATION.PII_MONITOR!DESCRIBE();

-- =============================================================================
-- SECTION 2: Profile Configuration Options
-- =============================================================================
-- 
-- | Parameter                                   | Default | Description                           |
-- |---------------------------------------------|---------|---------------------------------------|
-- | minimum_object_age_for_classification_days  | 1       | Wait N days before classifying new    |
-- | maximum_classification_validity_days        | 90      | Re-classify after N days              |
-- | auto_tag                                    | FALSE   | Auto-apply semantic tags to columns   |
-- | classify_views                              | FALSE   | Whether to classify views             |
--
-- Recommendations:
--   - Development: min_age=0, max_validity=7, auto_tag=FALSE
--   - Production:  min_age=1, max_validity=30, auto_tag=TRUE
--   - Compliance:  min_age=0, max_validity=14, auto_tag=TRUE

-- =============================================================================
-- SECTION 3: Test Profile with Manual Classification
-- =============================================================================

-- Test the profile against a specific table (before enabling auto-classification)
CALL SYSTEM$CLASSIFY(
    'AGUHA_DB.CLASSIFICATION.CUSTOMER_RECORDS', 
    'AGUHA_DB.CLASSIFICATION.PII_MONITOR'
);

-- Verify results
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
WHERE f.value:recommendation:semantic_category IS NOT NULL
ORDER BY column_name;

-- =============================================================================
-- SECTION 4: Enable Auto-Classification on Database
-- =============================================================================

-- Attach profile to database (monitors ALL tables in the database)
-- ALTER DATABASE AGUHA_DB 
--     SET CLASSIFICATION_PROFILE = 'AGUHA_DB.CLASSIFICATION.PII_MONITOR';

-- Attach to a specific schema only
-- ALTER SCHEMA AGUHA_DB.CLASSIFICATION 
--     SET CLASSIFICATION_PROFILE = 'AGUHA_DB.CLASSIFICATION.PII_MONITOR';

-- Verify the setting
-- SHOW PARAMETERS LIKE 'CLASSIFICATION_PROFILE' IN DATABASE AGUHA_DB;

-- Check which entities are monitored
-- SELECT SYSTEM$SHOW_SENSITIVE_DATA_MONITORED_ENTITIES('DATABASE');
-- SELECT SYSTEM$SHOW_SENSITIVE_DATA_MONITORED_ENTITIES('SCHEMA');

-- =============================================================================
-- SECTION 5: Disable / Remove Auto-Classification
-- =============================================================================

-- Remove from database
-- ALTER DATABASE AGUHA_DB UNSET CLASSIFICATION_PROFILE;

-- Remove from schema
-- ALTER SCHEMA AGUHA_DB.CLASSIFICATION UNSET CLASSIFICATION_PROFILE;

-- =============================================================================
-- SECTION 6: Profile with Auto-Tagging Enabled
-- =============================================================================

-- When auto_tag = TRUE, classified columns get system tags:
--   SNOWFLAKE.CORE.SEMANTIC_CATEGORY: EMAIL, NAME, PHONE_NUMBER, etc.
--   SNOWFLAKE.CORE.PRIVACY_CATEGORY: IDENTIFIER, QUASI_IDENTIFIER, SENSITIVE
--
-- These tags can then drive tag-based masking policies automatically!

CREATE OR REPLACE SNOWFLAKE.DATA_PRIVACY.CLASSIFICATION_PROFILE 
    AGUHA_DB.CLASSIFICATION.PII_MONITOR_WITH_TAGS(
    {
        'minimum_object_age_for_classification_days': 1,
        'maximum_classification_validity_days': 30,
        'auto_tag': TRUE
    }
);

-- With auto_tag enabled, the workflow becomes:
--   New table created → Auto-classified after 1 day → Tags applied → 
--   Tag-based masking policies activate → Data protected automatically!

-- =============================================================================
-- SECTION 7: Add Custom Classifier to Profile
-- =============================================================================

-- Associate custom classifier with the profile for comprehensive coverage
-- This enables detection of both built-in AND custom categories

-- Note: Adding classifiers to profiles is done at classification time:
CALL SYSTEM$CLASSIFY(
    'AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY',
    {'use_all_custom_classifiers': true, 'auto_tag': false}
);
