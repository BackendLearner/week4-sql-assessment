
-- Week 5: Transaction and Rollback Demonstration

USE climbrisk;


-- 0. Verify that both tables use InnoDB
SHOW TABLE STATUS
WHERE Name IN ('contracts', 'payouts');


-- 1. Check the original contract status

SELECT
    contract_id,
    status
FROM contracts
WHERE contract_id = 1;

-- query Output 
-- +-------------+--------+
-- | contract_id | status |
-- +-------------+--------+
-- |           1 | active |
-- +-------------+--------+

-- 2. check whether a specific payout record already exists in the payouts table.

SELECT
    COUNT(*) AS existing_payout_count
FROM payouts
WHERE contract_id = 1
  AND amount = 98765.43
  AND payout_date = CURRENT_DATE;

-- Query Output
--   -----------------------+
-- | existing_payout_count |
-- +-----------------------+
-- |                     0 |
-- +-----------------------+


-- 3. Start a transaction

START TRANSACTION;

-- 4. Insert a temporary payout

INSERT INTO payouts
    (contract_id, payout_date, amount)
VALUES
    (1, CURRENT_DATE, 98765.43);


-- 5. Update the contract status

UPDATE contracts
SET status = 'expired'
WHERE contract_id = 1;


-- 6. Intentionally cause an error

-- 'invalid_status' violates the CHECK constraint.
-- This statement is expected to fail.

UPDATE contracts
SET status = 'invalid_status'
WHERE contract_id = 1;

-- output 
-- ERROR 3819 (HY000): Check constraint 'contracts_chk_3' is violated.

-- 7. Roll back the transaction

-- ROLLBACK undoes the successful INSERT and UPDATE operations.

ROLLBACK;


-- 8. Verify that the contract status was restored

SELECT
    contract_id,
    status
FROM contracts
WHERE contract_id = 1;

-- Expected result: status should be 'active'
-- assuming its original status was active.


-- 9. Verify that the temporary payout was not saved

SELECT
    COUNT(*) AS temporary_payout_count
FROM payouts
WHERE contract_id = 1
  AND amount = 98765.43
  AND payout_date = CURRENT_DATE;

-- Expected result: 0
-- Confirms that the temporary payout was removed by ROLLBACK.
-- +------------------------+
-- | temporary_payout_count |
-- +------------------------+
-- |                      0 |
-- +------------------------+


-- 10. Display matching payout records

SELECT
    payout_id,
    contract_id,
    payout_date,
    amount
FROM payouts
WHERE contract_id = 1
  AND amount = 98765.43
  AND payout_date = CURRENT_DATE;

-- 11. Final verification: Check contract status and payout count together

SELECT
    c.contract_id,
    c.status,
    COUNT(p.payout_id) AS matching_payouts
FROM contracts c
LEFT JOIN payouts p
    ON c.contract_id = p.contract_id
    AND p.amount = 98765.43
    AND p.payout_date = CURRENT_DATE
WHERE c.contract_id = 1
GROUP BY c.contract_id, c.status;

-- Expected output:
-- contract_id | status | matching_payouts
--      1      | active |        0

-- Transaction Concepts Demonstrated

-- 1. START TRANSACTION:
--    Begins a transaction to group multiple SQL operations.

-- 2. INSERT:
--    Adds a temporary payout record.

-- 3. UPDATE:
--    Changes the contract status from active to expired.

-- 4. CHECK Constraint:
--    Rejects the invalid status 'invalid_status'.

-- 5. ROLLBACK:
--    Undoes the successful INSERT and UPDATE operations.

-- 6. Verification:
--    Confirms that the contract status is restored
--    and the temporary payout does not exist.


-- ACID Properties

-- Atomicity:
-- All operations in the transaction are treated as one unit.
-- ROLLBACK undoes the successful operations.

-- Consistency:
-- Database constraints prevent invalid data.

-- Isolation:
-- Transactions are protected from inappropriate interference
-- according to the configured isolation level.

-- Durability:
-- Once a transaction is committed, its changes persist.


-- Conclusion

-- This demonstration shows how MySQL transactions help maintain
-- data consistency. Even though the INSERT and first UPDATE
-- succeeded, ROLLBACK undid both operations after the
-- intentional CHECK constraint error.
