# Packaging Management System API - Postman Test Guide

This guide follows the current Spring Boot controllers and Oracle schema. Import [Packaging_API.postman_collection.json](../postman/Packaging_API.postman_collection.json) and use the requests in order so that referenced suppliers, materials, products and users already exist.

**Base URL:** `http://localhost:8081`  
**Backend:** Java 21, Spring Boot  
**Database:** Oracle (`FREEPDB1` by default)

## Oracle Database Preparation and Setup

This section explains how to prepare Oracle AI Database 26ai, create the project schema, execute the database scripts using SQL\*Plus, verify the data, and start the Spring Boot backend.

## 1. Oracle Configuration

| Setting | Value |
| ------- | ----- |
| Database | Oracle AI Database 26ai |
| Host | `localhost` |
| Port | `1521` |
| Service name | `FREEPDB1` |
| Oracle administrator | `SYSTEM` |
| SYSTEM password | Your local Oracle SYSTEM password |
| Project schema username | `PACKAGING_ADMIN` |
| Project schema password | `ChangeMe123` in the sample setup below |
| Backend port | `8081` |

> **Security note:** These are the credentials supplied for this local setup. Do not commit passwords to GitHub or use these example credentials in production.

## 2. Start Oracle Database

Open PowerShell and check the Oracle listener:

```powershell
lsnrctl status
```

If the listener is stopped, start it:

```powershell
lsnrctl start
```

Check Oracle-related Windows services:

```powershell
Get-Service *Oracle*
```

If the database service is stopped, start the appropriate Oracle database service from Windows Services (`services.msc`).

## 3. Open SQL\*Plus

Open PowerShell:

```powershell
sqlplus /nolog
```

If `sqlplus` is not recognized, open SQL\*Plus from the Oracle installation's `bin` directory or add that directory to your Windows `PATH`.

## 4. Connect as SYSTEM

At the SQL\*Plus prompt, connect to the pluggable database:

```sql
CONNECT SYSTEM@localhost:1521/FREEPDB1
```

When prompted, enter your local SYSTEM password.

Verify the connected user:

```sql
SHOW USER;
```

Expected:

```text
USER is "SYSTEM"
```

Check the database and service:

```sql
SELECT name FROM v$database;

SELECT SYS_CONTEXT('USERENV', 'SERVICE_NAME') AS service_name
FROM dual;
```

The service name should be `FREEPDB1`.

## 5. Create the Project Schema User

The application should use its own schema rather than the Oracle `SYSTEM` account.

First, check whether the project user already exists:

```sql
SELECT username, account_status
FROM dba_users
WHERE username = 'PACKAGING_ADMIN';
```

If no row is returned, create the user:

```sql
CREATE USER PACKAGING_ADMIN
IDENTIFIED BY "ChangeMe123"
DEFAULT TABLESPACE USERS
TEMPORARY TABLESPACE TEMP
QUOTA UNLIMITED ON USERS;
```

If the user already exists, update its password and quota instead of creating it again:

```sql
ALTER USER PACKAGING_ADMIN
IDENTIFIED BY "ChangeMe123";

ALTER USER PACKAGING_ADMIN
QUOTA UNLIMITED ON USERS;
```

Grant the project schema the privileges needed by the supplied database scripts:

```sql
GRANT CREATE SESSION TO PACKAGING_ADMIN;
GRANT CREATE TABLE TO PACKAGING_ADMIN;
GRANT CREATE VIEW TO PACKAGING_ADMIN;
GRANT CREATE SEQUENCE TO PACKAGING_ADMIN;
GRANT CREATE PROCEDURE TO PACKAGING_ADMIN;
GRANT CREATE TRIGGER TO PACKAGING_ADMIN;
GRANT CREATE TYPE TO PACKAGING_ADMIN;
GRANT CREATE SYNONYM TO PACKAGING_ADMIN;
```

Verify the account:

```sql
SELECT username, account_status
FROM dba_users
WHERE username = 'PACKAGING_ADMIN';
```

The account should be `OPEN`.

## 6. Connect as PACKAGING\_ADMIN

Switch to the project schema:

```sql
CONNECT PACKAGING_ADMIN@localhost:1521/FREEPDB1
```

When prompted, enter the project schema password configured above:

```text
ChangeMe123
```

Verify:

```sql
SHOW USER;
```

Expected:

```text
USER is "PACKAGING_ADMIN"
```

