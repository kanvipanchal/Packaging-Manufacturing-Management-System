-- ============================================================================
-- Packaging Manufacturing & Management System - PL/SQL Procedures
-- ============================================================================

-- ============================================================================
-- 1. ANONYMOUS BLOCKS - Basic PL/SQL Examples
-- ============================================================================

-- Example 1: Simple anonymous block with variables and conditions
DECLARE
    v_supplier_count   NUMBER;
    v_active_materials NUMBER;
    v_avg_cost         NUMBER(10,2);
BEGIN
    -- Count suppliers
    SELECT COUNT(*) INTO v_supplier_count FROM SUPPLIERS WHERE status = 'ACTIVE';

    -- Count active materials
    SELECT COUNT(*) INTO v_active_materials FROM MATERIALS WHERE status = 'ACTIVE';

    -- Average material cost
    SELECT AVG(unit_cost) INTO v_avg_cost FROM MATERIALS WHERE status = 'ACTIVE';

    DBMS_OUTPUT.PUT_LINE('Active Suppliers: ' || v_supplier_count);
    DBMS_OUTPUT.PUT_LINE('Active Materials: ' || v_active_materials);
    DBMS_OUTPUT.PUT_LINE('Average Material Cost: ' || TO_CHAR(v_avg_cost, 'FM999,999.00'));

    -- Conditional logic
    IF v_supplier_count < 3 THEN
        DBMS_OUTPUT.PUT_LINE('WARNING: Low supplier count - consider adding more suppliers');
    ELSIF v_supplier_count <= 5 THEN
        DBMS_OUTPUT.PUT_LINE('INFO: Adequate supplier base');
    ELSE
        DBMS_OUTPUT.PUT_LINE('INFO: Good supplier diversity');
    END IF;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('No data found in query');
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Example 2: Loop through low stock items
DECLARE
    CURSOR low_stock_cur IS
        SELECT
            i.inventory_id,
            COALESCE(p.product_code, m.material_code) AS item_code,
            COALESCE(p.product_name, m.material_name) AS item_name,
            i.quantity_available,
            i.minimum_stock,
            i.unit
        FROM INVENTORY i
        LEFT JOIN PRODUCTS p ON i.product_id = p.product_id
        LEFT JOIN MATERIALS m ON i.material_id = m.material_id
        WHERE i.quantity_available <= i.minimum_stock
        ORDER BY i.quantity_available ASC;

    v_item low_stock_cur%ROWTYPE;
    v_shortfall NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== LOW STOCK REPORT ===');
    DBMS_OUTPUT.PUT_LINE('Item Code    | Item Name              | Avail | Min | Unit | Shortfall');
    DBMS_OUTPUT.PUT_LINE('-------------|------------------------|-------|-----|------|----------');

    FOR v_item IN low_stock_cur LOOP
        v_shortfall := v_item.minimum_stock - v_item.quantity_available;
        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_item.item_code, 13) || '| ' ||
            RPAD(SUBSTR(v_item.item_name, 1, 22), 23) || '| ' ||
            LPAD(TO_CHAR(v_item.quantity_available), 5) || ' | ' ||
            LPAD(TO_CHAR(v_item.minimum_stock), 3) || ' | ' ||
            RPAD(v_item.unit, 4) || ' | ' ||
            v_shortfall
        );
    END LOOP;

    IF low_stock_cur%NOTFOUND THEN
        DBMS_OUTPUT.PUT_LINE('No low stock items found.');
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- ============================================================================
-- 2. EXPLICIT CURSORS - Detailed Examples
-- ============================================================================

