

SELECT
    v.ColumnName,
    SUM(
        CASE
            WHEN v.ColumnValue IS NULL
              OR LTRIM(RTRIM(v.ColumnValue)) = ''
            THEN 1
            ELSE 0
        END
    ) AS Missing_Values
FROM dbo.Stg_Healthcare s
CROSS APPLY
(
    VALUES
    ('Name', s.Name),
    ('Age', s.Age),
    ('Gender', s.Gender),
    ('Blood_Type', s.Blood_Type),
    ('Medical_Condition', s.Medical_Condition),
    ('Date_of_Admission', s.Date_of_Admission),
    ('Doctor', s.Doctor),
    ('Hospital', s.Hospital),
    ('Insurance_Provider', s.Insurance_Provider),
    ('Billing_Amount', s.Billing_Amount),
    ('Room_Number', s.Room_Number),
    ('Admission_Type', s.Admission_Type),
    ('Discharge_Date', s.Discharge_Date),
    ('Medication', s.Medication),
    ('Test_Results', s.Test_Results)
) v(ColumnName, ColumnValue)
GROUP BY v.ColumnName
ORDER BY v.ColumnName;