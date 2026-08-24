# 24-57567-2 CompanyApp
### Login & Registration + Employee Management System

**Student ID:** 24-57567-2  
**Name:** Tanvir Islam Tusar  
**Course:** OOP 2 (Lab)  
**Project:** Lab 2 — Merging Login/Register and Employee CRUD Applications  
**Technology:** C# WinForms · .NET Framework 4.8 · ADO.NET · SQL Server

---

## 📌 Project Overview

**CompanyApp** is a Windows desktop application developed in **C# Windows Forms** that combines two previously separate applications into one integrated system:

1. **User Login & Registration**
2. **Employee Management / CRUD**

The final application uses **one SQL Server database** and requires the user to authenticate before accessing employee management features.

After a successful login, the application opens a dashboard where the authenticated user can:

- View employee records
- Search employees by ID or name
- Add new employees
- Update existing employees
- Delete employees with confirmation
- See which user created an employee record
- Log out safely and return to a fresh login screen

The project also addresses the technical conflicts that occurred when merging applications built with different database technologies, namespaces, entry points, and framework versions.

---

## 🎯 Problem Statement

The original applications had different architectures and could not be directly combined without modification.

The main problems were:

- The Login/Register application used **MS Access + OleDb**
- The Employee application used **SQL Server + SqlClient**
- The applications used different namespaces
- There were two application entry points (`Main()` methods)
- The projects targeted different .NET Framework versions
- The two applications used separate databases
- Employee records did not have a reliable relationship with the logged-in user
- Some validation logic was incorrect
- The application could expose database operations directly from forms
- The original project contained an old Access database dependency
- Grid-row selection could fail depending on where the user clicked
- Deleting an employee could happen without a confirmation step

The goal was therefore not simply to copy the two applications, but to **understand the conflicts, resolve them, and produce one functional application with a consistent architecture.**

---

# 🏗️ System Architecture

The project follows a simple layered structure:

```text
┌───────────────────────────────────────────────┐
│              PRESENTATION LAYER               │
│                                               │
│  frmLogin → frmRegister → frmDashboard       │
│                         ↓                     │
│                  frmEmployee                  │
└───────────────────────┬───────────────────────┘
                        │
                        ▼
┌───────────────────────────────────────────────┐
│              DATA ACCESS LAYER                │
│                                               │
│        User.cs          Employee.cs           │
│                                               │
│     SqlConnection + SqlCommand +             │
│     SqlDataAdapter + Parameterized SQL       │
└───────────────────────┬───────────────────────┘
                        │
                        ▼
┌───────────────────────────────────────────────┐
│                 SQL SERVER                    │
│                                               │
│   dbCompanyApp                                │
│      ├── Users                                │
│      └── Emp_details                          │
│                                               │
│   Users.UserID                                │
│          │                                    │
│          └────── FK → Emp_details.CreatedBy   │
└───────────────────────────────────────────────┘
```

### Why this architecture?

The forms are responsible for **user interface and validation**, while database operations are handled by dedicated classes.

This prevents SQL statements from being scattered throughout button-click events and makes the application easier to understand, maintain, and debug.

---

# ✨ Main Features

## 🔐 1. User Registration

Users can create a new account from the registration form.

### Features

- Username input
- Password input
- Confirm-password input
- Required-field validation
- Password confirmation validation
- Duplicate username detection
- Password hashing before database storage
- Success/failure messages
- Return to login after successful registration

---

## 🔑 2. Secure Login

The login screen is the application's main entry point.

### Features

- Username validation
- Password validation
- Database authentication
- SHA-256 password hashing
- Session creation after successful login
- Invalid credential handling
- SQL Server exception handling

Successful authentication stores:

```text
Session.UserID
Session.Username
```

The user ID is later used when creating employee records.

---

## 👤 3. Session Management

A dedicated `Session` class keeps track of the currently authenticated user.

```csharp
Session.UserID
Session.Username
```

When the user logs out:

```csharp
Session.Clear();
```

This prevents the previous user's identity from remaining active after logout.

---

## 📊 4. Dashboard

After login, users are taken to the dashboard.

The dashboard displays:

- Welcome message
- Employee records
- Employee ID
- Employee name
- Age
- Contact number
- Gender
- Creator / `CreatedBy`
- Search functionality
- Employee management button
- Logout button

