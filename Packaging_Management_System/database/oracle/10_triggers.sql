-- ============================================================================
-- Packaging Manufacturing & Management System - PL/SQL Triggers
-- ============================================================================

-- Prevent row-level checks from querying child tables while foreign-key
-- cascades are changing those same tables.
ALTER TABLE PRODUCT_COMPATIBILITY DROP CONSTRAINT fk_compat_container;
ALTER TABLE PRODUCT_COMPATIBILITY ADD CONSTRAINT fk_compat_container
    FOREIGN KEY (container_product_id) REFERENCES PRODUCTS(product_id);
ALTER TABLE PRODUCT_COMPATIBILITY DROP CONSTRAINT fk_compat_component;
ALTER TABLE PRODUCT_COMPATIBILITY ADD CONSTRAINT fk_compat_component
    FOREIGN KEY (component_product_id) REFERENCES PRODUCTS(product_id);
ALTER TABLE BILL_OF_MATERIALS DROP CONSTRAINT fk_bom_product;
ALTER TABLE BILL_OF_MATERIALS ADD CONSTRAINT fk_bom_product
    FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id);
ALTER TABLE BILL_OF_MATERIALS DROP CONSTRAINT fk_bom_material;
ALTER TABLE BILL_OF_MATERIALS ADD CONSTRAINT fk_bom_material
    FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id);
ALTER TABLE PURCHASE_ITEMS DROP CONSTRAINT fk_pi_material;
ALTER TABLE PURCHASE_ITEMS ADD CONSTRAINT fk_pi_material
    FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id);
ALTER TABLE PURCHASE_ITEMS DROP CONSTRAINT fk_pi_product;
ALTER TABLE PURCHASE_ITEMS ADD CONSTRAINT fk_pi_product
    FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id);
ALTER TABLE INVENTORY DROP CONSTRAINT fk_inv_product;
ALTER TABLE INVENTORY ADD CONSTRAINT fk_inv_product
    FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id);
ALTER TABLE INVENTORY DROP CONSTRAINT fk_inv_material;
ALTER TABLE INVENTORY ADD CONSTRAINT fk_inv_material
    FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id);
ALTER TABLE PRODUCTION DROP CONSTRAINT fk_prod_product;
ALTER TABLE PRODUCTION ADD CONSTRAINT fk_prod_product
    FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id);

-- ============================================================================
-- 1. TRIGGER: Update Inventory Last_Updated on Quantity Change
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_inventory_last_updated
BEFORE UPDATE OF quantity_available ON INVENTORY
FOR EACH ROW
BEGIN
    :NEW.last_updated := CURRENT_TIMESTAMP;
END;
/

-- ============================================================================
-- 2. TRIGGER: Prevent Negative Inventory
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_prevent_negative_inventory
BEFORE UPDATE OF quantity_available ON INVENTORY
FOR EACH ROW
BEGIN
    IF :NEW.quantity_available < 0 THEN
        RAISE_APPLICATION_ERROR(-20100, 'Inventory quantity cannot be negative. Current: ' || :OLD.quantity_available || ', Attempted: ' || :NEW.quantity_available);
    END IF;
END;
/

-- ============================================================================
-- 3. TRIGGER: Auto-create Inventory Record for New Product
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auto_create_product_inventory
AFTER INSERT ON PRODUCTS
FOR EACH ROW
BEGIN
    IF :NEW.status = 'ACTIVE' THEN
        MERGE INTO INVENTORY inv
        USING (SELECT :NEW.product_id AS prod_id FROM DUAL) src
        ON (inv.product_id = src.prod_id)
        WHEN NOT MATCHED THEN
            INSERT (product_id, quantity_available, minimum_stock, unit, last_updated)
            VALUES (src.prod_id, 0, 100, 'PIECE', CURRENT_TIMESTAMP);
    END IF;
END;
/

