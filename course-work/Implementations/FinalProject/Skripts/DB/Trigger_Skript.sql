
-- ============================================
-- JOBS.BG - TRIGGER
-- Database: JobsBgDB
-- ============================================

USE JobsBgDB;
GO

CREATE OR ALTER TRIGGER dbo.trg_ValidateApplication
ON dbo.Application
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (
        SELECT 1
        FROM inserted i
        INNER JOIN dbo.JobListings j
            ON i.JobId = j.JobId
        WHERE j.ExpirationDate IS NOT NULL
          AND i.ApplicationDate > j.ExpirationDate
    )
    BEGIN
        THROW 50001,
            'Application date cannot be after job expiration date.',
            1;
    END;
END;
GO

