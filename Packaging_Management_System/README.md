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


## MongoDB mirror and Customers CRUD (Oracle + MongoDB)

The backend now uses Oracle as the relational system of record and mirrors entity saves/updates/deletes to MongoDB collections. MongoDB Compass is a GUI client: it connects to the MongoDB server configured below; it is not itself the database server.

### 1. Configure MongoDB
1. Install and start MongoDB Community Server locally, or use a MongoDB Atlas connection string.
2. Open MongoDB Compass and connect using `mongodb://localhost:27017`.
3. The application database is `packaging_management`.

Backend defaults are in `backend/src/main/resources/application.properties`:
- `MONGODB_URI=mongodb://localhost:27017/packaging_management`
- `MONGODB_DATABASE=packaging_management`

For Atlas, set `MONGODB_URI` to your Atlas connection string before starting Spring Boot. Do not commit credentials.

### 2. Create the Oracle Customers table
Run `database/oracle/14_customers.sql` once in the same Oracle schema configured by `DB_URL` and `DB_USERNAME`. The project uses `spring.jpa.hibernate.ddl-auto=validate`, so the application will not create this table automatically.

### 3. Start the backend
Set the Oracle and MongoDB environment variables, then start the backend from the `backend` directory:
`mvn spring-boot:run`

### 4. Customers CRUD
Open the application, sign in, and select **Customers (SQL + NoSQL)**. Create, view, update, and delete customer records there. Oracle rows are stored in `CUSTOMERS`; mirrored MongoDB documents appear in the `customers` collection with the same numeric Oracle ID as `_id`.

### 5. Inspect MongoDB
Use **NoSQL Data (MongoDB)** in the application to inspect mirrored collections, or refresh the database in MongoDB Compass. Existing entity collections are named `users`, `suppliers`, `materials`, `products`, `inventory`, `purchases`, `purchaseItems`, `production`, `billOfMaterials`, and `productCompatibility`.

Note: Oracle and MongoDB are separate database servers and do not share a distributed transaction. This implementation mirrors successful repository saves/updates and deletes; if MongoDB is unavailable, a mirror write can fail even though Oracle may already have committed. For production-grade guaranteed consistency, use a transactional outbox and retry worker.


## Sample database records — at least 25 per table

After creating the schema and running the existing seed file, run `database/oracle/14_customers.sql` to create the CUSTOMERS table, then run `database/oracle/15_seed_all_tables_25.sql`.

The existing `12_seed_data.sql` tops up the 10 core business tables (USERS, SUPPLIERS, MATERIALS, PRODUCTS, PRODUCT_COMPATIBILITY, BILL_OF_MATERIALS, PURCHASES, PURCHASE_ITEMS, INVENTORY, PRODUCTION) to at least 25 records. The new `15_seed_all_tables_25.sql` adds sample records until the Customers, Spatial, JSON, Object-Relational, and Audit tables also contain at least 25 records. It covers CUSTOMERS, SUPPLIER_LOCATIONS, FACILITY_LOCATIONS, PRODUCT_JSON_SPECS, MATERIAL_JSON_PROPERTIES, PACKAGING_SPECS_OBJ, MATERIAL_PROPERTIES_OBJ, PRODUCT_SPECIFICATIONS, PREFORM_SPECIFICATIONS, BOTTLE_SPECIFICATIONS, PRODUCTION_AUDIT, and INVENTORY_AUDIT. It does not drop or delete existing data. The script ends with a row-count report.

Run SQL scripts in SQL*Plus from the project root with `@database/oracle/15_seed_all_tables_25.sql`, or use the full path to the file. Run the script under the same Oracle schema that owns the project tables.

Important: Direct SQL inserts into Oracle do not pass through the Spring Boot repository layer, so they are not automatically mirrored to MongoDB by the application's repository synchronization. MongoDB mirroring is triggered by application CRUD operations.
