/* =====================================================================
   02_analysis.sql  |  HR Attrition Analytics
   Data quality checks, the clean view used by Power BI, and the four
   analysis queries. Results of these queries are saved in
   docs/sql_query_results.xlsx
   ===================================================================== */

USE HR_Analytics;
GO

/* ---------------------------------------------------------------------
   A. Data quality checks
   --------------------------------------------------------------------- */

-- Duplicates: total_rows and distinct_employees should match
SELECT COUNT(*)                       AS total_rows,
       COUNT(DISTINCT EmployeeNumber) AS distinct_employees
FROM dbo.hr_raw_employees;

-- Nulls in key analysis columns
SELECT SUM(CASE WHEN MonthlyIncome IS NULL THEN 1 ELSE 0 END) AS null_income,
       SUM(CASE WHEN Department    IS NULL THEN 1 ELSE 0 END) AS null_department
FROM dbo.hr_raw_employees;
GO

/* ---------------------------------------------------------------------
   B. Clean view for Power BI
   Adds age / income / tenure bands and a 0/1 attrition flag.
   --------------------------------------------------------------------- */
CREATE VIEW dbo.vw_employees AS
SELECT EmployeeNumber, Age,
  CASE WHEN Age < 25 THEN 'Under 25'
       WHEN Age BETWEEN 25 AND 34 THEN '25-34'
       WHEN Age BETWEEN 35 AND 44 THEN '35-44'
       WHEN Age BETWEEN 45 AND 54 THEN '45-54'
       ELSE '55+' END AS AgeBand,
  Department, JobRole, Gender, MaritalStatus, EducationField,
  BusinessTravel, OverTime, MonthlyIncome,
  CASE WHEN MonthlyIncome < 3000  THEN 'Low'
       WHEN MonthlyIncome < 6000  THEN 'Medium'
       WHEN MonthlyIncome < 10000 THEN 'High'
       ELSE 'Very High' END AS IncomeBand,
  YearsAtCompany,
  CASE WHEN YearsAtCompany < 2  THEN '0-1'
       WHEN YearsAtCompany < 5  THEN '2-4'
       WHEN YearsAtCompany < 10 THEN '5-9'
       ELSE '10+' END AS TenureBand,
  JobSatisfaction, WorkLifeBalance, DistanceFromHome,
  CASE WHEN Attrition = 'Yes' THEN 1 ELSE 0 END AS AttritionFlag
FROM dbo.hr_raw_employees;
GO

/* ---------------------------------------------------------------------
   C. Analysis queries
   --------------------------------------------------------------------- */

-- 1. Attrition by department
SELECT Department,
       COUNT(*) AS Headcount,
       SUM(AttritionFlag) AS Leavers,
       CAST(100.0 * SUM(AttritionFlag) / COUNT(*) AS DECIMAL(5,1)) AS AttritionPct
FROM dbo.vw_employees
GROUP BY Department
ORDER BY AttritionPct DESC;

-- 2. Does overtime change attrition?
SELECT OverTime,
       COUNT(*) AS Headcount,
       CAST(100.0 * SUM(AttritionFlag) / COUNT(*) AS DECIMAL(5,1)) AS AttritionPct
FROM dbo.vw_employees
GROUP BY OverTime;

-- 3. Job roles ranked by attrition (CTE + window function)
WITH role_stats AS (
  SELECT JobRole,
         COUNT(*) AS Headcount,
         100.0 * SUM(AttritionFlag) / COUNT(*) AS AttritionPct
  FROM dbo.vw_employees
  GROUP BY JobRole
)
SELECT JobRole, Headcount,
       CAST(AttritionPct AS DECIMAL(5,1)) AS AttritionPct,
       RANK() OVER (ORDER BY AttritionPct DESC) AS AttritionRank
FROM role_stats;

-- 4. Income of leavers vs stayers
-- Note: AVG() on an INT column returns a truncated integer in SQL Server.
SELECT AttritionFlag,
       COUNT(*) AS Employees,
       AVG(MonthlyIncome) AS AvgMonthlyIncome
FROM dbo.vw_employees
GROUP BY AttritionFlag;
