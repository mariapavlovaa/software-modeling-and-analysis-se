
-- ============================================
-- JOBS.BG - SEED DATA
-- Database: JobsBgDB
-- Microsoft SQL Server 2022
--
-- Execute after 01_create_database.sql
-- Requires empty tables.
-- ============================================


-- ============================================
-- 1. LOCATIONS (8 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.Locations
    (City, Region, Country, PostalCode)
VALUES
(N'Sofia', N'Sofia City', N'Bulgaria', N'1000'),
(N'Plovdiv', N'Plovdiv', N'Bulgaria', N'4000'),
(N'Varna', N'Varna', N'Bulgaria', N'9000'),
(N'Burgas', N'Burgas', N'Bulgaria', N'8000'),
(N'Ruse', N'Ruse', N'Bulgaria', N'7000'),
(N'Stara Zagora', N'Stara Zagora', N'Bulgaria', N'6000'),
(N'Berlin', N'Berlin', N'Germany', N'10115'),
(N'Amsterdam', N'North Holland', N'Netherlands', N'1012');


-- ============================================
-- 2. CATEGORY (8 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.Category
    (Name, Description)
VALUES
(N'Information Technology', N'Software development and IT'),
(N'Marketing', N'Digital marketing and advertising'),
(N'Finance', N'Accounting and financial analysis'),
(N'Engineering', N'Technical engineering'),
(N'Customer Support', N'Customer service'),
(N'Design', N'UI, UX and graphic design'),
(N'Human Resources', N'Recruitment and HR'),
(N'Tourism', N'Travel and hospitality');


-- ============================================
-- 3. SKILLS (15 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.Skills
    (Name, Description)
VALUES
(N'C#', N'C# programming'),
(N'.NET', N'.NET development'),
(N'SQL', N'Database development'),
(N'JavaScript', N'Web programming'),
(N'React', N'Frontend development'),
(N'Next.js', N'React framework'),
(N'Python', N'Python programming'),
(N'Git', N'Version control'),
(N'Docker', N'Containers'),
(N'Power BI', N'Business intelligence'),
(N'Figma', N'UI and UX design'),
(N'SEO', N'Search optimization'),
(N'English', N'Professional communication'),
(N'Excel', N'Spreadsheet analysis'),
(N'Linux', N'System administration');


-- ============================================
-- 4. COMPANY (8 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.Company
    (Name, Description, Website, Email, RegistrationDate)
VALUES
(N'CodeNova Labs',
 N'Software development company',
 N'https://codenova.example',
 N'hr@codenova.example', '2025-02-10'),

(N'PixelCraft Studio',
 N'Creative digital agency',
 N'https://pixelcraft.example',
 N'jobs@pixelcraft.example', '2025-05-20'),

(N'CloudBridge Technologies',
 N'Cloud infrastructure solutions',
 N'https://cloudbridge.example',
 N'hr@cloudbridge.example', '2025-01-15'),

(N'FinSight Analytics',
 N'Financial and data analytics',
 N'https://finsight.example',
 N'jobs@finsight.example', '2025-08-01'),

(N'GameForge Interactive',
 N'Video game development studio',
 N'https://gameforge.example',
 N'hr@gameforge.example', '2025-03-12'),

(N'GreenFuture Energy',
 N'Renewable energy engineering',
 N'https://greenfuture.example',
 N'jobs@greenfuture.example', '2025-06-18'),

(N'WanderWorld Travel',
 N'International tourism company',
 N'https://wanderworld.example',
 N'hr@wanderworld.example', '2025-09-01'),

(N'DataOrbit AI',
 N'Data engineering and AI solutions',
 N'https://dataorbit.example',
 N'jobs@dataorbit.example', '2026-03-05');


-- ============================================
-- 5. APPLICATION STATUS (6 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.ApplicationStatus (Name)
VALUES
(N'Submitted'),
(N'UnderReview'),
(N'Interview'),
(N'Accepted'),
(N'Rejected'),
(N'Withdrawn');


-- ============================================
-- 6. USER (8 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.[User]
    (LocationId, FirstName, LastName, Email,
     PasswordHash, PhoneNumber, RegistrationDate)
SELECT
    l.LocationId,
    v.FirstName,
    v.LastName,
    v.Email,
    v.PasswordHash,
    v.PhoneNumber,
    v.RegistrationDate
FROM (VALUES
    (N'Plovdiv', N'Bulgaria', N'Elena', N'Petrova',
     N'elena@example.com', N'TEST_HASH_001',
     N'0888000001', '2026-01-10'),

    (N'Sofia', N'Bulgaria', N'Martin', N'Ivanov',
     N'martin@example.com', N'TEST_HASH_002',
     N'0888000002', '2026-02-12'),

    (N'Varna', N'Bulgaria', N'Victoria', N'Georgieva',
     N'victoria@example.com', N'TEST_HASH_003',
     N'0888000003', '2026-02-20'),

    (N'Plovdiv', N'Bulgaria', N'Alex', N'Dimitrov',
     N'alex@example.com', N'TEST_HASH_004',
     N'0888000004', '2026-03-15'),

    (N'Sofia', N'Bulgaria', N'Maria', N'Nikolova',
     N'maria@example.com', N'TEST_HASH_005',
     N'0888000005', '2026-04-18'),

    (N'Burgas', N'Bulgaria', N'Daniel', N'Stoyanov',
     N'daniel@example.com', N'TEST_HASH_006',
     N'0888000006', '2026-05-11'),

    (N'Berlin', N'Germany', N'Sofia', N'Muller',
     N'sofia@example.com', N'TEST_HASH_007',
     NULL, '2026-05-22'),

    (N'Amsterdam', N'Netherlands', N'Lucas', N'Van Dijk',
     N'lucas@example.com', N'TEST_HASH_008',
     NULL, '2026-06-04')
) AS v(
    City, Country, FirstName, LastName,
    Email, PasswordHash, PhoneNumber, RegistrationDate
)
INNER JOIN JobsBgDB.dbo.Locations l
    ON l.City = v.City
    AND l.Country = v.Country;


-- ============================================
-- 7. RESUME (9 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.Resume
    (UserId, Title, FilePath, UploadDate, IsDefault)
SELECT
    u.UserId,
    v.Title,
    v.FilePath,
    v.UploadDate,
    v.IsDefault
FROM (VALUES
    (N'elena@example.com', N'Junior .NET Developer',
     N'/resumes/elena-dotnet.pdf', '2026-02-01', 1),

    (N'elena@example.com', N'QA Internship Resume',
     N'/resumes/elena-qa.pdf', '2026-03-01', 0),

    (N'martin@example.com', N'Frontend Developer',
     N'/resumes/martin.pdf', '2026-03-05', 1),

    (N'victoria@example.com', N'UX Designer',
     N'/resumes/victoria.pdf', '2026-04-10', 1),

    (N'alex@example.com', N'Data Analyst',
     N'/resumes/alex.pdf', '2026-05-15', 1),

    (N'maria@example.com', N'Marketing Specialist',
     N'/resumes/maria.pdf', '2026-06-02', 1),

    (N'daniel@example.com', N'Customer Support',
     N'/resumes/daniel.pdf', '2026-06-20', 1),

    (N'sofia@example.com', N'Python Developer',
     N'/resumes/sofia.pdf', '2026-07-01', 1),

    (N'lucas@example.com', N'DevOps Engineer',
     N'/resumes/lucas.pdf', '2026-07-12', 1)
) AS v(Email, Title, FilePath, UploadDate, IsDefault)
INNER JOIN JobsBgDB.dbo.[User] u
    ON u.Email = v.Email;


-- ============================================
-- 8. JOB LISTINGS (10 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.JobListings
    (CompanyId, Title, Description, Requirements,
     EmploymentType, WorkMode, SalaryMin, SalaryMax,
     PublishedDate, ExpirationDate)
SELECT
    c.CompanyId,
    v.Title,
    v.Description,
    v.Requirements,
    v.EmploymentType,
    v.WorkMode,
    v.SalaryMin,
    v.SalaryMax,
    v.PublishedDate,
    v.ExpirationDate
FROM (VALUES
    (N'CodeNova Labs', N'Junior .NET Developer',
     N'Build ASP.NET Core applications.',
     N'C#, SQL and Git.',
     N'Full-time', N'Hybrid', 1400, 2200,
     '2026-06-05', '2026-12-20'),

    (N'CloudBridge Technologies', N'Remote DevOps Engineer',
     N'Maintain cloud infrastructure.',
     N'Linux and Docker.',
     N'Full-time', N'Remote', 3500, 5500,
     '2026-06-15', '2027-01-15'),

    (N'PixelCraft Studio', N'Junior UX Designer',
     N'Design digital products.',
     N'Figma and design portfolio.',
     N'Full-time', N'Hybrid', 1600, 2400,
     '2026-07-02', '2026-12-10'),

    (N'FinSight Analytics', N'Business Intelligence Analyst',
     N'Build analytical dashboards.',
     N'SQL, Power BI and Excel.',
     N'Full-time', N'On-site', 2200, 3800,
     '2026-07-12', '2027-01-20'),

    (N'GameForge Interactive', N'Game Developer Intern',
     N'Create gameplay systems for a fantasy RPG.',
     N'C# and interest in games.',
     N'Internship', N'On-site', 900, 1400,
     '2026-08-01', '2026-12-15'),

    (N'DataOrbit AI', N'Remote Python Data Engineer',
     N'Build AI data pipelines.',
     N'Python, SQL and Docker.',
     N'Full-time', N'Remote', 3000, 4800,
     '2026-08-15', '2027-02-01'),

    (N'GreenFuture Energy', N'Renewable Energy Engineer',
     N'Develop solar energy solutions.',
     N'Engineering background and English.',
     N'Full-time', N'On-site', 2400, 3600,
     '2026-09-05', '2027-01-15'),

    (N'WanderWorld Travel', N'Travel Experience Coordinator',
     N'Organize European trips.',
     N'English and communication skills.',
     N'Full-time', N'On-site', 1400, 2100,
     '2026-09-15', '2026-12-30'),

    (N'PixelCraft Studio', N'SEO and Content Creator',
     N'Create digital marketing campaigns.',
     N'SEO and writing skills.',
     N'Full-time', N'Hybrid', 1500, 2300,
     '2026-10-01', '2027-02-28'),

    (N'CodeNova Labs', N'Next.js Frontend Developer',
     N'Build interactive web applications.',
     N'JavaScript, React, Next.js and Git.',
     N'Full-time', N'Remote', 2500, 4200,
     '2026-11-10', '2027-03-15')
) AS v(
    CompanyName, Title, Description, Requirements,
    EmploymentType, WorkMode, SalaryMin, SalaryMax,
    PublishedDate, ExpirationDate
)
INNER JOIN JobsBgDB.dbo.Company c
    ON c.Name = v.CompanyName;


-- ============================================
-- 9. JOB CATEGORIES (12 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.JobCategories
    (JobId, CategoryId)
SELECT
    j.JobId,
    c.CategoryId
FROM (VALUES
    (N'Junior .NET Developer', N'Information Technology'),
    (N'Remote DevOps Engineer', N'Information Technology'),
    (N'Junior UX Designer', N'Design'),
    (N'Business Intelligence Analyst', N'Finance'),
    (N'Business Intelligence Analyst', N'Information Technology'),
    (N'Game Developer Intern', N'Information Technology'),
    (N'Remote Python Data Engineer', N'Information Technology'),
    (N'Renewable Energy Engineer', N'Engineering'),
    (N'Travel Experience Coordinator', N'Tourism'),
    (N'SEO and Content Creator', N'Marketing'),
    (N'Next.js Frontend Developer', N'Information Technology'),
    (N'Next.js Frontend Developer', N'Design')
) AS v(JobTitle, CategoryName)
INNER JOIN JobsBgDB.dbo.JobListings j
    ON j.Title = v.JobTitle
INNER JOIN JobsBgDB.dbo.Category c
    ON c.Name = v.CategoryName;


-- ============================================
-- 10. JOB LOCATIONS (9 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.JobLocations
    (JobId, LocationId)
SELECT
    j.JobId,
    l.LocationId
FROM (VALUES
    (N'Junior .NET Developer', N'Plovdiv'),
    (N'Junior UX Designer', N'Sofia'),
    (N'Junior UX Designer', N'Plovdiv'),
    (N'Business Intelligence Analyst', N'Sofia'),
    (N'Game Developer Intern', N'Plovdiv'),
    (N'Renewable Energy Engineer', N'Stara Zagora'),
    (N'Travel Experience Coordinator', N'Varna'),
    (N'SEO and Content Creator', N'Sofia'),
    (N'SEO and Content Creator', N'Plovdiv')
) AS v(JobTitle, City)
INNER JOIN JobsBgDB.dbo.JobListings j
    ON j.Title = v.JobTitle
INNER JOIN JobsBgDB.dbo.Locations l
    ON l.City = v.City
    AND l.Country = N'Bulgaria';


-- ============================================
-- 11. JOB SKILLS (24 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.JobSkills
    (JobId, SkillId)
SELECT
    j.JobId,
    s.SkillId
FROM (VALUES
    (N'Junior .NET Developer', N'C#'),
    (N'Junior .NET Developer', N'.NET'),
    (N'Junior .NET Developer', N'SQL'),
    (N'Junior .NET Developer', N'Git'),
    (N'Remote DevOps Engineer', N'Docker'),
    (N'Remote DevOps Engineer', N'Linux'),
    (N'Remote DevOps Engineer', N'Git'),
    (N'Junior UX Designer', N'Figma'),
    (N'Business Intelligence Analyst', N'SQL'),
    (N'Business Intelligence Analyst', N'Power BI'),
    (N'Business Intelligence Analyst', N'Excel'),
    (N'Game Developer Intern', N'C#'),
    (N'Game Developer Intern', N'Git'),
    (N'Remote Python Data Engineer', N'Python'),
    (N'Remote Python Data Engineer', N'SQL'),
    (N'Remote Python Data Engineer', N'Docker'),
    (N'Renewable Energy Engineer', N'English'),
    (N'Travel Experience Coordinator', N'English'),
    (N'SEO and Content Creator', N'SEO'),
    (N'SEO and Content Creator', N'English'),
    (N'Next.js Frontend Developer', N'JavaScript'),
    (N'Next.js Frontend Developer', N'React'),
    (N'Next.js Frontend Developer', N'Next.js'),
    (N'Next.js Frontend Developer', N'Git')
) AS v(JobTitle, SkillName)
INNER JOIN JobsBgDB.dbo.JobListings j
    ON j.Title = v.JobTitle
INNER JOIN JobsBgDB.dbo.Skills s
    ON s.Name = v.SkillName;


-- ============================================
-- 12. USER SKILLS (23 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.UserSkills
    (UserId, SkillId)
SELECT
    u.UserId,
    s.SkillId
FROM (VALUES
    (N'elena@example.com', N'C#'),
    (N'elena@example.com', N'.NET'),
    (N'elena@example.com', N'SQL'),
    (N'elena@example.com', N'Git'),
    (N'martin@example.com', N'JavaScript'),
    (N'martin@example.com', N'React'),
    (N'martin@example.com', N'Next.js'),
    (N'martin@example.com', N'Git'),
    (N'victoria@example.com', N'Figma'),
    (N'victoria@example.com', N'English'),
    (N'alex@example.com', N'SQL'),
    (N'alex@example.com', N'Power BI'),
    (N'alex@example.com', N'Excel'),
    (N'maria@example.com', N'SEO'),
    (N'maria@example.com', N'English'),
    (N'daniel@example.com', N'English'),
    (N'daniel@example.com', N'Excel'),
    (N'sofia@example.com', N'Python'),
    (N'sofia@example.com', N'SQL'),
    (N'sofia@example.com', N'Docker'),
    (N'lucas@example.com', N'Linux'),
    (N'lucas@example.com', N'Docker'),
    (N'lucas@example.com', N'Git')
) AS v(Email, SkillName)
INNER JOIN JobsBgDB.dbo.[User] u
    ON u.Email = v.Email
INNER JOIN JobsBgDB.dbo.Skills s
    ON s.Name = v.SkillName;


-- ============================================
-- 13. APPLICATION (19 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.Application
    (UserId, JobId, StatusId,
     ApplicationDate, CoverLetter, Notes)
SELECT
    u.UserId,
    j.JobId,
    st.StatusId,
    v.ApplicationDate,
    v.CoverLetter,
    v.Notes
FROM (VALUES
    (N'elena@example.com', N'Junior .NET Developer',
     N'Interview', '2026-06-12',
     N'I enjoy ASP.NET Core.', NULL),

    (N'martin@example.com', N'Junior .NET Developer',
     N'Rejected', '2026-06-18', NULL, NULL),

    (N'alex@example.com', N'Junior .NET Developer',
     N'UnderReview', '2026-07-05', NULL, NULL),

    (N'lucas@example.com', N'Remote DevOps Engineer',
     N'Interview', '2026-07-01',
     N'Linux and Docker experience.', NULL),

    (N'sofia@example.com', N'Remote DevOps Engineer',
     N'Accepted', '2026-07-15', NULL, N'Offer accepted'),

    (N'victoria@example.com', N'Junior UX Designer',
     N'Interview', '2026-07-12', NULL, NULL),

    (N'alex@example.com', N'Business Intelligence Analyst',
     N'Accepted', '2026-07-20', NULL, N'Offer accepted'),

    (N'maria@example.com', N'Business Intelligence Analyst',
     N'UnderReview', '2026-08-04', NULL, NULL),

    (N'elena@example.com', N'Game Developer Intern',
     N'Rejected', '2026-08-15', NULL, NULL),

    (N'sofia@example.com', N'Remote Python Data Engineer',
     N'Interview', '2026-08-22', NULL, NULL),

    (N'alex@example.com', N'Remote Python Data Engineer',
     N'UnderReview', '2026-09-02', NULL, NULL),

    (N'lucas@example.com', N'Remote Python Data Engineer',
     N'Submitted', '2026-09-12', NULL, NULL),

    (N'daniel@example.com', N'Renewable Energy Engineer',
     N'Rejected', '2026-09-15', NULL, NULL),

    (N'maria@example.com', N'Travel Experience Coordinator',
     N'UnderReview', '2026-09-20', NULL, NULL),

    (N'daniel@example.com', N'Travel Experience Coordinator',
     N'Accepted', '2026-10-04', NULL, NULL),

    (N'victoria@example.com', N'SEO and Content Creator',
     N'Withdrawn', '2026-10-15', NULL, NULL),

    (N'maria@example.com', N'SEO and Content Creator',
     N'Submitted', '2026-10-18', NULL, NULL),

    (N'martin@example.com', N'Next.js Frontend Developer',
     N'Submitted', '2026-11-15', NULL, NULL),

    (N'elena@example.com', N'Next.js Frontend Developer',
     N'Submitted', '2026-11-18', NULL, NULL)
) AS v(
    Email, JobTitle, StatusName,
    ApplicationDate, CoverLetter, Notes
)
INNER JOIN JobsBgDB.dbo.[User] u
    ON u.Email = v.Email
INNER JOIN JobsBgDB.dbo.JobListings j
    ON j.Title = v.JobTitle
INNER JOIN JobsBgDB.dbo.ApplicationStatus st
    ON st.Name = v.StatusName;


-- ============================================
-- 14. SAVED JOBS (16 records)
-- ============================================

INSERT INTO JobsBgDB.dbo.SavedJobs
    (UserId, JobId, SavedDate)
SELECT
    u.UserId,
    j.JobId,
    v.SavedDate
FROM (VALUES
    (N'elena@example.com', N'Junior .NET Developer', '2026-06-07'),
    (N'elena@example.com', N'Game Developer Intern', '2026-08-03'),
    (N'elena@example.com', N'Next.js Frontend Developer', '2026-11-12'),
    (N'martin@example.com', N'Junior .NET Developer', '2026-06-10'),
    (N'martin@example.com', N'Next.js Frontend Developer', '2026-11-12'),
    (N'victoria@example.com', N'Junior UX Designer', '2026-07-08'),
    (N'victoria@example.com', N'SEO and Content Creator', '2026-10-03'),
    (N'alex@example.com', N'Business Intelligence Analyst', '2026-07-15'),
    (N'alex@example.com', N'Remote Python Data Engineer', '2026-08-19'),
    (N'maria@example.com', N'Travel Experience Coordinator', '2026-09-17'),
    (N'maria@example.com', N'SEO and Content Creator', '2026-10-05'),
    (N'daniel@example.com', N'Travel Experience Coordinator', '2026-09-17'),
    (N'sofia@example.com', N'Remote DevOps Engineer', '2026-06-20'),
    (N'sofia@example.com', N'Remote Python Data Engineer', '2026-08-17'),
    (N'lucas@example.com', N'Remote DevOps Engineer', '2026-06-18'),
    (N'lucas@example.com', N'Remote Python Data Engineer', '2026-08-18')
) AS v(Email, JobTitle, SavedDate)
INNER JOIN JobsBgDB.dbo.[User] u
    ON u.Email = v.Email
INNER JOIN JobsBgDB.dbo.JobListings j
    ON j.Title = v.JobTitle;


-- ============================================
-- 15. FINAL VERIFICATION
-- ============================================

SELECT 'Company' AS TableName, COUNT(*) AS Records
FROM JobsBgDB.dbo.Company

UNION ALL
SELECT 'Locations', COUNT(*) FROM JobsBgDB.dbo.Locations
UNION ALL
SELECT 'Category', COUNT(*) FROM JobsBgDB.dbo.Category
UNION ALL
SELECT 'Skills', COUNT(*) FROM JobsBgDB.dbo.Skills
UNION ALL
SELECT 'ApplicationStatus', COUNT(*) FROM JobsBgDB.dbo.ApplicationStatus
UNION ALL
SELECT 'User', COUNT(*) FROM JobsBgDB.dbo.[User]
UNION ALL
SELECT 'Resume', COUNT(*) FROM JobsBgDB.dbo.Resume
UNION ALL
SELECT 'JobListings', COUNT(*) FROM JobsBgDB.dbo.JobListings
UNION ALL
SELECT 'JobCategories', COUNT(*) FROM JobsBgDB.dbo.JobCategories
UNION ALL
SELECT 'JobLocations', COUNT(*) FROM JobsBgDB.dbo.JobLocations
UNION ALL
SELECT 'JobSkills', COUNT(*) FROM JobsBgDB.dbo.JobSkills
UNION ALL
SELECT 'UserSkills', COUNT(*) FROM JobsBgDB.dbo.UserSkills
UNION ALL
SELECT 'Application', COUNT(*) FROM JobsBgDB.dbo.Application
UNION ALL
SELECT 'SavedJobs', COUNT(*) FROM JobsBgDB.dbo.SavedJobs;
