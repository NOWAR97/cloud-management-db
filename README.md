# Cloud Management System Database

An Oracle database that models a cloud provider: customers, subscriptions,
invoices, resource groups, instances, monitoring logs, backups and services.

Team project (3 students) for the Database Systems course at AAST.

## ERD
![ERD](erd.png)

## Design highlights
- 11 tables with primary keys, foreign keys and CHECK constraints
- Weak entities: Invoices, Monitoring, Backups
- M:N relationship between instances and services (junction table)
- IS-A hierarchy: Service → Storage, Computer

## Tech
Oracle 11g XE, SQL Developer

## How to run
1. Open `schema.sql` in Oracle SQL Developer
2. Press **Run Script** (F5)

## Files
- `schema.sql` – all CREATE TABLE statements
- `erd.png` – entity relationship diagram
