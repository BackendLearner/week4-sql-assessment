# ClimbRisk Database Design

## 1. Database Overview

ClimbRisk is a climate-risk management application that stores information about companies, their portfolios, assets, insurance contracts, and payouts.

The database uses MySQL 8 with the InnoDB storage engine.

It contains five main tables:

1. `companies`
2. `portfolios`
3. `assets`
5. `payouts`

The database follows relational database design principles. Primary keys identify records, foreign keys maintain relationships, and constraints help maintain data integrity.

The database is designed to reduce data duplication, maintain consistency, and support efficient data retrieval.

## 2. Database Relationships

The ClimbRisk database contains the following one-to-many relationships:

- One company can have multiple portfolios.
- One portfolio can contain multiple assets.
- One asset can have multiple contracts.
- One contract can have multiple payouts.

The relationships are:

**Companies → Portfolios → Assets → Contracts → Payouts**

Each child table contains a foreign key referencing its parent table.

## 3. Entity Relationship Diagram (ER Diagram)

The following ER diagram represents the five main tables in the ClimbRisk database, including their primary keys, foreign keys, attributes, and relationships.

```mermaid
erDiagram
    COMPANIES ||--o{ PORTFOLIOS : owns
    PORTFOLIOS ||--o{ ASSETS : contains
    ASSETS ||--o{ CONTRACTS : has
    CONTRACTS ||--o{ PAYOUTS : receives

    COMPANIES {
        INT company_id PK
        VARCHAR company_name
        VARCHAR email
        TIMESTAMP created_at
    }

    PORTFOLIOS {
        INT portfolio_id PK
        INT company_id FK
        VARCHAR portfolio_name
        TIMESTAMP created_at
    }

    ASSETS {
        INT asset_id PK
        INT portfolio_id FK
        VARCHAR asset_name
        VARCHAR asset_type
        VARCHAR city
        DECIMAL asset_value
    }

    CONTRACTS {
        INT contract_id PK
        INT asset_id FK
        DATE start_date
        DATE end_date
        DECIMAL premium
        VARCHAR status
    }

    PAYOUTS {
        INT payout_id PK
        INT contract_id FK
        DATE payout_date
        DECIMAL amount
    }
```

### Relationship Explanation

- One company can have multiple portfolios.
- One portfolio can contain multiple assets.
- One asset can have multiple contracts.
- One contract can have multiple payouts.

Primary keys uniquely identify records, while foreign keys connect related tables and maintain referential integrity.

## 4. Table Design and Justification

### Companies

The companies table stores company information such as company name, email, and creation date.

It is kept separate because one company can have multiple portfolios. If company details were merged into the portfolios table, company information would be repeated for every portfolio. This could cause update anomalies and unnecessary data duplication.

It also allows a company to exist in the database even if it has no portfolios yet.

### Portfolios

The portfolios table stores portfolios belonging to companies. Each portfolio references a company using `company_id`.

It is kept separate because one company can have multiple portfolios, and each portfolio can contain multiple assets. If portfolios were merged into companies, multiple portfolio details would need to be stored in the same company record or company information would be repeated.

Keeping portfolios separate makes it easier to manage portfolios independently and represent companies that have multiple portfolios.

### Assets

The assets table stores asset details such as asset name, type, city, and value. Each asset belongs to a portfolio through `portfolio_id`.

It is kept separate because one portfolio can contain multiple assets. If assets were merged into portfolios, portfolio information would be repeated for each asset, and portfolios without assets would be difficult to represent.

Separating assets also allows asset details and values to be managed independently.

### Contracts

The contracts table stores insurance contract details such as start date, end date, premium, and status. Each contract references an asset using `asset_id`.

It is kept separate because one asset can have multiple contracts. If contracts were merged into assets, asset information would be repeated for every contract, making contract history and management difficult.

Keeping contracts separate allows multiple contracts to be associated with the same asset over time.

### Payouts

The payouts table stores individual payout transactions, including payout date and amount. Each payout references a contract through `contract_id`.

It is kept separate because one contract can have multiple payouts. If payouts were merged into contracts, a contract could not easily store multiple payout transactions as separate records without repeating contract details.

Separating payouts supports financial transaction history, reporting, and individual payout management.

### Why Payouts References Contracts Instead of Assets

The payouts table references `contract_id` instead of `asset_id` because each payout belongs to a specific insurance contract.

An asset may have multiple contracts, and each contract may have different terms, premiums, and payout history.

Referencing the contract ensures that each payout is associated with the correct insurance agreement. If payouts referenced only assets, it would be difficult to identify which contract a payout belonged to when an asset had multiple contracts.

## 5. Database Normalization

The ClimbRisk database follows relational normalization principles to reduce data duplication and maintain data consistency.

