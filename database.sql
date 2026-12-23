-- Banking Management System
-- MySQL 8.x script. Re-running CREATE TABLE is safe.
-- To wipe data, uncomment the DROP statements first.

CREATE DATABASE IF NOT EXISTS banking_db;
USE banking_db;

-- DROP TABLE IF EXISTS transactions;
-- DROP TABLE IF EXISTS accounts;
-- DROP TABLE IF EXISTS customers;

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100)  NOT NULL,
    email       VARCHAR(100)  NOT NULL UNIQUE,
    mobile      VARCHAR(15)   NOT NULL,
    address     VARCHAR(255)  NOT NULL
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS accounts (
    account_number BIGINT PRIMARY KEY,
    customer_id    INT            NOT NULL,
    account_type   VARCHAR(30)    NOT NULL,
    balance        DECIMAL(15,2)  NOT NULL DEFAULT 0.00,
    status         VARCHAR(20)    NOT NULL DEFAULT 'ACTIVE',
    created_at     TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_accounts_customer
        FOREIGN KEY (customer_id) REFERENCES customers (customer_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_accounts_balance CHECK (balance >= 0),
    CONSTRAINT chk_accounts_status CHECK (status IN ('ACTIVE', 'INACTIVE')),
    INDEX idx_accounts_customer (customer_id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS transactions (
    transaction_id   BIGINT PRIMARY KEY AUTO_INCREMENT,
    account_number   BIGINT         NOT NULL,
    transaction_type VARCHAR(20)    NOT NULL,
    amount           DECIMAL(15,2)  NOT NULL,
    transaction_date TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    description      VARCHAR(255),
    CONSTRAINT fk_transactions_account
        FOREIGN KEY (account_number) REFERENCES accounts (account_number)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    CONSTRAINT chk_transactions_amount CHECK (amount > 0),
    CONSTRAINT chk_transactions_type CHECK (
        transaction_type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER_IN', 'TRANSFER_OUT')
    ),
    INDEX idx_transactions_account (account_number),
    INDEX idx_transactions_type (transaction_type)
) ENGINE=InnoDB;

-- Relationship overview
-- customers 1 ----< accounts 1 ----< transactions
-- A transfer updates two account rows and inserts two transaction rows
-- inside a single JDBC transaction (commit, or rollback on any failure).
