
-- ============================================
-- JOBS.BG - STORED PROCEDURE
-- Database: JobsBgDB
-- ============================================


--удължава крайния срок на обявата за робота

CREATE OR ALTER PROCEDURE dbo.usp_ExtendJobExpiration
    @JobId INT,
    @Days INT
AS
BEGIN
	
    SET NOCOUNT ON;
    IF @Days IS NULL OR @Days <= 0
        THROW 50001, 'Days must be positive.', 1;

    UPDATE dbo.JobListings
    SET ExpirationDate = DATEADD(DAY, @Days, ExpirationDate)
    WHERE JobId = @JobId;

    IF @@ROWCOUNT = 0
        THROW 50002, 'Job listing not found.', 1;
END;




--тестване

SELECT JobId, ExpirationDate
FROM dbo.JobListings
WHERE JobId = 1;



EXEC dbo.usp_ExtendJobExpiration
    @JobId = 1,
    @Days = 7;


SELECT JobId, ExpirationDate
FROM dbo.JobListings
WHERE JobId = 1;

