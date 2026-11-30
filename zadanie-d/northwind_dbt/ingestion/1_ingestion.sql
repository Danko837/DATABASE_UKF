-- =====================================================================
-- 1_ingestion.sql - BRONZE vrstva (Extract + Load)
-- Nacitanie CSV suborov databazy Northwind do schemy bronze.
--
-- Databazu vytvorte raz, samostatne mimo skriptu:
--   CREATE DATABASE northwind_dbt;
--
-- Spustenie z korenoveho priecinka projektu northwind_dbt (cesty k CSV su
-- relativne voci aktualnemu pracovnemu priecinku terminalu):
--   psql -h localhost -U postgres -d northwind_dbt -f ingestion/1_ingestion.sql
-- =====================================================================

\set ON_ERROR_STOP on
\encoding UTF8

CREATE SCHEMA IF NOT EXISTS bronze;

-- ---------------------------------------------------------------------
-- Tabulky. Datove typy su urcene preskumanim CSV suborov, takze v silver
-- vrstve uz netreba pretypovavat:
--   identifikatory a mnozstva  -> INT
--   cena produktu              -> NUMERIC(10,2)  (napr. 21.35)
--   datumy (RRRR-MM-DD HH:MI:SS) -> TIMESTAMP
--   ostatne                    -> TEXT (aj postalcode a phone, obsahuju
--                                 pismena, medzery a zatvorky)
-- Nazvy tabuliek a stlpcov su rovnake ako v CSV suboroch.
-- Technicke stlpce _source_file a _loaded_at sa vyplnia predvolenou
-- hodnotou, pretoze sa v zozname stlpcov \COPY nenachadzaju.
-- ---------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS bronze.categories (
    categoryid   INT,
    categoryname TEXT,
    description  TEXT,
    _source_file TEXT DEFAULT 'categories.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.customers (
    customerid   INT,
    customername TEXT,
    contactname  TEXT,
    address      TEXT,
    city         TEXT,
    postalcode   TEXT,
    country      TEXT,
    _source_file TEXT DEFAULT 'customers.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.employees (
    employeeid   INT,
    lastname     TEXT,
    firstname    TEXT,
    birthdate    TIMESTAMP,
    photo        TEXT,
    notes        TEXT,
    _source_file TEXT DEFAULT 'employees.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.shippers (
    shipperid    INT,
    shippername  TEXT,
    phone        TEXT,
    _source_file TEXT DEFAULT 'shippers.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.suppliers (
    supplierid   INT,
    suppliername TEXT,
    contactname  TEXT,
    address      TEXT,
    city         TEXT,
    postalcode   TEXT,
    country      TEXT,
    phone        TEXT,
    _source_file TEXT DEFAULT 'suppliers.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.products (
    productid    INT,
    productname  TEXT,
    supplierid   INT,
    categoryid   INT,
    unit         TEXT,
    price        NUMERIC(10,2),
    _source_file TEXT DEFAULT 'products.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orders (
    orderid      INT,
    customerid   INT,
    employeeid   INT,
    orderdate    TIMESTAMP,
    shipperid    INT,
    _source_file TEXT DEFAULT 'orders.csv',
    _loaded_at   TIMESTAMPTZ DEFAULT now()
);

CREATE TABLE IF NOT EXISTS bronze.orderdetails (
    orderdetailid INT,
    orderid       INT,
    productid     INT,
    quantity      INT,
    _source_file  TEXT DEFAULT 'orderdetails.csv',
    _loaded_at    TIMESTAMPTZ DEFAULT now()
);

-- ---------------------------------------------------------------------
-- Naplnenie. Cele nacitanie bezi v jednej transakcii, aby sa pri chybe
-- v ktoromkolvek subore nezapisalo nic napoly. TRUNCATE zabezpeci, ze
-- skript mozno spustit opakovane bez duplicit (full refresh).
-- CSV subory pouzivaju ako oddelovac bodkociarku a maju hlavicku.
-- ---------------------------------------------------------------------
BEGIN;

TRUNCATE bronze.categories, bronze.customers, bronze.employees, bronze.shippers,
         bronze.suppliers, bronze.products, bronze.orders, bronze.orderdetails;

\COPY bronze.categories (categoryid, categoryname, description) FROM 'ingestion/data/categories.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.customers (customerid, customername, contactname, address, city, postalcode, country) FROM 'ingestion/data/customers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.employees (employeeid, lastname, firstname, birthdate, photo, notes) FROM 'ingestion/data/employees.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.shippers (shipperid, shippername, phone) FROM 'ingestion/data/shippers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.suppliers (supplierid, suppliername, contactname, address, city, postalcode, country, phone) FROM 'ingestion/data/suppliers.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.products (productid, productname, supplierid, categoryid, unit, price) FROM 'ingestion/data/products.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.orders (orderid, customerid, employeeid, orderdate, shipperid) FROM 'ingestion/data/orders.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')
\COPY bronze.orderdetails (orderdetailid, orderid, productid, quantity) FROM 'ingestion/data/orderdetails.csv' WITH (FORMAT CSV, HEADER TRUE, DELIMITER ';', ENCODING 'UTF8')

COMMIT;

-- ---------------------------------------------------------------------
-- Kontrola poctu nacitanych riadkov
-- (ocakavane: categories 8, customers 91, employees 10, shippers 3,
--  suppliers 29, products 77, orders 196, orderdetails 518)
-- ---------------------------------------------------------------------
SELECT 'categories' AS tabulka, COUNT(*) AS pocet FROM bronze.categories
UNION ALL SELECT 'customers',    COUNT(*) FROM bronze.customers
UNION ALL SELECT 'employees',    COUNT(*) FROM bronze.employees
UNION ALL SELECT 'shippers',     COUNT(*) FROM bronze.shippers
UNION ALL SELECT 'suppliers',    COUNT(*) FROM bronze.suppliers
UNION ALL SELECT 'products',     COUNT(*) FROM bronze.products
UNION ALL SELECT 'orders',       COUNT(*) FROM bronze.orders
UNION ALL SELECT 'orderdetails', COUNT(*) FROM bronze.orderdetails;
