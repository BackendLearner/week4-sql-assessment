# Week 5 - Deadlocks and Prevention

## 1. What is a Deadlock?

A deadlock occurs when two or more transactions wait for each other to release locked resources.

As a result, none of the transactions can continue.

MySQL InnoDB automatically detects deadlocks and rolls back one of the transactions so that the other transaction can proceed.

## 2. Deadlock Demonstration

I demonstrated a deadlock using two separate MySQL sessions and the existing payouts table.

### Step 1: Terminal 1

Started a transaction and locked payout record 1.

```sql
START TRANSACTION;

SELECT *
FROM payouts
WHERE payout_id = 1
FOR UPDATE;
```

**Output:**

```text
+-----------+-------------+-------------+----------+---------------------+
| payout_id | contract_id | payout_date | amount   | created_at          |
+-----------+-------------+-------------+----------+---------------------+
|         1 |           1 | 2026-03-15  | 50000.00 | 2026-12-01 11:40:09 |
+-----------+-------------+-------------+----------+---------------------+
```

### Step 2: Terminal 2

Started another transaction and locked payout record 2.

```sql
START TRANSACTION;

SELECT *
FROM payouts
WHERE payout_id = 2
FOR UPDATE;
```

**Output:**

```text
+-----------+-------------+-------------+----------+---------------------+
| payout_id | contract_id | payout_date | amount   | created_at          |
+-----------+-------------+-------------+----------+---------------------+
|         2 |           1 | 2026-08-20  | 25000.00 | 2026-12-01 11:40:09 |
+-----------+-------------+-------------+----------+---------------------+
```

### Step 3: Terminal 1

Requested payout record 2, which was already locked by Terminal 2.

```sql
SELECT *
FROM payouts
WHERE payout_id = 2
FOR UPDATE;
```

**Output / Expected Behavior:**

```text
Query execution is waiting...

Terminal 1 is waiting for Terminal 2 to release the lock.
The query does not return immediately.
```

Terminal 1 had to wait because Terminal 2 was holding the lock on payout record 2.

### Step 4: Terminal 2

Requested payout record 1, which was already locked by Terminal 1.

```sql
SELECT *
FROM payouts
WHERE payout_id = 1
FOR UPDATE;
```

**Output:**

```text
ERROR 1213 (40001): Deadlock found when trying to get lock;
try restarting transaction
```

This created a deadlock because both transactions were waiting for each other.

## 3. MySQL Deadlock Error

MySQL returned the following error in Terminal 2:

```text
ERROR 1213 (40001): Deadlock found when trying to get lock;
try restarting transaction
```

Terminal 1 then successfully acquired the lock on payout record 2.

## 4. How MySQL Handled the Deadlock

InnoDB automatically detected the deadlock and selected Terminal 2 as the victim transaction.

It rolled back the entire Terminal 2 transaction and released its locks.

As a result, Terminal 1 was able to acquire the requested lock on payout record 2 and continue its execution.

After the demonstration, I used `ROLLBACK` in the remaining active session to release its locks and clean up the transaction.

```sql
ROLLBACK;
```

## 5. Deadlock Prevention Techniques

1. **Access records in the same order:**

   Always access database records in a consistent order across transactions.

2. **Keep transactions short:**

   Complete database operations quickly and avoid holding locks longer than necessary.

3. **Use proper indexes:**

   Indexes help MySQL locate records efficiently and can reduce the number of records that need to be locked.

4. **Avoid unnecessary locks:**

   Lock only the records required for the transaction.

5. **Handle deadlock errors:**

   Applications should be prepared to retry a transaction when MySQL detects a deadlock.

## 6. Conclusion

This experiment demonstrated how deadlocks occur when two transactions request resources locked by each other.

I also learned how MySQL InnoDB detects deadlocks, rolls back one transaction, and allows the other transaction to continue.

Consistent locking order, short transactions, and proper indexing help reduce deadlocks in database applications.