-- ============================================================================
-- 4. TRIGGER: Auto-create Inventory Record for New Material
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_auto_create_material_inventory
AFTER INSERT ON MATERIALS
FOR EACH ROW
BEGIN
    IF :NEW.status = 'ACTIVE' THEN
        MERGE INTO INVENTORY inv
        USING (SELECT :NEW.material_id AS mat_id, :NEW.unit AS un FROM DUAL) src
        ON (inv.material_id = src.mat_id)
        WHEN NOT MATCHED THEN
            INSERT (material_id, quantity_available, minimum_stock, unit, last_updated)
            VALUES (src.mat_id, 0, 50, src.un, CURRENT_TIMESTAMP);
    END IF;
END;
/

-- ============================================================================
-- 5. TRIGGER: Update Purchase Total Amount on Item Insert/Update/Delete
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_purchase_items_total
FOR INSERT OR UPDATE OR DELETE ON PURCHASE_ITEMS
COMPOUND TRIGGER
    TYPE t_purchase_ids IS TABLE OF BOOLEAN INDEX BY PLS_INTEGER;
    g_purchase_ids t_purchase_ids;

    AFTER EACH ROW IS
    BEGIN
        IF INSERTING OR UPDATING THEN
            g_purchase_ids(:NEW.purchase_id) := TRUE;
        END IF;

        IF DELETING OR UPDATING THEN
            g_purchase_ids(:OLD.purchase_id) := TRUE;
        END IF;
    END AFTER EACH ROW;

    AFTER STATEMENT IS
        v_purchase_id PLS_INTEGER;
    BEGIN
        v_purchase_id := g_purchase_ids.FIRST;
        WHILE v_purchase_id IS NOT NULL LOOP
            UPDATE PURCHASES p
            SET total_amount = (
                SELECT COALESCE(SUM(pi.total_price), 0)
                FROM PURCHASE_ITEMS pi
                WHERE pi.purchase_id = v_purchase_id
            )
            WHERE p.purchase_id = v_purchase_id;

            v_purchase_id := g_purchase_ids.NEXT(v_purchase_id);
        END LOOP;
    END AFTER STATEMENT;
END;
/

-- ============================================================================
-- 6. TRIGGER: Validate Production Status Transitions
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_validate_production_status
BEFORE UPDATE OF production_status ON PRODUCTION
FOR EACH ROW
BEGIN
    -- Valid transitions:
    -- PLANNED -> IN_PROGRESS, CANCELLED
    -- IN_PROGRESS -> COMPLETED, CANCELLED
    -- COMPLETED -> (no transitions allowed)
    -- CANCELLED -> (no transitions allowed)

    IF :OLD.production_status = 'PLANNED' THEN
        IF :NEW.production_status NOT IN ('IN_PROGRESS', 'CANCELLED') THEN
            RAISE_APPLICATION_ERROR(-20110, 'Invalid status transition from PLANNED to ' || :NEW.production_status);
        END IF;
    ELSIF :OLD.production_status = 'IN_PROGRESS' THEN
        IF :NEW.production_status NOT IN ('COMPLETED', 'CANCELLED') THEN
            RAISE_APPLICATION_ERROR(-20111, 'Invalid status transition from IN_PROGRESS to ' || :NEW.production_status);
        END IF;
    ELSIF :OLD.production_status IN ('COMPLETED', 'CANCELLED') THEN
        RAISE_APPLICATION_ERROR(-20112, 'Cannot change status from ' || :OLD.production_status);
    END IF;
END;
/

-- ============================================================================
-- 7. TRIGGER: Auto-set Production Number on Insert
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_production_number
BEFORE INSERT ON PRODUCTION
FOR EACH ROW
BEGIN
    IF :NEW.production_number IS NULL THEN
        :NEW.production_number := get_next_production_number();
    END IF;

    IF :NEW.created_at IS NULL THEN
        :NEW.created_at := CURRENT_TIMESTAMP;
    END IF;
END;
/

-- ============================================================================
-- 8. TRIGGER: Auto-set Purchase Number on Insert
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_purchase_number
BEFORE INSERT ON PURCHASES
FOR EACH ROW
BEGIN
    IF :NEW.purchase_number IS NULL THEN
        :NEW.purchase_number := get_next_purchase_number();
    END IF;