-- Cursor with parameters for supplier purchase history
CREATE OR REPLACE PROCEDURE print_supplier_purchase_history (
    p_supplier_id IN NUMBER,
    p_start_date  IN DATE DEFAULT SYSDATE - 365,
    p_end_date    IN DATE DEFAULT SYSDATE
) IS
    CURSOR purchase_cur (p_sid NUMBER, p_start DATE, p_end DATE) IS
        SELECT
            p.purchase_number,
            p.purchase_date,
            p.total_amount,
            p.purchase_status,
            COUNT(pi.purchase_item_id) AS item_count
        FROM PURCHASES p
        LEFT JOIN PURCHASE_ITEMS pi ON p.purchase_id = pi.purchase_id
        WHERE p.supplier_id = p_sid
        AND p.purchase_date BETWEEN p_start AND p_end
        GROUP BY p.purchase_id, p.purchase_number, p.purchase_date, p.total_amount, p.purchase_status
        ORDER BY p.purchase_date DESC;

    v_supplier_name SUPPLIERS.supplier_name%TYPE;
    v_total_amount  NUMBER(14,2) := 0;
    v_purchase_count NUMBER := 0;
BEGIN
    -- Get supplier name
    SELECT supplier_name INTO v_supplier_name
    FROM SUPPLIERS
    WHERE supplier_id = p_supplier_id;

    DBMS_OUTPUT.PUT_LINE('Purchase History for: ' || v_supplier_name);
    DBMS_OUTPUT.PUT_LINE('Period: ' || TO_CHAR(p_start_date, 'DD-MON-YYYY') || ' to ' || TO_CHAR(p_end_date, 'DD-MON-YYYY'));
    DBMS_OUTPUT.PUT_LINE('PO Number    | Date       | Amount       | Status      | Items');
    DBMS_OUTPUT.PUT_LINE('-------------|------------|--------------|-------------|------');

    FOR rec IN purchase_cur(p_supplier_id, p_start_date, p_end_date) LOOP
        DBMS_OUTPUT.PUT_LINE(
            RPAD(rec.purchase_number, 13) || '| ' ||
            TO_CHAR(rec.purchase_date, 'DD-MON-YYYY') || ' | ' ||
            LPAD(TO_CHAR(rec.total_amount, 'FM999,999,990.00'), 12) || ' | ' ||
            RPAD(rec.purchase_status, 11) || ' | ' ||
            rec.item_count
        );
        v_total_amount := v_total_amount + rec.total_amount;
        v_purchase_count := v_purchase_count + 1;
    END LOOP;

    DBMS_OUTPUT.PUT_LINE('-------------|------------|--------------|-------------|------');
    DBMS_OUTPUT.PUT_LINE('Total Purchases: ' || v_purchase_count || ' | Total Amount: ' || TO_CHAR(v_total_amount, 'FM999,999,990.00'));

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('Supplier not found: ' || p_supplier_id);
    WHEN OTHERS THEN
        DBMS_OUTPUT.PUT_LINE('Error: ' || SQLERRM);
END;
/

-- Cursor FOR UPDATE for inventory adjustment
CREATE OR REPLACE PROCEDURE adjust_inventory_quantity (
    p_inventory_id IN NUMBER,
    p_adjustment   IN NUMBER,  -- Positive for stock-in, negative for stock-out
    p_reason       IN VARCHAR2
) IS
    v_current_qty INVENTORY.quantity_available%TYPE;
    v_new_qty     NUMBER;
    v_item_name   VARCHAR2(200);
BEGIN
    -- Lock the row for update
    SELECT quantity_available,
           COALESCE(p.product_name, m.material_name)
    INTO v_current_qty, v_item_name
    FROM INVENTORY i
    LEFT JOIN PRODUCTS p ON i.product_id = p.product_id
    LEFT JOIN MATERIALS m ON i.material_id = m.material_id
    WHERE i.inventory_id = p_inventory_id
    FOR UPDATE;

    v_new_qty := v_current_qty + p_adjustment;

    IF v_new_qty < 0 THEN
        RAISE_APPLICATION_ERROR(-20001, 'Insufficient stock for ' || v_item_name ||
            '. Current: ' || v_current_qty || ', Requested adjustment: ' || p_adjustment);
    END IF;

    UPDATE INVENTORY
    SET quantity_available = v_new_qty,
        last_updated = CURRENT_TIMESTAMP
    WHERE inventory_id = p_inventory_id;

    DBMS_OUTPUT.PUT_LINE('Inventory adjusted for ' || v_item_name);
    DBMS_OUTPUT.PUT_LINE('Previous: ' || v_current_qty || ', Adjustment: ' || p_adjustment || ', New: ' || v_new_qty);
    DBMS_OUTPUT.PUT_LINE('Reason: ' || p_reason);

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20002, 'Inventory record not found: ' || p_inventory_id);
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- ============================================================================
-- 3. STORED PROCEDURES - Business Logic
-- ============================================================================