**Important:** Execute all project schema and seed scripts while connected as `PACKAGING_ADMIN`, not `SYSTEM`.

## 7. Navigate to the Oracle Scripts Folder

Exit SQL\*Plus:

```sql
EXIT
```

In PowerShell, navigate to the project's Oracle scripts directory:

```powershell
Set-Location "C:\Users\Temp kanvi\Desktop\DATABASE - SQL\Packaging_Management_System\database\oracle"
```

If the project is stored elsewhere, replace this path with the actual directory.

List the files:

```powershell
Get-ChildItem
```

The guide expects these scripts:

```text
01_schema.sql
02_constraints.sql
03_sequences.sql
04_indexes.sql
05_object_types.sql
06_spatial.sql
07_json_nosql.sql
08_plsql_procedures.sql
09_functions.sql
10_triggers.sql
11_packages.sql
12_seed_data.sql
13_practical_queries.sql
```

## 8. Run the Database Scripts

Start SQL\*Plus:

```powershell
sqlplus /nolog
```

Connect to the project schema:

```sql
CONNECT PACKAGING_ADMIN@localhost:1521/FREEPDB1
```

Enter the project password when prompted.

Run the scripts in numeric order, waiting for each script to finish:

```sql
@01_schema.sql
@02_constraints.sql
@03_sequences.sql
@04_indexes.sql
@05_object_types.sql
@06_spatial.sql
@07_json_nosql.sql
@08_plsql_procedures.sql
@09_functions.sql
@10_triggers.sql
@11_packages.sql
@12_seed_data.sql
```

The practical query script is optional:

```sql
@13_practical_queries.sql
```

### Important warnings

* Run the scripts against a fresh project schema.
* `01_schema.sql` drops and recreates application tables. Do not run it if you need to preserve existing data.
* `12_seed_data.sql` inserts sample records. Do not run it repeatedly unless the script is designed to prevent duplicates.
* The seed script is expected to insert at least 25 records in each of the 10 core business tables. Verify the counts after it finishes.
* The backend uses `spring.jpa.hibernate.ddl-auto=validate`; Hibernate validates the existing schema and does not create the tables.

## 9. Verify the Tables

List tables in the current schema:

```sql
SELECT table_name
FROM user_tables
ORDER BY table_name;
```

Count the tables:

```sql
SELECT COUNT(*) AS total_tables
FROM user_tables;
```

The project guide expects 10 core business tables. If additional supporting objects or tables exist in the actual schema, inspect the result rather than assuming the count.

Check the row counts in the core tables:

```sql
SELECT 'USERS' AS table_name, COUNT(*) AS record_count FROM USERS
UNION ALL SELECT 'SUPPLIERS', COUNT(*) FROM SUPPLIERS
UNION ALL SELECT 'MATERIALS', COUNT(*) FROM MATERIALS
UNION ALL SELECT 'PRODUCTS', COUNT(*) FROM PRODUCTS
UNION ALL SELECT 'PRODUCT_COMPATIBILITY', COUNT(*) FROM PRODUCT_COMPATIBILITY
UNION ALL SELECT 'BILL_OF_MATERIALS', COUNT(*) FROM BILL_OF_MATERIALS
UNION ALL SELECT 'PURCHASES', COUNT(*) FROM PURCHASES
UNION ALL SELECT 'PURCHASE_ITEMS', COUNT(*) FROM PURCHASE_ITEMS
UNION ALL SELECT 'INVENTORY', COUNT(*) FROM INVENTORY
UNION ALL SELECT 'PRODUCTION', COUNT(*) FROM PRODUCTION
ORDER BY table_name;
```

Confirm that the seed script's expected counts have been inserted.

## 10. Verify the Administrator Account

Inspect the user records:

```sql
SELECT USER_ID, USERNAME, EMAIL, ROLE
FROM USERS;
```

The seeded API login is expected to be:

```text
Username: admin
Password: Admin@123
```

The password should be stored as a BCrypt hash in the database, not as plain text.

## 11. Useful SQL\*Plus Commands

| Command | Purpose |
| ------- | ------- |
| `SHOW USER;` | Shows the current database user |
| `SHOW CON_NAME;` | Shows the current container |
| `DESC USERS;` | Displays the structure of the USERS table |
| `SELECT user_id, full_name, username, email, role FROM USERS;` | Displays user records without password hashes |
| `SELECT * FROM PRODUCTS;` | Displays product records |
| `SELECT * FROM INVENTORY;` | Displays inventory records |
| `COMMIT;` | Saves the current transaction |
| `ROLLBACK;` | Reverses uncommitted changes |
| `CLEAR SCREEN;` | Clears the SQL\*Plus screen |
| `EXIT;` | Exits SQL\*Plus |

