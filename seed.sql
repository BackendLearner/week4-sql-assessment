
USE climbrisk;

-- Insert 5 client companies
INSERT INTO companies (company_id, company_name, email) VALUES
(1, 'ABC Insurance', 'abc@example.com'),
(2, 'Global Risk Solutions', 'global@example.com'),
(3, 'Green Earth Finance', 'green@example.com'),
(4, 'SafeFuture Ltd', 'safe@example.com'),
(5, 'Climate Shield', 'shield@example.com');



-- Insert 7 portfolios belonging to companies
INSERT INTO portfolios (portfolio_id, company_id, portfolio_name) VALUES
(1, 1, 'Mumbai Properties'),
(2, 1, 'Pune Industrial Assets'),
(3, 2, 'Delhi Commercial Assets'),
(4, 2, 'Bangalore Infrastructure'),
(5, 3, 'Chennai Assets'),
(6, 4, 'Hyderabad Properties'),
(7, 5, 'Empty Portfolio');



-- Insert 12 physical assets
INSERT INTO assets
(asset_id, portfolio_id, asset_name, asset_type, city, asset_value)
VALUES
(1, 1, 'Mumbai Warehouse', 'Warehouse', 'Mumbai', 5000000.00),
(2, 1, 'Mumbai Office', 'Office', 'Mumbai', 3500000.00),
(3, 2, 'Pune Factory', 'Factory', 'Pune', 8000000.00),
(4, 2, 'Pune Storage Unit', 'Warehouse', 'Pune', 2500000.00),
(5, 3, 'Delhi Shopping Mall', 'Commercial', 'Delhi', 12000000.00),
(6, 3, 'Delhi Office Tower', 'Office', 'Delhi', 9000000.00),
(7, 4, 'Bangalore IT Park', 'Commercial', 'Bangalore', 15000000.00),
(8, 4, 'Bangalore Warehouse', 'Warehouse', 'Bangalore', 4500000.00),
(9, 5, 'Chennai Port Facility', 'Industrial', 'Chennai', 11000000.00),
(10, 5, 'Chennai Factory', 'Factory', 'Chennai', 7000000.00),
(11, 6, 'Hyderabad Office', 'Office', 'Hyderabad', 6000000.00),
(12, 6, 'Hyderabad Warehouse', 'Warehouse', 'Hyderabad', 4000000.00);



-- Insert 15 weather contracts
INSERT INTO contracts
(contract_id, asset_id, start_date, end_date, premium, status)
VALUES
(1, 1, '2026-01-01', '2026-12-31', 25000.00, 'active'),
(2, 2, '2026-02-01', '2026-12-31', 18000.00, 'active'),
(3, 3, '2026-01-01', '2026-11-30', 35000.00, 'active'),
(4, 4, '2025-01-01', '2025-12-31', 12000.00, 'expired'),
(5, 5, '2026-03-01', '2027-02-28', 50000.00, 'active'),
(6, 6, '2025-01-01', '2025-12-31', 30000.00, 'expired'),
(7, 7, '2026-04-01', '2027-03-31', 60000.00, 'active'),
(8, 8, '2026-01-15', '2026-12-31', 22000.00, 'active'),
(9, 9, '2026-01-01', '2026-12-31', 45000.00, 'active'),
(10, 10, '2025-01-01', '2025-12-31', 28000.00, 'expired'),
(11, 11, '2026-05-01', '2027-04-30', 20000.00, 'active'),
(12, 12, '2026-06-01', '2027-05-31', 15000.00, 'active'),
(13, 1, '2025-01-01', '2025-12-31', 10000.00, 'expired'),
(14, 5, '2026-07-01', '2027-06-30', 40000.00, 'active'),
(15, 7, '2026-08-01', '2027-07-31', 32000.00, 'active');



-- Insert 20 payouts against contracts
INSERT INTO payouts
(payout_id, contract_id, payout_date, amount)
VALUES
(1, 1, '2026-03-15', 50000.00),
(2, 1, '2026-08-20', 25000.00),
(3, 2, '2026-05-10', 30000.00),
(4, 3, '2026-04-12', 75000.00),
(5, 3, '2026-09-18', 40000.00),
(6, 4, '2025-06-20', 15000.00),
(7, 5, '2026-07-15', 90000.00),
(8, 5, '2026-10-10', 45000.00),
(9, 6, '2025-08-12', 20000.00),
(10, 7, '2026-06-25', 80000.00),
(11, 8, '2026-04-30', 35000.00),
(12, 9, '2026-05-15', 65000.00),
(13, 9, '2026-09-22', 30000.00),
(14, 10, '2025-07-10', 18000.00),
(15, 11, '2026-08-05', 40000.00),
(16, 12, '2026-09-12', 25000.00),
(17, 13, '2025-04-15', 12000.00),
(18, 14, '2026-10-20', 55000.00),
(19, 2, '2026-11-01', 10000.00),
(20, 7, '2026-11-10', 20000.00);