-- Procedure 1: Add Supplier Purchase
CREATE OR REPLACE PROCEDURE add_supplier_purchase (
    p_supplier_id     IN NUMBER,
    p_purchase_number IN VARCHAR2,
    p_purchase_date   IN DATE,
    p_remarks         IN VARCHAR2 DEFAULT NULL,
    p_purchase_id     OUT NUMBER
) IS
    v_supplier_status SUPPLIERS.status%TYPE;
BEGIN
    -- Validate supplier
    SELECT status INTO v_supplier_status FROM SUPPLIERS WHERE supplier_id = p_supplier_id;

    IF v_supplier_status != 'ACTIVE' THEN
        RAISE_APPLICATION_ERROR(-20010, 'Supplier is not active');
    END IF;

    -- Check duplicate purchase number
    IF (SELECT COUNT(*) FROM PURCHASES WHERE purchase_number = p_purchase_number) > 0 THEN
        RAISE_APPLICATION_ERROR(-20011, 'Purchase number already exists: ' || p_purchase_number);
    END IF;

    -- Insert purchase header
    INSERT INTO PURCHASES (supplier_id, purchase_number, purchase_date, total_amount, purchase_status, remarks)
    VALUES (p_supplier_id, p_purchase_number, p_purchase_date, 0, 'PENDING', p_remarks)
    RETURNING purchase_id INTO p_purchase_id;

    DBMS_OUTPUT.PUT_LINE('Purchase created: ' || p_purchase_number || ' (ID: ' || p_purchase_id || ')');

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20012, 'Supplier not found: ' || p_supplier_id);
    WHEN OTHERS THEN
        RAISE;
END;
/

-- Procedure 2: Add Purchase Item (Material or Product)
CREATE OR REPLACE PROCEDURE add_purchase_item (
    p_purchase_id IN NUMBER,
    p_material_id IN NUMBER DEFAULT NULL,
    p_product_id  IN NUMBER DEFAULT NULL,
    p_quantity    IN NUMBER,
    p_unit_price  IN NUMBER
) IS
    v_purchase_status PURCHASES.purchase_status%TYPE;
    v_item_count      NUMBER;
BEGIN
    -- Validate purchase exists and is PENDING
    SELECT purchase_status INTO v_purchase_status FROM PURCHASES WHERE purchase_id = p_purchase_id;

    IF v_purchase_status != 'PENDING' THEN
        RAISE_APPLICATION_ERROR(-20020, 'Cannot add items to non-PENDING purchase');
    END IF;

    -- Validate exactly one of material_id or product_id
    IF (p_material_id IS NULL AND p_product_id IS NULL) OR
       (p_material_id IS NOT NULL AND p_product_id IS NOT NULL) THEN
        RAISE_APPLICATION_ERROR(-20021, 'Exactly one of material_id or product_id must be provided');
    END IF;

    -- Validate material exists
    IF p_material_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_item_count FROM MATERIALS WHERE material_id = p_material_id AND status = 'ACTIVE';
        IF v_item_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20022, 'Material not found or inactive: ' || p_material_id);
        END IF;
    END IF;

    -- Validate product exists
    IF p_product_id IS NOT NULL THEN
        SELECT COUNT(*) INTO v_item_count FROM PRODUCTS WHERE product_id = p_product_id AND status = 'ACTIVE';
        IF v_item_count = 0 THEN
            RAISE_APPLICATION_ERROR(-20023, 'Product not found or inactive: ' || p_product_id);
        END IF;
    END IF;

    -- Insert item
    INSERT INTO PURCHASE_ITEMS (purchase_id, material_id, product_id, quantity, unit_price)
    VALUES (p_purchase_id, p_material_id, p_product_id, p_quantity, p_unit_price);

    DBMS_OUTPUT.PUT_LINE('Purchase item added to purchase ' || p_purchase_id);

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20024, 'Purchase not found: ' || p_purchase_id);
    WHEN OTHERS THEN
        RAISE;
