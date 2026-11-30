-- create Database
CREATE DATABASE IF NOT EXISTS climbrisk;

USE climbrisk;

-- Stores client company information
CREATE TABLE IF NOT EXISTS companies (
    company_id INT AUTO_INCREMENT PRIMARY KEY,
    company_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);


-- Stores portfolios owned by companies
CREATE TABLE IF NOT EXISTS portfolios (
    portfolio_id INT AUTO_INCREMENT PRIMARY KEY,
    company_id INT NOT NULL,
    portfolio_name VARCHAR(100) NOT NULL,

    FOREIGN KEY (company_id)
        REFERENCES companies(company_id),

    UNIQUE (company_id, portfolio_name)
);


-- Stores physical assets belonging to portfolios
CREATE TABLE IF NOT EXISTS assets (
    asset_id INT AUTO_INCREMENT PRIMARY KEY,
    portfolio_id INT NOT NULL,
    asset_name VARCHAR(100) NOT NULL,
    asset_type VARCHAR(50) NOT NULL,
    city VARCHAR(100) NOT NULL,
    asset_value DECIMAL(15,2) NOT NULL,

    FOREIGN KEY (portfolio_id)
        REFERENCES portfolios(portfolio_id),

    CHECK (asset_value >= 0)
);


-- Stores weather contracts associated with assets
CREATE TABLE IF NOT EXISTS contracts (
    contract_id INT AUTO_INCREMENT PRIMARY KEY,
    asset_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    premium DECIMAL(15,2) NOT NULL,
    status VARCHAR(20) NOT NULL,

    FOREIGN KEY (asset_id)
        REFERENCES assets(asset_id),

    CHECK (end_date > start_date),
    CHECK (premium >= 0),
    CHECK (status IN ('active', 'expired', 'cancelled'))
);

-- Stores payouts made against weather contracts
CREATE TABLE IF NOT EXISTS payouts (
    payout_id INT AUTO_INCREMENT PRIMARY KEY,
    contract_id INT NOT NULL,
    payout_date DATE NOT NULL,
    amount DECIMAL(15,2) NOT NULL,

    FOREIGN KEY (contract_id)
        REFERENCES contracts(contract_id),

    CHECK (amount >= 0)
);



