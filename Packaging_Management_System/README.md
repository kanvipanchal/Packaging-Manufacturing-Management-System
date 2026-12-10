# Packaging Manufacturing & Management System

A Java 21/Spring Boot 3 project for managing packaging manufacturing, suppliers, materials, inventory, BOMs, purchases, compatibility and production.

## Project layout

* `backend/` \- Spring Boot REST API
* `database/oracle/` \- Oracle schema and demonstrations
* `database/mysql/` \- MySQL academic demonstration
* `docs/` \- Design and operational documentation
* `postman/` \- API collection

This project has exactly 10 main relational business tables. Spatial, JSON, audit and object-relational demonstrations use supporting structures.
The Oracle seed script provides at least 25 records in each of the 10 main tables. The MySQL demo seed data also provides at least 25 records in each of its three tables.

## Oracle setup

Run SQL\*Plus as a privileged Oracle account:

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

* `/api/auth/login`, `/api/auth/register`
* `/api/users`, `/api/users/{id}`
* `/api/suppliers`
* `/api/materials`
* `/api/products`
* `/api/compatibility`
* `/api/bom/{productId}`
* `/api/purchases`
* `/api/inventory`
* `/api/production`
* `/api/reports/*`

CREATE OR REPLACE FUNCTION get\_material\_cost\_for\_production (
p\_product\_id IN NUMBER,
p\_quantity IN NUMBER
) RETURN NUMBER IS
v\_total\_cost NUMBER(14,2) := 0;
BEGIN
IF p\_quantity <= 0 THEN
RETURN 0;
END IF;

```
SELECT COALESCE(SUM(
    b.quantity_required * p_quantity * (1 + b.wastage_percentage / 100) * m.unit_cost
), 0)
INTO v_total_cost
FROM BILL_OF_MATERIALS b
JOIN MATERIALS m ON b.material_id = m.material_id
WHERE b.product_id = p_product_id;

RETURN v_total_cost;
```

EXCEPTION
WHEN OTHERS THEN
RETURN 0;
END;
/

## MongoDB mirror and Customers CRUD (Oracle + MongoDB)

The backend now uses Oracle as the relational system of record and mirrors entity saves/updates/deletes to MongoDB collections. MongoDB Compass is a GUI client: it connects to the MongoDB server configured below; it is not itself the database server.

### 1\. Configure MongoDB

1. Install and start MongoDB Community Server locally, or use a MongoDB Atlas connection string.
2. Open MongoDB Compass and connect using `mongodb://localhost:27017`.
3. The application database is `packaging_management`.

Backend defaults are in `backend/src/main/resources/application.properties`:

* `MONGODB_URI=mongodb://localhost:27017/packaging_management`
* `MONGODB_DATABASE=packaging_management`

For Atlas, set `MONGODB_URI` to your Atlas connection string before starting Spring Boot. Do not commit credentials.

### 2\. Create the Oracle Customers table

Run `database/oracle/14_customers.sql` once in the same Oracle schema configured by `DB_URL` and `DB_USERNAME`. The project uses `spring.jpa.hibernate.ddl-auto=validate`, so the application will not create this table automatically.

### 3\. Start the backend

Set the Oracle and MongoDB environment variables, then start the backend from the `backend` directory:
`mvn spring-boot:run`

### 4\. Customers CRUD

Open the application, sign in, and select **Customers (SQL + NoSQL)**. Create, view, update, and delete customer records there. Oracle rows are stored in `CUSTOMERS`; mirrored MongoDB documents appear in the `customers` collection with the same numeric Oracle ID as `_id`.

### 5\. Inspect MongoDB

Use **NoSQL Data (MongoDB)** in the application to inspect mirrored collections, or refresh the database in MongoDB Compass. Existing entity collections are named `users`, `suppliers`, `materials`, `products`, `inventory`, `purchases`, `purchaseItems`, `production`, `billOfMaterials`, and `productCompatibility`.

Note: Oracle and MongoDB are separate database servers and do not share a distributed transaction. This implementation mirrors successful repository saves/updates and deletes; if MongoDB is unavailable, a mirror write can fail even though Oracle may already have committed. For production-grade guaranteed consistency, use a transactional outbox and retry worker.

## Sample database records — at least 25 per table

After creating the schema and running the existing seed file, run `database/oracle/14_customers.sql` to create the CUSTOMERS table, then run `database/oracle/15_seed_all_tables_25.sql`.

