-- Initialize Hevo Source Database
-- This script creates tables and loads data from CSV files

-- Create raw_customers table
CREATE TABLE raw_customers (
    customer_id INTEGER PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL
);

-- Create raw_orders table
CREATE TABLE raw_orders (
    order_id INTEGER PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    order_date DATE NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES raw_customers(customer_id)
);

-- Create raw_payments table
CREATE TABLE raw_payments (
    payment_id INTEGER PRIMARY KEY,
    order_id INTEGER NOT NULL,
    payment_amount DECIMAL(10, 2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES raw_orders(order_id)
);

-- Load data from CSV files
COPY raw_customers(customer_id, first_name, last_name)
FROM '/data/raw_customers.csv'
DELIMITER ','
CSV HEADER;

COPY raw_orders(order_id, customer_id, order_date)
FROM '/data/raw_orders.csv'
DELIMITER ','
CSV HEADER;

COPY raw_payments(payment_id, order_id, payment_amount)
FROM '/data/raw_payments.csv'
DELIMITER ','
CSV HEADER;

-- Create a replication user for Hevo (optional, can be done manually)
-- Uncomment if you want to create a dedicated replication user
-- CREATE USER hevo_replication WITH REPLICATION PASSWORD 'replication_password';
-- GRANT SELECT ON ALL TABLES IN SCHEMA public TO hevo_replication;
-- ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO hevo_replication;

-- Verify data loaded successfully
SELECT 'Customers loaded: ' || COUNT(*) FROM raw_customers;
SELECT 'Orders loaded: ' || COUNT(*) FROM raw_orders;
SELECT 'Payments loaded: ' || COUNT(*) FROM raw_payments;
