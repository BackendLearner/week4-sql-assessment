-- Week 5 - Indexes and EXPLAIN Analysis

USE climbrisk;

-- 1. Insert 50,000 records into the existing payouts table

-- DROP PROCEDURE IF EXISTS generate_payouts;

-- DELIMITER //

-- CREATE PROCEDURE generate_payouts()
-- BEGIN
--     DECLARE i INT DEFAULT 1;

--     START TRANSACTION;

--     WHILE i <= 50000 DO

--         INSERT INTO payouts
--             (contract_id, payout_date, amount)
--         VALUES (
--             1 + MOD(i, 15),
--             DATE_ADD('2024-01-01', INTERVAL MOD(i, 1000) DAY),
--             ROUND(100 + MOD(i * 37, 100000) / 100, 2)
--         );

--         SET i = i + 1;

--     END WHILE;

--     COMMIT;
-- END //

-- DELIMITER ;


-- -- Execute the stored procedure

-- CALL generate_payouts();


-- -- Remove the procedure after execution

-- DROP PROCEDURE IF EXISTS generate_payouts;



-- Verify the total number of payouts
SELECT COUNT(*) AS total_payouts
FROM payouts;

-- Expected total: 50020
-- +---------------+
-- | total_payouts |
-- +---------------+
-- |         50020 |
-- +---------------+
-- 1 row in set (0.01 sec)

-- IGNORE INDEX simulates the query plan without using
-- idx_payouts_contract_date.

EXPLAIN
SELECT *
FROM payouts IGNORE INDEX (idx_payouts_contract_date)
WHERE contract_id = 10
ORDER BY payout_date DESC;

-- 2.Baseline EXPLAIN output from the previous run:
-- BEFORE INDEX: EXPLAIN OUTPUT
--
-- +----+-------------+---------+------------+------+---------------+------+---------+------+-------+----------+-----------------------------+
-- | id | select_type | table   | partitions | type | possible_keys | key  | key_len | ref  | rows  | filtered | Extra                       |
-- +----+-------------+---------+------------+------+---------------+------+---------+------+-------+----------+-----------------------------+
-- |  1 | SIMPLE      | payouts | NULL       | ALL  | NULL          | NULL | NULL    | NULL | 50340 |     7.14 | Using where; Using filesort |
-- +----+-------------+---------+------------+------+---------------+------+---------+------+-------+----------+-----------------------------+
-- 1 row in set, 1 warning (0.00 sec)

-- Explanation:
-- ALL means MySQL scans the entire table.
-- Using where means MySQL filters matching records.
-- Using filesort means MySQL performs an additional
-- sorting operation.


-- STEP 3: Create a composite index 
-- Already created in the database.
-- Keeping the command here for documentation.

-- CREATE INDEX idx_payouts_contract_date
-- ON payouts (contract_id, payout_date);

-- -----------------------------------------------------
-- STEP 4: Verify the created composite index
-- -----------------------------------------------------

SHOW INDEX FROM payouts;

-- Expected index:
-- idx_payouts_contract_date
-- Column 1: contract_id
-- Column 2: payout_date


-- -----------------------------------------------------
-- STEP 5: Run EXPLAIN using the composite index
-- -----------------------------------------------------

EXPLAIN
SELECT *
FROM payouts
WHERE contract_id = 10
ORDER BY payout_date DESC;

-- Previously observed output:
--
-- type: ref
-- possible_keys: idx_payouts_contract_date
-- key: idx_payouts_contract_date
-- rows: 3334
-- Extra: Backward index scan
--
-- AFTER INDEX: EXPLAIN OUTPUT
--
-- +----+-------------+---------+------------+------+---------------------------+---------------------------+---------+-------+------+----------+---------------------+
-- | id | select_type | table   | partitions | type | possible_keys             | key                       | key_len | ref   | rows | filtered | Extra               |
-- +----+-------------+---------+------------+------+---------------------------+---------------------------+---------+-------+------+----------+---------------------+
-- |  1 | SIMPLE      | payouts | NULL       | ref  | idx_payouts_contract_date | idx_payouts_contract_date | 4       | const | 3334 |   100.00 | Backward index scan |
-- +----+-------------+---------+------------+------+---------------------------+---------------------------+---------+-------+------+----------+---------------------+
-- 1 row in set, 1 warning (0.00 sec)

-- -----------------------------------------------------
-- STEP 6: Compare before and after index creation
-- -----------------------------------------------------

-- BEFORE INDEX:
-- type: ALL
-- rows: 50339
-- Extra: Using where; Using filesort
--
-- AFTER INDEX:
-- type: ref
-- rows: 3334
-- Extra: Backward index scan
--
-- Comparison:
-- 1. Before the index, MySQL performed a full table scan.
-- 2. After the index, MySQL used the composite index.
-- 3. The estimated rows decreased from 50339 to 3334.
-- 4. The backward index scan supports descending date order
--    without a separate filesort operation.


-- -----------------------------------------------------
-- STEP 7: Why did we use a composite index?
-- -----------------------------------------------------

-- The index contains two columns:
-- contract_id and payout_date.
--
-- contract_id helps MySQL find payouts for a specific
-- contract.
--
-- payout_date helps MySQL retrieve those payouts
-- in date order.
--
-- The column order matters because contract_id is the
-- first column in the composite index.


-- -----------------------------------------------------
-- CONCLUSION
-- -----------------------------------------------------

-- A composite index on (contract_id, payout_date)
-- improves the query execution plan for filtering payouts
-- by contract and sorting them by payout date.
--
-- EXPLAIN helps us understand how MySQL executes a query.
-- Indexes can improve read performance, but they also
-- require storage and can add overhead to INSERT, UPDATE,
-- and DELETE operations.