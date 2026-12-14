

/*DATA VALIDATION */

-- 1) age validation
SELECT
    MIN(TRY_CAST(Age AS INT)) AS Minimum_Age,
    MAX(TRY_CAST(Age AS INT)) AS Maximum_Age,
    COUNT(CASE
        WHEN TRY_CAST(Age AS INT) IS NULL
        THEN 1
    END) AS Invalid_Age_Records
FROM dbo.Stg_Healthcare;

-- 2) DATE VALIDATION 
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, Date_of_Admission, 23) IS NULL
        THEN 1 ELSE 0
    END) AS Invalid_Admission_Dates,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, Discharge_Date, 23) IS NULL
        THEN 1 ELSE 0
    END) AS Invalid_Discharge_Dates,

    SUM(CASE
        WHEN TRY_CONVERT(DATE, Discharge_Date, 23)
           < TRY_CONVERT(DATE, Date_of_Admission, 23)
        THEN 1 ELSE 0
    END) AS Discharge_Before_Admission

FROM dbo.Stg_Healthcare;

-- 3) Validate billing amounts
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,6), Billing_Amount) IS NULL
        THEN 1 ELSE 0
    END) AS Invalid_Billing_Amounts,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,6), Billing_Amount) < 0
        THEN 1 ELSE 0
    END) AS Negative_Billing_Amounts,

    SUM(CASE
        WHEN TRY_CONVERT(DECIMAL(18,6), Billing_Amount) = 0
        THEN 1 ELSE 0
    END) AS Zero_Billing_Amounts,

    MIN(TRY_CONVERT(DECIMAL(18,6), Billing_Amount))
        AS Minimum_Billing,

    MAX(TRY_CONVERT(DECIMAL(18,6), Billing_Amount))
        AS Maximum_Billing

FROM dbo.Stg_Healthcare;

--Identify the 108 negative billing records

SELECT
    Name,
    Age,
    Gender,
    Medical_Condition,
    Hospital,
    Insurance_Provider,
    Admission_Type,
    Billing_Amount,
    Date_of_Admission,
    Discharge_Date
FROM dbo.Stg_Healthcare
WHERE TRY_CONVERT(DECIMAL(18,6), Billing_Amount) < 0
ORDER BY TRY_CONVERT(DECIMAL(18,6), Billing_Amount);

-- INVESTIGATE THE NEGATIVE BILLING DISTRIBUTION

SELECT
    Admission_Type,
    COUNT(*) AS Negative_Billing_Count,
    MIN(TRY_CONVERT(DECIMAL(18,6), Billing_Amount))
        AS Minimum_Billing,
    MAX(TRY_CONVERT(DECIMAL(18,6), Billing_Amount))
        AS Maximum_Billing
FROM dbo.Stg_Healthcare
WHERE TRY_CONVERT(DECIMAL(18,6), Billing_Amount) < 0
GROUP BY Admission_Type;

--Next step: inspect the negative records
SELECT
    Name,
    Age,
    Medical_Condition,
    Hospital,
    Admission_Type,
    Date_of_Admission,
    Discharge_Date,
    Billing_Amount
FROM dbo.Stg_Healthcare
WHERE TRY_CONVERT(DECIMAL(18,6), Billing_Amount) < 0
ORDER BY Admission_Type, Billing_Amount;

-- GENDER VALIDATION
SELECT
    Gender,
    COUNT(*) AS Frequency
FROM dbo.Stg_Healthcare
GROUP BY Gender
ORDER BY Frequency DESC;

--Check missing and blank gender values
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Gender IS NULL THEN 1 ELSE 0
    END) AS Null_Gender,

    SUM(CASE
        WHEN LTRIM(RTRIM(Gender)) = '' THEN 1 ELSE 0
    END) AS Blank_Gender

FROM dbo.Stg_Healthcare;

--Step 3. Identify inconsistent formatting
SELECT
    Gender AS Original_Gender,
    UPPER(LTRIM(RTRIM(Gender))) AS Standardized_Gender,
    COUNT(*) AS Frequency
FROM dbo.Stg_Healthcare
GROUP BY Gender,
         UPPER(LTRIM(RTRIM(Gender)))
ORDER BY Standardized_Gender;

--Identify potentially invalid gender categories
SELECT
    Gender,
    COUNT(*) AS Invalid_Category_Count
