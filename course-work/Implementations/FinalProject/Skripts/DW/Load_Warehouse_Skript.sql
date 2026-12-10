-- =================================================
-- JOBS.BG - DATA WAREHOUSE ETL
-- File: 07_load_warehouse.sql
-- Source: JobsBgDB
-- Destination: JobsBgDW
-- Microsoft SQL Server 2022
--
-- 7 Dimension Tables
-- 3 Fact Tables
-- =================================================

USE JobsBgDW;
GO

SET XACT_ABORT ON;
GO

BEGIN TRY

    BEGIN TRANSACTION;

    -- =============================================
    -- 1. DIM DATE
    -- Calendar: 2025-01-01 to 2027-12-31
    -- =============================================

    ;WITH CalendarDates AS (
        SELECT CAST('2025-01-01' AS DATE) AS FullDate

        UNION ALL

        SELECT DATEADD(DAY, 1, FullDate)
        FROM CalendarDates
        WHERE FullDate < '2027-12-31'
    )
    INSERT INTO dbo.DimDate (
        DateKey,
        FullDate,
        DayNumber,
        MonthNumber,
        MonthName,
        QuarterNumber,
        YearNumber,
        DayOfWeek
    )
    SELECT
        YEAR(d.FullDate) * 10000
            + MONTH(d.FullDate) * 100
            + DAY(d.FullDate),

        d.FullDate,
        DAY(d.FullDate),
        MONTH(d.FullDate),

        CHOOSE(
            MONTH(d.FullDate),
            N'January', N'February', N'March',
            N'April', N'May', N'June',
            N'July', N'August', N'September',
            N'October', N'November', N'December'
        ),

        DATEPART(QUARTER, d.FullDate),
        YEAR(d.FullDate),

        (DATEDIFF(DAY, '19000101', d.FullDate) % 7) + 1

    FROM CalendarDates d
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimDate existing
        WHERE existing.FullDate = d.FullDate
    )
    OPTION (MAXRECURSION 0);


    -- =============================================
    -- 2. DIM COMPANY
    -- =============================================

    INSERT INTO dbo.DimCompany (
        CompanyId,
        Name,
        Description,
        Website
    )
    SELECT
        c.CompanyId,
        c.Name,
        c.Description,
        c.Website
    FROM JobsBgDB.dbo.Company c
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimCompany d
        WHERE d.CompanyId = c.CompanyId
    );


    -- =============================================
    -- 3. DIM CATEGORY
    -- =============================================

    INSERT INTO dbo.DimCategory (
        CategoryId,
        Name,
        Description
    )
    SELECT
        c.CategoryId,
        c.Name,
        c.Description
    FROM JobsBgDB.dbo.Category c
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimCategory d
        WHERE d.CategoryId = c.CategoryId
    );


    -- =============================================
    -- 4. DIM LOCATION
    -- =============================================

    INSERT INTO dbo.DimLocation (
        LocationId,
        City,
        Region,
        Country,
        PostalCode
    )
    SELECT
        l.LocationId,
        l.City,
        l.Region,
        l.Country,
        l.PostalCode
    FROM JobsBgDB.dbo.Locations l
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimLocation d
        WHERE d.LocationId = l.LocationId
    );


    -- =============================================
    -- 5. DIM JOB
    -- =============================================

    INSERT INTO dbo.DimJob (
        JobId,
        Title,
        EmploymentType,
        WorkMode
    )
    SELECT
        j.JobId,
        j.Title,
        j.EmploymentType,
        j.WorkMode
    FROM JobsBgDB.dbo.JobListings j
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimJob d
        WHERE d.JobId = j.JobId
    );


    -- =============================================
    -- 6. DIM CANDIDATE
    -- =============================================

    INSERT INTO dbo.DimCandidate (
        UserId,
        FirstName,
        LastName
    )
    SELECT
        u.UserId,
        u.FirstName,
        u.LastName
    FROM JobsBgDB.dbo.[User] u
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimCandidate d
        WHERE d.UserId = u.UserId
    );


    -- =============================================
    -- 7. DIM APPLICATION STATUS
    -- =============================================

    INSERT INTO dbo.DimApplicationStatus (
        StatusId,
        Name
    )
    SELECT
        s.StatusId,
        s.Name
    FROM JobsBgDB.dbo.ApplicationStatus s
    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.DimApplicationStatus d
        WHERE d.StatusId = s.StatusId
    );


    -- =============================================
    -- 8. FACT JOB LISTINGS
    -- Grain: One record per job listing
    -- One category and one location per job
    -- =============================================

    INSERT INTO dbo.FactJobListings (
        JobKey,
        CompanyKey,
        PublishedDateKey,
        ExpirationDateKey,
        LocationKey,
        CategoryKey,
        JobCount,
        SalaryMin,
        SalaryMax
    )
    SELECT
        dj.JobKey,
        dc.CompanyKey,
        dp.DateKey,
        de.DateKey,
        dl.LocationKey,
        dcat.CategoryKey,
        1,
        j.SalaryMin,
        j.SalaryMax

    FROM JobsBgDB.dbo.JobListings j

    INNER JOIN dbo.DimJob dj
        ON dj.JobId = j.JobId

    INNER JOIN dbo.DimCompany dc
        ON dc.CompanyId = j.CompanyId

    INNER JOIN dbo.DimDate dp
        ON dp.FullDate = CAST(j.PublishedDate AS DATE)

    LEFT JOIN dbo.DimDate de
        ON de.FullDate = CAST(j.ExpirationDate AS DATE)

    CROSS APPLY (
        SELECT TOP (1)
            jc.CategoryId
        FROM JobsBgDB.dbo.JobCategories jc
        WHERE jc.JobId = j.JobId
        ORDER BY jc.CategoryId
    ) selectedCategory

    INNER JOIN dbo.DimCategory dcat
        ON dcat.CategoryId = selectedCategory.CategoryId

    CROSS APPLY (
        SELECT TOP (1)
            jl.LocationId
        FROM JobsBgDB.dbo.JobLocations jl
        WHERE jl.JobId = j.JobId
        ORDER BY jl.LocationId
    ) selectedLocation

    INNER JOIN dbo.DimLocation dl
        ON dl.LocationId = selectedLocation.LocationId

    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.FactJobListings f
        WHERE f.JobKey = dj.JobKey
    );


    -- =============================================
    -- 9. FACT APPLICATIONS
    -- Grain: One record per application
    -- =============================================

    INSERT INTO dbo.FactApplications (
        ApplicationId,
        JobKey,
        CandidateKey,
        CompanyKey,
        StatusKey,
        ApplicationDateKey,
        ApplicationCount
    )
    SELECT
        a.ApplicationId,
        dj.JobKey,
        dcan.CandidateKey,
        dc.CompanyKey,
        ds.StatusKey,
        dd.DateKey,
        1

    FROM JobsBgDB.dbo.Application a

    INNER JOIN JobsBgDB.dbo.JobListings j
        ON j.JobId = a.JobId

    INNER JOIN dbo.DimJob dj
        ON dj.JobId = a.JobId

    INNER JOIN dbo.DimCandidate dcan
        ON dcan.UserId = a.UserId

    INNER JOIN dbo.DimCompany dc
        ON dc.CompanyId = j.CompanyId

    INNER JOIN dbo.DimApplicationStatus ds
        ON ds.StatusId = a.StatusId

    INNER JOIN dbo.DimDate dd
        ON dd.FullDate = CAST(a.ApplicationDate AS DATE)

    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.FactApplications f
        WHERE f.ApplicationId = a.ApplicationId
    );


    -- =============================================
    -- 10. FACT SAVED JOBS
    -- Grain: One saved job per candidate
    -- =============================================

    INSERT INTO dbo.FactSavedJobs (
        JobKey,
        CandidateKey,
        CompanyKey,
        SavedDateKey,
        SavedCount
    )
    SELECT
        dj.JobKey,
        dcan.CandidateKey,
        dc.CompanyKey,
        dd.DateKey,
        1

    FROM JobsBgDB.dbo.SavedJobs sj

    INNER JOIN JobsBgDB.dbo.JobListings j
        ON j.JobId = sj.JobId

    INNER JOIN dbo.DimJob dj
        ON dj.JobId = sj.JobId

    INNER JOIN dbo.DimCandidate dcan
        ON dcan.UserId = sj.UserId

    INNER JOIN dbo.DimCompany dc
        ON dc.CompanyId = j.CompanyId

    INNER JOIN dbo.DimDate dd
        ON dd.FullDate = CAST(sj.SavedDate AS DATE)

    WHERE NOT EXISTS (
        SELECT 1
        FROM dbo.FactSavedJobs f
        WHERE f.JobKey = dj.JobKey
          AND f.CandidateKey = dcan.CandidateKey
    );


    -- =============================================
    -- COMMIT TRANSACTION
    -- =============================================

    COMMIT TRANSACTION;

    PRINT 'Data Warehouse loaded successfully.';

