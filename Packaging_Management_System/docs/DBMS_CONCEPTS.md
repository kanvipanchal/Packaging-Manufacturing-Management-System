# DBMS Concepts Demonstration

## Relational database

The application uses 10 normalized Oracle tables with primary keys, foreign keys, unique constraints and check constraints.

## ODBMS/Object-Relational Database

`05_object_types.sql` declares `packaging_spec_t` and specialized preform, bottle, jar, cap and lid object types. Constructors and member methods demonstrate object attributes, behavior and inheritance.

## Spatial database

`06_spatial.sql` stores supplier and facility points as `SDO_GEOMETRY`, registers spatial metadata and creates spatial indexes. `SDO_GEOM.SDO_DISTANCE`, `SDO_WITHIN_DISTANCE` and `SDO_NN` demonstrate proximity analysis.

## NoSQL/JSON

`07_json_nosql.sql` stores additional specifications as Oracle native JSON documents. Oracle JSON functions demonstrate `JSON_VALUE`, `JSON_QUERY`, `JSON_EXISTS` and `JSON_TABLE`. JSON complements the relational schema; it is not a separate MongoDB database.

## MySQL

`database/mysql/mysql_demo.sql` demonstrates MySQL DDL/DML, joins, grouping, subqueries, transactions and stored procedures. MySQL is for academic demonstration only; Oracle remains the application database.

## PL/SQL

Scripts 08-11 demonstrate variables, conditions, cursors, procedures, functions, triggers, exception handling and packages. Java controls application transactions while Oracle procedures provide reusable database logic.
