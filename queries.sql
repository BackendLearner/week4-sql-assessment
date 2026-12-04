-- Week 4 SQL Assessment
-- Database: climbrisk

  USE climbrisk;

-- Query 1: Display all companies
Select * from companies;


-- Query 2: Find a company by its name
SELECT *
FROM companies
WHERE company_name = 'ABC Insurance';


-- Query 3: Display assets sorted by value (highest first)
SELECT asset_name, city, asset_value
FROM assets
ORDER BY asset_value DESC;


-- Query 4: Display the top 5 most valuable assets
SELECT asset_name, city, asset_value
FROM assets
ORDER BY asset_value DESC
LIMIT 5;

-- Query 5: Display portfolios with their company names
SELECT
    p.portfolio_name,
    c.company_name
FROM portfolios p
INNER JOIN companies c
    ON p.company_id = c.company_id;

-- Query 6: Display all portfolios with their assets
SELECT
    p.portfolio_name,
    a.asset_name,
    a.city
FROM portfolios p
LEFT JOIN assets a
    ON p.portfolio_id = a.portfolio_id;


-- Query 7: Display assets with their contract details
SELECT
    a.asset_name,
    a.city,
    c.contract_id,
    c.premium,
    c.status
FROM assets a
INNER JOIN contracts c
    ON a.asset_id = c.asset_id;


-- Query 8: Display all contracts with their payout details
SELECT
    c.contract_id,
    c.status,
    c.premium,
    p.payout_id,
    p.amount
FROM contracts c
LEFT JOIN payouts p
    ON c.contract_id = p.contract_id;


-- Query 9: Count the number of assets in each city
SELECT
    city,
    COUNT(*) AS total_assets
FROM assets
GROUP BY city;


-- Query 10: Calculate total asset value in each city
SELECT
    city,
    SUM(asset_value) AS total_asset_value
FROM assets
GROUP BY city;


-- Query 11: Calculate average asset value in each city
SELECT
    city,
    AVG(asset_value) AS average_asset_value
FROM assets
GROUP BY city;


-- Query 12: Find cities where total asset value is greater than 10 million
SELECT
    city,
    SUM(asset_value) AS total_asset_value
FROM assets
GROUP BY city
HAVING SUM(asset_value) > 10000000;


-- Query 13: Find assets with value greater than the average asset value
SELECT
    asset_name,
    city,
    asset_value
FROM assets
WHERE asset_value > (
    SELECT AVG(asset_value)
    FROM assets
);


-- Query 14: Find companies that own assets worth more than 10 million
SELECT
    company_name
FROM companies
WHERE company_id IN (
    SELECT p.company_id
    FROM portfolios p
    INNER JOIN assets a
        ON p.portfolio_id = a.portfolio_id
    WHERE a.asset_value > 10000000
);


-- Query 15: Find contracts that do not have any payouts  Subquery using NOT EXISTS
SELECT
    contract_id,
    status
FROM contracts c
WHERE NOT EXISTS (
    SELECT 1
    FROM payouts p
    WHERE p.contract_id = c.contract_id
);


-- Query 16: Use a CTE to find cities with total asset value above 10 million
WITH city_totals AS (
    SELECT
        city,
        SUM(asset_value) AS total_asset_value
    FROM assets
    GROUP BY city
)
SELECT
    city,
    total_asset_value
FROM city_totals
WHERE total_asset_value > 10000000;


-- Query 17: Use a CTE to calculate total payouts for each contract
WITH payout_totals AS (
    SELECT
        contract_id,
        SUM(amount) AS total_payout
    FROM payouts
    GROUP BY contract_id
)
SELECT
    c.contract_id,
    c.premium,
    COALESCE(pt.total_payout, 0) AS total_payout
FROM contracts c
LEFT JOIN payout_totals pt
    ON c.contract_id = pt.contract_id;


--Query 18: Compare payout totals with and without NULL handling
--SUM returns NULL when a contract has no payouts.
--COALESCE changes that NULL value to 0.
SELECT
    c.contract_id,
    SUM(p.amount) AS total_without_coalesce,
    COALESCE(SUM(p.amount), 0) AS total_with_coalesce
FROM contracts c
LEFT JOIN payouts p
    ON c.contract_id = p.contract_id
GROUP BY c.contract_id;


-- Query 19: Find active contracts valid today
SELECT
    contract_id,
    asset_id,
    start_date,
    end_date,
    status
FROM contracts
WHERE status = 'active'
AND CURDATE() BETWEEN start_date AND end_date;


-- Query 20: Compare total premiums and payouts for each company
WITH company_premiums AS (
    SELECT
        co.company_id,
        co.company_name,
        COALESCE(SUM(c.premium), 0) AS total_premium
    FROM companies co
    LEFT JOIN portfolios po
        ON co.company_id = po.company_id
    LEFT JOIN assets a
        ON po.portfolio_id = a.portfolio_id
    LEFT JOIN contracts c
        ON a.asset_id = c.asset_id
    GROUP BY co.company_id, co.company_name
),
company_payouts AS (
    SELECT
        co.company_id,
        COALESCE(SUM(p.amount), 0) AS total_payouts
    FROM companies co
    LEFT JOIN portfolios po
        ON co.company_id = po.company_id
    LEFT JOIN assets a
        ON po.portfolio_id = a.portfolio_id
    LEFT JOIN contracts c
        ON a.asset_id = c.asset_id
    LEFT JOIN payouts p
        ON c.contract_id = p.contract_id
    GROUP BY co.company_id
)
SELECT
    cp.company_name,
    cp.total_premium,
    cpay.total_payouts
FROM company_premiums cp
LEFT JOIN company_payouts cpay
    ON cp.company_id = cpay.company_id;

-- -- Print total asset value for each Company(Cid,cname,Total Asset Value)
with total_asset_value As (
   Select 
   c.company_id,c.company_name,
     COALESCE(SUM(a.asset_value), 0) AS total_assetvalue
    from companies c
    LEFT JOIN portfolios po
        ON c.company_id = po.company_id
    LEFT JOIN assets a
        ON po.portfolio_id = a.portfolio_id
  GROUP BY c.company_id, c.company_name      
)

Select 
company_id,company_name,total_assetvalue 
from total_asset_value


-- print second highest asset value with company_name, portfolio_name
SELECT
    c.company_name,
    p.portfolio_name,
    a.asset_value
FROM companies c
INNER JOIN portfolios p
    ON c.company_id = p.company_id
INNER JOIN assets a
    ON p.portfolio_id = a.portfolio_id
ORDER BY a.asset_value DESC
LIMIT 1 OFFSET 1;