### First Normal Form (1NF)

A table is in 1NF when each column contains atomic values, each record is uniquely identifiable, and there are no repeating groups.

In ClimbRisk, each company, portfolio, asset, contract, and payout is stored as a separate record.

For example, multiple assets belonging to one portfolio are stored as separate rows in the assets table rather than as multiple asset values in a single column.

### Second Normal Form (2NF)

A table must be in 1NF, and every non-key attribute must depend on the whole candidate key.

Since the current ClimbRisk tables use single-column primary keys, partial dependency on a composite primary key does not arise in this design.

Company, portfolio, asset, contract, and payout details are stored in their respective tables to avoid unnecessary duplication and maintain clear relationships.

### Third Normal Form (3NF)

A table is in 3NF when it is in 2NF and non-key attributes do not depend on other non-key attributes.

In ClimbRisk, company details are stored in companies, portfolio details in portfolios, asset details in assets, contract details in contracts, and payout details in payouts.

This separation avoids storing unrelated descriptive information in the same table and reduces transitive dependencies.

### Database Anomalies

Normalization helps prevent the following database anomalies:

**Insert Anomaly:**

Occurs when a record cannot be inserted without adding unrelated information.

For example, if company information were stored only in portfolios, it would be difficult to insert a company before creating its first portfolio.

**Update Anomaly:**

Occurs when repeated information must be updated in multiple records, potentially causing inconsistency.

For example, if company email were repeated in every portfolio record, changing the email would require updating multiple rows.

**Delete Anomaly:**

Occurs when deleting one record unintentionally removes other important information.

For example, if company details were stored only in portfolio records, deleting the last portfolio could also remove the only copy of the company's information.

Normalization helps prevent these problems by separating related information into appropriate tables.

## 6. Index Design and Justification

Indexes improve query performance by helping MySQL locate records efficiently without scanning the entire table in many cases.

The ClimbRisk database uses primary key indexes, unique indexes, foreign key supporting indexes, and a composite index.

### Existing Indexes

#### Companies

- Primary key on `company_id`.
- Unique index on `email`.
- Unique index on `company_name` (`uq_companies_company_name`).

The primary key uniquely identifies each company and supports joins using `company_id`.

The unique email index prevents duplicate email addresses and supports searches by email.

The unique company name index prevents duplicate company names and supports company name lookups.

#### Portfolios

- Primary key on `portfolio_id`.
- Composite unique index on (`company_id`, `portfolio_name`).

The primary key uniquely identifies each portfolio.

The composite unique index ensures that a company cannot have duplicate portfolio names while allowing different companies to use the same portfolio name.

Because `company_id` is the leftmost column, this index also supports lookups and joins using `company_id`.

#### Assets

- Primary key on `asset_id`.
- Index on `portfolio_id`.

The primary key uniquely identifies each asset.

The `portfolio_id` index helps MySQL find assets belonging to a specific portfolio and supports joins between portfolios and assets.

#### Contracts

- Primary key on `contract_id`.
- Index on `asset_id`.

The primary key uniquely identifies each contract.

The `asset_id` index supports joins and lookups for contracts belonging to a particular asset.

#### Payouts

- Primary key on `payout_id`.
- Composite index on (`contract_id`, `payout_date`).

The primary key uniquely identifies each payout.

The composite index supports queries filtering by `contract_id` and sorting by `payout_date`.

It can help MySQL retrieve payout records in the required date order without performing a separate sorting operation.

### Composite Index

A composite index contains more than one column.

The ClimbRisk database uses the composite index:

```sql
CREATE INDEX idx_payouts_contract_date
ON payouts(contract_id, payout_date);
```

The first column, `contract_id`, is used for filtering.

The second column, `payout_date`, supports date ordering.

### Leftmost-Prefix Rule

MySQL can use a composite index efficiently when a query uses the leftmost column or a prefix of the indexed columns.

For example, an index on:

```sql
(contract_id, payout_date)
```

can support queries filtering by `contract_id` and queries filtering by both `contract_id` and `payout_date`.

However, it is generally less useful for a query filtering only by `payout_date` because `payout_date` is not the leftmost column.

The order of columns in a composite index is important and should be based on query requirements.

### EXPLAIN Analysis

The MySQL `EXPLAIN` command shows the query execution plan and helps understand how MySQL accesses data.

Important EXPLAIN fields include:

- **type:** Indicates the access method used by MySQL, such as ALL or ref.
- **possible_keys:** Shows indexes MySQL may consider using.
- **key:** Shows the index actually selected by the optimizer.
- **rows:** Estimates the number of rows MySQL expects to examine.
- **Extra:** Provides additional execution information, such as Using filesort or Backward index scan.

