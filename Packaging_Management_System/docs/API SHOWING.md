# Packaging Management System API - Postman Test Guide

This guide follows the current Spring Boot controllers and Oracle schema. Use the requests in order so that referenced suppliers, materials, products and users already exist.

**Base URL:** `http://localhost:8081`  
**Backend:** Java 21, Spring Boot  
**Database:** Oracle (`FREEPDB1` by default)

## 1. Prepare Oracle

1. Start Oracle and make sure the application schema/user `PACKAGING_ADMIN` exists.
2. Connect to that schema in SQL*Plus.
3. From the `database\oracle` directory, run scripts `01_schema.sql` through `12_seed_data.sql` in numeric order. The seed script creates at least 25 records in each of the 10 core business tables, including suppliers, materials, products, inventory and an admin user. Run it only once after creating the schema.
4. `01_schema.sql` drops and recreates the application's tables. **Do not run it against data you need to keep.**
5. `13_practical_queries.sql` is optional SQL practice; it is not needed to start or test the API.

For example, from SQL*Plus with the current directory set to `database\oracle`:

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

The backend uses `spring.jpa.hibernate.ddl-auto=validate`; it checks the schema but does not create it.

After running `12_seed_data.sql`, the script prints a count for each core table. Confirm that every count is at least 25 before starting the API. IDs in an existing database may differ from the examples below, so use the GET requests to find actual IDs.

Run these scripts only for a fresh database. If you already have project data, do not rerun `01_schema.sql` or `12_seed_data.sql`: the first drops the tables and the second inserts duplicate sample rows. The corrected admin hash in `12_seed_data.sql` does not update an existing `admin` row; for an existing database, either register a new staff user and log in with it, or update the seeded admin password deliberately.

## 2. Start the backend

Open PowerShell and run:

```powershell
Set-Location "C:\Users\Temp kanvi\Desktop\DATABASE - SQL\Packaging_Management_System\backend"
.\run-backend.ps1
```

Enter the Oracle password when prompted. The script defaults to `FREEPDB1` and port `8081`. Keep this terminal open and wait for Spring Boot to report that it started successfully. If you use another database or port, update the Postman `baseUrl` to match.

## 3. Configure Postman authentication and variables

Import `postman\Packaging_API.postman_collection.json`. It contains a request for every endpoint listed in this guide. The collection variables start with IDs from a freshly seeded database; update them from GET/POST responses if your IDs differ. You can use the collection variables directly or create a Postman environment with the same names:

| Variable | Initial value |
|---|---|
| `baseUrl` | `http://localhost:8081` |
| `token` | empty |
| `userId` | `1` |
| `supplierId` | `1` |
| `materialId` | `1` |
| `productId` | `6` |
| `componentProductId` | `14` |
| `purchaseId` | `1` |
| `productionId` | `1` |
| `deleteSupplierId` | set to a disposable supplier ID before DELETE |
| `deleteMaterialId` | set to a disposable material ID before DELETE |
| `deleteProductId` | set to a disposable product ID before DELETE |

The Login request saves its returned token to `token`. Set collection authorization to **Bearer Token** with token `{{token}}`. Protected requests inherit this authorization; `/api/auth/register` and `/api/auth/login` use **No Auth**. For JSON requests, choose **Body → raw → JSON**; Postman should send `Content-Type: application/json`.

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

Usernames must be 3-50 letters, numbers or underscores. Use a new username and email if repeating the test. The allowed roles are `ADMIN`, `MANAGER`, `INVENTORY_STAFF` and `PRODUCTION_STAFF`. Do not use this public endpoint to grant an admin role.

The seeded account is `admin` / `Admin@123`. The password hash in `12_seed_data.sql` is valid for this password. To log in:

`POST {{baseUrl}}/api/auth/login`

```json
{
  "username": "admin",
  "password": "Admin@123"
}
```

The imported collection saves the `token` value from this response automatically; if you create requests manually, copy it into the `token` variable. Login returns `token`, `username` and `role`. A bad username or password returns HTTP 400 with `{"error":"Invalid credentials"}`.

## 4. Find IDs before using dependent requests

Run these GET requests with the bearer token and use the IDs returned by this database. Do not assume IDs are `1`, `6`, etc. if the database was not freshly seeded.

| Request | Find |
|---|---|
| `GET {{baseUrl}}/api/users` | user ID for production `createdBy` |
| `GET {{baseUrl}}/api/suppliers` | supplier ID |
| `GET {{baseUrl}}/api/materials` | material ID |
| `GET {{baseUrl}}/api/products` | product ID |

For example, use the seeded products `BOT-500-28` (500ml bottle) and `CAP-28-WHT` (cap), and the seeded material `MAT-PET-001` (PET resin). The seed script also inserts BOM and compatibility examples for some products; do not POST the same product/material or product pair again because the database enforces uniqueness.

## 5. Users

These are the only user-management routes besides authentication:

- `GET {{baseUrl}}/api/users`
- `GET {{baseUrl}}/api/users/{{userId}}`

