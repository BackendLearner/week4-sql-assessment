# Week 4 SQL Assessment – ClimbRisk Database

## Project Overview

This project demonstrates SQL database design and querying using MySQL 8.0. It includes five related tables, sample data, and 20 SQL queries covering basic to advanced SQL concepts.

## Technologies Used

- MySQL Community Server 8.0
- SQL

## Database Setup

### 1. Create the database and tables

Run the following command in PowerShell from the project folder:

```powershell
Get-Content .\schema.sql | mysql -u root -p
```

### 2. Insert sample data

```powershell
Get-Content .\seed.sql | mysql -u root -p
```

### 3. Execute SQL queries

```powershell
Get-Content .\queries.sql | mysql -u root -p
```

### 4. Verify the database

Connect to MySQL:

```powershell
mysql -u root -p
```

Then run:

```sql
USE climbrisk;
SHOW TABLES;
SELECT VERSION();
```

## Database Tables

The database contains five tables:

| Table | Description |
|---|---|
| `companies` | Stores company information. |
| `portfolios` | Stores portfolios belonging to companies. |
| `assets` | Stores assets and their values, types, and cities. |
| `contracts` | Stores insurance contract details, dates, premiums, and status. |
| `payouts` | Stores payout amounts and dates for contracts. |

## SQL Concepts Covered

The `queries.sql` file contains 20 queries covering:

- SELECT, WHERE, ORDER BY, and LIMIT
- INNER JOIN and LEFT JOIN
- GROUP BY, COUNT, SUM, AVG, and HAVING
- Subqueries
- Common Table Expressions (CTEs)
- NULL handling using COALESCE
- Date filtering using CURDATE()
- Aggregating company premiums and payouts

## Sample Data

The database contains approximately 59 sample records across all five tables.

It also includes:
- An empty portfolio with no assets.
- A contract with no payouts.
- Realistic asset values and payout amounts.
- Multiple companies and Indian cities.

## Project Structure

```text
week4-sql/
│
├── schema.sql
├── seed.sql
├── queries.sql
└── README.md
```

## Author

Week 4 SQL Assessment