END;
/

-- Procedure 3: Complete Purchase and Update Inventory
CREATE OR REPLACE PROCEDURE complete_purchase (
    p_purchase_id IN NUMBER
) IS
    v_total_amount    NUMBER(14,2) := 0;
    v_purchase_status PURCHASES.purchase_status%TYPE;

    CURSOR item_cur IS
        SELECT pi.purchase_item_id, pi.material_id, pi.product_id, pi.quantity, pi.unit_price, pi.total_price,
               COALESCE(m.unit, p.unit) AS unit,
               COALESCE(m.material_name, p.product_name) AS item_name
        FROM PURCHASE_ITEMS pi
        LEFT JOIN MATERIALS m ON pi.material_id = m.material_id
        LEFT JOIN PRODUCTS p ON pi.product_id = p.product_id
        WHERE pi.purchase_id = p_purchase_id;
BEGIN
    -- Check purchase status
    SELECT purchase_status INTO v_purchase_status FROM PURCHASES WHERE purchase_id = p_purchase_id;

    IF v_purchase_status != 'PENDING' THEN
        RAISE_APPLICATION_ERROR(-20030, 'Purchase is not in PENDING status');
    END IF;

    -- Process each item and update inventory
    FOR item IN item_cur LOOP
        v_total_amount := v_total_amount + item.total_price;

        IF item.material_id IS NOT NULL THEN
            -- Update material inventory
            MERGE INTO INVENTORY inv
            USING (SELECT item.material_id AS mat_id, item.quantity AS qty, item.unit AS un FROM DUAL) src
            ON (inv.material_id = src.mat_id)
            WHEN MATCHED THEN
                UPDATE SET inv.quantity_available = inv.quantity_available + src.qty,
                           inv.last_updated = CURRENT_TIMESTAMP
            WHEN NOT MATCHED THEN
                INSERT (material_id, quantity_available, minimum_stock, unit, last_updated)
                VALUES (src.mat_id, src.qty, 0, src.un, CURRENT_TIMESTAMP);

            DBMS_OUTPUT.PUT_LINE('Material stock updated: ' || item.item_name || ' +' || item.quantity || ' ' || item.unit);

        ELSIF item.product_id IS NOT NULL THEN
            -- Update product inventory
            MERGE INTO INVENTORY inv
            USING (SELECT item.product_id AS prod_id, item.quantity AS qty, item.unit AS un FROM DUAL) src
            ON (inv.product_id = src.prod_id)
            WHEN MATCHED THEN
                UPDATE SET inv.quantity_available = inv.quantity_available + src.qty,
                           inv.last_updated = CURRENT_TIMESTAMP
            WHEN NOT MATCHED THEN
                INSERT (product_id, quantity_available, minimum_stock, unit, last_updated)
                VALUES (src.prod_id, src.qty, 0, src.un, CURRENT_TIMESTAMP);

            DBMS_OUTPUT.PUT_LINE('Product stock updated: ' || item.item_name || ' +' || item.quantity || ' ' || item.unit);
        END IF;
    END LOOP;

    -- Update purchase header
    UPDATE PURCHASES
    SET total_amount = v_total_amount,
        purchase_status = 'COMPLETED'
    WHERE purchase_id = p_purchase_id;

    DBMS_OUTPUT.PUT_LINE('Purchase completed: ' || p_purchase_id || ', Total: ' || TO_CHAR(v_total_amount, 'FM999,999,990.00'));

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20031, 'Purchase not found: ' || p_purchase_id);
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Procedure 4: Calculate Required Raw Materials for Production
CREATE OR REPLACE PROCEDURE calculate_production_materials (
    p_product_id    IN NUMBER,
    p_quantity      IN NUMBER,
    p_result_cursor OUT SYS_REFCURSOR
) IS
    v_product_count NUMBER;