### Composite Index Performance Comparison

I used the existing payouts table and inserted 50,000 additional records to analyze query performance.

The total payout count became **50,020**, including the original 20 records.

**Query requirement:** Retrieve payouts for `contract_id = 10` and sort them by `payout_date` in descending order.

**Query used:**

```sql
EXPLAIN
SELECT *
FROM payouts
WHERE contract_id = 10
ORDER BY payout_date DESC;
```

**Before using the composite index:**

The composite index was ignored to compare the execution plan without it.

```sql
EXPLAIN
SELECT *
FROM payouts IGNORE INDEX (idx_payouts_contract_date)
WHERE contract_id = 10
ORDER BY payout_date DESC;
```

Observed results:

- Access type: ALL
- possible_keys: NULL
- key: NULL
- Estimated rows: 50,339
- Extra: Using where; Using filesort

MySQL performed a full table scan and an additional sorting operation.

**After using the composite index:**

The following index was used:

```sql
CREATE INDEX idx_payouts_contract_date
ON payouts(contract_id, payout_date);
```

Observed results:

- Access type: ref
- possible_keys: idx_payouts_contract_date
- key: idx_payouts_contract_date
- Estimated rows: 3,334
- Extra: Backward index scan

MySQL used the composite index to find matching payouts and retrieve them in descending `payout_date` order.

The separate sorting operation was avoided.

**Conclusion:**

The composite index on (`contract_id`, `payout_date`) improved the query execution plan.

The access type changed from ALL to ref, the estimated rows decreased from 50,339 to 3,334, and Using filesort was replaced by Backward index scan.

The `rows` value is an optimizer estimate, not an exact count of rows actually read. The exact number of records in the payouts table is 50,020, verified using `COUNT(*)`.

### Indexing Considerations

Indexes improve data retrieval performance, but they also require additional storage and maintenance.

INSERT, UPDATE, and DELETE operations may require MySQL to update relevant indexes.

Creating indexes on every column could slow down write operations and increase storage requirements.

Therefore, indexes should be selected based on frequently used query conditions, join columns, sorting requirements, and measured query performance.

## 7. Primary Keys and Natural Keys

The ClimbRisk database uses auto-increment integer IDs as primary keys, such as `company_id`, `portfolio_id`, `asset_id`, `contract_id`, and `payout_id`.

Auto-increment IDs provide unique, stable, and simple identifiers for records.

Natural keys such as company names or email addresses may change over time or contain longer values.

Therefore, surrogate keys are preferred as primary keys. Unique constraints can still be applied to natural-key columns such as email and company name to maintain uniqueness.

## 8. Company Deletion Strategy

The ClimbRisk database uses restrictive foreign key behavior to protect important business and financial records.

A company may have portfolios, assets, contracts, and payouts associated with it. Deleting a company that has related records could affect historical business information.

Therefore, the database prevents deletion of referenced parent records through its foreign key constraints.

For companies that are no longer active, a soft-delete approach can be implemented by adding an `is_active` or `deleted_at` column.

This allows the company to be marked inactive while preserving its historical records.

**Note:** Soft deletion is a possible future enhancement. It is not implemented unless the relevant column and application logic are added.

## 9. One-to-Many and Many-to-Many Relationships

The current ClimbRisk database mainly uses one-to-many relationships:

- One company can have multiple portfolios.
- One portfolio can contain multiple assets.
- One asset can have multiple contracts.
- One contract can have multiple payouts.

The current schema does not contain a many-to-many relationship.

If a future requirement allows multiple portfolios to share assets, a junction table such as `portfolio_assets` could be introduced to connect portfolios and assets.

This would allow multiple portfolios to contain the same asset while maintaining normalized relationships.

## 10. When to Denormalize

Denormalization means intentionally storing some duplicated data to improve read performance.

It may be considered when complex joins or repeated calculations become expensive in frequently used queries or reports.

For example, ClimbRisk could store a pre-calculated total payout amount for a company or portfolio to make reporting faster.

However, denormalization introduces duplicated data and requires additional logic to keep values consistent.

It should be considered only when performance measurements justify it.

## 11. Conclusion

The ClimbRisk database uses relational database design principles to maintain data integrity, reduce duplication, and support efficient data retrieval.

Normalization separates related information into appropriate tables and helps prevent database anomalies.

Primary keys uniquely identify records, while foreign keys maintain relationships between tables.

Indexes improve query performance when designed according to query requirements. Composite indexes can support both filtering and sorting, while EXPLAIN helps analyze query execution plans.

The design also considers natural keys, deletion strategies, relationship types, indexing trade-offs, and potential denormalization for future performance needs.

Overall, the database design provides a structured foundation for managing companies, portfolios, assets, contracts, and payout transactions.