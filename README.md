# HR Attrition Analytics: SQL Server + Power BI

An end-to-end analysis of employee attrition. Raw HR data is loaded and cleaned in **SQL Server (SSMS)**, modelled as a star schema, and presented in a 2-page **Power BI** dashboard built with **DAX**.

![Overview page](screenshots/01_overview.png)
![Drivers page](screenshots/02_drivers.png)

## Business questions

1. Where is attrition highest, and how large is the problem?
2. What is linked to employees leaving: overtime, pay, tenure, age, travel?

## Key findings

Overall attrition is **16.1%** (237 of 1,470 employees).

| Question | Finding |
| --- | --- |
| Department | Sales has the highest rate at 20.6%, then Human Resources at 19.0% and Research & Development at 13.8% |
| Overtime | Employees working overtime left at 30.5%, against 10.4% for those who did not |
| Job role | Sales Representatives lead at 39.8% (83 employees), then Laboratory Technicians at 23.9% and Human Resources at 23.1%. Research Directors are lowest at 2.5% |
| Pay | Leavers averaged 4,787 monthly income against 6,832 for stayers (about 30% lower), and about 26% below the company average of 6,503 |
| Tenure | Attrition is 34.9% in the first year (0-1 years) and 18.1% at 2-4 years, falling to about 11% after that |
| Age | Employees under 25 left at 39.2% and those aged 25-34 at 20.2% |
| Business travel | Frequent travellers left at 24.9%, against 8.0% for non-travellers |

The raw query output is in [`docs/sql_query_results.xlsx`](docs/sql_query_results.xlsx).

### What this might suggest (hypotheses, not proven causes)

- Review workload and overtime in Sales and the roles with the highest attrition.
- Focus retention effort on the first two years of employment.
- Check pay levels for the lowest income band, which has an attrition rate of 28.6%.

## Tools

- **SQL Server / SSMS:** data loading, data quality checks, views, aggregation, CTE and window function
- **Power BI Desktop:** Power Query, star-schema data model, DAX measures, conditional formatting, slicers
- **DAX:** `CALCULATE`, `DIVIDE`, `ALL`, `RANKX`, `HASONEVALUE`, `SWITCH`

## Project structure

```
hr-attrition-sql-powerbi/
├── README.md
├── sql/
│   ├── 01_setup.sql          # database, table structure, post-load checks
│   └── 02_analysis.sql       # quality checks, vw_employees view, 4 analysis queries
├── powerbi/
│   ├── measures.dax          # all DAX measures and sort-order columns
│   ├── HR_theme.json         # colour theme (navy / steel blue / orange)
│   └── HR_Attrition_Dashboard.pbix
├── docs/
│   └── sql_query_results.xlsx
├── data/
│   └── README.md             # dataset link and notes
└── screenshots/
    ├── 01_overview.png
    └── 02_drivers.png
```

## Data model

`vw_employees` is loaded into Power BI as `FactEmployees`. Two dimension tables are created in Power Query with Reference and Remove Duplicates:

- `DimDepartment[Department]` to `FactEmployees[Department]`
- `DimJobRole[JobRole]` to `FactEmployees[JobRole]`

Both relationships are one-to-many with single-direction filtering. All measures sit in an empty `_Measures` table.

## How I built it

1. **Load:** imported the CSV into SQL Server with text columns as `varchar` and `EmployeeNumber` as the primary key.
2. **Check:** verified the row count (1,470), duplicate employees (primary key on `EmployeeNumber`) and nulls in the key columns.
3. **Clean:** created the `vw_employees` view with age, income and tenure bands and a 0/1 attrition flag.
4. **Analyse:** wrote four queries answering the business questions (see `sql/02_analysis.sql`).
5. **Model:** loaded the view into Power BI, added the dimension tables and relationships, and set sort-by-column for the bands.
6. **Measure:** wrote DAX for headcount, leavers, attrition rate, income comparison, company-gap, ranking and bar colour (see `powerbi/measures.dax`).
7. **Visualise:** built the Overview and Drivers pages with synced slicers, tooltips and conditional colours.

## How to reproduce

1. Download the dataset (see `data/README.md`).
2. Run `sql/01_setup.sql`, then import the CSV as described in its header.
3. Run `sql/02_analysis.sql`.
4. Open `powerbi/HR_Attrition_Dashboard.pbix` and point the SQL Server connection to your server.

## Limitations

- The dataset is fictional, so the findings apply to this dataset and not to any real organisation.
- The analysis shows associations, not causes.
- Some groups are small (for example 63 employees in Human Resources and 83 Sales Representatives), so their rates move a lot with a few leavers.

## Author

Martin Dsouza | Data Analyst
[LinkedIn](https://www.linkedin.com/in/martin-dsouza-513039278) | [GitHub](https://github.com/Martin89Dsouza)