BEGIN
    -- Validate product
    SELECT COUNT(*)
    INTO v_product_count
    FROM PRODUCTS
    WHERE product_id = p_product_id
      AND status = 'ACTIVE';

    IF v_product_count = 0 THEN
        RAISE_APPLICATION_ERROR(-20040, 'Product not found or inactive: ' || p_product_id);
    END IF;

    IF p_quantity <= 0 THEN
        RAISE_APPLICATION_ERROR(-20041, 'Production quantity must be positive');
    END IF;

    OPEN p_result_cursor FOR
        SELECT
            b.bom_id,
            m.material_id,
            m.material_code,
            m.material_name,
            m.unit,
            m.unit_cost,
            b.quantity_required,
            b.wastage_percentage,
            -- Calculate total required including wastage
            ROUND(b.quantity_required * p_quantity * (1 + b.wastage_percentage / 100), 4) AS total_required,
            -- Calculate estimated cost
            ROUND(b.quantity_required * p_quantity * (1 + b.wastage_percentage / 100) * m.unit_cost, 2) AS estimated_cost,
            -- Current available stock
            COALESCE(i.quantity_available, 0) AS available_stock,
            -- Shortfall
            GREATEST(0, ROUND(b.quantity_required * p_quantity * (1 + b.wastage_percentage / 100), 4) - COALESCE(i.quantity_available, 0)) AS shortfall
        FROM BILL_OF_MATERIALS b
        JOIN MATERIALS m ON b.material_id = m.material_id
        LEFT JOIN INVENTORY i ON m.material_id = i.material_id
        WHERE b.product_id = p_product_id
        ORDER BY m.material_code;

    DBMS_OUTPUT.PUT_LINE('Material requirements calculated for product ' || p_product_id || ' x ' || p_quantity);

EXCEPTION
    WHEN OTHERS THEN
        RAISE;
END;
/

-- Procedure 5: Complete Production
CREATE OR REPLACE PROCEDURE complete_production (
    p_production_id IN NUMBER,
    p_quantity_produced IN NUMBER,
    p_quantity_rejected IN NUMBER DEFAULT 0,
    p_remarks       IN VARCHAR2 DEFAULT NULL
) IS
    v_production_status PRODUCTION.production_status%TYPE;
    v_product_id        PRODUCTION.product_id%TYPE;
    v_quantity_planned  PRODUCTION.quantity_planned%TYPE;
    v_created_by        PRODUCTION.created_by%TYPE;

    CURSOR bom_cur IS
        SELECT b.material_id, b.quantity_required, b.wastage_percentage, m.material_name, m.unit
        FROM BILL_OF_MATERIALS b
        JOIN MATERIALS m ON b.material_id = m.material_id
        WHERE b.product_id = v_product_id;

    v_total_consumed NUMBER(12,4);
    v_material_shortfall EXCEPTION;
    PRAGMA EXCEPTION_INIT(v_material_shortfall, -20050);
