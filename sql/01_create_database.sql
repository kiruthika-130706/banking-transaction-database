-- Run this file while connected to the default postgres database.
-- CREATE DATABASE cannot run inside a transaction block.
SELECT 'CREATE DATABASE banking_db'
WHERE NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = 'banking_db')\gexec
