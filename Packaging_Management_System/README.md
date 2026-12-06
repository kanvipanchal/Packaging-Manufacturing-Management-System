# Packaging Manufacturing & Management System

A Java 21/Spring Boot 3 project for managing packaging manufacturing, suppliers, materials, inventory, BOMs, purchases, compatibility and production.

## Project layout

- `backend/` - Spring Boot REST API
- `database/oracle/` - Oracle schema and demonstrations
- `database/mysql/` - MySQL academic demonstration
- `docs/` - Design and operational documentation
- `postman/` - API collection

This project has exactly 10 main relational business tables. Spatial, JSON, audit and object-relational demonstrations use supporting structures.
The Oracle seed script provides at least 25 records in each of the 10 main tables. The MySQL demo seed data also provides at least 25 records in each of its three tables.

## Oracle setup

Run SQL*Plus as a privileged Oracle account:

```sql
sqlplus / as sysdba
CREATE PLUGGABLE DATABASE freepdb1 ADMIN USER packaging_admin IDENTIFIED BY "ChangeMe123";
ALTER PLUGGABLE DATABASE freepdb1 OPEN;
ALTER SESSION SET CONTAINER=FREEPDB1;
CREATE USER PACKAGING_ADMIN IDENTIFIED BY "ChangeMe123";
GRANT DBA, CONNECT, RESOURCE TO PACKAGING_ADMIN;
EXIT;
```

Execute scripts in order:

```sql
sqlplus PACKAGING_ADMIN/ChangeMe123@localhost:1521/FREEPDB1
@database/oracle/01_schema.sql
@database/oracle/02_constraints.sql
@database/oracle/03_sequences.sql
@database/oracle/04_indexes.sql
@database/oracle/05_object_types.sql
@database/oracle/06_spatial.sql
@database/oracle/07_json_nosql.sql
@database/oracle/08_plsql_procedures.sql
@database/oracle/09_functions.sql
@database/oracle/10_triggers.sql
@database/oracle/11_packages.sql
@database/oracle/12_seed_data.sql
@database/oracle/13_practical_queries.sql
EXIT;
```

## Backend startup

Use the project runner to pass database credentials to Maven:

```powershell
cd "C:\Users\Temp kanvi\Desktop\DATABASE\Packaging_Management_System\backend"
.\run-backend.ps1
```

The script prompts for the Oracle application password. You can also pass it
for the current process:

```powershell
.\run-backend.ps1 -DatabasePassword "your_oracle_password"
```

The seed administrator is `admin` with password `Admin@123`.

## API base

Base URL: `http://localhost:8081`

- `/api/auth/login`, `/api/auth/register`
- `/api/users`, `/api/users/{id}`
- `/api/suppliers`
- `/api/materials`
- `/api/products`
- `/api/compatibility`
- `/api/bom/{productId}`
- `/api/purchases`
- `/api/inventory`
- `/api/production`
- `/api/reports/*`
