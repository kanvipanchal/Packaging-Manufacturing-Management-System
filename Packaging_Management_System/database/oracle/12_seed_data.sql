-- Packaging Manufacturing & Management System - Oracle sample data

INSERT INTO USERS (full_name, username, email, password, role)
VALUES ('System Administrator', 'admin', 'admin@packaging.local',
        '$2a$10$047BPMMdzxOa1uwXBApaaeqrRvMvh9LeHMoYnaLF9qzGHeUl9ovx6', 'ADMIN');

INSERT INTO SUPPLIERS (supplier_name, contact_person, phone, email, address, status) VALUES
('Petro Polymers Ltd', 'Rakesh Shah', '+91-9876543210', 'sales@petropolymers.example', 'MIDC Pune, Maharashtra', 'ACTIVE');
INSERT INTO SUPPLIERS (supplier_name, contact_person, phone, email, address, status) VALUES
('ColorTech Masterbatches', 'Neha Patel', '+91-9876543211', 'sales@colortech.example', 'GIDC Ankleshwar, Gujarat', 'ACTIVE');
INSERT INTO SUPPLIERS (supplier_name, contact_person, phone, email, address, status) VALUES
('PackComponents India', 'Vikram Singh', '+91-9876543212', 'sales@packcomponents.example', 'Bhiwandi, Maharashtra', 'ACTIVE');

INSERT INTO MATERIALS (material_name, material_code, material_type, unit, unit_cost, supplier_id, status) VALUES
('Virgin PET Resin', 'MAT-PET-001', 'PET', 'KG', 95.5000, 1, 'ACTIVE');
INSERT INTO MATERIALS (material_name, material_code, material_type, unit, unit_cost, supplier_id, status) VALUES
('HDPE Resin', 'MAT-HDPE-001', 'HDPE', 'KG', 112.0000, 1, 'ACTIVE');
INSERT INTO MATERIALS (material_name, material_code, material_type, unit, unit_cost, supplier_id, status) VALUES
('Polypropylene Resin', 'MAT-PP-001', 'PP', 'KG', 118.0000, 1, 'ACTIVE');
INSERT INTO MATERIALS (material_name, material_code, material_type, unit, unit_cost, supplier_id, status) VALUES
('Clear Masterbatch', 'MAT-MB-CLR', 'MASTERBATCH', 'KG', 180.0000, 2, 'ACTIVE');
INSERT INTO MATERIALS (material_name, material_code, material_type, unit, unit_cost, supplier_id, status) VALUES
('Blue Color Masterbatch', 'MAT-MB-BLU', 'MASTERBATCH', 'KG', 195.0000, 2, 'ACTIVE');

INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('PREF-28-25', '28mm PET Preform 25g', 'PREFORM', 'PET', 25.000, NULL, 112.500, 27.800, '28mm', 1.8500, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('PREF-28-38', '28mm PET Preform 38g', 'PREFORM', 'PET', 38.000, NULL, 135.000, 27.800, '28mm', 2.4000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('PREF-38-55', '38mm PET Preform 55g', 'PREFORM', 'PET', 55.000, NULL, 145.000, 37.500, '38mm', 3.2000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('PREF-28-18', '28mm PET Preform 18g', 'PREFORM', 'PET', 18.000, NULL, 92.000, 27.800, '28mm', 1.5000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('PREF-38-42', '38mm PET Preform 42g', 'PREFORM', 'PET', 42.000, NULL, 128.000, 37.500, '38mm', 2.9000, 'ACTIVE');

INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('BOT-500-28', '500ml PET Bottle', 'BOTTLE', 'PET', 24.800, 500, 210.500, 65.200, '28mm', 4.5000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('BOT-1000-28', '1L PET Bottle', 'BOTTLE', 'PET', 38.500, 1000, 285.000, 78.500, '28mm', 6.8000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('BOT-200-28', '200ml PET Bottle', 'BOTTLE', 'PET', 12.500, 200, 145.000, 48.000, '28mm', 3.1000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('BOT-2000-38', '2L PET Bottle', 'BOTTLE', 'PET', 72.000, 2000, 330.000, 105.000, '38mm', 10.5000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('BOT-1500-38', '1.5L PET Bottle', 'BOTTLE', 'PET', 55.000, 1500, 300.000, 88.000, '38mm', 8.8000, 'ACTIVE');

INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('JAR-500-82', '500ml HDPE Jar', 'JAR', 'HDPE', 46.000, 500, 112.000, 82.000, '82mm', 7.2000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('JAR-1000-100', '1L HDPE Jar', 'JAR', 'HDPE', 72.000, 1000, 145.000, 100.000, '100mm', 10.5000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('JAR-250-70', '250ml PP Jar', 'JAR', 'PP', 32.000, 250, 92.000, 70.000, '70mm', 5.4000, 'ACTIVE');

INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('CAP-28-WHT', '28mm White Bottle Cap', 'CAP', 'PP', 2.200, NULL, 12.000, 28.000, '28mm', 0.6500, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('CAP-28-BLU', '28mm Blue Bottle Cap', 'CAP', 'PP', 2.200, NULL, 12.000, 28.000, '28mm', 0.7000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('CAP-38-WHT', '38mm White Bottle Cap', 'CAP', 'PP', 3.800, NULL, 14.000, 38.000, '38mm', 0.9500, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('CAP-28-SPORT', '28mm Sports Bottle Cap', 'CAP', 'PP', 3.000, NULL, 25.000, 28.000, '28mm', 1.1000, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('CAP-28-CR', '28mm Child Resistant Cap', 'CAP', 'PP', 3.500, NULL, 16.000, 28.000, '28mm', 1.3500, 'ACTIVE');

INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('LID-82-WHT', '82mm White Jar Lid', 'LID', 'PP', 8.500, NULL, 8.000, 82.000, '82mm', 1.2500, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('LID-100-WHT', '100mm White Jar Lid', 'LID', 'PP', 11.500, NULL, 9.000, 100.000, '100mm', 1.6500, 'ACTIVE');
INSERT INTO PRODUCTS (product_code, product_name, product_type, material, weight_g, capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status) VALUES
('LID-70-WHT', '70mm White Jar Lid', 'LID', 'PP', 6.800, NULL, 7.500, 70.000, '70mm', 1.0500, 'ACTIVE');

INSERT INTO PRODUCT_COMPATIBILITY (container_product_id, component_product_id, compatibility_type, notes) VALUES
(6, 14, 'CAP_FIT', '28mm standard cap fits 500ml bottle');
INSERT INTO PRODUCT_COMPATIBILITY (container_product_id, component_product_id, compatibility_type, notes) VALUES
(7, 14, 'CAP_FIT', '28mm standard cap fits 1L bottle');
INSERT INTO PRODUCT_COMPATIBILITY (container_product_id, component_product_id, compatibility_type, notes) VALUES
(9, 16, 'CAP_FIT', '38mm cap fits 2L bottle');
INSERT INTO PRODUCT_COMPATIBILITY (container_product_id, component_product_id, compatibility_type, notes) VALUES
(11, 19, 'LID_FIT', '82mm lid fits 500ml jar');
INSERT INTO PRODUCT_COMPATIBILITY (container_product_id, component_product_id, compatibility_type, notes) VALUES
(12, 20, 'LID_FIT', '100mm lid fits 1L jar');
INSERT INTO PRODUCT_COMPATIBILITY (container_product_id, component_product_id, compatibility_type, notes) VALUES
(1, 6, 'PREFORM_FIT', '25g preform is compatible with 500ml bottle');

INSERT INTO BILL_OF_MATERIALS (product_id, material_id, quantity_required, unit, wastage_percentage) VALUES
(6, 1, 0.025, 'KG', 3.000);
INSERT INTO BILL_OF_MATERIALS (product_id, material_id, quantity_required, unit, wastage_percentage) VALUES
(7, 1, 0.038, 'KG', 3.000);
INSERT INTO BILL_OF_MATERIALS (product_id, material_id, quantity_required, unit, wastage_percentage) VALUES
(11, 2, 0.046, 'KG', 4.000);
INSERT INTO BILL_OF_MATERIALS (product_id, material_id, quantity_required, unit, wastage_percentage) VALUES
(14, 3, 0.0022, 'KG', 2.000);
INSERT INTO BILL_OF_MATERIALS (product_id, material_id, quantity_required, unit, wastage_percentage) VALUES
(19, 3, 0.0085, 'KG', 2.500);

MERGE INTO INVENTORY i USING (SELECT 1 AS id, 500 AS qty, 100 AS min_qty, 'KG' AS un FROM DUAL) s
ON (i.material_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (material_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 2 AS id, 300 AS qty, 75 AS min_qty, 'KG' AS un FROM DUAL) s
ON (i.material_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (material_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 3 AS id, 200 AS qty, 50 AS min_qty, 'KG' AS un FROM DUAL) s
ON (i.material_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (material_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 4 AS id, 80 AS qty, 20 AS min_qty, 'KG' AS un FROM DUAL) s
ON (i.material_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (material_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 5 AS id, 60 AS qty, 15 AS min_qty, 'KG' AS un FROM DUAL) s
ON (i.material_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (material_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);

MERGE INTO INVENTORY i USING (SELECT 6 AS id, 5000 AS qty, 1000 AS min_qty, 'PIECE' AS un FROM DUAL) s
ON (i.product_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (product_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 7 AS id, 3000 AS qty, 750 AS min_qty, 'PIECE' AS un FROM DUAL) s
ON (i.product_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (product_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 11 AS id, 1200 AS qty, 300 AS min_qty, 'PIECE' AS un FROM DUAL) s
ON (i.product_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (product_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 14 AS id, 10000 AS qty, 2000 AS min_qty, 'PIECE' AS un FROM DUAL) s
ON (i.product_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (product_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);
MERGE INTO INVENTORY i USING (SELECT 19 AS id, 2500 AS qty, 500 AS min_qty, 'PIECE' AS un FROM DUAL) s
ON (i.product_id = s.id) WHEN MATCHED THEN UPDATE SET i.quantity_available=s.qty,i.minimum_stock=s.min_qty,i.unit=s.un
WHEN NOT MATCHED THEN INSERT (product_id,quantity_available,minimum_stock,unit) VALUES (s.id,s.qty,s.min_qty,s.un);

INSERT INTO PURCHASES (supplier_id, purchase_number, purchase_date, total_amount, purchase_status, remarks) VALUES
(1, 'PO-2026-001', DATE '2026-11-10', 47750, 'COMPLETED', 'PET resin purchase');
INSERT INTO PURCHASE_ITEMS (purchase_id, material_id, quantity, unit_price) VALUES (1, 1, 500, 95.5000);

INSERT INTO PURCHASES (supplier_id, purchase_number, purchase_date, total_amount, purchase_status, remarks) VALUES
(2, 'PO-2026-002', DATE '2026-11-12', 11700, 'COMPLETED', 'Masterbatch purchase');
INSERT INTO PURCHASE_ITEMS (purchase_id, material_id, quantity, unit_price) VALUES (2, 4, 60, 180.0000);
INSERT INTO PURCHASE_ITEMS (purchase_id, material_id, quantity, unit_price) VALUES (2, 5, 10, 195.0000);

INSERT INTO PRODUCTION (production_number, product_id, quantity_planned, quantity_produced, quantity_rejected, production_date, production_status, remarks, created_by) VALUES
('PROD-2026-001', 6, 1000, 970, 30, DATE '2026-11-15', 'COMPLETED', '500ml bottle production run', 1);
INSERT INTO PRODUCTION (production_number, product_id, quantity_planned, quantity_produced, quantity_rejected, production_date, production_status, remarks, created_by) VALUES
('PROD-2026-002', 11, 500, 480, 20, DATE '2026-11-18', 'COMPLETED', '500ml jar production run', 1);

-- Top up the 10 core business tables so each has at least 25 sample records.
DECLARE
    v_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_count FROM USERS;
    WHILE v_count < 25 LOOP
        INSERT INTO USERS (full_name, username, email, password, role)
        VALUES (
            'Seed User ' || LPAD(v_count + 1, 2, '0'),
            'seeduser' || LPAD(v_count + 1, 2, '0'),
            'seeduser' || LPAD(v_count + 1, 2, '0') || '@packaging.local',
            '$2a$10$047BPMMdzxOa1uwXBApaaeqrRvMvh9LeHMoYnaLF9qzGHeUl9ovx6',
            CASE MOD(v_count, 4)
                WHEN 0 THEN 'ADMIN'
                WHEN 1 THEN 'MANAGER'
                WHEN 2 THEN 'INVENTORY_STAFF'
                ELSE 'PRODUCTION_STAFF'
            END
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM SUPPLIERS;
    WHILE v_count < 25 LOOP
        INSERT INTO SUPPLIERS (supplier_name, contact_person, phone, email, address, status)
        VALUES (
            'Seed Supplier ' || LPAD(v_count + 1, 2, '0'),
            'Contact Person ' || LPAD(v_count + 1, 2, '0'),
            '+91-98' || LPAD(v_count + 1, 8, '0'),
            'supplier' || LPAD(v_count + 1, 2, '0') || '@packaging.example',
            'Industrial Zone ' || LPAD(v_count + 1, 2, '0'),
            'ACTIVE'
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM MATERIALS;
    WHILE v_count < 25 LOOP
        INSERT INTO MATERIALS (material_name, material_code, material_type, unit, unit_cost, supplier_id, status)
        VALUES (
            'Seed Polymer Material ' || LPAD(v_count + 1, 2, '0'),
            'MAT-SEED-' || LPAD(v_count + 1, 3, '0'),
            CASE MOD(v_count, 3)
                WHEN 0 THEN 'PET'
                WHEN 1 THEN 'HDPE'
                ELSE 'PP'
            END,
            'KG',
            90 + v_count,
            MOD(v_count, 25) + 1,
            'ACTIVE'
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM PRODUCTS;
    WHILE v_count < 25 LOOP
        INSERT INTO PRODUCTS (
            product_code, product_name, product_type, material, weight_g,
            capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status
        )
        VALUES (
            'CAP-SEED-' || LPAD(v_count + 1, 2, '0'),
            '28mm Seed Bottle Cap ' || LPAD(v_count + 1, 2, '0'),
            'CAP',
            'PP',
            2.4 + (v_count - 21) * 0.2,
            NULL,
            12,
            28,
            '28mm',
            0.75 + (v_count - 21) * 0.05,
            'ACTIVE'
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM INVENTORY;
    FOR r IN (
        SELECT item.product_id, item.material_id, item.unit
        FROM (
            SELECT product_id, CAST(NULL AS NUMBER) AS material_id, 'PIECE' AS unit
            FROM PRODUCTS
            UNION ALL
            SELECT CAST(NULL AS NUMBER) AS product_id, material_id, unit
            FROM MATERIALS
        ) item
        WHERE NOT EXISTS (
            SELECT 1
            FROM INVENTORY i
            WHERE (item.product_id IS NOT NULL AND i.product_id = item.product_id)
               OR (item.material_id IS NOT NULL AND i.material_id = item.material_id)
        )
        ORDER BY item.product_id NULLS FIRST, item.material_id
    ) LOOP
        EXIT WHEN v_count >= 25;
        INSERT INTO INVENTORY (
            product_id, material_id, quantity_available, minimum_stock, unit
        )
        VALUES (
            r.product_id,
            r.material_id,
            0,
            CASE WHEN r.product_id IS NULL THEN 50 ELSE 100 END,
            r.unit
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM PRODUCT_COMPATIBILITY;
    FOR r IN (
        SELECT c.product_id AS container_id,
               x.product_id AS component_id,
               x.product_type AS component_type
        FROM PRODUCTS c
        JOIN PRODUCTS x ON x.neck_finish = c.neck_finish
        WHERE c.product_type IN ('BOTTLE', 'JAR')
          AND ((c.product_type = 'BOTTLE' AND x.product_type IN ('CAP', 'PREFORM'))
            OR (c.product_type = 'JAR' AND x.product_type = 'LID'))
          AND NOT EXISTS (
              SELECT 1
              FROM PRODUCT_COMPATIBILITY pc
              WHERE pc.container_product_id = c.product_id
                AND pc.component_product_id = x.product_id
          )
        ORDER BY c.product_id, x.product_id
    ) LOOP
        EXIT WHEN v_count >= 25;
        INSERT INTO PRODUCT_COMPATIBILITY (
            container_product_id, component_product_id, compatibility_type, notes
        )
        VALUES (
            r.container_id,
            r.component_id,
            CASE r.component_type
                WHEN 'CAP' THEN 'CAP_FIT'
                WHEN 'LID' THEN 'LID_FIT'
                ELSE 'PREFORM_FIT'
            END,
            'Seed compatibility for matching neck finish'
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM BILL_OF_MATERIALS;
    FOR r IN (
        SELECT p.product_id, m.material_id
        FROM PRODUCTS p
        CROSS JOIN MATERIALS m
        WHERE NOT EXISTS (
            SELECT 1
            FROM BILL_OF_MATERIALS b
            WHERE b.product_id = p.product_id
              AND b.material_id = m.material_id
        )
        ORDER BY p.product_id, m.material_id
    ) LOOP
        EXIT WHEN v_count >= 25;
        INSERT INTO BILL_OF_MATERIALS (
            product_id, material_id, quantity_required, unit, wastage_percentage
        )
        VALUES (r.product_id, r.material_id, 0.025, 'KG', 3);
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM PURCHASES;
    WHILE v_count < 25 LOOP
        INSERT INTO PURCHASES (
            supplier_id, purchase_number, purchase_date, total_amount, purchase_status, remarks
        )
        VALUES (
            MOD(v_count, 25) + 1,
            'PO-SEED-2026-' || LPAD(v_count + 1, 3, '0'),
            DATE '2026-11-01' + MOD(v_count, 30),
            0,
            CASE MOD(v_count, 3)
                WHEN 0 THEN 'PENDING'
                WHEN 1 THEN 'COMPLETED'
                ELSE 'CANCELLED'
            END,
            'Seed purchase order'
        );
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM PURCHASE_ITEMS;
    FOR r IN (
        SELECT p.purchase_id, m.material_id, m.unit_cost
        FROM PURCHASES p
        CROSS JOIN MATERIALS m
        WHERE NOT EXISTS (
            SELECT 1
            FROM PURCHASE_ITEMS pi
            WHERE pi.purchase_id = p.purchase_id
              AND pi.material_id = m.material_id
        )
        ORDER BY p.purchase_id, m.material_id
    ) LOOP
        EXIT WHEN v_count >= 25;
        INSERT INTO PURCHASE_ITEMS (purchase_id, material_id, quantity, unit_price)
        VALUES (r.purchase_id, r.material_id, 10, r.unit_cost);
        v_count := v_count + 1;
    END LOOP;

    SELECT COUNT(*) INTO v_count FROM PRODUCTION;
    WHILE v_count < 25 LOOP
        INSERT INTO PRODUCTION (
            production_number, product_id, quantity_planned, quantity_produced,
            quantity_rejected, production_date, production_status, remarks, created_by
        )
        VALUES (
            'PROD-SEED-' || LPAD(v_count + 1, 3, '0'),
            MOD(v_count, 25) + 1,
            1000,
            950,
            50,
            DATE '2026-11-20' + MOD(v_count, 30),
            CASE MOD(v_count, 3)
                WHEN 0 THEN 'PLANNED'
                WHEN 1 THEN 'IN_PROGRESS'
                ELSE 'COMPLETED'
            END,
            'Seed production run',
            MOD(v_count, 25) + 1
        );
        v_count := v_count + 1;
    END LOOP;
END;
/

COMMIT;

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