END TRY

BEGIN CATCH

    IF @@TRANCOUNT > 0
        ROLLBACK TRANSACTION;

    THROW;

END CATCH;
GO


-- =============================================
-- 11. FINAL VERIFICATION
-- Expected: 10 tables
-- =============================================

SELECT 'DimDate' AS TableName,
       COUNT(*) AS Records
FROM JobsBgDW.dbo.DimDate

UNION ALL

SELECT 'DimCompany', COUNT(*)
FROM JobsBgDW.dbo.DimCompany

UNION ALL

SELECT 'DimCategory', COUNT(*)
FROM JobsBgDW.dbo.DimCategory

UNION ALL

SELECT 'DimLocation', COUNT(*)
FROM JobsBgDW.dbo.DimLocation

UNION ALL

SELECT 'DimJob', COUNT(*)
FROM JobsBgDW.dbo.DimJob

UNION ALL

SELECT 'DimCandidate', COUNT(*)
FROM JobsBgDW.dbo.DimCandidate

UNION ALL

SELECT 'DimApplicationStatus', COUNT(*)
FROM JobsBgDW.dbo.DimApplicationStatus

UNION ALL

SELECT 'FactJobListings', COUNT(*)
FROM JobsBgDW.dbo.FactJobListings

UNION ALL

SELECT 'FactApplications', COUNT(*)
FROM JobsBgDW.dbo.FactApplications

UNION ALL

SELECT 'FactSavedJobs', COUNT(*)
FROM JobsBgDW.dbo.FactSavedJobs;

GO