BEGIN
    -- Get production record
    SELECT production_status, product_id, quantity_planned, created_by
    INTO v_production_status, v_product_id, v_quantity_planned, v_created_by
    FROM PRODUCTION
    WHERE production_id = p_production_id;

    -- Validate status
    IF v_production_status NOT IN ('PLANNED', 'IN_PROGRESS') THEN
        RAISE_APPLICATION_ERROR(-20051, 'Production cannot be completed from status: ' || v_production_status);
    END IF;

    -- Validate quantities
    IF p_quantity_produced < 0 OR p_quantity_rejected < 0 THEN
        RAISE_APPLICATION_ERROR(-20052, 'Produced and rejected quantities must be non-negative');
    END IF;

    IF (p_quantity_produced + p_quantity_rejected) > v_quantity_planned * 1.1 THEN
        RAISE_APPLICATION_ERROR(-20053, 'Total produced + rejected exceeds planned quantity by more than 10%');
    END IF;

    -- Check and consume materials
    FOR bom IN bom_cur LOOP
        v_total_consumed := ROUND(bom.quantity_required * p_quantity_produced * (1 + bom.wastage_percentage / 100), 4);

        -- Check available stock
        DECLARE
            v_available INVENTORY.quantity_available%TYPE;
        BEGIN
            SELECT quantity_available INTO v_available
            FROM INVENTORY
            WHERE material_id = bom.material_id;

            IF v_available < v_total_consumed THEN
                RAISE_APPLICATION_ERROR(-20050, 'Insufficient ' || bom.material_name ||
                    '. Required: ' || v_total_consumed || ' ' || bom.unit ||
                    ', Available: ' || v_available || ' ' || bom.unit);
            END IF;

            -- Consume material
            UPDATE INVENTORY
            SET quantity_available = quantity_available - v_total_consumed,
                last_updated = CURRENT_TIMESTAMP
            WHERE material_id = bom.material_id;

            DBMS_OUTPUT.PUT_LINE('Consumed: ' || bom.material_name || ' - ' || v_total_consumed || ' ' || bom.unit);

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20054, 'No inventory record for material: ' || bom.material_name);
        END;
    END LOOP;

    -- Add finished product to inventory
    MERGE INTO INVENTORY inv
    USING (SELECT v_product_id AS prod_id, p_quantity_produced AS qty FROM DUAL) src
    ON (inv.product_id = src.prod_id)
    WHEN MATCHED THEN
        UPDATE SET inv.quantity_available = inv.quantity_available + src.qty,
                   inv.last_updated = CURRENT_TIMESTAMP
    WHEN NOT MATCHED THEN
        INSERT (product_id, quantity_available, minimum_stock, unit, last_updated)
        VALUES (src.prod_id, src.qty, 0, 'PIECE', CURRENT_TIMESTAMP);

    -- Update production record
    UPDATE PRODUCTION
    SET quantity_produced = p_quantity_produced,
        quantity_rejected = p_quantity_rejected,
        production_status = 'COMPLETED',
        remarks = COALESCE(remarks, '') || ' ' || COALESCE(p_remarks, ''),
        created_at = CURRENT_TIMESTAMP
    WHERE production_id = p_production_id;

    DBMS_OUTPUT.PUT_LINE('Production completed: ' || p_production_id);
    DBMS_OUTPUT.PUT_LINE('Produced: ' || p_quantity_produced || ', Rejected: ' || p_quantity_rejected);
    DBMS_OUTPUT.PUT_LINE('Finished product added to inventory');

    COMMIT;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RAISE_APPLICATION_ERROR(-20055, 'Production record not found: ' || p_production_id);
    WHEN OTHERS THEN
        ROLLBACK;
        RAISE;
END;
/

