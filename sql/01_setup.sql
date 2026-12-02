/* =====================================================================
   01_setup.sql  |  HR Attrition Analytics
   Creates the database and documents the raw table structure.

   How the data was loaded in this project:
   SSMS > right-click HR_Analytics > Tasks > Import Flat File
   - Source: WA_Fn-UseC_-HR-Employee-Attrition.csv (Kaggle, see data/README.md)
   - Table name: hr_raw_employees
   - On the "Modify Columns" screen:
       * Set the 9 text columns to VARCHAR (NOT bit): Attrition, OverTime,
         BusinessTravel, Department, EducationField, Gender, JobRole,
         MaritalStatus, Over18
       * Tick "Primary Key" for EmployeeNumber (this also makes it NOT NULL)
   The CREATE TABLE below documents the intended structure of that table.
   ===================================================================== */

CREATE DATABASE HR_Analytics;
GO
USE HR_Analytics;
GO

CREATE TABLE dbo.hr_raw_employees (
    Age                       INT,
    Attrition                 VARCHAR(10),
    BusinessTravel            VARCHAR(30),
    DailyRate                 INT,
    Department                VARCHAR(50),
    DistanceFromHome          INT,
    Education                 INT,
    EducationField            VARCHAR(30),
    EmployeeCount             INT,
    EmployeeNumber            INT NOT NULL,
    EnvironmentSatisfaction   INT,
    Gender                    VARCHAR(10),
    HourlyRate                INT,
    JobInvolvement            INT,
    JobLevel                  INT,
    JobRole                   VARCHAR(50),
    JobSatisfaction           INT,
    MaritalStatus             VARCHAR(15),
    MonthlyIncome             INT,
    MonthlyRate               INT,
    NumCompaniesWorked        INT,
    Over18                    VARCHAR(1),
    OverTime                  VARCHAR(10),
    PercentSalaryHike         INT,
    PerformanceRating         INT,
    RelationshipSatisfaction  INT,
    StandardHours             INT,
    StockOptionLevel          INT,
    TotalWorkingYears         INT,
    TrainingTimesLastYear     INT,
    WorkLifeBalance           INT,
    YearsAtCompany            INT,
    YearsInCurrentRole        INT,
    YearsSinceLastPromotion   INT,
    YearsWithCurrManager      INT,
    CONSTRAINT PK_hr_raw_employees PRIMARY KEY (EmployeeNumber)
);
GO

/* ---- Post-load checks (run after the import) ---- */

-- Expect 1470 rows
SELECT COUNT(*) AS total_rows FROM dbo.hr_raw_employees;

-- Attrition must read Yes / No (about 237 Yes, 1233 No), not 1 / 0
SELECT Attrition, COUNT(*) AS rows_count
FROM dbo.hr_raw_employees
GROUP BY Attrition;

-- Primary key exists
SELECT name, type_desc
FROM sys.key_constraints
WHERE parent_object_id = OBJECT_ID('dbo.hr_raw_employees');
