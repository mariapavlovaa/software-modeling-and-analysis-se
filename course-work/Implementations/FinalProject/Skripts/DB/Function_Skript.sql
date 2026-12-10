
-- ============================================
-- JOBS.BG - SCALAR FUNCTION
-- Database: JobsBgDB
-- ============================================

USE JobsBgDB;
GO

CREATE OR ALTER FUNCTION dbo.fn_GetApplicationCount
(
    @JobId INT
)
RETURNS INT
AS
BEGIN
    DECLARE @ApplicationCount INT;

    SELECT @ApplicationCount = COUNT(*)
    FROM dbo.Application
    WHERE JobId = @JobId;

    RETURN @ApplicationCount;
END;
GO