There is no separate API endpoint for updating or deleting users. Use the ID returned by registration or `GET /api/users`.

## 6. Suppliers

- `GET {{baseUrl}}/api/suppliers`
- `POST {{baseUrl}}/api/suppliers`
- `PUT {{baseUrl}}/api/suppliers/{{supplierId}}`
- `DELETE {{baseUrl}}/api/suppliers/{{supplierId}}`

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

## 7. Materials

- `GET {{baseUrl}}/api/materials`
- `POST {{baseUrl}}/api/materials`
- `PUT {{baseUrl}}/api/materials/{{materialId}}`
- `DELETE {{baseUrl}}/api/materials/{{materialId}}`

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

## 8. Products

- `GET {{baseUrl}}/api/products`
- `POST {{baseUrl}}/api/products`
- `PUT {{baseUrl}}/api/products/{{productId}}`
- `DELETE {{baseUrl}}/api/products/{{productId}}`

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

## 9. Product compatibility

- `GET {{baseUrl}}/api/compatibility`
- `POST {{baseUrl}}/api/compatibility`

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

## 10. Bill of materials (BOM)

- `GET {{baseUrl}}/api/bom/{{productId}}`
- `POST {{baseUrl}}/api/bom`
- `GET {{baseUrl}}/api/bom/{{productId}}/requirements?quantity=100`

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

`quantityRequired` must be positive, the unit must be allowed, and wastage must be from 0 to 100. The requirements endpoint calculates quantity multiplied by the requested production quantity and wastage.

## 11. Purchases and inventory

Purchase endpoints:

- `GET {{baseUrl}}/api/purchases`
- `GET {{baseUrl}}/api/purchases/{{purchaseId}}`
- `POST {{baseUrl}}/api/purchases`

The POST body uses `supplierId`, `materialId` and/or `productId` as shown. Each item must have **exactly one** of `materialId` or `productId`. Use a unique `purchaseNumber` each time.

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

Creating a purchase marks it `COMPLETED`, calculates its total, and adds item quantities to inventory.

Inventory is read-only through this API:

- `GET {{baseUrl}}/api/inventory`
- `GET {{baseUrl}}/api/inventory/low-stock`
- `GET {{baseUrl}}/api/inventory/value`
- `GET {{baseUrl}}/api/inventory/products/{{productId}}`

There is no direct inventory POST/PUT endpoint. Purchases add stock; completing production consumes BOM materials and adds finished-product stock. The product inventory endpoint requires an inventory row for that product; use a seeded product with inventory or complete production first.

## 12. Production

Production endpoints:

- `GET {{baseUrl}}/api/production`
- `POST {{baseUrl}}/api/production`
- `POST {{baseUrl}}/api/production/{{productionId}}/complete`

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

The product must have a BOM and enough material inventory for the produced quantity plus wastage. The API deducts that material and adds `quantityProduced` to finished-product inventory. Completion changes the status to `COMPLETED`; do not repeat the same completion request.

## 13. Reports

All report requests are GET requests and require the bearer token:

- `GET {{baseUrl}}/api/reports/stock-summary`
- `GET {{baseUrl}}/api/reports/production-summary`
- `GET {{baseUrl}}/api/reports/purchase-summary`
- `GET {{baseUrl}}/api/reports/material-consumption`

Run them after creating purchases and completing production to see the updated results.

## 14. Test the DELETE endpoints safely

Delete requests are available only for suppliers, materials and products. Test them last using disposable records that are not referenced by any other record:

1. Create a disposable supplier, material and product using unique names/codes. Do not reference the disposable material/product from purchases, BOM, compatibility, production or inventory.
2. Update each disposable record with its PUT endpoint.
3. Set `deleteMaterialId`, `deleteProductId` and `deleteSupplierId` to those disposable IDs.
4. Run the DELETE requests in the collection. Keep these records separate from the supplier/material/product used for the purchase and production workflow.

There are no DELETE endpoints for purchases, purchase items, BOM, compatibility, inventory or production. The API also does not provide POST/PUT/DELETE for users.

## 15. Troubleshooting

- **401/403 on protected endpoints:** log in again and set the fresh response token in the active Postman environment. Check that protected requests inherit the collection's Bearer Token authorization.
- **403 on `/api/auth/register` or `/api/auth/login`:** these routes are public in this backend and need **No Auth**. The checked-in security configuration permits `/api/auth/**`. A 403 there indicates the request is reaching a different/stale backend or another security layer; confirm `baseUrl`, restart this project's backend and inspect its startup/terminal output. Do not add an admin token to registration as a workaround.
- **400 or database constraint errors:** check unique username/email/code/number values, enum values, required IDs, nested entity JSON shape and allowed units.
- **404/not found:** use an ID returned by a GET or POST request; verify the referenced row exists.
- **Duplicate key / unique constraint:** choose a new username, email, material/product code, purchase number or unique BOM/compatibility pair.
- **Database connection or schema errors at startup:** verify Oracle is running, `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`, and that scripts `01`-`12` were run in order.
- **Do not repeat state-changing requests casually:** purchase and production-completion requests update inventory.
