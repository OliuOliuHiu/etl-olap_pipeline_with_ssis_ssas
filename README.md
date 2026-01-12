# HR Sales Data Warehouse Project

## Overview

This project demonstrates the end-to-end implementation of a Data Warehouse (DWH) system for HR sales data, utilizing:

- SQL Server Integration Services (SSIS) for ETL (Extract, Transform, Load) processes.
- SQL Server Analysis Services (SSAS) for multidimensional data modeling and OLAP analysis.
- T-SQL and MDX for querying and data retrieval.
- Dashboard visualization to present key insights.

---

## Folder Structure
```
etl&olap_pipeline_with_ssis_ssas/
│
├── dashboard/
│ └── dashboard.png              -- dashboard image
│
├── experimental_results_image/  -- Stores experiment outputs
├── FINALPROJECT_SSIS/           -- SSIS project folder including ETL packages
├── FinalProjectHRSales_SSAS/    -- SSAS project folder including cube
│
├── data/
│ └── HRSalesDWH.bak             -- Sales Data Source
|
├── CreateTableinDestination.sql -- Script to create the destination tables
├── DecentralizeDW.sql           -- SQL script decentralize the data warehouse
├── FinalMDXQuery.mdx            -- MDX script for analytical queries OLAP cube
├── SqlRetrieveData.sql          -- T-SQL script for data retrieval 
```                                 
---

## Workflow

### 1. Restore the Database

Use SQL Server Management Studio (SSMS) to restore the `HRSalesDWH.bak` file.

### 2. ETL with SSIS

- Use the SSIS packages from the `FINALPROJECT_SSIS` folder.
- Extract data from source systems.
- Transform and load the data into the destination tables (created using `CreateTableinDestination.sql`).

### 3. Data Modeling with SSAS

- Use the SSAS project in `FinalProjectHRSales_SSAS`.
- Define cubes, measures, and dimensions.
- Deploy the OLAP model to SSAS.

### 4. Analysis and Querying

- Execute MDX queries from `FinalMDXQuery.mdx` against the SSAS cube.
- Retrieve final results using `SqlRetrieveData.sql`.

### 5. Visualization

- The analysis results were visualized using tool Power BI.
- A result is included in `dashboard/dashboard.png`.

---