Example:

```text
Welcome, admin!

Employee records
────────────────────────────────────────────────────
EmpId | EmpName | EmpAge | EmpContact | EmpGender | CreatedBy
────────────────────────────────────────────────────
E001  | ...     | ...    | ...        | ...       | admin
E002  | ...     | ...    | ...        | ...       | Tanvir Islam
```

---

# 👨‍💼 5. Employee Management / CRUD

The employee management form provides complete CRUD functionality.

### Create

Add a new employee with:

- Employee ID
- Employee name
- Age
- Contact number
- Gender

The logged-in user's ID is automatically stored as `CreatedBy`.

### Read

All employee records can be displayed in the DataGridView.

### Update

Select an employee and modify the employee information.

### Delete

Employees can be deleted after a confirmation prompt.

```text
Delete employee E004?

        Yes       No
```

---

# 🔎 6. Employee Search

Employees can be searched by:

- Employee ID
- Employee name

The application uses:

```sql
WHERE e.EmpId LIKE @kw
   OR e.EmpName LIKE @kw
```

An empty search value returns all records.

---

# 🛡️ 7. Parameterized SQL Queries

All database operations use parameters such as:

```csharp
@Username
@Password
@EmpId
@EmpName
@EmpAge
@EmpContact
@EmpGender
@CreatedBy
@kw
```

This avoids constructing SQL by directly concatenating user input.

Example:

```csharp
com.Parameters.AddWithValue("@Username", username);
```

This is safer and also prevents problems caused by special characters in user input.

---

# 🔐 8. Password Hashing

Passwords are not stored as plain text.

The application uses:

```text
SHA-256
```

through:

```csharp
Security.Sha256Hex()
```

Registration flow:

```text
User enters password
        ↓
SHA-256 hashing
        ↓
Hash stored in SQL Server
```

Login flow:

```text
User enters password
        ↓
SHA-256 hashing
        ↓
Compare hash with database
        ↓
Login success/failure
```

### Important security note

This implementation uses a **single-round unsalted SHA-256 hash**, which is acceptable for the academic/lab requirement but is **not the recommended password-storage approach for a production application**.

A production system should use a password-specific, salted and deliberately slow key-derivation function such as **Argon2, bcrypt, or PBKDF2**.

---

# 🗄️ Database Design

The project uses one SQL Server database:

```text
dbCompanyApp
```

## Users Table

```text
dbo.Users
────────────────────────────────────
UserID       INT IDENTITY PRIMARY KEY
Username     NVARCHAR(50) UNIQUE
Password     NVARCHAR(200)
CreatedAt    DATETIME
```

## Employee Table

```text
dbo.Emp_details
────────────────────────────────────
EmpId        NVARCHAR(50) PRIMARY KEY
EmpName      NVARCHAR(100)
EmpAge       INT
EmpContact   NVARCHAR(20)
EmpGender    NVARCHAR(10)
CreatedBy    INT NULL
```

## Relationship

```text
Users.UserID
     │
     │ FOREIGN KEY
     ▼
Emp_details.CreatedBy
```

The foreign key is:

```text
FK_Emp_CreatedBy
```

This establishes which registered user created an employee record.

---

# 🔗 Why `LEFT JOIN` Is Used

The employee query uses:

```sql
LEFT JOIN Users u
ON e.CreatedBy = u.UserID
```

This is intentional.

Some employee records were migrated from the original employee application and therefore do not have a known creator.

If an `INNER JOIN` were used, those records would disappear from the result.

With `LEFT JOIN`, legacy records remain visible while newly created records display the creator's username.

---

# 🧩 Major Merge Conflicts Solved

The project resolved six major integration conflicts.

| # | Original Problem | Final Solution |
|---|---|---|
| 1 | Different namespaces | Consolidated into `EmployeeDetails` |
| 2 | OleDb vs SqlClient | Standardized on SQL Server + `SqlClient` |
| 3 | Two separate databases | Unified into `dbCompanyApp` |
| 4 | .NET Framework 4.7.2 vs 4.8 | Standardized on .NET Framework 4.8 |
| 5 | Two `Main()` methods | Kept one entry point: `frmLogin` |
| 6 | Old Access database dependency | Removed Access dependency and migrated users to SQL Server |

