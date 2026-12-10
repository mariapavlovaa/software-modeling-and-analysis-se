		USE master;
		GO
		IF DB_ID(N'JobsBgDB') IS NULL
		BEGIN
		    CREATE DATABASE JobsBgDB;
		END;
		GO
		USE JobsBgDB;
		GO
		
		-- 1. Company
		IF OBJECT_ID(N'dbo.Company', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.Company (
		        CompanyId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        Name NVARCHAR(150) NOT NULL,
		        Description NVARCHAR(MAX) NULL,
		        Website NVARCHAR(255) NULL,
		        Email NVARCHAR(255) NULL,
		        RegistrationDate DATETIME2 NOT NULL
		    );
		END;
		GO
		
		-- 2. Locations
		IF OBJECT_ID(N'dbo.Locations', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.Locations (
		        LocationId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        City NVARCHAR(100) NOT NULL,
		        Region NVARCHAR(100) NULL,
		        Country NVARCHAR(100) NOT NULL,
		        PostalCode NVARCHAR(20) NULL
		    );
		END;
		GO
		
		-- 3. Category
		IF OBJECT_ID(N'dbo.Category', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.Category (
		        CategoryId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        Name NVARCHAR(100) NOT NULL,
		        Description NVARCHAR(1000) NULL
		    );
		END;
		GO
		
		-- 4. Skills
		IF OBJECT_ID(N'dbo.Skills', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.Skills (
		        SkillId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        Name NVARCHAR(100) NOT NULL,
		        Description NVARCHAR(1000) NULL
		    );
		END;
		GO
		
		-- 5. ApplicationStatus
		IF OBJECT_ID(N'dbo.ApplicationStatus', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.ApplicationStatus (
		        StatusId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        Name NVARCHAR(100) NOT NULL
		    );
		END;
		GO
		
		-- 6. User
		IF OBJECT_ID(N'dbo.[User]', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.[User] (
		        UserId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        LocationId INT NOT NULL,
		        FirstName NVARCHAR(100) NOT NULL,
		        LastName NVARCHAR(100) NOT NULL,
		        Email NVARCHAR(255) NOT NULL UNIQUE,
		        PasswordHash NVARCHAR(255) NOT NULL,
		        PhoneNumber NVARCHAR(20) NULL,
		        RegistrationDate DATETIME2 NOT NULL,
		        CONSTRAINT FK_User_Locations FOREIGN KEY (LocationId)
		            REFERENCES dbo.Locations(LocationId)
		    );
		END;
		GO
		
		
		   -- 7. JobListings
		IF OBJECT_ID(N'dbo.JobListings', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.JobListings (
		        JobId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        CompanyId INT NOT NULL,
		        Title NVARCHAR(200) NOT NULL,
		        Description NVARCHAR(2000) NOT NULL,
		        Requirements NVARCHAR(2000) NULL,
		        EmploymentType NVARCHAR(100) NOT NULL,
		        WorkMode NVARCHAR(50) NOT NULL,
		        SalaryMin DECIMAL(12,2) NULL,
		        SalaryMax DECIMAL(12,2) NULL,
		        PublishedDate DATETIME2 NOT NULL,
		        ExpirationDate DATETIME2 NULL,
		
		        CONSTRAINT FK_JobListings_Company
		            FOREIGN KEY (CompanyId)
		            REFERENCES dbo.Company(CompanyId),
		
		        CONSTRAINT CHK_JobListings_Salary CHECK (
		            (SalaryMin IS NULL OR SalaryMin >= 0)
		            AND (SalaryMax IS NULL OR SalaryMax >= 0)
		            AND (SalaryMin IS NULL OR SalaryMax IS NULL
		                 OR SalaryMax >= SalaryMin)
		        ),
		
		        CONSTRAINT CHK_JobListings_Dates CHECK (
		            ExpirationDate IS NULL
		            OR ExpirationDate >= PublishedDate
		        )
		    );
		END;
		GO
		
		-- 8. Resume
		IF OBJECT_ID(N'dbo.Resume', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.Resume (
		        ResumeId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        UserId INT NOT NULL,
		        Title NVARCHAR(200) NOT NULL,
		        FilePath NVARCHAR(500) NOT NULL,
		        UploadDate DATETIME2 NOT NULL,
		        IsDefault BIT NOT NULL DEFAULT (0),
		
		        CONSTRAINT FK_Resume_User
		            FOREIGN KEY (UserId)
		            REFERENCES dbo.[User](UserId)
		    );
		END;
		GO
		
		
		-- 9. Application
		IF OBJECT_ID(N'dbo.Application', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.Application (
		        ApplicationId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		        UserId INT NOT NULL,
		        JobId INT NOT NULL,
		        StatusId INT NOT NULL,
		        ApplicationDate DATETIME2 NOT NULL,
		        CoverLetter NVARCHAR(2000) NULL,
		        Notes NVARCHAR(1000) NULL,
		
		        CONSTRAINT FK_Application_User
		            FOREIGN KEY (UserId)
		            REFERENCES dbo.[User](UserId),
		
		        CONSTRAINT FK_Application_JobListings
		            FOREIGN KEY (JobId)
		            REFERENCES dbo.JobListings(JobId),
		
		        CONSTRAINT FK_Application_Status
		            FOREIGN KEY (StatusId)
		            REFERENCES dbo.ApplicationStatus(StatusId)
		    );
		END;
		GO
		-- 10. JobSkills
		IF OBJECT_ID(N'dbo.JobSkills', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.JobSkills (
		        JobId INT NOT NULL,
		        SkillId INT NOT NULL,
		        CONSTRAINT PK_JobSkills PRIMARY KEY (JobId, SkillId),
		        CONSTRAINT FK_JobSkills_JobListings FOREIGN KEY (JobId)
		            REFERENCES dbo.JobListings(JobId),
		        CONSTRAINT FK_JobSkills_Skills FOREIGN KEY (SkillId)
		            REFERENCES dbo.Skills(SkillId)
		    );
		END;
		GO
		
		-- 11. UserSkills
		IF OBJECT_ID(N'dbo.UserSkills', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.UserSkills (
		        UserId INT NOT NULL,
		        SkillId INT NOT NULL,
		        CONSTRAINT PK_UserSkills PRIMARY KEY (UserId, SkillId),
		        CONSTRAINT FK_UserSkills_User FOREIGN KEY (UserId)
		            REFERENCES dbo.[User](UserId),
		        CONSTRAINT FK_UserSkills_Skills FOREIGN KEY (SkillId)
		            REFERENCES dbo.Skills(SkillId)
		    );
		END;
		GO
		
		-- 12. JobLocations
		IF OBJECT_ID(N'dbo.JobLocations', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.JobLocations (
		        JobId INT NOT NULL,
		        LocationId INT NOT NULL,
		        CONSTRAINT PK_JobLocations PRIMARY KEY (JobId, LocationId),
		        CONSTRAINT FK_JobLocations_JobListings FOREIGN KEY (JobId)
		            REFERENCES dbo.JobListings(JobId),
		        CONSTRAINT FK_JobLocations_Locations FOREIGN KEY (LocationId)
		            REFERENCES dbo.Locations(LocationId)
		    );
		END;
		GO
		
		-- 13. JobCategories
		IF OBJECT_ID(N'dbo.JobCategories', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.JobCategories (
		        JobId INT NOT NULL,
		        CategoryId INT NOT NULL,
		        CONSTRAINT PK_JobCategories PRIMARY KEY (JobId, CategoryId),
		        CONSTRAINT FK_JobCategories_JobListings FOREIGN KEY (JobId)
		            REFERENCES dbo.JobListings(JobId),
		        CONSTRAINT FK_JobCategories_Category FOREIGN KEY (CategoryId)
		            REFERENCES dbo.Category(CategoryId)
		    );
		END;
		GO
		
		-- 14. SavedJobs
		IF OBJECT_ID(N'dbo.SavedJobs', N'U') IS NULL
		BEGIN
		    CREATE TABLE dbo.SavedJobs (
		        UserId INT NOT NULL,
		        JobId INT NOT NULL,
		        SavedDate DATETIME2 NOT NULL,
		        CONSTRAINT PK_SavedJobs PRIMARY KEY (UserId, JobId),
		        CONSTRAINT FK_SavedJobs_User FOREIGN KEY (UserId)
		            REFERENCES dbo.[User](UserId),
		        CONSTRAINT FK_SavedJobs_JobListings FOREIGN KEY (JobId)
		            REFERENCES dbo.JobListings(JobId)
		    );
		END;
		GO
		
		-- Ensure unique applications on existing installations too.
		IF NOT EXISTS (
		    SELECT 1 FROM sys.key_constraints
		    WHERE parent_object_id = OBJECT_ID(N'dbo.Application')
		      AND name = N'UQ_Application_User_Job'
		)
		BEGIN
		    ALTER TABLE dbo.Application
		        ADD CONSTRAINT UQ_Application_User_Job UNIQUE (UserId, JobId);
		END;
		GO
		
		-- One default resume at most per user.
		IF OBJECT_ID(N'dbo.Resume', N'U') IS NOT NULL
		   AND NOT EXISTS (
		       SELECT 1 FROM sys.indexes
		       WHERE object_id = OBJECT_ID(N'dbo.Resume')
		         AND name = N'UX_Resume_OneDefaultPerUser'
		   )
		BEGIN
		    CREATE UNIQUE INDEX UX_Resume_OneDefaultPerUser
		        ON dbo.Resume(UserId)
		        WHERE IsDefault = 1;
		END;
		GO
		
		-- Verification: 14 tables expected.
		SELECT COUNT(*) AS TablesCreated
		FROM sys.tables
		WHERE schema_id = SCHEMA_ID(N'dbo')
		  AND name IN (
		      N'Company', N'Locations', N'Category', N'Skills',
		      N'ApplicationStatus', N'User', N'JobListings', N'Resume',
		      N'Application', N'JobSkills', N'UserSkills',
		      N'JobLocations', N'JobCategories', N'SavedJobs'
		  );
