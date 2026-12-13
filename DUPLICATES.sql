WITH HashedRecords AS
(
    SELECT
        HASHBYTES(
            'SHA2_256',
            (
                SELECT
                    s.Name,
                    s.Age,
                    s.Gender,
                    s.Blood_Type,
                    s.Medical_Condition,
                    s.Date_of_Admission,
                    s.Doctor,
                    s.Hospital,
                    s.Insurance_Provider,
                    s.Billing_Amount,
                    s.Room_Number,
                    s.Admission_Type,
                    s.Discharge_Date,
                    s.Medication,
                    s.Test_Results
                FOR JSON PATH, WITHOUT_ARRAY_WRAPPER,
                INCLUDE_NULL_VALUES
            )
        ) AS Record_Hash
    FROM dbo.Stg_Healthcare s
),
DuplicateGroups AS
(
    SELECT
        Record_Hash,
        COUNT(*) AS Occurrences
    FROM HashedRecords
    GROUP BY Record_Hash
    HAVING COUNT(*) > 1
)
SELECT
    COUNT(*) AS Duplicate_Groups,
    COALESCE(SUM(Occurrences - 1), 0)
        AS Duplicate_Extra_Rows
FROM DuplicateGroups;

--Let's identify the actual duplicated records

WITH HashedRecords AS
(
    SELECT
        s.*,
        HASHBYTES(
            'SHA2_256',
            (
                SELECT
                    s.Name AS Name,
                    s.Age AS Age,
                    s.Gender AS Gender,
                    s.Blood_Type AS Blood_Type,
                    s.Medical_Condition AS Medical_Condition,
                    s.Date_of_Admission AS Date_of_Admission,
                    s.Doctor AS Doctor,
                    s.Hospital AS Hospital,
                    s.Insurance_Provider AS Insurance_Provider,
                    s.Billing_Amount AS Billing_Amount,
                    s.Room_Number AS Room_Number,
                    s.Admission_Type AS Admission_Type,
                    s.Discharge_Date AS Discharge_Date,
                    s.Medication AS Medication,
                    s.Test_Results AS Test_Results
                FOR JSON PATH,
                WITHOUT_ARRAY_WRAPPER,
                INCLUDE_NULL_VALUES
            )
        ) AS Record_Hash
    FROM dbo.Stg_Healthcare AS s
),
MarkedRecords AS
(
    SELECT *,
        COUNT(*) OVER (
            PARTITION BY Record_Hash
        ) AS Duplicate_Count
    FROM HashedRecords
)
SELECT TOP 20
    Name,
    Age,
    Gender,
    Blood_Type,
    Medical_Condition,
    Date_of_Admission,
    Doctor,
    Hospital,
    Insurance_Provider,
    Billing_Amount,
    Room_Number,
    Admission_Type,
    Discharge_Date,
    Medication,
    Test_Results,
    Duplicate_Count
FROM MarkedRecords
WHERE Duplicate_Count > 1
ORDER BY Record_Hash;

-- ALL DUPLICATE RECORDS



WITH HashedRecords AS
(
    SELECT
        s.*,
        HASHBYTES(
            'SHA2_256',
            (
                SELECT
                    s.Name AS Name,
                    s.Age AS Age,
                    s.Gender AS Gender,
                    s.Blood_Type AS Blood_Type,
                    s.Medical_Condition AS Medical_Condition,
                    s.Date_of_Admission AS Date_of_Admission,
                    s.Doctor AS Doctor,
                    s.Hospital AS Hospital,
                    s.Insurance_Provider AS Insurance_Provider,
                    s.Billing_Amount AS Billing_Amount,
                    s.Room_Number AS Room_Number,
                    s.Admission_Type AS Admission_Type,
                    s.Discharge_Date AS Discharge_Date,
                    s.Medication AS Medication,
                    s.Test_Results AS Test_Results
                FOR JSON PATH,
                WITHOUT_ARRAY_WRAPPER,
                INCLUDE_NULL_VALUES
            )
        ) AS Record_Hash
    FROM dbo.Stg_Healthcare AS s
),
DuplicateRecords AS
(
    SELECT *,
        COUNT(*) OVER (
            PARTITION BY Record_Hash
        ) AS DuplicateCount
    FROM HashedRecords
)
SELECT *
FROM DuplicateRecords
WHERE DuplicateCount > 1
ORDER BY DuplicateCount DESC;


--Let's verify the duplicate distribution

WITH HashedRecords AS
(
    SELECT
        HASHBYTES(
            'SHA2_256',
            (
                SELECT
                    s.Name AS Name,
                    s.Age AS Age,
                    s.Gender AS Gender,
                    s.Blood_Type AS Blood_Type,
                    s.Medical_Condition AS Medical_Condition,
                    s.Date_of_Admission AS Date_of_Admission,
                    s.Doctor AS Doctor,
                    s.Hospital AS Hospital,
                    s.Insurance_Provider AS Insurance_Provider,
                    s.Billing_Amount AS Billing_Amount,
                    s.Room_Number AS Room_Number,
                    s.Admission_Type AS Admission_Type,
                    s.Discharge_Date AS Discharge_Date,
                    s.Medication AS Medication,
                    s.Test_Results AS Test_Results
                FOR JSON PATH,
                WITHOUT_ARRAY_WRAPPER,
                INCLUDE_NULL_VALUES
            )
        ) AS Record_Hash
    FROM dbo.Stg_Healthcare s
)
SELECT
    Occurrences,
    COUNT(*) AS Number_of_Groups
FROM
(
    SELECT Record_Hash, COUNT(*) AS Occurrences
    FROM HashedRecords
    GROUP BY Record_Hash
    HAVING COUNT(*) > 1
) D
GROUP BY Occurrences
ORDER BY Occurrences;
