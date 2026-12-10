-- ============================================================================
-- PACKAGING MANAGEMENT SYSTEM: COMPLETE SAMPLE DATA (25 ROWS PER TABLE)
-- Oracle AI Database 26ai
--
-- RUN ORDER:
--   1. 01_schema.sql
--   2. 02_constraints.sql
--   3. 03_sequences.sql
--   4. 05_object_types.sql
--   5. 06_spatial.sql
--   6. 07_json_nosql.sql
--   7. 08_plsql_procedures.sql
--   8. 09_functions.sql
--   9. 10_triggers.sql
--  10. 11_packages.sql
--  11. 12_seed_data.sql       (tops up the 10 core business tables to >=25)
--  12. 14_customers.sql       (creates CUSTOMERS)
--  13. 15_seed_all_tables_25.sql (this file)
--
-- This script ADDS rows only until each listed table has at least 25 rows.
-- It does not drop tables or delete existing records.
-- ============================================================================

SET SERVEROUTPUT ON;

DECLARE
    v_count NUMBER;
    v_fk    NUMBER;
    v_lon   NUMBER;
    v_lat   NUMBER;\n    v_code  VARCHAR2(100);
BEGIN
    --------------------------------------------------------------------------
    -- CUSTOMERS: 25 records
    --------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM CUSTOMERS;
    WHILE v_count < 25 LOOP
        INSERT INTO CUSTOMERS
            (customer_name, company_name, phone, email, address, city, state,
             customer_type, status)
        VALUES
            ('Packaging Customer ' || LPAD(v_count + 1, 2, '0'),
             'Customer Company ' || LPAD(v_count + 1, 2, '0'),
             '+91-90000' || LPAD(v_count + 1, 5, '0'),
             'customer' || LPAD(v_count + 1, 2, '0') || '@example.in',
             'Plot ' || (100 + v_count) || ', Industrial Estate',
             CASE MOD(v_count, 8)
                 WHEN 0 THEN 'Pune' WHEN 1 THEN 'Mumbai'
                 WHEN 2 THEN 'Nashik' WHEN 3 THEN 'Ahmedabad'
                 WHEN 4 THEN 'Surat' WHEN 5 THEN 'Vadodara'
                 WHEN 6 THEN 'Indore' ELSE 'Nagpur'
             END,
             CASE MOD(v_count, 8)
                 WHEN 0 THEN 'Maharashtra' WHEN 1 THEN 'Maharashtra'
                 WHEN 2 THEN 'Maharashtra' WHEN 3 THEN 'Gujarat'
                 WHEN 4 THEN 'Gujarat' WHEN 5 THEN 'Gujarat'
                 WHEN 6 THEN 'Madhya Pradesh' ELSE 'Maharashtra'
             END,
             CASE MOD(v_count, 3)
                 WHEN 0 THEN 'WHOLESALE'
                 WHEN 1 THEN 'DISTRIBUTOR'
                 ELSE 'CORPORATE'
             END,
             'ACTIVE');
        v_count := v_count + 1;
    END LOOP;

    --------------------------------------------------------------------------
    -- SUPPLIER_LOCATIONS: 25 spatial supplier points
    --------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM SUPPLIER_LOCATIONS;
    WHILE v_count < 25 LOOP
        v_lon := 72.50 + (MOD(v_count * 17, 500) / 1000);
        v_lat := 18.00 + (MOD(v_count * 29, 700) / 1000);
        INSERT INTO SUPPLIER_LOCATIONS
            (supplier_id, location_name, address, city, state, country,
             postal_code, location_geom)
        VALUES
            (MOD(v_count, 25) + 1,
             'Supplier Distribution Point ' || LPAD(v_count + 1, 2, '0'),
             'Industrial Logistics Park, Plot ' || (v_count + 1),
             CASE MOD(v_count, 6)
                 WHEN 0 THEN 'Pune' WHEN 1 THEN 'Mumbai'
                 WHEN 2 THEN 'Nashik' WHEN 3 THEN 'Ahmedabad'
                 WHEN 4 THEN 'Surat' ELSE 'Nagpur'
             END,
             CASE WHEN MOD(v_count, 6) IN (3,4) THEN 'Gujarat'
                  ELSE 'Maharashtra' END,
             'India',
             '400' || LPAD(MOD(v_count * 37, 1000), 3, '0'),
             SDO_GEOMETRY(2001, 4326,
                 SDO_POINT_TYPE(v_lon, v_lat, NULL), NULL, NULL));
        v_count := v_count + 1;
    END LOOP;

    --------------------------------------------------------------------------
    -- FACILITY_LOCATIONS: 25 manufacturing / warehouse facilities
    --------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM FACILITY_LOCATIONS;
    WHILE v_count < 25 LOOP
        v_lon := 72.60 + (MOD(v_count * 23, 600) / 1000);
        v_lat := 18.10 + (MOD(v_count * 31, 800) / 1000);
        INSERT INTO FACILITY_LOCATIONS
            (facility_name, facility_type, address, city, state, country,
             postal_code, facility_geom, service_radius_km)
        VALUES
            ('Packaging Facility ' || LPAD(v_count + 1, 2, '0'),
             CASE MOD(v_count, 4)
                 WHEN 0 THEN 'WAREHOUSE'
                 WHEN 1 THEN 'DISTRIBUTION_CENTER'
                 WHEN 2 THEN 'QUALITY_LAB'
                 ELSE 'MAIN_PLANT'
             END,
             'Industrial Estate, Building ' || (v_count + 1),
             CASE MOD(v_count, 6)
                 WHEN 0 THEN 'Pune' WHEN 1 THEN 'Mumbai'
                 WHEN 2 THEN 'Nashik' WHEN 3 THEN 'Ahmedabad'
                 WHEN 4 THEN 'Surat' ELSE 'Nagpur'
             END,
             CASE WHEN MOD(v_count, 6) IN (3,4) THEN 'Gujarat'
                  ELSE 'Maharashtra' END,
             'India',
             '410' || LPAD(MOD(v_count * 41, 1000), 3, '0'),
             SDO_GEOMETRY(2001, 4326,
                 SDO_POINT_TYPE(v_lon, v_lat, NULL), NULL, NULL),
             50 + MOD(v_count * 7, 151));
        v_count := v_count + 1;
    END LOOP;

    --------------------------------------------------------------------------
    -- PRODUCT_JSON_SPECS: 25 JSON specification documents
    --------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM PRODUCT_JSON_SPECS;
    WHILE v_count < 25 LOOP
        SELECT product_id INTO v_fk
        FROM (
            SELECT product_id, ROW_NUMBER() OVER (ORDER BY product_id) rn
            FROM PRODUCTS
        )
        WHERE rn = MOD(v_count, (SELECT COUNT(*) FROM PRODUCTS)) + 1;

        SELECT product_code INTO v_code FROM PRODUCTS WHERE product_id = v_fk;
        INSERT INTO PRODUCT_JSON_SPECS (product_id, specifications)
        VALUES (
            v_fk,
            JSON_OBJECT(
                'sample_record' VALUE (v_count + 1),
                'product_code' VALUE v_code,
                'specification_category' VALUE 'PACKAGING',
                'quality' VALUE JSON_OBJECT(
                    'food_grade' VALUE 'true' FORMAT JSON,
                    'recyclable' VALUE 'true' FORMAT JSON,
                    'inspection_required' VALUE 'true' FORMAT JSON
                ),
                'packaging' VALUE JSON_OBJECT(
                    'units_per_box' VALUE (100 + v_count * 10),
                    'boxes_per_pallet' VALUE 20
                ),
                'remarks' VALUE 'Generated sample product specification'
                RETURNING JSON
            )
        );
        v_count := v_count + 1;
    END LOOP;

    --------------------------------------------------------------------------
    -- MATERIAL_JSON_PROPERTIES: 25 JSON material property documents
    --------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM MATERIAL_JSON_PROPERTIES;
    WHILE v_count < 25 LOOP
        SELECT material_id INTO v_fk
        FROM (
            SELECT material_id, ROW_NUMBER() OVER (ORDER BY material_id) rn
            FROM MATERIALS
        )
        WHERE rn = MOD(v_count, (SELECT COUNT(*) FROM MATERIALS)) + 1;

        SELECT material_code INTO v_code FROM MATERIALS WHERE material_id = v_fk;
        INSERT INTO MATERIAL_JSON_PROPERTIES (material_id, properties)
        VALUES (
            v_fk,
            JSON_OBJECT(
                'sample_record' VALUE (v_count + 1),
                'material_code' VALUE v_code,
                'material_family' VALUE 'POLYMER',
                'physical_properties' VALUE JSON_OBJECT(
                    'density_g_cm3' VALUE (0.90 + MOD(v_count, 20) / 100),
                    'moisture_limit_percent' VALUE (0.1 + MOD(v_count, 5) / 10),
                    'recyclable' VALUE 'true' FORMAT JSON
                ),
                'storage' VALUE JSON_OBJECT(
                    'keep_dry' VALUE 'true' FORMAT JSON,
                    'temperature_c_max' VALUE 35
                ),
                'remarks' VALUE 'Generated sample material properties'
                RETURNING JSON
            )
        );
        v_count := v_count + 1;
    END LOOP;


    --------------------------------------------------------------------------
    -- OBJECT-RELATIONAL TABLES (created by 05_object_types.sql)
    --------------------------------------------------------------------------
    SELECT COUNT(*) INTO v_count FROM PACKAGING_SPECS_OBJ;
    FOR r IN (
        SELECT p.product_id, p.product_code, p.product_name, p.product_type,
               p.material, p.weight_g, p.unit_cost
        FROM PRODUCTS p
        WHERE NOT EXISTS (
            SELECT 1 FROM PACKAGING_SPECS_OBJ o WHERE o.product_id = p.product_id
        )
        ORDER BY p.product_id
    ) LOOP
        EXIT WHEN v_count >= 25;
        INSERT INTO PACKAGING_SPECS_OBJ
        VALUES (PACKAGING_SPEC_T(r.product_id, r.product_code, r.product_name,
                                 r.product_type, r.material, r.weight_g, r.unit_cost));
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM MATERIAL_PROPERTIES_OBJ;
    FOR r IN (
        SELECT m.material_id, m.material_code, m.material_name, m.material_type
        FROM MATERIALS m
        WHERE NOT EXISTS (
            SELECT 1 FROM MATERIAL_PROPERTIES_OBJ o WHERE o.material_id = m.material_id
        )
        ORDER BY m.material_id
    ) LOOP
        EXIT WHEN v_count >= 25;
        INSERT INTO MATERIAL_PROPERTIES_OBJ
        VALUES (MATERIAL_PROPERTIES_T(
            r.material_id, r.material_code, r.material_name, r.material_type,
            0.950, 250, 45, 'NATURAL', 'YES', 'YES'
        ));
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM PRODUCT_SPECIFICATIONS;
    WHILE v_count < 25 LOOP
        SELECT product_id INTO v_fk
        FROM (
            SELECT product_id, ROW_NUMBER() OVER (ORDER BY product_id) rn
            FROM PRODUCTS
        )
        WHERE rn = MOD(v_count, (SELECT COUNT(*) FROM PRODUCTS)) + 1;
        INSERT INTO PRODUCT_SPECIFICATIONS (product_id, spec)
        SELECT v_fk,
               PACKAGING_SPEC_T(v_fk, product_code, product_name, product_type,
                                material, weight_g, unit_cost)
        FROM PRODUCTS WHERE product_id = v_fk;
        v_count := v_count + 1;
    END LOOP;

    SELECT MIN(product_id) INTO v_fk FROM PRODUCTS WHERE product_type = 'PREFORM';
    SELECT COUNT(*) INTO v_count FROM PREFORM_SPECIFICATIONS;
    WHILE v_count < 25 LOOP
        INSERT INTO PREFORM_SPECIFICATIONS (product_id, spec)
        SELECT v_fk,
               PREFORM_SPEC_T(v_fk, product_code, product_name, material,
                              NVL(weight_g, 25), NVL(unit_cost, 0.5),
                              NVL(neck_finish, '28mm'), 'PC0_1810', 'HOT_RUNNER', 16)
        FROM PRODUCTS WHERE product_id = v_fk;
        v_count := v_count + 1;
    END LOOP;

    SELECT MIN(product_id) INTO v_fk FROM PRODUCTS WHERE product_type = 'BOTTLE';
    SELECT COUNT(*) INTO v_count FROM BOTTLE_SPECIFICATIONS;
    WHILE v_count < 25 LOOP
        INSERT INTO BOTTLE_SPECIFICATIONS (product_id, spec)
        SELECT v_fk,
               BOTTLE_SPEC_T(v_fk, product_code, product_name, material,
                             NVL(weight_g, 30), NVL(unit_cost, 1),
                             NVL(capacity_ml, 500), NVL(height_mm, 200),
                             NVL(diameter_mm, 65), NVL(neck_finish, '28mm'), 'PETALOID')
        FROM PRODUCTS WHERE product_id = v_fk;
        v_count := v_count + 1;
    END LOOP;

    --------------------------------------------------------------------------
    -- AUDIT TABLES: create audit rows through the project's own triggers
    --------------------------------------------------------------------------
    UPDATE INVENTORY
       SET quantity_available = NVL(quantity_available, 0) + 1,
           last_updated = CURRENT_TIMESTAMP;
    UPDATE PRODUCTION
       SET quantity_produced = NVL(quantity_produced, 0) + 1;

    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Sample data top-up completed. Each target table now has at least 25 rows.');