---

# 🐛 Problems / Bugs Faced and Fixed

## 1. Different database providers

### Problem

One application used:

```text
MS Access → OleDb
```

while the other used:

```text
SQL Server → SqlClient
```

### Solution

The login/register functionality was rewritten to use:

```text
System.Data.SqlClient
```

This allowed the complete application to use one SQL Server database.

---

## 2. Two different databases

### Problem

The original applications stored their data separately.

That made it difficult to determine which user created an employee.

### Solution

Both systems were moved into:

```text
dbCompanyApp
```

with:

```text
Users.UserID
        ↓
Emp_details.CreatedBy
```

---

## 3. Two application entry points

### Problem

Both applications originally contained their own `Main()` method.

This can cause:

```text
CS0017: Program has more than one entry point
```

### Solution

A single entry point was kept:

```csharp
Application.Run(new frmLogin());
```

The application now starts with authentication.

---

## 4. Registration validation bug

### Problem

The original validation logic could incorrectly allow incomplete registration input because the conditions were combined incorrectly.

### Solution

The validation was changed so that **any missing required field** is detected.

```csharp
if (txtUsername.Text.Trim() == "" ||
    txtPassword.Text == "" ||
    txtConfirmPassword.Text == "")
```

---

## 5. Password confirmation

### Problem

A user could enter different values into password and confirmation fields.

### Solution

The application explicitly compares:

```csharp
txtPassword.Text
```

with:

```csharp
txtConfirmPassword.Text
```

and blocks registration if they do not match.

---

## 6. Duplicate usernames

### Problem

Two accounts should not use the same username.

### Solution

The application checks:

```csharp
UsernameExists()
```

before inserting a new user.

The database also contains a unique constraint:

```text
UQ_Users_Uname
```

---

## 7. Employee creator relationship

### Problem

Employee records originally had no reliable relationship with the logged-in account.

### Solution

A new:

```text
CreatedBy
```

column was added and linked to:

```text
Users.UserID
```

When an employee is created:

```csharp
emp.CreatedBy = Session.UserID;
```

---

## 8. Legacy employees disappearing from the grid

### Problem

Migrated employees did not have a creator.

An `INNER JOIN` would hide them.

### Solution

The project uses:

```sql
LEFT JOIN Users
```

so legacy records remain visible.

---

## 9. Grid row selection problem

### Problem

Selecting only the row header was not convenient because users normally click inside the row.

### Solution

Both events are handled:

```text
CellClick
RowHeaderMouseClick
```

The application can therefore populate the employee form regardless of where the row is clicked.

---

## 10. Grid column position problem

### Problem

Reading grid cells by numeric index becomes fragile when columns are added or reordered.

### Solution

Cells are retrieved by column name:

```csharp
row.Cells["EmpId"]
row.Cells["EmpName"]
row.Cells["EmpAge"]
row.Cells["EmpContact"]
row.Cells["EmpGender"]
```

This makes the code more reliable.

---

## 11. Accidental deletion

### Problem

Deleting an employee is irreversible.

### Solution

A confirmation dialog was added before deletion.

---

## 12. Database access during Visual Studio Designer loading

### Problem

Database access inside a form constructor can cause Visual Studio Designer problems.

### Solution

Employee data is loaded inside:

```text
Form_Load
```

instead of the constructor.

This keeps the designer from trying to connect to SQL Server while designing the form.

---

# 🧠 Object-Oriented Programming Concepts Used

The project applies several important OOP concepts.

### Encapsulation

Employee and user data are represented through classes:

```csharp
class Employee
class User
```

Properties encapsulate the object's data.

### Abstraction

Database operations are hidden behind methods such as:

```csharp
RegisterUser()
ValidateLogin()
InsertEmployee()
UpdateEmployee()
DeleteEmployee()
GetEmployees()
SearchEmployees()
```

The forms do not need to know the SQL implementation details.

### Separation of Responsibilities

Different classes have different responsibilities:

```text
User.cs       → User database operations
Employee.cs   → Employee database operations
Security.cs   → Password hashing
Session.cs    → Current user
Forms         → UI and validation
Schema.sql    → Database structure
```

---