The existing `12_seed_data.sql` tops up the 10 core business tables (USERS, SUPPLIERS, MATERIALS, PRODUCTS, PRODUCT\_COMPATIBILITY, BILL\_OF\_MATERIALS, PURCHASES, PURCHASE\_ITEMS, INVENTORY, PRODUCTION) to at least 25 records. The new `15_seed_all_tables_25.sql` adds sample records until the Customers, Spatial, JSON, Object-Relational, and Audit tables also contain at least 25 records. It covers CUSTOMERS, SUPPLIER\_LOCATIONS, FACILITY\_LOCATIONS, PRODUCT\_JSON\_SPECS, MATERIAL\_JSON\_PROPERTIES, PACKAGING\_SPECS\_OBJ, MATERIAL\_PROPERTIES\_OBJ, PRODUCT\_SPECIFICATIONS, PREFORM\_SPECIFICATIONS, BOTTLE\_SPECIFICATIONS, PRODUCTION\_AUDIT, and INVENTORY\_AUDIT. It does not drop or delete existing data. The script ends with a row-count report.

Run SQL scripts in SQL\*Plus from the project root with `@database/oracle/15_seed_all_tables_25.sql`, or use the full path to the file. Run the script under the same Oracle schema that owns the project tables.

Important: Direct SQL inserts into Oracle do not pass through the Spring Boot repository layer, so they are not automatically mirrored to MongoDB by the application's repository synchronization. MongoDB mirroring is triggered by application CRUD operations.

# MONGO COMMANDS

Find / Read Operations

// Find all customers
db.customers.find()

// Find by \_id (numeric Long)
db.customers.find({ \_id: NumberLong(1) })

// Find by customerName (case-insensitive)
db.customers.find({ customerName: { $regex: "Acme", $options: "i" } })

// Find by email
db.customers.find({ email: "john@example.com" })

// Find by city and state
db.customers.find({ city: "New York", state: "NY" })

// Find customers with specific customerType
db.customers.find({ customerType: "WHOLESALE" })

// Find active customers only
db.customers.find({ status: "ACTIVE" })

// Pagination: skip 10, limit 20
db.customers.find().skip(10).limit(20)

// Sort by customerName ascending
db.customers.find().sort({ customerName: 1 })

// Select only specific fields (projection)
db.customers.find({}, { customerName: 1, email: 1, city: 1, \_id: 0 })

// Count total customers
db.customers.countDocuments()

// Count with filter
db.customers.countDocuments({ status: "ACTIVE" })

// Find with multiple conditions (AND)
db.customers.find({
status: "ACTIVE",
customerType: "RETAIL"
})

// Find with OR condition
db.customers.find({
$or: [
{ city: "New York" },
{ city: "Los Angeles" }
]
})

// Find customers created after a date (if you have createdAt field)
db.customers.find({ syncedAt: { $gt: ISODate("2024-01-01") } })

Create / Insert Operations

// Insert single customer (numeric \_id matching Oracle PK)
db.customers.insertOne({
\_id: NumberLong(101),
customerName: "Acme Corp",
companyName: "Acme Corporation",
phone: "+1-555-0123",
email: "contact@acme.com",
address: "123 Main St",
city: "New York",
state: "NY",
customerType: "WHOLESALE",
status: "ACTIVE",
oracleEntity: "Customer",
syncedAt: new Date()
})

// Insert multiple customers
db.customers.insertMany([
{
\_id: NumberLong(102),
customerName: "Beta LLC",
companyName: "Beta Limited",
phone: "+1-555-0456",
email: "info@beta.com",
address: "456 Oak Ave",
city: "Los Angeles",
state: "CA",
customerType: "RETAIL",
status: "ACTIVE",
oracleEntity: "Customer",
syncedAt: new Date()
},
{
\_id: NumberLong(103),
customerName: "Gamma Inc",
companyName: "Gamma Incorporated",
phone: "+1-555-0789",
email: "sales@gamma.com",
address: "789 Pine Rd",
city: "Chicago",
state: "IL",
customerType: "DISTRIBUTOR",
status: "ACTIVE",
oracleEntity: "Customer",
syncedAt: new Date()
}
])

Update Operations

// Update by \_id (single field)
db.customers.updateOne(
{ \_id: NumberLong(1) },
{ $set: { phone: "+1-555-9999" } }
)

// Update multiple fields
db.customers.updateOne(
{ \_id: NumberLong(1) },
{
$set: {
customerName: "Acme Corporation Updated",
email: "newcontact@acme.com",
city: "Boston",
state: "MA",
syncedAt: new Date()
}
}
)

