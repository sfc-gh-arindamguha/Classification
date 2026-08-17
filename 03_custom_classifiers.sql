-- =============================================================================
-- Snowflake Auto Data Classification: Custom Classifiers
-- Schema: AGUHA_DB.CLASSIFICATION
-- =============================================================================
-- Custom classifiers detect domain-specific data that Snowflake's built-in
-- categories don't cover: employee IDs, patient IDs, project codes, etc.
-- =============================================================================

USE SCHEMA AGUHA_DB.CLASSIFICATION;

-- =============================================================================
-- SECTION 1: Create Custom Classifier
-- =============================================================================
-- Two-step process:
--   Step 1: Create the classifier instance
--   Step 2: Add regex patterns using ADD_REGEX method

-- Create the classifier
CREATE OR REPLACE SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER 
    AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER();

-- Add pattern for Employee IDs (format: EMP-XXXXX)
CALL AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER!ADD_REGEX(
    'EMPLOYEE_ID',           -- semantic_category
    'IDENTIFIER',            -- privacy_category (IDENTIFIER | QUASI_IDENTIFIER | SENSITIVE)
    'EMP-[0-9]{5}',          -- value_regex
    'emp|employee',          -- col_name_regex (optional column name pattern)
    'Detects employee IDs in format EMP-XXXXX',  -- description
    0.8                      -- threshold (0.0 to 1.0)
);

-- Add pattern for Patient IDs (format: PAT-YYYY-NNN)
CALL AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER!ADD_REGEX(
    'PATIENT_ID',
    'IDENTIFIER',
    'PAT-[0-9]{4}-[0-9]{3}',
    'patient|pat',
    'Detects patient IDs in format PAT-YYYY-NNN',
    0.8
);

-- =============================================================================
-- SECTION 2: Verify Custom Classifier
-- =============================================================================

-- List all custom classifiers in the schema
SHOW SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER IN SCHEMA AGUHA_DB.CLASSIFICATION;

-- View regex patterns registered in the classifier
SELECT AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER!LIST();

-- =============================================================================
-- SECTION 3: Use Custom Classifier with SYSTEM$CLASSIFY
-- =============================================================================

-- Method 1: Specify the custom classifier explicitly
CALL SYSTEM$CLASSIFY(
    'AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY', 
    {'custom_classifiers': ['AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER']}
);

-- Method 2: Use ALL accessible custom classifiers automatically
CALL SYSTEM$CLASSIFY(
    'AGUHA_DB.CLASSIFICATION.EMPLOYEE_DIRECTORY', 
    {'use_all_custom_classifiers': true}
);

-- =============================================================================
-- SECTION 4: Additional Custom Classifier Examples
-- =============================================================================

-- Example: Insurance ID Classifier
CREATE OR REPLACE SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER 
    AGUHA_DB.CLASSIFICATION.INSURANCE_CLASSIFIER();

CALL AGUHA_DB.CLASSIFICATION.INSURANCE_CLASSIFIER!ADD_REGEX(
    'INSURANCE_ID',
    'IDENTIFIER',
    'INS-[A-Z]{2}-[0-9]{5}',
    'insurance|ins',
    'Detects insurance IDs in format INS-XX-XXXXX',
    0.8
);

-- Example: Project Code Classifier
CREATE OR REPLACE SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER 
    AGUHA_DB.CLASSIFICATION.PROJECT_CODE_CLASSIFIER();

CALL AGUHA_DB.CLASSIFICATION.PROJECT_CODE_CLASSIFIER!ADD_REGEX(
    'PROJECT_CODE',
    'QUASI_IDENTIFIER',
    'PRJ-[A-Z]{3}-[0-9]{3}',
    'project|prj',
    'Detects project codes in format PRJ-XXX-NNN',
    0.7
);

-- =============================================================================
-- SECTION 5: Management Commands
-- =============================================================================

-- Drop a classifier
-- DROP SNOWFLAKE.DATA_PRIVACY.CUSTOM_CLASSIFIER AGUHA_DB.CLASSIFICATION.INSURANCE_CLASSIFIER;

-- Remove a specific regex pattern (by semantic category)
-- CALL AGUHA_DB.CLASSIFICATION.EMPLOYEE_ID_CLASSIFIER!REMOVE_REGEX('PATIENT_ID');

-- =============================================================================
-- KNOWN LIMITATIONS
-- =============================================================================
-- 1. Custom classifiers need sufficient data volume (>50 rows recommended)
--    for reliable detection above the threshold
-- 2. The value_regex must match a significant portion of column values
--    (controlled by the threshold parameter, default 0.8 = 80%)
-- 3. Column name regex is optional but improves accuracy for borderline cases
-- 4. Custom classifiers only work when explicitly referenced or when
--    'use_all_custom_classifiers': true is set