END;
/

-- ============================================================================
-- 9. TRIGGER: Log Production Completion (Audit)
-- ============================================================================
-- Create audit table first
BEGIN
    EXECUTE IMMEDIATE q'[
        CREATE TABLE production_audit (
            audit_id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            production_id     NUMBER NOT NULL,
            production_number VARCHAR2(50),
            product_id        NUMBER,
            product_code      VARCHAR2(50),
            old_status        VARCHAR2(20),
            new_status        VARCHAR2(20),
            quantity_planned  NUMBER,
            quantity_produced NUMBER,
            quantity_rejected NUMBER,
            changed_by        NUMBER,
            changed_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]';
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE != -955 THEN RAISE; END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_production_audit
AFTER UPDATE OF production_status, quantity_produced, quantity_rejected ON PRODUCTION
FOR EACH ROW
BEGIN
    IF :OLD.production_status != :NEW.production_status
       OR :OLD.quantity_produced != :NEW.quantity_produced
       OR :OLD.quantity_rejected != :NEW.quantity_rejected THEN

        DECLARE
            v_product_code PRODUCTS.product_code%TYPE;
        BEGIN
            SELECT product_code INTO v_product_code FROM PRODUCTS WHERE product_id = :NEW.product_id;

            INSERT INTO production_audit (
                production_id, production_number, product_id, product_code,
                old_status, new_status, quantity_planned, quantity_produced, quantity_rejected,
                changed_by
            ) VALUES (
                :NEW.production_id, :NEW.production_number, :NEW.product_id, v_product_code,
                :OLD.production_status, :NEW.production_status,
                :NEW.quantity_planned, :NEW.quantity_produced, :NEW.quantity_rejected,
                :NEW.created_by
            );
        END;
    END IF;
END;
/

-- ============================================================================
-- 10. TRIGGER: Log Inventory Changes (Audit)
-- ============================================================================
BEGIN
    EXECUTE IMMEDIATE q'[
        CREATE TABLE inventory_audit (
            audit_id          NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            inventory_id      NUMBER NOT NULL,
            item_type         VARCHAR2(20),
            item_code         VARCHAR2(50),
            item_name         VARCHAR2(200),
            old_quantity      NUMBER,
            new_quantity      NUMBER,
            change_reason     VARCHAR2(200),
            changed_by        NUMBER,
            changed_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        )
    ]';
EXCEPTION WHEN OTHERS THEN
    IF SQLCODE != -955 THEN RAISE; END IF;
END;
/

CREATE OR REPLACE TRIGGER trg_inventory_audit
AFTER UPDATE OF quantity_available ON INVENTORY
FOR EACH ROW
BEGIN
    IF :OLD.quantity_available != :NEW.quantity_available THEN
        DECLARE
            v_item_type VARCHAR2(20);
            v_item_code VARCHAR2(50);
            v_item_name VARCHAR2(200);
        BEGIN
            IF :NEW.product_id IS NOT NULL THEN
                SELECT 'PRODUCT', product_code, product_name
                INTO v_item_type, v_item_code, v_item_name
                FROM PRODUCTS WHERE product_id = :NEW.product_id;
            ELSIF :NEW.material_id IS NOT NULL THEN
                SELECT 'MATERIAL', material_code, material_name
                INTO v_item_type, v_item_code, v_item_name
                FROM MATERIALS WHERE material_id = :NEW.material_id;
            END IF;

            INSERT INTO inventory_audit (
                inventory_id, item_type, item_code, item_name,
                old_quantity, new_quantity, changed_at
            ) VALUES (
                :NEW.inventory_id, v_item_type, v_item_code, v_item_name,
                :OLD.quantity_available, :NEW.quantity_available,
                COALESCE(:NEW.last_updated, CURRENT_TIMESTAMP)
            );
        END;
    END IF;
END;
/

