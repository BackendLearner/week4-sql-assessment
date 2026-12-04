CREATE DATABASE IF NOT EXISTS climbrisk;

USE climbrisk;

CREATE TABLE IF NOT EXISTS companies (
    company_id INT AUTO_INCREMENT,
    company_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_companies PRIMARY KEY (company_id),
    CONSTRAINT uq_company_name UNIQUE (company_name),
    CONSTRAINT uq_company_email UNIQUE (email)
);

CREATE TABLE IF NOT EXISTS portfolios (
    portfolio_id INT AUTO_INCREMENT,
    company_id INT NOT NULL,
    portfolio_name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_portfolios PRIMARY KEY (portfolio_id),

    CONSTRAINT fk_portfolio_company
        FOREIGN KEY (company_id)
        REFERENCES companies(company_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT uq_company_portfolio
        UNIQUE (company_id, portfolio_name)
);

CREATE TABLE IF NOT EXISTS assets (
    asset_id INT AUTO_INCREMENT,
    portfolio_id INT NOT NULL,
    asset_name VARCHAR(100) NOT NULL,
    asset_type VARCHAR(50) NOT NULL,
    city VARCHAR(100) NOT NULL,
    asset_value DECIMAL(15,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_assets PRIMARY KEY (asset_id),

    CONSTRAINT fk_asset_portfolio
        FOREIGN KEY (portfolio_id)
        REFERENCES portfolios(portfolio_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_asset_value
        CHECK (asset_value >= 0)
);

CREATE TABLE IF NOT EXISTS contracts (
    contract_id INT AUTO_INCREMENT,
    asset_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    premium DECIMAL(15,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_contracts PRIMARY KEY (contract_id),

    CONSTRAINT fk_contract_asset
        FOREIGN KEY (asset_id)
        REFERENCES assets(asset_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_contract_dates
        CHECK (end_date > start_date),

    CONSTRAINT chk_contract_premium
        CHECK (premium >= 0),

    CONSTRAINT chk_contract_status
        CHECK (status IN ('active', 'expired', 'cancelled'))
);

CREATE TABLE IF NOT EXISTS payouts (
    payout_id INT AUTO_INCREMENT,
    contract_id INT NOT NULL,
    payout_date DATE NOT NULL,
    amount DECIMAL(15,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_payouts PRIMARY KEY (payout_id),

    CONSTRAINT fk_payout_contract
        FOREIGN KEY (contract_id)
        REFERENCES contracts(contract_id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT chk_payout_amount
        CHECK (amount >= 0)
);