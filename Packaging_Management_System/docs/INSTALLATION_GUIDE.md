# Installation Guide

## Requirements

- Java 21
- Maven 3.9+
- Oracle Database 26ai or compatible Oracle Free PDB
- SQL*Plus
- Optional: MySQL for the academic demo

## Oracle

1. Start Oracle Listener.
2. Open SQL*Plus and create the `PACKAGING_ADMIN` application schema/user.
3. Execute every script in `database/oracle/` by numeric filename order.
4. Do not execute the MySQL demonstration against Oracle.

Example:

```sql
sqlplus PACKAGING_ADMIN/ChangeMe123@localhost:1521/FREEPDB1
@01_schema.sql
@02_constraints.sql
...
```

`Hibernate ddl-auto=validate` means SQL scripts create the schema and Hibernate validates it.

## MySQL demonstration

```sql
mysql -u root -p < database/mysql/mysql_demo.sql
```

## Verification

```sql
SELECT COUNT(*) FROM user_tables
WHERE table_name IN ('USERS','SUPPLIERS','MATERIALS','PRODUCTS','PRODUCT_COMPATIBILITY',
'BILL_OF_MATERIALS','PURCHASES','PURCHASE_ITEMS','INVENTORY','PRODUCTION');

SELECT table_name FROM user_tables ORDER BY table_name;
```