`SHOW TABLES` is not a standard SQL\*Plus command. Use `USER_TABLES` to list tables.

Examples:

```sql
DESC USERS;
DESC PRODUCTS;
DESC INVENTORY;
```

Display records:

```sql
SELECT user_id, full_name, username, email, role FROM USERS;
SELECT * FROM SUPPLIERS;
SELECT * FROM PRODUCTS;
SELECT * FROM INVENTORY;
```

Display the first 10 products:

```sql
SELECT *
FROM PRODUCTS
FETCH FIRST 10 ROWS ONLY;
```

The inventory quantity column is `QUANTITY_AVAILABLE`:

```sql
SELECT *
FROM INVENTORY
WHERE QUANTITY_AVAILABLE <= MINIMUM_STOCK;
```

## 12. Start the Spring Boot Backend

Open a **new PowerShell window** and navigate to the backend directory:

```powershell
Set-Location "C:\Users\Temp kanvi\Desktop\DATABASE - SQL\Packaging_Management_System\backend"
```

Check Java and Maven:

```powershell
java -version
mvn -version
```

The project requires Java 21.

Start the backend:

```powershell
.\run-backend.ps1
```

If PowerShell blocks the script due to the execution policy, run this in the same PowerShell window:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
```

Then run:

```powershell
.\run-backend.ps1
```

The script prompts for the Oracle `PACKAGING_ADMIN` password.

The application's JDBC connection must use the **project schema credentials**, not the SYSTEM account:

```text
Database service: FREEPDB1
Database username: PACKAGING_ADMIN
Database password: ChangeMe123
Host: localhost
Port: 1521
Application port: 8081
```

The JDBC URL is expected to be:

```text
jdbc:oracle:thin:@localhost:1521/FREEPDB1
```

Keep the backend terminal open and wait for Spring Boot to report successful startup.

The API base URL is:

```text
http://localhost:8081
```

A 404 response from the root URL does not necessarily mean the backend failed; test the actual API routes in Postman.

## 13. Troubleshooting

### ORA-01017: Invalid username/password

Check the username, password and service name. Connect using the correct account:

```sql
CONNECT SYSTEM@localhost:1521/FREEPDB1
```

or:

```sql
CONNECT PACKAGING_ADMIN@localhost:1521/FREEPDB1
```

Enter the corresponding password when prompted.

### ORA-65096: Invalid common user or role name

You may be connected to the CDB root instead of the `FREEPDB1` pluggable database. Connect directly to the service:

```sql
CONNECT SYSTEM@localhost:1521/FREEPDB1
```

Then create the project user.

### ORA-01920: User name conflicts

The project user may already exist. Check:

```sql
SELECT username
FROM dba_users
WHERE username = 'PACKAGING_ADMIN';
```

If it exists, use `ALTER USER` rather than `CREATE USER`.

### ORA-00942: Table or view does not exist

Check the current schema:

```sql
SHOW USER;
```

It should show `PACKAGING_ADMIN` when you are checking project tables.

List the tables:

```sql
SELECT table_name
FROM user_tables
ORDER BY table_name;
```

### ORA-01950: No privileges on tablespace

Connect as SYSTEM and run:

```sql
ALTER USER PACKAGING_ADMIN
QUOTA UNLIMITED ON USERS;
```

### ORA-01031: Insufficient privileges

Connect as SYSTEM and grant the required schema privileges listed in Section 5.

### Backend cannot connect to Oracle

Check:

1. Oracle Database is running.
2. The listener is running (`lsnrctl status`).
3. The `FREEPDB1` service is available.
4. The JDBC URL is correct.
5. The backend uses `PACKAGING_ADMIN`, not `SYSTEM`.
6. The project schema password is correct.
7. The backend port is `8081`.

## 14. Credential and Data Safety

* Use `PACKAGING_ADMIN` for application tables and API operations.
* Do not use `SYSTEM` as the application's database account.
* Do not commit database passwords or secrets to GitHub.
* Do not run `01_schema.sql` against data you need to keep.
* Do not rerun `12_seed_data.sql` casually; it may insert duplicate sample records.
* Run project scripts only after confirming `SHOW USER;` displays `PACKAGING_ADMIN`.

## Postman API Guide

These are the routes exposed by the current Spring Boot controllers. Every route except login and registration requires a valid Bearer token. The API checks authentication but does not apply role-specific authorization rules.

| Method | Route |
|---|---|
| POST | `/api/auth/register` |
| POST | `/api/auth/login` |
| GET | `/api/users`, `/api/users/{id}` |
| GET | `/api/suppliers`, `/api/materials`, `/api/products` |
| POST | `/api/suppliers`, `/api/materials`, `/api/products` |
| PUT, DELETE | `/api/suppliers/{id}`, `/api/materials/{id}`, `/api/products/{id}` |
| GET, POST | `/api/compatibility` |
| GET | `/api/bom/{productId}`, `/api/bom/{productId}/requirements?quantity=...` |
| POST | `/api/bom` |
| GET | `/api/purchases`, `/api/purchases/{id}` |
| POST | `/api/purchases` |
| GET, POST | `/api/production` |
| POST | `/api/production/{id}/complete` |
| GET | `/api/inventory`, `/api/inventory/low-stock`, `/api/inventory/value`, `/api/inventory/products/{id}` |
| GET | `/api/reports/stock-summary`, `/api/reports/production-summary`, `/api/reports/purchase-summary`, `/api/reports/material-consumption` |

### 1. Start the backend

Open PowerShell and run:

```powershell
Set-Location "C:\Users\Temp kanvi\Desktop\DATABASE - SQL\Packaging_Management_System\backend"
.\run-backend.ps1
```

Enter the Oracle `PACKAGING_ADMIN` password when prompted. The script defaults to `FREEPDB1` and port `8081`. Keep this terminal open and wait for Spring Boot to report that it started successfully. If you use another database or port, update the Postman `baseUrl` to match.

### 2. Configure Postman authentication and variables

Import `postman\Packaging_API.postman_collection.json`. It contains a request for every endpoint listed in this guide. The collection variables start with IDs from a freshly seeded database; update them from GET/POST responses if your IDs differ. You can use the collection variables directly or create a Postman environment with the same names:

| Variable | Initial value |
| -------- | ------------- |
| `baseUrl` | `http://localhost:8081` |
| `token` | empty |
| `userId` | `1` |
| `supplierId` | `1` |
| `materialId` | `2` |
| `productId` | `6` |
| `componentProductId` | `15` |
| `purchaseId` | `1` |
| `productionId` | empty; set by Plan production |
| `deleteSupplierId` | set by the disposable-record request |
| `deleteMaterialId` | set by the disposable-record request |
| `deleteProductId` | set by the disposable-record request |