// Update status to INACTIVE
db.customers.updateOne(
{ \_id: NumberLong(1) },
{ $set: { status: "INACTIVE", syncedAt: new Date() } }
)

// Update many - set all RETAIL to WHOLESALE
db.customers.updateMany(
{ customerType: "RETAIL" },
{ $set: { customerType: "WHOLESALE", syncedAt: new Date() } }
)

// Upsert (insert if not exists, update if exists)
db.customers.replaceOne(
{ \_id: NumberLong(200) },
{
\_id: NumberLong(200),
customerName: "New Customer",
companyName: "New Corp",
phone: "+1-555-0000",
email: "new@corp.com",
address: "100 New St",
city: "Seattle",
state: "WA",
customerType: "RETAIL",
status: "ACTIVE",
oracleEntity: "Customer",
syncedAt: new Date()
},
{ upsert: true }
)

// Increment a numeric field (if you had orderCount, etc.)
db.customers.updateOne(
{ \_id: NumberLong(1) },
{ $inc: { orderCount: 1 } }
)

Delete Operations

// Delete by \_id
db.customers.deleteOne({ \_id: NumberLong(1) })

// Delete by customerName
db.customers.deleteOne({ customerName: "Old Customer" })

// Delete many inactive customers
db.customers.deleteMany({ status: "INACTIVE" })

// Delete all customers (use with caution!)
db.customers.deleteMany({})

Aggregation Examples

// Group by customerType and count
db.customers.aggregate([
{ $group: { \_id: "$customerType", count: { $sum: 1 } } }
])

// Group by city and count
db.customers.aggregate([
{ $group: { \_id: "$city", count: { $sum: 1 } } },
{ $sort: { count: -1 } }
])

// Find customers with their order count (if you had an orders field)
db.customers.aggregate([
{ $lookup: {
from: "purchases",
localField: "\_id",
foreignField: "customerId",
as: "orders"
}},
{ $addFields: { orderCount: { $size: "$orders" } } },
{ $project: { customerName: 1, city: 1, orderCount: 1 } },
{ $sort: { orderCount: -1 } }
])

// Text search (requires text index first)
db.customers.createIndex({ customerName: "text", companyName: "text", email: "text" })
db.customers.find({ $text: { $search: "Acme" } })

Spring Data MongoDB (Java) Equivalents

// In your Spring service/controller:
@Autowired MongoTemplate mongo;

// Find all
List all = mongo.findAll(Document.class, "customers");

// Find by ID
Document customer = mongo.findById(1L, Document.class, "customers");

// Find with query
Query query = Query.query(Criteria.where("status").is("ACTIVE"));
List active = mongo.find(query, Document.class, "customers");

// Insert
Document doc = new Document("\_id", 101L)
.append("customerName", "Acme")
.append("email", "a@b.com")
.append("oracleEntity", "Customer")
.append("syncedAt", new Date());
mongo.insert(doc, "customers");

// Update
mongo.updateFirst(
Query.query(Criteria.where("\_id").is(1L)),
Update.update("phone", "+1-555-9999").set("syncedAt", new Date()),
"customers"
);

// Delete
mongo.remove(Query.query(Criteria.where("\_id").is(1L)), "customers");

<br>
<br>
File location: C:\\Users\\Temp kanvi\\Desktop\\DATABASE - SQL\\Packaging\_Management\_System\\database\\oracle\\05\_object\_types.sql
New function added (lines 211-212 and 256-273):
\- Member function: calculate\_material\_cost\(p\_density\_g\_cm3 NUMBER DEFAULT 1\.38\) RETURN NUMBER
\- Added to: bottle\_spec\_t object type \(which extends packaging\_spec\_t\)
\- Purpose: Calculates the material cost for a bottle based on its weight and material density\. The default density is 1\.38 g/cm³ \(PET\)\, but can be overridden for other materials like HDPE \(0\.95\)\, PP \(0\.90\)\, Glass \(2\.5\)\, etc\.
\- Uses inheritance: Accesses weight\_g and unit\_cost from the parent packaging\_spec\_t type
This demonstrates OOPL/SQL concepts:
\- Inheritance \- bottle\_spec\_t UNDER packaging\_spec\_t
\- Encapsulation \- Data \(weight\_g\, unit\_cost\) and behavior \(calculate\_material\_cost\) together
\- Polymorphism \- Can be called on any bottle\_spec\_t instance
\- Default parameter \- Optional density parameter with PET as default