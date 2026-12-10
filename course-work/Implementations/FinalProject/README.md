# Jobs.bg – Database Modeling and Recruitment Analytics

## Student Information

- **Student:** Maria Pavlova
- **Faculty Number:** 2401321061
- **Course:** Software Modeling and Analysis

## Project Description

This project represents the design and implementation of a database system inspired by the Jobs.bg recruitment platform.

The project includes a relational database, a Data Warehouse, an ETL process, and an analytical dashboard for recruitment data analysis.

## Technologies Used

- Microsoft SQL Server 2022
- Transact-SQL (T-SQL)
- DBeaver
- Draw.io
- Data Warehouse
- ETL
- CSV Data Export

## Database Modeling

The project includes three database diagrams:

- Conceptual ER model – Chen's notation.
- Logical ER model – Crow's Foot notation.
- Physical Data Warehouse model – UML database notation.

## Relational Database – JobsBgDB

The operational database consists of 14 tables:

- Company
- Locations
- Category
- Skills
- ApplicationStatus
- User
- JobListings
- Resume
- Application
- JobSkills
- UserSkills
- JobLocations
- JobCategories
- SavedJobs

The database implements primary and foreign keys, many-to-many relationships, integrity constraints, and sample data.

### SQL Programmability

- **Stored Procedure:** `usp_ExtendJobExpiration` – extends the expiration date of a job listing.
- **Function:** `fn_GetApplicationCount` – returns the number of applications for a job listing.
- **Trigger:** `tr