# 🛠️ Technology Stack

| Technology | Purpose |
|---|---|
| C# | Main programming language |
| Windows Forms | Desktop GUI |
| .NET Framework 4.8 | Application framework |
| ADO.NET | Database connectivity |
| System.Data.SqlClient | SQL Server communication |
| SQL Server | Database management |
| SSMS | Database creation/testing |
| Visual Studio | Development environment |
| Git / GitHub | Version control and project hosting |

---

# 📁 Project Structure

```text
24-57567-2_CompanyApp/
│
├── 24-57567-2_CompanyApp.csproj
├── App.config
├── Schema.sql
├── Program.cs
├── Session.cs
├── Security.cs
├── User.cs
├── Employee.cs
│
├── frmLogin.cs
├── frmLogin.Designer.cs
├── frmLogin.resx
│
├── frmRegister.cs
├── frmRegister.Designer.cs
├── frmRegister.resx
│
├── frmDashboard.cs
├── frmDashboard.Designer.cs
├── frmDashboard.resx
│
├── frmEmployee.cs
├── frmEmployee.Designer.cs
├── frmEmployee.resx
│
├── Properties/
│   ├── AssemblyInfo.cs
│   ├── Resources.resx
│   ├── Resources.Designer.cs
│   ├── Settings.settings
│   └── Settings.Designer.cs
│
├── screenshots/
│   ├── login.png
│   ├── register.png
│   ├── dashboard.png
│   ├── employee-management.png
│   ├── database.png
│   └── ...
│
└── .gitignore
```

> `bin/`, `obj/`, `.vs/`, `.pdb`, and other generated files should not be committed. The included `.gitignore` is configured to exclude them.

---

# ⚙️ How to Run the Project

## 1. Requirements

Install:

- Visual Studio with **.NET Framework 4.8 Developer Tools**
- SQL Server / SQL Server Express / LocalDB
- SQL Server Management Studio (SSMS)

---

## 2. Create the Database

Open:

```text
Schema.sql
```

in SSMS.

Connect to your SQL Server instance and execute the complete script.

The script creates:

```text
dbCompanyApp
```

with:

```text
Users
Emp_details
```

and the required foreign key.

---

## 3. Configure SQL Server Connection

Open:

```text
App.config
```

The current project contains a machine-specific connection string.

Example:

```xml
<add name="connString"
     connectionString="Data Source=YOUR_SERVER_NAME;Initial Catalog=dbCompanyApp;Integrated Security=True;Connect Timeout=30"
     providerName="System.Data.SqlClient" />
```

### Important

**Do not blindly copy the existing `Data Source` value from this repository to another computer.**

Replace:

```text
YOUR_SERVER_NAME
```

with the SQL Server instance installed on your computer.

For example, depending on your setup:

```text
.\SQLEXPRESS
```

or:

```text
(localdb)\MSSQLLocalDB
```

or your own SQL Server instance name.

---

## 4. Open the Project

Open:

```text
24-57567-2_CompanyApp.csproj
```

in Visual Studio.

Then:

```text
Build → Rebuild Solution
```

and run with:

```text
F5
```

---

# 🔑 Demo Accounts

The database script contains seeded accounts for testing:

| Username | Password |
|---|---|
| `admin` | `admin123` |
| `sayan` | `pass123` |

These passwords are stored in the database as SHA-256 hashes.

You can also create a new account using the **Register** form.

---

# 🧪 Application Flow

```text
START
  │
  ▼
Login
  │
  ├── Register ──► Create Account
  │                    │
  │                    ▼
  │                  Login
  │
  ▼
Validate Credentials
  │
  ├── Invalid ──► Error Message
  │
  ▼
Create Session
  │
  ▼
Dashboard
  │
  ├── Search Employees
  │
  ├── Manage Employees
  │      │
  │      ├── Add
  │      ├── Update
  │      ├── Delete
  │      └── Clear
  │
  └── Logout
          │
          ▼
     Clear Session
          │
          ▼
        Login
```

---

# 📸 Project Outcomes / Screenshots

The project was tested through the complete application flow.

### Login

![Login](screenshots/login.png)

### Registration

![Registration](screenshots/register.png)

### Dashboard

![Dashboard](screenshots/dashboard.png)

