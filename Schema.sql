/* =====================================================================
   Schema.sql  —  ONE unified database for the merged CompanyApp
   Course: OOP 2 (Lab) · Lab 2 — Merging Login/Register + Employee CRUD
   Server: (localdb)\MSSQLLocalDB
   Run this whole script once in SSMS (or VS SQL Server Object Explorer)
   before running the application.
   ===================================================================== */

/* ---------- 1. Create the single database ---------- */
IF DB_ID('dbCompanyApp') IS NULL
    CREATE DATABASE dbCompanyApp;
GO

USE dbCompanyApp;
GO

/* ---------- 2. Users table (was Access tbl_users, OleDb) ----------
   UserID is an integer IDENTITY — the stable key that Emp_details.CreatedBy
   points at. A text username is a fragile key, so we do NOT use it as the FK. */
IF OBJECT_ID('dbo.Emp_details', 'U') IS NOT NULL DROP TABLE dbo.Emp_details;
IF OBJECT_ID('dbo.Users', 'U')       IS NOT NULL DROP TABLE dbo.Users;
GO

CREATE TABLE dbo.Users
(
    UserID    INT           IDENTITY(1,1) NOT NULL,
    Username  NVARCHAR(50)  NOT NULL,
    Password  NVARCHAR(200) NOT NULL,          -- stores a SHA-256 hex hash, never plain text
    CreatedAt DATETIME      NOT NULL CONSTRAINT DF_Users_Created DEFAULT (GETDATE()),

    CONSTRAINT PK_Users       PRIMARY KEY (UserID),
    CONSTRAINT UQ_Users_Uname UNIQUE (Username)
);
GO

/* ---------- 3. Emp_details table (was SQL Server, SqlClient) ----------
   CreatedBy is NULL-able ON PURPOSE: rows migrated from the old app have no
   known creator, and NOT NULL would block the import. The FK still guarantees
   that any non-NULL CreatedBy refers to a real user. */
CREATE TABLE dbo.Emp_details
(
    EmpId      NVARCHAR(50)  NOT NULL,
    EmpName    NVARCHAR(100) NOT NULL,
    EmpAge     INT           NOT NULL,
    EmpContact NVARCHAR(20)  NULL,
    EmpGender  NVARCHAR(10)  NULL,
    CreatedBy  INT           NULL,             -- the link between the two former apps

    CONSTRAINT PK_Emp_details   PRIMARY KEY (EmpId),
    CONSTRAINT FK_Emp_CreatedBy FOREIGN KEY (CreatedBy) REFERENCES dbo.Users(UserID)
);
GO

/* ---------- 4. Migrated Access accounts (from db_users.mdb) ----------
   Passwords are stored as SHA-256 (lowercase hex, UTF-8) — the SAME hash the
   C# Security.Sha256Hex() produces — so the migrated rows log in normally.
   UserID is NOT supplied: IDENTITY generates it.

   Login credentials to test with (plain text -> stored hash):
     admin / admin123
     sayan / pass123
*/
INSERT INTO dbo.Users (Username, [Password]) VALUES
    ('admin', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9'),  -- admin123
    ('sayan', '9b8769a4a742959a2d0298c36fb70623f2dfacda8436237df08d8dfd5b37374c');  -- pass123
GO

/* ---------- 5. A couple of migrated employee rows ----------
   CreatedBy is NULL for these (unknown creator). They must still appear in the
   grid — that is exactly why the app uses LEFT JOIN, not JOIN. */
INSERT INTO dbo.Emp_details (EmpId, EmpName, EmpAge, EmpContact, EmpGender, CreatedBy) VALUES
    ('E001', 'Alice Rahman', 25, '01711000001', 'Female', NULL),
    ('E002', 'Bob Hossain',  30, '01912000002', 'Male',   NULL);
GO

/* ---------- 6. Verify ---------- */
SELECT * FROM dbo.Users;
SELECT e.EmpId, e.EmpName, e.EmpAge, e.EmpContact, e.EmpGender, u.Username AS CreatedBy
FROM   dbo.Emp_details e
LEFT JOIN dbo.Users u ON e.CreatedBy = u.UserID;
GO