The Login request saves its returned token to `token`. Set collection authorization to **Bearer Token** with token `{{token}}`. Protected requests inherit this authorization; `/api/auth/register` and `/api/auth/login` use **No Auth**. For JSON requests, choose **Body → raw → JSON**; Postman sends `Content-Type: application/json`. The default product/material/component IDs are chosen so the sample compatibility and BOM POSTs do not duplicate seeded pairs.

### Register and log in

Registration is public in the current backend; it does not need an admin token.

`POST {{baseUrl}}/api/auth/register`

```json
{
  "fullName": "Production Staff Demo",
  "username": "production_staff_demo",
  "email": "production.staff.demo@example.com",
  "password": "DemoPass123!",
  "role": "PRODUCTION_STAFF"
}
```

Usernames must be 3-50 letters, numbers or underscores. Use a new username and email if repeating the test. The allowed roles are `ADMIN`, `MANAGER`, `INVENTORY_STAFF` and `PRODUCTION_STAFF`; omitting `role` defaults to `INVENTORY_STAFF`. Registration is public and accepts a requested role, so do not use it to grant an admin role.

The seeded account is `admin` / `Admin@123`. The password hash in `12_seed_data.sql` is valid for this password. To log in:

`POST {{baseUrl}}/api/auth/login`

```json
{
  "username": "admin",
  "password": "Admin@123"
}
```

The imported collection saves the `token` value from this response automatically; if you create requests manually, copy it into the `token` variable. Login returns `token`, `username` and `role`. A bad username or password returns HTTP 400 with `{"error":"Invalid credentials"}`.

### 3. Find IDs before using dependent requests

