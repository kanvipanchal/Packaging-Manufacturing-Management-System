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
cd "C:\Users\Temp kanvi\Desktop\DATABASE - SQL\Packaging_Management_System\backend"
.\run-backend.ps1
```

The script prompts for the Oracle application password. You can also pass it
for the current process:

```powershell
.\run-backend.ps1 -DatabasePassword "your_oracle_password"
```

The seed administrator is `admin` with password `Admin@123`.

## Web frontend

The basic web application is served by Spring Boot at `http://localhost:8081/`. Start the backend with the command above, open that URL, and sign in with the seeded administrator or a registered account. The frontend calls the same backend and database APIs; no separate frontend server or CORS configuration is needed.

### Spatial and PL/SQL demos

After signing in, open **Spatial & PL/SQL demos**. Load the spatial data, add a supplier location using longitude and latitude, then search within a radius or find the nearest suppliers. The location is stored as an Oracle `SDO_GEOMETRY` point (WGS 84, SRID 4326).

The same page runs read-only PL/SQL functions, the `pkg_packaging_management` package, and cursor-returning procedures for material requirements, available stock, inventory valuation, and low stock. Completion procedures that change inventory are not exposed by the demo. These examples require the Oracle Spatial objects from `06_spatial.sql` and the routines from `08_plsql_procedures.sql`, `09_functions.sql`, and `11_packages.sql`. If those objects were already installed, re-run the updated `08_plsql_procedures.sql` to compile the corrected `calculate_production_materials` procedure before using that button.

For the Spatial walkthrough, including sample coordinates and expected query results, see [SPATIAL_DATABASE_DEMO.md](./docs/SPATIAL_DATABASE_DEMO.md).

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




CREATE OR REPLACE FUNCTION get_material_cost_for_production (
    p_product_id IN NUMBER,
    p_quantity   IN NUMBER
) RETURN NUMBER IS
    v_total_cost NUMBER(14,2) := 0;
BEGIN
    IF p_quantity <= 0 THEN
        RETURN 0;
    END IF;

    SELECT COALESCE(SUM(
        b.quantity_required * p_quantity * (1 + b.wastage_percentage / 100) * m.unit_cost
    ), 0)
    INTO v_total_cost
    FROM BILL_OF_MATERIALS b
    JOIN MATERIALS m ON b.material_id = m.material_id
    WHERE b.product_id = p_product_id;

    RETURN v_total_cost;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/