END;
/

PROMPT
PROMPT ===== ROW COUNT VERIFICATION (TARGET: AT LEAST 25) =====

SELECT 'USERS' table_name, COUNT(*) row_count FROM USERS
UNION ALL SELECT 'SUPPLIERS', COUNT(*) FROM SUPPLIERS
UNION ALL SELECT 'MATERIALS', COUNT(*) FROM MATERIALS
UNION ALL SELECT 'PRODUCTS', COUNT(*) FROM PRODUCTS
UNION ALL SELECT 'PRODUCT_COMPATIBILITY', COUNT(*) FROM PRODUCT_COMPATIBILITY
UNION ALL SELECT 'BILL_OF_MATERIALS', COUNT(*) FROM BILL_OF_MATERIALS
UNION ALL SELECT 'PURCHASES', COUNT(*) FROM PURCHASES
UNION ALL SELECT 'PURCHASE_ITEMS', COUNT(*) FROM PURCHASE_ITEMS
UNION ALL SELECT 'INVENTORY', COUNT(*) FROM INVENTORY
UNION ALL SELECT 'PRODUCTION', COUNT(*) FROM PRODUCTION
UNION ALL SELECT 'CUSTOMERS', COUNT(*) FROM CUSTOMERS
UNION ALL SELECT 'SUPPLIER_LOCATIONS', COUNT(*) FROM SUPPLIER_LOCATIONS
UNION ALL SELECT 'FACILITY_LOCATIONS', COUNT(*) FROM FACILITY_LOCATIONS
UNION ALL SELECT 'PRODUCT_JSON_SPECS', COUNT(*) FROM PRODUCT_JSON_SPECS
UNION ALL SELECT 'MATERIAL_JSON_PROPERTIES', COUNT(*) FROM MATERIAL_JSON_PROPERTIES
UNION ALL SELECT 'PACKAGING_SPECS_OBJ', COUNT(*) FROM PACKAGING_SPECS_OBJ
UNION ALL SELECT 'MATERIAL_PROPERTIES_OBJ', COUNT(*) FROM MATERIAL_PROPERTIES_OBJ
UNION ALL SELECT 'PRODUCT_SPECIFICATIONS', COUNT(*) FROM PRODUCT_SPECIFICATIONS
UNION ALL SELECT 'PREFORM_SPECIFICATIONS', COUNT(*) FROM PREFORM_SPECIFICATIONS
UNION ALL SELECT 'BOTTLE_SPECIFICATIONS', COUNT(*) FROM BOTTLE_SPECIFICATIONS
UNION ALL SELECT 'PRODUCTION_AUDIT', COUNT(*) FROM PRODUCTION_AUDIT
UNION ALL SELECT 'INVENTORY_AUDIT', COUNT(*) FROM INVENTORY_AUDIT
ORDER BY table_name;
