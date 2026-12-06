-- Packaging Manufacturing & Management System - PL/SQL Package

CREATE OR REPLACE PACKAGE pkg_packaging_management IS
    PROCEDURE complete_purchase(p_purchase_id IN NUMBER);
    PROCEDURE complete_production(
        p_production_id IN NUMBER,
        p_quantity_produced IN NUMBER,
        p_quantity_rejected IN NUMBER DEFAULT 0
    );
    FUNCTION get_material_requirement(p_product_id IN NUMBER, p_quantity IN NUMBER) RETURN NUMBER;
    FUNCTION get_inventory_value RETURN NUMBER;
    FUNCTION get_available_stock(
        p_material_id IN NUMBER DEFAULT NULL,
        p_product_id IN NUMBER DEFAULT NULL
    ) RETURN NUMBER;
END pkg_packaging_management;
/

CREATE OR REPLACE PACKAGE BODY pkg_packaging_management IS
    PROCEDURE complete_purchase(p_purchase_id IN NUMBER) IS
        v_status PURCHASES.purchase_status%TYPE;
    BEGIN
        SELECT purchase_status INTO v_status
        FROM PURCHASES
        WHERE purchase_id = p_purchase_id;

        IF v_status != 'PENDING' THEN
            RAISE_APPLICATION_ERROR(-20201, 'Purchase is not PENDING');
        END IF;

        FOR item IN (
            SELECT material_id, product_id, quantity
            FROM PURCHASE_ITEMS
            WHERE purchase_id = p_purchase_id
        ) LOOP
            IF item.material_id IS NOT NULL THEN
                MERGE INTO INVENTORY i
                USING (SELECT item.material_id AS mat_id, item.quantity AS qty FROM DUAL) s
                ON (i.material_id = s.mat_id)
                WHEN MATCHED THEN UPDATE SET i.quantity_available = i.quantity_available + s.qty,
                                             i.last_updated = CURRENT_TIMESTAMP
                WHEN NOT MATCHED THEN INSERT (material_id, quantity_available, minimum_stock, unit)
                                     VALUES (s.mat_id, s.qty, 0, 'KG');
            ELSE
                MERGE INTO INVENTORY i
                USING (SELECT item.product_id AS prod_id, item.quantity AS qty FROM DUAL) s
                ON (i.product_id = s.prod_id)
                WHEN MATCHED THEN UPDATE SET i.quantity_available = i.quantity_available + s.qty,
                                             i.last_updated = CURRENT_TIMESTAMP
                WHEN NOT MATCHED THEN INSERT (product_id, quantity_available, minimum_stock, unit)
                                     VALUES (s.prod_id, s.qty, 0, 'PIECE');
            END IF;
        END LOOP;

        UPDATE PURCHASES
        SET purchase_status = 'COMPLETED'
        WHERE purchase_id = p_purchase_id;
    END complete_purchase;

    PROCEDURE complete_production(
        p_production_id IN NUMBER,
        p_quantity_produced IN NUMBER,
        p_quantity_rejected IN NUMBER DEFAULT 0
    ) IS
        v_status PRODUCTION.production_status%TYPE;
        v_product_id PRODUCTION.product_id%TYPE;
        v_planned PRODUCTION.quantity_planned%TYPE;
    BEGIN
        SELECT production_status, product_id, quantity_planned
        INTO v_status, v_product_id, v_planned
        FROM PRODUCTION
        WHERE production_id = p_production_id;

        IF v_status NOT IN ('PLANNED', 'IN_PROGRESS') THEN
            RAISE_APPLICATION_ERROR(-20202, 'Production cannot be completed');
        END IF;
        IF p_quantity_produced < 0 OR p_quantity_rejected < 0
           OR p_quantity_produced + p_quantity_rejected > v_planned * 1.1 THEN
            RAISE_APPLICATION_ERROR(-20203, 'Invalid produced or rejected quantity');
        END IF;

        FOR b IN (
            SELECT b.material_id, b.quantity_required, b.wastage_percentage
            FROM BILL_OF_MATERIALS b
            WHERE b.product_id = v_product_id
        ) LOOP
            DECLARE
                v_required NUMBER;
                v_available NUMBER;
            BEGIN
                v_required := ROUND(b.quantity_required * p_quantity_produced *
                                     (1 + b.wastage_percentage / 100), 4);
                SELECT quantity_available INTO v_available
                FROM INVENTORY
                WHERE material_id = b.material_id;
                IF v_available < v_required THEN
                    RAISE_APPLICATION_ERROR(-20204, 'Insufficient material inventory');
                END IF;
                UPDATE INVENTORY
                SET quantity_available = quantity_available - v_required,
                    last_updated = CURRENT_TIMESTAMP
                WHERE material_id = b.material_id;
            END;
        END LOOP;

        MERGE INTO INVENTORY i
        USING (SELECT v_product_id AS prod_id, p_quantity_produced AS qty FROM DUAL) s
        ON (i.product_id = s.prod_id)
        WHEN MATCHED THEN UPDATE SET i.quantity_available = i.quantity_available + s.qty,
                                     i.last_updated = CURRENT_TIMESTAMP
        WHEN NOT MATCHED THEN INSERT (product_id, quantity_available, minimum_stock, unit)
                             VALUES (s.prod_id, s.qty, 0, 'PIECE');

        UPDATE PRODUCTION
        SET quantity_produced = p_quantity_produced,
            quantity_rejected = p_quantity_rejected,
            production_status = 'COMPLETED'
        WHERE production_id = p_production_id;
    END complete_production;

    FUNCTION get_material_requirement(p_product_id IN NUMBER, p_quantity IN NUMBER) RETURN NUMBER IS
        v_total NUMBER := 0;
    BEGIN
        SELECT COALESCE(SUM(quantity_required * p_quantity *
                           (1 + wastage_percentage / 100)), 0)
        INTO v_total
        FROM BILL_OF_MATERIALS
        WHERE product_id = p_product_id;
        RETURN v_total;
    END get_material_requirement;

    FUNCTION get_inventory_value RETURN NUMBER IS
        v_total NUMBER := 0;
    BEGIN
        SELECT COALESCE(SUM(i.quantity_available * COALESCE(p.unit_cost, m.unit_cost)), 0)
        INTO v_total
        FROM INVENTORY i
        LEFT JOIN PRODUCTS p ON i.product_id = p.product_id
        LEFT JOIN MATERIALS m ON i.material_id = m.material_id;
        RETURN v_total;
    END get_inventory_value;

    FUNCTION get_available_stock(
        p_material_id IN NUMBER DEFAULT NULL,
        p_product_id IN NUMBER DEFAULT NULL
    ) RETURN NUMBER IS
        v_qty NUMBER := 0;
    BEGIN
        SELECT COALESCE(quantity_available, 0)
        INTO v_qty
        FROM INVENTORY
        WHERE (p_material_id IS NOT NULL AND material_id = p_material_id)
           OR (p_product_id IS NOT NULL AND product_id = p_product_id);
        RETURN v_qty;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN RETURN 0;
    END get_available_stock;
END pkg_packaging_management;
/