Run these GET requests with the bearer token and use the IDs returned by this database. Do not assume IDs are `1`, `6`, etc. if the database was not freshly seeded.

| Request | Find |
| ------- | ---- |
| `GET {{baseUrl}}/api/users` | user ID for production `createdBy` |
| `GET {{baseUrl}}/api/suppliers` | supplier ID |
| `GET {{baseUrl}}/api/materials` | material ID |
| `GET {{baseUrl}}/api/products` | product ID |

For example, use the seeded products `BOT-500-28` (500ml bottle) and `CAP-28-WHT` (cap), and the seeded material `MAT-PET-001` (PET resin). The seed script also inserts BOM and compatibility examples for some products; do not POST the same product/material or product pair again because the database enforces uniqueness. On a freshly seeded database, the collection defaults (`productId=6`, `materialId=2`, `componentProductId=15`) are new pairs.

### 4. Users

These are the only user-management routes besides authentication:

* `GET {{baseUrl}}/api/users`
* `GET {{baseUrl}}/api/users/{{userId}}`

There is no separate API endpoint for updating or deleting users. Use the ID returned by registration or `GET /api/users`.

### 5. Suppliers

* `GET {{baseUrl}}/api/suppliers`
* `POST {{baseUrl}}/api/suppliers`
* `PUT {{baseUrl}}/api/suppliers/{{supplierId}}`
* `DELETE {{baseUrl}}/api/suppliers/{{supplierId}}`

Use this body for POST and PUT; change the email/name to make a new disposable record when testing POST:

```json
{
  "supplierName": "Postman Demo Supplier",
  "contactPerson": "Test Contact",
  "phone": "+1-555-010-1234",
  "email": "postman.supplier.demo@example.com",
  "address": "Demo address",
  "status": "ACTIVE"
}
```

Save the returned `id` as `supplierId`. Delete only the disposable supplier created for this test and only after removing any material that references it.

### 6. Materials

* `GET {{baseUrl}}/api/materials`
* `POST {{baseUrl}}/api/materials`
* `PUT {{baseUrl}}/api/materials/{{materialId}}`
* `DELETE {{baseUrl}}/api/materials/{{materialId}}`

The material's supplier is an entity reference named `supplier`, not a `supplierId` field. Set its nested `id` to a real supplier ID, or use `null`:

```json
{
  "materialName": "Postman Demo PET Resin",
  "materialCode": "MAT-POSTMAN-DEMO",
  "materialType": "PET",
  "unit": "KG",
  "unitCost": 95.5,
  "supplier": {
    "id": {{supplierId}}
  },
  "status": "ACTIVE"
}
```

Allowed units are `KG`, `GRAM`, `LITER`, `ML`, `PIECE`, `METER`, `CM`, `MM` and `TON`. Material codes must be unique. Save the returned `id` as `materialId`.

### 7. Products

* `GET {{baseUrl}}/api/products`
* `POST {{baseUrl}}/api/products`
* `PUT {{baseUrl}}/api/products/{{productId}}`
* `DELETE {{baseUrl}}/api/products/{{productId}}`

Use this body for POST and PUT. Product type must be `PREFORM`, `BOTTLE`, `JAR`, `CAP` or `LID`; product codes must be unique.

```json
{
  "productCode": "BOT-POSTMAN-DEMO",
  "productName": "Postman Demo 500ml Bottle",
  "productType": "BOTTLE",
  "material": "PET",
  "weightG": 25,
  "capacityMl": 500,
  "heightMm": 210,
  "diameterMm": 65,
  "neckFinish": "28mm",
  "unitCost": 4.5,
  "status": "ACTIVE"
}
```

Save the returned `id` as `productId`. Create a separate cap or lid product if you want to test compatibility with disposable records.

### 8. Product compatibility

* `GET {{baseUrl}}/api/compatibility`
* `POST {{baseUrl}}/api/compatibility`

The API expects nested `container` and `component` product references, not `containerProductId` and `componentProductId`. Use distinct product IDs that are not already paired:

```json
{
  "container": {
    "id": {{productId}}
  },
  "component": {
    "id": {{componentProductId}}
  },
  "compatibilityType": "CAP_FIT",
  "notes": "Postman compatibility test"
}
```

Allowed compatibility types are `CAP_FIT`, `LID_FIT` and `PREFORM_FIT`. Set `componentProductId` to the ID of an existing cap, lid or preform as appropriate. The same container/component pair can only be added once.

### 9. Bill of materials (BOM)