FROM dbo.Stg_Healthcare
WHERE UPPER(LTRIM(RTRIM(Gender)))
      NOT IN ('MALE', 'FEMALE')
   OR Gender IS NULL
GROUP BY Gender;

-- BLOOD GROUP VALIDATION 
-- 1) Step 1: Identify distinct blood groups and their frequencies.

SELECT
    Blood_Type,
    COUNT(*) AS Frequency
FROM dbo.Stg_Healthcare
GROUP BY Blood_Type
ORDER BY Frequency DESC;

-- Step 2: Check missing and blank values.

SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Blood_Type IS NULL THEN 1
        ELSE 0
    END) AS Null_Blood_Type,

    SUM(CASE
        WHEN LTRIM(RTRIM(Blood_Type)) = ''
        THEN 1 ELSE 0
    END) AS Blank_Blood_Type

FROM dbo.Stg_Healthcare;

--Step 3: Identify unexpected blood group categories.

SELECT
    Blood_Type,
    COUNT(*) AS Invalid_Category_Count
FROM dbo.Stg_Healthcare
WHERE UPPER(LTRIM(RTRIM(Blood_Type)))
      NOT IN ('A+', 'A-', 'B+', 'B-',
              'AB+', 'AB-', 'O+', 'O-')
GROUP BY Blood_Type;

-- Step 1: Identify distinct medical conditions

SELECT
    Medical_Condition,
    COUNT(*) AS Frequency
FROM dbo.Stg_Healthcare
GROUP BY Medical_Condition
ORDER BY Frequency DESC; 

--Step 2: Check missing and blank values
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Medical_Condition IS NULL
        THEN 1 ELSE 0
    END) AS Null_Conditions,

    SUM(CASE
        WHEN LTRIM(RTRIM(Medical_Condition)) = ''
        THEN 1 ELSE 0
    END) AS Blank_Conditions

FROM dbo.Stg_Healthcare;

--Step 3: Check formatting consistency
SELECT
    Medical_Condition AS Original_Condition,

    UPPER(LTRIM(RTRIM(Medical_Condition)))
        AS Standardized_Condition,

    COUNT(*) AS Frequency

FROM dbo.Stg_Healthcare
GROUP BY
    Medical_Condition,
    UPPER(LTRIM(RTRIM(Medical_Condition)))
ORDER BY Standardized_Condition;

--2. Investigate the discrepancy
SELECT
    Medical_Condition,
    LEN(Medical_Condition) AS Character_Length,
    DATALENGTH(Medical_Condition) AS Storage_Length,
    COUNT(*) AS Frequency
FROM dbo.Stg_Healthcare
WHERE UPPER(LTRIM(RTRIM(Medical_Condition)))
      = 'ARTHRITIS'
GROUP BY
    Medical_Condition,
    LEN(Medical_Condition),
    DATALENGTH(Medical_Condition);

--Step 4: Identify unexpected categories
SELECT
    Medical_Condition,
    COUNT(*) AS Invalid_Category_Count
FROM dbo.Stg_Healthcare
WHERE UPPER(LTRIM(RTRIM(Medical_Condition)))
      NOT IN (
          'ASTHMA',
          'CANCER',
          'DIABETES',
          'HYPERTENSION',
          'OBESITY',
          'ARTHRITIS'
      )
GROUP BY Medical_Condition;


-- Hospital
--Step 1: Identify distinct hospitals and their frequencies.

SELECT
    Hospital,
    COUNT(*) AS Frequency
FROM dbo.Stg_Healthcare
GROUP BY Hospital
ORDER BY Frequency DESC;

--Step 2: Check missing and blank values.
SELECT
    COUNT(*) AS Total_Records,

    SUM(CASE
        WHEN Hospital IS NULL THEN 1
        ELSE 0
    END) AS Null_Hospital,

    SUM(CASE
        WHEN LTRIM(RTRIM(Hospital)) = ''
        THEN 1 ELSE 0
    END) AS Blank_Hospital

FROM dbo.Stg_Healthcare;

--Step 3: Check formatting consistency.
SELECT
    Hospital AS Original_Hospital,

    UPPER(LTRIM(RTRIM(Hospital)))
        AS Standardized_Hospital,

    COUNT(*) AS Frequency

FROM dbo.Stg_Healthcare
GROUP BY
    Hospital,
    UPPER(LTRIM(RTRIM(Hospital)))
ORDER BY Standardized_Hospital;