### Employee Management

![Employee Management](screenshots/employee-management.png)

### Employee Added Successfully

![Employee Added](screenshots/employee-added.png)

### Employee Updated Successfully

![Employee Updated](screenshots/employee-updated.png)

### Employee Search

![Employee Search](screenshots/employee-search.png)

### Logout Confirmation

![Logout](screenshots/logout.png)

### SQL Server Foreign Key

![Database Foreign Key](screenshots/database-fk.png)

> The screenshots above correspond to the demonstrated project outcomes supplied with the project. Rename/copy the outcome images into the `screenshots/` folder using the filenames referenced above, or adjust the Markdown paths to match your actual filenames.

---

# ✅ Tested Functionality

The supplied demonstration evidence shows the following working scenarios:

- [x] Login form loads
- [x] Registration form works
- [x] New account creation
- [x] Successful login
- [x] Dashboard opens after authentication
- [x] Employee records are displayed
- [x] Employee search works
- [x] Employee insertion works
- [x] Employee update works
- [x] Employee deletion functionality is implemented
- [x] Delete confirmation is implemented
- [x] Creator information is displayed
- [x] Logout confirmation works
- [x] Session is cleared on logout
- [x] SQL Server foreign-key relationship exists
- [x] Passwords are stored as hashes rather than plain text

---

# 🔍 Database Verification

The database can be inspected directly through SSMS.

Important objects:

```text
dbCompanyApp
│
├── Tables
│   ├── dbo.Users
│   └── dbo.Emp_details
│
└── Foreign Keys
    └── FK_Emp_CreatedBy
```

The project also includes SQL queries in `Schema.sql` to verify the inserted users and employee records.

---

# 🔒 Security Considerations

Implemented:

- Parameterized SQL queries
- Password hashing
- Unique username constraint
- Database foreign key
- Login authentication
- Session clearing on logout
- Delete confirmation
- Input validation
- SQL exception handling
- No Access database dependency
- `.gitignore` for generated/build files

### Current limitations

This is an academic desktop application rather than a production authentication system.

For a production version, the following would be recommended:

- Salted password hashing using Argon2/bcrypt/PBKDF2
- Strong password policy
- Account lockout / rate limiting
- Better centralized exception logging
- Role-based authorization
- Encrypted secrets/configuration
- Stronger input validation
- Database transactions for multi-step operations
- More granular user permissions

---

# 🚀 Future Improvements

Possible upgrades include:

- Admin/User roles
- Role-based employee permissions
- Employee profile pictures
- Department management
- Salary management
- Employee attendance
- Advanced filtering
- Sorting and pagination
- Export to Excel/PDF
- Audit logs
- Password reset
- Change-password functionality
- Dark/light UI themes
- Better responsive UI
- Production-grade password hashing
- Deployment installer

---

# 📚 Learning Outcomes

This project demonstrates practical understanding of:

- C# Windows Forms
- Object-Oriented Programming
- Event-driven programming
- ADO.NET
- SQL Server connectivity
- `SqlConnection`
- `SqlCommand`
- `SqlDataAdapter`
- `DataTable`
- Parameterized queries
- CRUD operations
- Foreign keys
- Relational database design
- Authentication
- Session management
- Password hashing
- Form navigation
- Input validation
- Exception handling
- Debugging
- Application integration
- Git/GitHub project organization

---

# 👨‍💻 Author

**Tanvir Islam Tusar**

**Student ID:** 24-57567-2

Computer Science & Engineering student

---

# 📄 Academic Context

This repository contains the implementation of an OOP 2 laboratory project focused on merging two applications into one working Windows Forms application.

The project emphasizes not only functionality, but also understanding and resolving integration problems involving:

```text
Database
Architecture
Namespaces
Entry points
Framework versions
Authentication
CRUD
Data relationships
Validation
Security
```

---

## ⭐ Project Summary

**CompanyApp** transforms two separate applications into one integrated employee management system:

```text
Authentication
     +
Registration
     +
SQL Server
     +
Employee CRUD
     +
User-to-Employee Relationship
     +
Search
     +
Session Management
     +
Validation
     +
Password Hashing
     =
Complete CompanyApp
```

**Built by Tanvir Islam Tusar — ID: 24-57567-2**
