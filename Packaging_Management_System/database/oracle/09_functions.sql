-- ============================================================================
-- Packaging Manufacturing & Management System - PL/SQL Functions
-- ============================================================================

-- ============================================================================
-- 1. FUNCTION: Get Material Cost for Production
-- ============================================================================
CREATE OR REPLACE FUNCTION get_material_cost_for_production (
    p_product_id   IN NUMBER,
    p_quantity     IN NUMBER,
    p_material_id  IN NUMBER DEFAULT NULL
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
    WHERE b.product_id = p_product_id
      AND (p_material_id IS NULL OR b.material_id = p_material_id);

    RETURN v_total_cost;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- ============================================================================
-- 2. FUNCTION: Check Material Availability
-- ============================================================================
CREATE OR REPLACE FUNCTION check_material_availability (
    p_product_id IN NUMBER,
    p_quantity   IN NUMBER
) RETURN VARCHAR2 IS
    v_shortfall_count NUMBER := 0;
    v_material_name   MATERIALS.material_name%TYPE;
    v_required        NUMBER;
    v_available       NUMBER;
BEGIN
    IF p_quantity <= 0 THEN
        RETURN 'INVALID_QUANTITY';
    END IF;

    FOR rec IN (
        SELECT
            m.material_name,
            ROUND(b.quantity_required * p_quantity * (1 + b.wastage_percentage / 100), 4) AS required_qty,
            COALESCE(i.quantity_available, 0) AS available_qty
        FROM BILL_OF_MATERIALS b
        JOIN MATERIALS m ON b.material_id = m.material_id
        LEFT JOIN INVENTORY i ON m.material_id = i.material_id
        WHERE b.product_id = p_product_id
    ) LOOP
        IF rec.available_qty < rec.required_qty THEN
            v_shortfall_count := v_shortfall_count + 1;
        END IF;
    END LOOP;

    IF v_shortfall_count = 0 THEN
        RETURN 'AVAILABLE';
    ELSE
        RETURN 'SHORTFALL_' || v_shortfall_count || '_MATERIALS';
    END IF;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/

-- ============================================================================
-- 3. FUNCTION: Get Product Compatibility
-- ============================================================================
CREATE OR REPLACE FUNCTION get_compatible_components (
    p_container_product_id IN NUMBER,
    p_compatibility_type   IN VARCHAR2 DEFAULT 'CAP_FIT'
) RETURN SYS_REFCURSOR IS
    v_cursor SYS_REFCURSOR;
BEGIN
    OPEN v_cursor FOR
        SELECT
            pc.compatibility_id,
            p.product_id,
            p.product_code,
            p.product_name,
            p.product_type,
            pc.compatibility_type,
            pc.notes
        FROM PRODUCT_COMPATIBILITY pc
        JOIN PRODUCTS p ON pc.component_product_id = p.product_id
        WHERE pc.container_product_id = p_container_product_id
        AND (p_compatibility_type IS NULL OR pc.compatibility_type = p_compatibility_type)
        AND p.status = 'ACTIVE'
        ORDER BY p.product_type, p.product_code;

    RETURN v_cursor;
END;
/

-- ============================================================================
-- 4. FUNCTION: Calculate Inventory Value by Category
-- ============================================================================
CREATE OR REPLACE FUNCTION get_inventory_value_by_category (
    p_category IN VARCHAR2 DEFAULT 'ALL' -- 'PRODUCT', 'MATERIAL', 'ALL'
) RETURN NUMBER IS
    v_total_value NUMBER(14,2) := 0;
BEGIN
    IF p_category IN ('PRODUCT', 'ALL') THEN
        SELECT COALESCE(SUM(i.quantity_available * p.unit_cost), 0)
        INTO v_total_value
        FROM INVENTORY i
        JOIN PRODUCTS p ON i.product_id = p.product_id
        WHERE i.quantity_available > 0;
    END IF;

    IF p_category IN ('MATERIAL', 'ALL') THEN
        SELECT COALESCE(SUM(i.quantity_available * m.unit_cost), 0) + v_total_value
        INTO v_total_value
        FROM INVENTORY i
        JOIN MATERIALS m ON i.material_id = m.material_id
        WHERE i.quantity_available > 0;
    END IF;

    RETURN v_total_value;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- ============================================================================
-- 5. FUNCTION: Get Production Efficiency
-- ============================================================================
CREATE OR REPLACE FUNCTION get_production_efficiency (
    p_product_id IN NUMBER DEFAULT NULL,
    p_start_date IN DATE DEFAULT SYSDATE - 30,
    p_end_date   IN DATE DEFAULT SYSDATE
) RETURN NUMBER IS
    v_total_planned   NUMBER := 0;
    v_total_produced  NUMBER := 0;
    v_efficiency      NUMBER := 0;
BEGIN
    IF p_product_id IS NOT NULL THEN
        SELECT COALESCE(SUM(quantity_planned), 0), COALESCE(SUM(quantity_produced), 0)
        INTO v_total_planned, v_total_produced
        FROM PRODUCTION
        WHERE product_id = p_product_id
        AND production_date BETWEEN p_start_date AND p_end_date
        AND production_status = 'COMPLETED';
    ELSE
        SELECT COALESCE(SUM(quantity_planned), 0), COALESCE(SUM(quantity_produced), 0)
        INTO v_total_planned, v_total_produced
        FROM PRODUCTION
        WHERE production_date BETWEEN p_start_date AND p_end_date
        AND production_status = 'COMPLETED';
    END IF;

    IF v_total_planned > 0 THEN
        v_efficiency := ROUND((v_total_produced / v_total_planned) * 100, 2);
    ELSE
        v_efficiency := 0;
    END IF;

    RETURN v_efficiency;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- ============================================================================
-- 6. FUNCTION: Get Supplier Performance
-- ============================================================================
CREATE OR REPLACE FUNCTION get_supplier_performance (
    p_supplier_id IN NUMBER,
    p_start_date  IN DATE DEFAULT SYSDATE - 365,
    p_end_date    IN DATE DEFAULT SYSDATE
) RETURN VARCHAR2 IS
    v_total_purchases  NUMBER := 0;
    v_total_amount     NUMBER := 0;
    v_completed_count  NUMBER := 0;
    v_cancelled_count  NUMBER := 0;
    v_avg_lead_time    NUMBER := 0;
    v_rating           VARCHAR2(50);
BEGIN
    SELECT COUNT(*), COALESCE(SUM(total_amount), 0),
           SUM(CASE WHEN purchase_status = 'COMPLETED' THEN 1 ELSE 0 END),
           SUM(CASE WHEN purchase_status = 'CANCELLED' THEN 1 ELSE 0 END)
    INTO v_total_purchases, v_total_amount, v_completed_count, v_cancelled_count
    FROM PURCHASES
    WHERE supplier_id = p_supplier_id
    AND purchase_date BETWEEN p_start_date AND p_end_date;

    IF v_total_purchases = 0 THEN
        RETURN 'NO_DATA';
    END IF;

    -- Calculate completion rate
    IF v_total_purchases > 0 THEN
        IF (v_completed_count / v_total_purchases) >= 0.95 THEN
            v_rating := 'EXCELLENT';
        ELSIF (v_completed_count / v_total_purchases) >= 0.85 THEN
            v_rating := 'GOOD';
        ELSIF (v_completed_count / v_total_purchases) >= 0.70 THEN
            v_rating := 'AVERAGE';
        ELSE
            v_rating := 'POOR';
        END IF;
    END IF;

    RETURN v_rating || ' | Purchases: ' || v_total_purchases ||
           ' | Completed: ' || v_completed_count ||
           ' | Cancelled: ' || v_cancelled_count ||
           ' | Total Value: ' || TO_CHAR(v_total_amount, 'FM999,999,990.00');
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 'SUPPLIER_NOT_FOUND';
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/

-- ============================================================================
-- 7. FUNCTION: Get Next Production Number
-- ============================================================================
CREATE OR REPLACE FUNCTION get_next_production_number RETURN VARCHAR2 IS
    v_next_num NUMBER;
    v_prefix   VARCHAR2(10) := 'PROD';
    v_date_part VARCHAR2(8) := TO_CHAR(SYSDATE, 'YYYYMMDD');
BEGIN
    SELECT COALESCE(MAX(TO_NUMBER(SUBSTR(production_number, 13))), 0) + 1
    INTO v_next_num
    FROM PRODUCTION
    WHERE production_number LIKE v_prefix || '-' || v_date_part || '-%';

    RETURN v_prefix || '-' || v_date_part || '-' || LPAD(v_next_num, 4, '0');
EXCEPTION
    WHEN OTHERS THEN
        RETURN v_prefix || '-' || v_date_part || '-0001';
END;
/

-- ============================================================================
-- 8. FUNCTION: Get Next Purchase Number
-- ============================================================================
CREATE OR REPLACE FUNCTION get_next_purchase_number RETURN VARCHAR2 IS
    v_next_num NUMBER;
    v_prefix   VARCHAR2(10) := 'PO';
    v_date_part VARCHAR2(8) := TO_CHAR(SYSDATE, 'YYYYMMDD');
BEGIN
    SELECT COALESCE(MAX(TO_NUMBER(SUBSTR(purchase_number, 11))), 0) + 1
    INTO v_next_num
    FROM PURCHASES
    WHERE purchase_number LIKE v_prefix || '-' || v_date_part || '-%';

    RETURN v_prefix || '-' || v_date_part || '-' || LPAD(v_next_num, 4, '0');
EXCEPTION
    WHEN OTHERS THEN
        RETURN v_prefix || '-' || v_date_part || '-0001';
END;
/

-- ============================================================================
-- 9. FUNCTION: Validate BOM Completeness
-- ============================================================================
CREATE OR REPLACE FUNCTION validate_bom_completeness (
    p_product_id IN NUMBER
) RETURN VARCHAR2 IS
    v_bom_count     NUMBER := 0;
    v_missing_mats  NUMBER := 0;
    v_result        VARCHAR2(200);
BEGIN
    -- Count BOM entries
    SELECT COUNT(*) INTO v_bom_count FROM BILL_OF_MATERIALS WHERE product_id = p_product_id;

    IF v_bom_count = 0 THEN
        RETURN 'NO_BOM_DEFINED';
    END IF;

    -- Check if all BOM materials have inventory records
    SELECT COUNT(*) INTO v_missing_mats
    FROM BILL_OF_MATERIALS b
    LEFT JOIN INVENTORY i ON b.material_id = i.material_id
    WHERE b.product_id = p_product_id
    AND i.inventory_id IS NULL;

    IF v_missing_mats > 0 THEN
        v_result := 'INCOMPLETE_INVENTORY_' || v_missing_mats || '_MATERIALS';
    ELSE
        v_result := 'COMPLETE';
    END IF;

    RETURN v_result || ' | BOM_Items: ' || v_bom_count;
EXCEPTION
    WHEN OTHERS THEN
        RETURN 'ERROR';
END;
/

-- ============================================================================
-- 10. FUNCTION: Calculate Reorder Quantity
-- ============================================================================
CREATE OR REPLACE FUNCTION calculate_reorder_quantity (
    p_inventory_id IN NUMBER
) RETURN NUMBER IS
    v_current_qty    INVENTORY.quantity_available%TYPE;
    v_min_stock      INVENTORY.minimum_stock%TYPE;
    v_max_stock      NUMBER := 0;
    v_reorder_qty    NUMBER := 0;
    v_avg_consumption NUMBER := 0;
BEGIN
    SELECT i.quantity_available, i.minimum_stock
    INTO v_current_qty, v_min_stock
    FROM INVENTORY i
    WHERE i.inventory_id = p_inventory_id;

    -- Calculate average daily consumption from production (last 30 days)
    IF (SELECT COUNT(*) FROM INVENTORY i JOIN MATERIALS m ON i.material_id = m.material_id WHERE i.inventory_id = p_inventory_id) > 0 THEN
        -- Material - check BOM consumption
        SELECT COALESCE(AVG(
            b.quantity_required * pr.quantity_produced * (1 + b.wastage_percentage / 100)
        ), 0)
        INTO v_avg_consumption
        FROM INVENTORY i
        JOIN MATERIALS m ON i.material_id = m.material_id
        JOIN BILL_OF_MATERIALS b ON m.material_id = b.material_id
        JOIN PRODUCTION pr ON b.product_id = pr.product_id
        WHERE i.inventory_id = p_inventory_id
        AND pr.production_date >= SYSDATE - 30
        AND pr.production_status = 'COMPLETED';
    END IF;

    -- Simple reorder logic: reorder up to 3x minimum stock or based on consumption
    IF v_avg_consumption > 0 THEN
        -- Reorder 30 days supply + safety stock
        v_reorder_qty := ROUND(v_avg_consumption * 30 + v_min_stock);
    ELSE
        -- Default: reorder to 3x minimum stock
        v_reorder_qty := v_min_stock * 3 - v_current_qty;
    END IF;

    RETURN GREATEST(v_reorder_qty, 0);
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN 0;
    WHEN OTHERS THEN
        RETURN 0;
END;
/

-- ============================================================================
-- 11. FUNCTION: Get Product Specification JSON
-- ============================================================================
CREATE OR REPLACE FUNCTION get_product_spec_json (
    p_product_id IN NUMBER
) RETURN CLOB IS
    v_json CLOB;
BEGIN
    SELECT specifications.getClobVal()
    INTO v_json
    FROM product_json_specs
    WHERE product_id = p_product_id;

    RETURN v_json;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN '{"error": "Product specification not found"}';
    WHEN OTHERS THEN
        RETURN '{"error": "Database error"}';
END;
/

-- ============================================================================
-- 12. FUNCTION: Get Material Properties JSON
-- ============================================================================
CREATE OR REPLACE FUNCTION get_material_props_json (
    p_material_id IN NUMBER
) RETURN CLOB IS
    v_json CLOB;
BEGIN
    SELECT properties.getClobVal()
    INTO v_json
    FROM material_json_properties
    WHERE material_id = p_material_id;

    RETURN v_json;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        RETURN '{"error": "Material properties not found"}';
    WHEN OTHERS THEN
        RETURN '{"error": "Database error"}';
END;
/

PROMPT PL/SQL Functions created successfully