* `GET {{baseUrl}}/api/bom/{{productId}}`
* `POST {{baseUrl}}/api/bom`
* `GET {{baseUrl}}/api/bom/{{productId}}/requirements?quantity=100`

The POST body uses nested `product` and `material` references. Use a product/material pair not already present in the BOM:

```json
{
  "product": {
    "id": {{productId}}
  },
  "material": {
    "id": {{materialId}}
  },
  "quantityRequired": 0.025,
  "unit": "KG",
  "wastagePercentage": 3
}
```

`quantityRequired` must be positive, the unit must be allowed, and wastage must be from 0 to 100. The requirements endpoint calculates quantity multiplied by the requested production quantity and wastage. Its `quantity` query parameter defaults to `1`.

### 10. Purchases and inventory

Purchase endpoints:

* `GET {{baseUrl}}/api/purchases`
* `GET {{baseUrl}}/api/purchases/{{purchaseId}}`
* `POST {{baseUrl}}/api/purchases`

The POST body uses `supplierId`, `materialId` and/or `productId` as shown. Each item must have **exactly one** of `materialId` or `productId`. Quantity must be positive, unit price must be non-negative, and `purchaseNumber` must be unique.

```json
{
  "supplierId": {{supplierId}},
  "purchaseNumber": "PO-POSTMAN-DEMO-001",
  "purchaseDate": "2026-12-06",
  "remarks": "Postman purchase test",
  "items": [
    {
      "materialId": {{materialId}},
      "productId": null,
      "quantity": 100,
      "unitPrice": 95.5
    }
  ]
}
```

Creating a purchase marks it `COMPLETED`, calculates its total from item quantity and unit price, and adds each item quantity to the corresponding material or product inventory. Purchase item quantities must be positive and each item must specify exactly one of `materialId` or `productId`.

Inventory is read-only through this API:

* `GET {{baseUrl}}/api/inventory`
* `GET {{baseUrl}}/api/inventory/low-stock`
* `GET {{baseUrl}}/api/inventory/value`
* `GET {{baseUrl}}/api/inventory/products/{{productId}}`

There is no direct inventory POST/PUT endpoint. Purchases add stock; completing production consumes BOM materials and adds finished-product stock. The product inventory endpoint requires an inventory row for that product; use a seeded product with inventory or complete production first.

### 11. Production

Production endpoints:

* `GET {{baseUrl}}/api/production`
* `POST {{baseUrl}}/api/production`
* `POST {{baseUrl}}/api/production/{{productionId}}/complete`

Plan a production run using an existing product and user:

```json
{
  "productId": {{productId}},
  "quantityPlanned": 10,
  "productionDate": "2026-12-06",
  "remarks": "Postman production test",
  "createdBy": {{userId}}
}
```

Save the returned production `id` as `productionId`. Complete it once:

```json
{
  "quantityProduced": 10,
  "quantityRejected": 0,
  "remarks": "Postman production test completed"
}
```

For each BOM row on the product, completion needs enough corresponding material inventory for the produced quantity plus wastage; it deducts that amount and adds `quantityProduced` to finished-product inventory. The controller does not require a BOM, so choose a product with BOM rows to demonstrate material consumption. `quantityProduced + quantityRejected` must not exceed 110% of the planned amount. Completion changes the status to `COMPLETED`; do not repeat the same completion request.

### 12. Reports

All report requests are GET requests and require the bearer token. They return raw result arrays rather than named-field report DTOs; material consumption includes completed production only:

* `GET {{baseUrl}}/api/reports/stock-summary`
* `GET {{baseUrl}}/api/reports/production-summary`
* `GET {{baseUrl}}/api/reports/purchase-summary`
* `GET {{baseUrl}}/api/reports/material-consumption`

Run them after creating purchases and completing production to see the updated results.

### 13. Test the DELETE endpoints safely

Delete requests are available only for suppliers, materials and products. Test them last using disposable records that are not referenced by any other record:

1. Finish the normal purchase and production workflow first.
2. Run the collection folder **Prepare disposable records (run last before DELETE)**. It creates a new supplier, a material linked only to that supplier, and an unreferenced product; the requests save their IDs to the delete variables.
3. Run **DELETE - disposable records only**. It deletes the material and product before the supplier. Do not link these disposable records to purchases, BOM, compatibility or production.

There are no DELETE endpoints for purchases, purchase items, BOM, compatibility, inventory or production. The API also does not provide POST/PUT/DELETE for users.

