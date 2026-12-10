-- ============================================
-- JOBS.BG - DATA WAREHOUSE CREATION
-- Database: JobsBgDW
-- Microsoft SQL Server 2022
--
-- 7 Dimension Tables
-- 3 Fact Tables
-- Total: 10 tables
-- ============================================

USE master;
GO

-- ============================================
-- 1. CREATE DATA WAREHOUSE DATABASE
-- ============================================

IF DB_ID(N'JobsBgDW') IS NULL
BEGIN
    CREATE DATABASE JobsBgDW;
END;
GO

USE JobsBgDW;
GO

-- ============================================
-- DIMENSION TABLES
-- ============================================

-- ============================================
-- 2. DIM DATE
-- ============================================

IF OBJECT_ID(N'dbo.DimDate', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimDate (
        DateKey INT NOT NULL PRIMARY KEY,
        FullDate DATE NOT NULL UNIQUE,
        DayNumber INT NOT NULL,
        MonthNumber INT NOT NULL,
        MonthName NVARCHAR(20) NOT NULL,
        QuarterNumber INT NOT NULL,
        YearNumber INT NOT NULL,
        DayOfWeek INT NOT NULL
    );
END;
GO

-- ============================================
-- 3. DIM COMPANY
-- ============================================

IF OBJECT_ID(N'dbo.DimCompany', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimCompany (
        CompanyKey INT IDENTITY(1,1) PRIMARY KEY,
        CompanyId INT NOT NULL UNIQUE,
        Name NVARCHAR(200) NOT NULL,
        Description NVARCHAR(MAX) NULL,
        Website NVARCHAR(500) NULL
    );
END;
GO

-- ============================================
-- 4. DIM CATEGORY
-- ============================================

IF OBJECT_ID(N'dbo.DimCategory', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimCategory (
        CategoryKey INT IDENTITY(1,1) PRIMARY KEY,
        CategoryId INT NOT NULL UNIQUE,
        Name NVARCHAR(200) NOT NULL,
        Description NVARCHAR(1000) NULL
    );
END;
GO

-- ============================================
-- 5. DIM LOCATION
-- ============================================

IF OBJECT_ID(N'dbo.DimLocation', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimLocation (
        LocationKey INT IDENTITY(1,1) PRIMARY KEY,
        LocationId INT NOT NULL UNIQUE,
        City NVARCHAR(100) NOT NULL,
        Region NVARCHAR(100) NULL,
        Country NVARCHAR(100) NOT NULL,
        PostalCode NVARCHAR(20) NULL
    );
END;
GO

-- ============================================
-- 6. DIM JOB
-- ============================================

IF OBJECT_ID(N'dbo.DimJob', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimJob (
        JobKey INT IDENTITY(1,1) PRIMARY KEY,
        JobId INT NOT NULL UNIQUE,
        Title NVARCHAR(200) NOT NULL,
        EmploymentType NVARCHAR(100) NOT NULL,
        WorkMode NVARCHAR(50) NOT NULL
    );
END;
GO

-- ============================================
-- 7. DIM CANDIDATE
-- ============================================

IF OBJECT_ID(N'dbo.DimCandidate', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimCandidate (
        CandidateKey INT IDENTITY(1,1) PRIMARY KEY,
        UserId INT NOT NULL UNIQUE,
        FirstName NVARCHAR(100) NOT NULL,
        LastName NVARCHAR(100) NOT NULL
    );
END;
GO

-- ============================================
-- 8. DIM APPLICATION STATUS
-- ============================================

IF OBJECT_ID(N'dbo.DimApplicationStatus', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.DimApplicationStatus (
        StatusKey INT IDENTITY(1,1) PRIMARY KEY,
        StatusId INT NOT NULL UNIQUE,
        Name NVARCHAR(100) NOT NULL
    );
END;
GO

-- ============================================
-- FACT TABLES
-- ============================================

-- ============================================
-- 9. FACT JOB LISTINGS
-- Grain: One row per job listing
-- ============================================

IF OBJECT_ID(N'dbo.FactJobListings', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FactJobListings (
        FactJobKey INT IDENTITY(1,1) PRIMARY KEY,

        JobKey INT NOT NULL UNIQUE,
        CompanyKey INT NOT NULL,
        PublishedDateKey INT NOT NULL,
        ExpirationDateKey INT NULL,
        LocationKey INT NOT NULL,
        CategoryKey INT NOT NULL,

        JobCount INT NOT NULL DEFAULT 1,
        SalaryMin DECIMAL(12,2) NULL,
        SalaryMax DECIMAL(12,2) NULL,

        CONSTRAINT FK_FactJobListings_Job
            FOREIGN KEY (JobKey)
            REFERENCES dbo.DimJob(JobKey),

        CONSTRAINT FK_FactJobListings_Company
            FOREIGN KEY (CompanyKey)
            REFERENCES dbo.DimCompany(CompanyKey),

        CONSTRAINT FK_FactJobListings_PublishedDate
            FOREIGN KEY (PublishedDateKey)
            REFERENCES dbo.DimDate(DateKey),

        CONSTRAINT FK_FactJobListings_ExpirationDate
            FOREIGN KEY (ExpirationDateKey)
            REFERENCES dbo.DimDate(DateKey),

        CONSTRAINT FK_FactJobListings_Location
            FOREIGN KEY (LocationKey)
            REFERENCES dbo.DimLocation(LocationKey),

        CONSTRAINT FK_FactJobListings_Category
            FOREIGN KEY (CategoryKey)
            REFERENCES dbo.DimCategory(CategoryKey),

        CONSTRAINT CHK_FactJobListings_JobCount
            CHECK (JobCount = 1),

        CONSTRAINT CHK_FactJobListings_Salary
            CHECK (
                (SalaryMin IS NULL OR SalaryMin >= 0)
                AND (SalaryMax IS NULL OR SalaryMax >= 0)
                AND (
                    SalaryMin IS NULL
                    OR SalaryMax IS NULL
                    OR SalaryMax >= SalaryMin
                )
            )
    );
END;
GO

-- ============================================
-- 10. FACT APPLICATIONS
-- Grain: One row per application
-- ============================================

IF OBJECT_ID(N'dbo.FactApplications', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FactApplications (
        FactApplicationKey INT IDENTITY(1,1) PRIMARY KEY,

        ApplicationId INT NOT NULL UNIQUE,

        JobKey INT NOT NULL,
        CandidateKey INT NOT NULL,
        CompanyKey INT NOT NULL,
        StatusKey INT NOT NULL,
        ApplicationDateKey INT NOT NULL,

        ApplicationCount INT NOT NULL DEFAULT 1,

        CONSTRAINT FK_FactApplications_Job
            FOREIGN KEY (JobKey)
            REFERENCES dbo.DimJob(JobKey),

        CONSTRAINT FK_FactApplications_Candidate
            FOREIGN KEY (CandidateKey)
            REFERENCES dbo.DimCandidate(CandidateKey),

        CONSTRAINT FK_FactApplications_Company
            FOREIGN KEY (CompanyKey)
            REFERENCES dbo.DimCompany(CompanyKey),

        CONSTRAINT FK_FactApplications_Status
            FOREIGN KEY (StatusKey)
            REFERENCES dbo.DimApplicationStatus(StatusKey),

        CONSTRAINT FK_FactApplications_Date
            FOREIGN KEY (ApplicationDateKey)
            REFERENCES dbo.DimDate(DateKey),

        CONSTRAINT CHK_FactApplications_Count
            CHECK (ApplicationCount = 1)
    );
END;
GO

-- ============================================
-- 11. FACT SAVED JOBS
-- Grain: One row per saved job
-- ============================================

IF OBJECT_ID(N'dbo.FactSavedJobs', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.FactSavedJobs (
        FactSavedJobKey INT IDENTITY(1,1) PRIMARY KEY,

        JobKey INT NOT NULL,
        CandidateKey INT NOT NULL,
        CompanyKey INT NOT NULL,
        SavedDateKey INT NOT NULL,

        SavedCount INT NOT NULL DEFAULT 1,

        CONSTRAINT UQ_FactSavedJobs_Candidate_Job
            UNIQUE (CandidateKey, JobKey),

        CONSTRAINT FK_FactSavedJobs_Job
            FOREIGN KEY (JobKey)
            REFERENCES dbo.DimJob(JobKey),

        CONSTRAINT FK_FactSavedJobs_Candidate
            FOREIGN KEY (CandidateKey)
            REFERENCES dbo.DimCandidate(CandidateKey),

        CONSTRAINT FK_FactSavedJobs_Company
            FOREIGN KEY (CompanyKey)
            REFERENCES dbo.DimCompany(CompanyKey),

        CONSTRAINT FK_FactSavedJobs_Date
            FOREIGN KEY (SavedDateKey)
            REFERENCES dbo.DimDate(DateKey),

        CONSTRAINT CHK_FactSavedJobs_Count
            CHECK (SavedCount = 1)
    );
END;
GO

-- ============================================
-- 12. FINAL VERIFICATION
-- Expected: 10 tables
-- ============================================

SELECT
    COUNT(*) AS TablesCreated
FROM sys.tables
WHERE schema_id = SCHEMA_ID(N'dbo');
GO