-- Procedure 6: Calculate Available Stock
CREATE OR REPLACE PROCEDURE calculate_available_stock (
    p_product_id IN NUMBER DEFAULT NULL,
    p_material_id IN NUMBER DEFAULT NULL,
    p_result_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    IF p_product_id IS NOT NULL AND p_material_id IS NOT NULL THEN
        RAISE_APPLICATION_ERROR(-20060, 'Provide either product_id or material_id, not both');
    END IF;

    IF p_product_id IS NOT NULL THEN
        OPEN p_result_cursor FOR
            SELECT
                'PRODUCT' AS item_type,
                p.product_id,
                p.product_code,
                p.product_name,
                i.quantity_available,
                i.minimum_stock,
                i.unit,
                CASE WHEN i.quantity_available <= i.minimum_stock THEN 'LOW' ELSE 'OK' END AS stock_status,
                i.last_updated
            FROM PRODUCTS p
            JOIN INVENTORY i ON p.product_id = i.product_id
            WHERE p.product_id = p_product_id;
    ELSIF p_material_id IS NOT NULL THEN
        OPEN p_result_cursor FOR
            SELECT
                'MATERIAL' AS item_type,
                m.material_id,
                m.material_code,
                m.material_name,
                i.quantity_available,
                i.minimum_stock,
                i.unit,
                CASE WHEN i.quantity_available <= i.minimum_stock THEN 'LOW' ELSE 'OK' END AS stock_status,
                i.last_updated
            FROM MATERIALS m
            JOIN INVENTORY i ON m.material_id = i.material_id
            WHERE m.material_id = p_material_id;
    ELSE
        OPEN p_result_cursor FOR
            SELECT
                'PRODUCT' AS item_type,
                p.product_id,
                p.product_code,
                p.product_name,
                i.quantity_available,
                i.minimum_stock,
                i.unit,
                CASE WHEN i.quantity_available <= i.minimum_stock THEN 'LOW' ELSE 'OK' END AS stock_status,
                i.last_updated
            FROM PRODUCTS p
            JOIN INVENTORY i ON p.product_id = i.product_id
            UNION ALL
            SELECT
                'MATERIAL' AS item_type,
                m.material_id,
                m.material_code,
                m.material_name,
                i.quantity_available,
                i.minimum_stock,
                i.unit,
                CASE WHEN i.quantity_available <= i.minimum_stock THEN 'LOW' ELSE 'OK' END AS stock_status,
                i.last_updated
            FROM MATERIALS m
            JOIN INVENTORY i ON m.material_id = i.material_id
            ORDER BY item_type, stock_status DESC, quantity_available ASC;
    END IF;
END;
/

-- Procedure 7: Calculate Total Inventory Value
CREATE OR REPLACE PROCEDURE calculate_inventory_value (
    p_result_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_result_cursor FOR
        SELECT
            'PRODUCT' AS item_type,
            p.product_code,
            p.product_name,
            i.quantity_available,
            p.unit_cost AS unit_value,
            (i.quantity_available * p.unit_cost) AS total_value
        FROM PRODUCTS p
        JOIN INVENTORY i ON p.product_id = i.product_id
        WHERE i.quantity_available > 0
        UNION ALL
        SELECT
            'MATERIAL' AS item_type,
            m.material_code,
            m.material_name,
            i.quantity_available,
            m.unit_cost AS unit_value,
            (i.quantity_available * m.unit_cost) AS total_value
        FROM MATERIALS m
        JOIN INVENTORY i ON m.material_id = i.material_id
        WHERE i.quantity_available > 0
        ORDER BY item_type, total_value DESC;
END;
/

-- Procedure 8: Identify Low Stock Products/Materials
CREATE OR REPLACE PROCEDURE identify_low_stock (
    p_threshold_pct IN NUMBER DEFAULT 100, -- 100% = at or below minimum stock
    p_result_cursor OUT SYS_REFCURSOR
) IS
BEGIN
    OPEN p_result_cursor FOR
        SELECT
            'PRODUCT' AS item_type,
            p.product_id,
            p.product_code,
            p.product_name,
            i.quantity_available,
            i.minimum_stock,
            i.unit,
            ROUND((i.quantity_available / NULLIF(i.minimum_stock, 0)) * 100, 1) AS stock_pct,
            i.last_updated
        FROM PRODUCTS p
        JOIN INVENTORY i ON p.product_id = i.product_id
        WHERE i.quantity_available <= (i.minimum_stock * p_threshold_pct / 100)
        UNION ALL
        SELECT
            'MATERIAL' AS item_type,
            m.material_id,
            m.material_code,
            m.material_name,
            i.quantity_available,
            i.minimum_stock,
            i.unit,
            ROUND((i.quantity_available / NULLIF(i.minimum_stock, 0)) * 100, 1) AS stock_pct,
            i.last_updated
        FROM MATERIALS m
        JOIN INVENTORY i ON m.material_id = i.material_id
        WHERE i.quantity_available <= (i.minimum_stock * p_threshold_pct / 100)
        ORDER BY item_type, stock_pct ASC;
END;
/

PROMPT PL/SQL Procedures created successfully