### 14. Troubleshooting

* **401/403 on protected endpoints:** log in again and set the fresh response token in the active Postman environment. Check that protected requests inherit the collection's Bearer Token authorization.
* **403 on `/api/auth/register` or `/api/auth/login`:** these routes are public in this backend and need **No Auth**. The checked-in security configuration permits `/api/auth/**`. A 403 there indicates the request is reaching a different/stale backend or another security layer; confirm `baseUrl`, restart this project's backend and inspect its startup/terminal output. Do not add an admin token to registration as a workaround.
* **400 or database constraint errors:** check unique username/email/code/number values, enum values, required IDs, nested entity JSON shape and allowed units.
* **Not found or invalid reference:** use an ID returned by a GET or POST request and verify that the referenced row exists. Some missing-resource errors return 404, but not every controller exception has a dedicated status mapping.
* **Duplicate key / unique constraint:** choose a new username, email, material/product code, purchase number or unique BOM/compatibility pair.
* **Database connection or schema errors at startup:** verify Oracle is running, `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, and that scripts `01`-`12` were run in order.
* **Do not repeat state-changing requests casually:** purchase and production-completion requests update inventory.

## 15. Role permissions and restrictions

The intended application roles are `ADMIN`, `INVENTORY_MANAGER` and `PACKAGING_MANAGER`. This is the recommended access matrix for those roles:

| Area | Admin | Inventory Manager | Packaging Manager |
|---|---|---|---|
| Users | View users; administer the system. User create/update/delete routes are not currently exposed. | No user access required. | No user access required. |
| Suppliers and supplier locations | View, create, update and delete suppliers; add spatial supplier locations. | View and manage suppliers; add spatial supplier locations. | Read suppliers and supplier locations only. |
| Materials | View, create, update and delete materials. | View and manage materials. | Read materials for BOM and production planning. |
| Products and compatibility | View and manage products; view and add compatibility records. | Read products and compatibility records for inventory/purchasing. | View and manage products; view and add compatibility records. |
| Bill of materials | View and add BOM records. | Read BOMs and material requirements. | View and add BOM records. |
| Purchases | View and create purchases. | View and create purchases. | Read purchases only. |
| Inventory | View stock, low-stock items, valuation and product inventory. Inventory changes occur through purchases or production completion, not direct inventory endpoints. | View stock, low-stock items, valuation and product inventory; stock is changed through purchases. | View stock, low-stock items, valuation and product inventory; production completion consumes material stock and adds finished-product stock. |
| Production | View, plan and complete production runs. | Read production records only. | View, plan and complete production runs. |
| Reports | View all reports. | View stock and purchase reports. | View production and material-consumption reports. |
| Spatial and PL/SQL demos | Use all demo endpoints, including adding supplier locations. | Read spatial/PLSQL results and add supplier locations. | Read spatial/PLSQL results; cannot add supplier locations. |

### Endpoint scope and restrictions

- **Admin:** may use every protected endpoint listed in this guide. The API currently has no user create, update or delete endpoint, and no purchase, inventory, BOM, compatibility or production delete endpoint.
- **Inventory Manager:** may use supplier/material CRUD, `POST /api/spatial/locations`, purchase reads/creation, inventory reads, stock/purchase reports, and read-only production, catalog, BOM, spatial and PL/SQL endpoints. Must not create or alter products/BOM/compatibility, plan or complete production, or access user endpoints.
- **Packaging Manager:** may use product CRUD, compatibility and BOM reads/creation, production reads/planning/completion, inventory reads, production/material-consumption reports, and read-only supplier/material/purchase/spatial/PLSQL endpoints. Must not modify suppliers/materials, add spatial supplier locations, create purchases, or access user endpoints.
- Both manager roles are read-only for inventory endpoints: there is no direct inventory write endpoint. Purchases increase stock and completing production changes material and finished-product stock.

**Important current implementation note:** this matrix describes the requested policy; role-specific authorization is not enforced by the current backend. `SecurityConfig` requires authentication for protected routes but does not check roles, so any authenticated user can currently call them. The current schema and registration use `ADMIN`, `MANAGER`, `INVENTORY_STAFF` and `PRODUCTION_STAFF`, rather than the three role names above; public registration also accepts a requested role. Align the role values, restrict role assignment during registration, and add route-level authorization before treating this matrix as enforced access control.