-- ============================================================================
-- 11. TRIGGER: Validate BOM Material Exists in Inventory
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_validate_bom_material
BEFORE INSERT OR UPDATE ON BILL_OF_MATERIALS
FOR EACH ROW
DECLARE
    v_inv_count NUMBER;
BEGIN
    SELECT COUNT(*) INTO v_inv_count
    FROM INVENTORY
    WHERE material_id = :NEW.material_id;

    IF v_inv_count = 0 THEN
        -- Auto-create inventory record with zero stock
        INSERT INTO INVENTORY (material_id, quantity_available, minimum_stock, unit, last_updated)
        VALUES (:NEW.material_id, 0, 0, :NEW.unit, CURRENT_TIMESTAMP);
    END IF;
END;
/

-- ============================================================================
-- 12. TRIGGER: Prevent Deletion of Referenced Products
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_prevent_product_delete
BEFORE DELETE ON PRODUCTS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    -- Check BOM
    SELECT COUNT(*) INTO v_count FROM BILL_OF_MATERIALS WHERE product_id = :OLD.product_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20120, 'Cannot delete product: referenced in Bill of Materials');
    END IF;

    -- Check Compatibility (as container)
    SELECT COUNT(*) INTO v_count FROM PRODUCT_COMPATIBILITY WHERE container_product_id = :OLD.product_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20121, 'Cannot delete product: referenced in Compatibility as container');
    END IF;

    -- Check Compatibility (as component)
    SELECT COUNT(*) INTO v_count FROM PRODUCT_COMPATIBILITY WHERE component_product_id = :OLD.product_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20122, 'Cannot delete product: referenced in Compatibility as component');
    END IF;

    -- Check Production
    SELECT COUNT(*) INTO v_count FROM PRODUCTION WHERE product_id = :OLD.product_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20123, 'Cannot delete product: referenced in Production records');
    END IF;

    -- Check Purchase Items
    SELECT COUNT(*) INTO v_count FROM PURCHASE_ITEMS WHERE product_id = :OLD.product_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20124, 'Cannot delete product: referenced in Purchase Items');
    END IF;

    -- Check Inventory
    SELECT COUNT(*) INTO v_count FROM INVENTORY WHERE product_id = :OLD.product_id AND quantity_available > 0;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20125, 'Cannot delete product: has inventory stock');
    END IF;
END;
/

-- ============================================================================
-- 13. TRIGGER: Prevent Deletion of Referenced Materials
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_prevent_material_delete
BEFORE DELETE ON MATERIALS
FOR EACH ROW
DECLARE
    v_count NUMBER;
BEGIN
    -- Check BOM
    SELECT COUNT(*) INTO v_count FROM BILL_OF_MATERIALS WHERE material_id = :OLD.material_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20130, 'Cannot delete material: referenced in Bill of Materials');
    END IF;

    -- Check Purchase Items
    SELECT COUNT(*) INTO v_count FROM PURCHASE_ITEMS WHERE material_id = :OLD.material_id;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20131, 'Cannot delete material: referenced in Purchase Items');
    END IF;

    -- Check Inventory with stock
    SELECT COUNT(*) INTO v_count FROM INVENTORY WHERE material_id = :OLD.material_id AND quantity_available > 0;
    IF v_count > 0 THEN
        RAISE_APPLICATION_ERROR(-20132, 'Cannot delete material: has inventory stock');
    END IF;
END;
/

-- ============================================================================
-- 14. TRIGGER: Update Product Specification JSON Timestamp
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_product_json_updated
BEFORE UPDATE ON product_json_specs
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- ============================================================================
-- 15. TRIGGER: Update Material Properties JSON Timestamp
-- ============================================================================
CREATE OR REPLACE TRIGGER trg_material_json_updated
BEFORE UPDATE ON material_json_properties
FOR EACH ROW
BEGIN
    :NEW.updated_at := CURRENT_TIMESTAMP;
END;
/

-- ============================================================================
-- TRIGGER CREATION COMPLETE
-- ============================================================================
PROMPT Triggers created successfully