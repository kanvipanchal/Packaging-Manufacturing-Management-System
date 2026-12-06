-- ============================================================================
-- Packaging Manufacturing & Management System - Oracle Schema
-- ============================================================================
-- 10 Main Relational Tables
-- Oracle AI Database 26ai Compatible
-- ============================================================================

-- Drop tables if they exist (for clean re-creation)
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE PRODUCTION CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE INVENTORY CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE PURCHASE_ITEMS CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE PURCHASES CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE BILL_OF_MATERIALS CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE PRODUCT_COMPATIBILITY CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE PRODUCTS CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE MATERIALS CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE SUPPLIERS CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE USERS CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================================
-- 1. USERS TABLE
-- ============================================================================
CREATE TABLE USERS (
    user_id           NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    full_name         VARCHAR2(200) NOT NULL,
    username          VARCHAR2(100) NOT NULL UNIQUE,
    email             VARCHAR2(200) NOT NULL UNIQUE,
    password          VARCHAR2(255) NOT NULL,
    role              VARCHAR2(50) NOT NULL CHECK (role IN ('ADMIN', 'MANAGER', 'INVENTORY_STAFF', 'PRODUCTION_STAFF')),
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL
);

COMMENT ON TABLE USERS IS 'System users with role-based access';
COMMENT ON COLUMN USERS.role IS 'ADMIN, MANAGER, INVENTORY_STAFF, PRODUCTION_STAFF';

-- ============================================================================
-- 2. SUPPLIERS TABLE
-- ============================================================================
CREATE TABLE SUPPLIERS (
    supplier_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_name     VARCHAR2(200) NOT NULL,
    contact_person    VARCHAR2(200),
    phone             VARCHAR2(50),
    email             VARCHAR2(200),
    address           CLOB,
    status            VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE'))
);

COMMENT ON TABLE SUPPLIERS IS 'Companies supplying raw materials and packaging components';

-- ============================================================================
-- 3. MATERIALS TABLE
-- ============================================================================
CREATE TABLE MATERIALS (
    material_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    material_name     VARCHAR2(200) NOT NULL,
    material_code     VARCHAR2(50) NOT NULL UNIQUE,
    material_type     VARCHAR2(100),
    unit              VARCHAR2(20) NOT NULL,
    unit_cost         NUMBER(12,4) DEFAULT 0,
    supplier_id       NUMBER,
    status            VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    CONSTRAINT fk_materials_supplier FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id) ON DELETE SET NULL
);

COMMENT ON TABLE MATERIALS IS 'Raw materials used in manufacturing (PET, HDPE, PP, etc.)';

-- ============================================================================
-- 4. PRODUCTS TABLE
-- ============================================================================
CREATE TABLE PRODUCTS (
    product_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_code      VARCHAR2(50) NOT NULL UNIQUE,
    product_name      VARCHAR2(200) NOT NULL,
    product_type      VARCHAR2(20) NOT NULL CHECK (product_type IN ('PREFORM', 'BOTTLE', 'JAR', 'CAP', 'LID')),
    material          VARCHAR2(100),
    weight_g          NUMBER(10,3),
    capacity_ml       NUMBER(10,2),
    height_mm         NUMBER(10,2),
    diameter_mm       NUMBER(10,2),
    neck_finish       VARCHAR2(50),
    unit_cost         NUMBER(12,4) DEFAULT 0,
    status            VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE'))
);

COMMENT ON TABLE PRODUCTS IS 'Finished packaging products (Preforms, Bottles, Jars, Caps, Lids)';
COMMENT ON COLUMN PRODUCTS.product_type IS 'PREFORM, BOTTLE, JAR, CAP, LID';

-- ============================================================================
-- 5. PRODUCT_COMPATIBILITY TABLE
-- ============================================================================
CREATE TABLE PRODUCT_COMPATIBILITY (
    compatibility_id      NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    container_product_id  NUMBER NOT NULL,
    component_product_id  NUMBER NOT NULL,
    compatibility_type    VARCHAR2(30) NOT NULL CHECK (compatibility_type IN ('CAP_FIT', 'LID_FIT', 'PREFORM_FIT')),
    notes                 CLOB,
    CONSTRAINT fk_compat_container FOREIGN KEY (container_product_id) REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_compat_component FOREIGN KEY (component_product_id) REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    CONSTRAINT uk_compatibility UNIQUE (container_product_id, component_product_id)
);

COMMENT ON TABLE PRODUCT_COMPATIBILITY IS 'Which caps/lids fit which bottles/jars, preform-to-bottle compatibility';

-- ============================================================================
-- 6. BILL_OF_MATERIALS TABLE
-- ============================================================================
CREATE TABLE BILL_OF_MATERIALS (
    bom_id              NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id          NUMBER NOT NULL,
    material_id         NUMBER NOT NULL,
    quantity_required   NUMBER(12,4) NOT NULL,
    unit                VARCHAR2(20) NOT NULL,
    wastage_percentage  NUMBER(5,2) DEFAULT 0,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_bom_product FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_bom_material FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id) ON DELETE CASCADE,
    CONSTRAINT uk_bom UNIQUE (product_id, material_id)
);

COMMENT ON TABLE BILL_OF_MATERIALS IS 'Raw materials required to manufacture each product';

-- ============================================================================
-- 7. PURCHASES TABLE
-- ============================================================================
CREATE TABLE PURCHASES (
    purchase_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id         NUMBER NOT NULL,
    purchase_number     VARCHAR2(50) NOT NULL UNIQUE,
    purchase_date       DATE NOT NULL,
    total_amount        NUMBER(14,2) DEFAULT 0,
    purchase_status     VARCHAR2(20) DEFAULT 'PENDING' CHECK (purchase_status IN ('PENDING', 'COMPLETED', 'CANCELLED')),
    remarks             CLOB,
    CONSTRAINT fk_purchases_supplier FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id) ON DELETE CASCADE
);

COMMENT ON TABLE PURCHASES IS 'Raw material and component purchases from suppliers';

-- ============================================================================
-- 8. PURCHASE_ITEMS TABLE
-- ============================================================================
CREATE TABLE PURCHASE_ITEMS (
    purchase_item_id    NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    purchase_id         NUMBER NOT NULL,
    material_id         NUMBER,
    product_id          NUMBER,
    quantity            NUMBER(12,4) NOT NULL,
    unit_price          NUMBER(12,4) NOT NULL,
    total_price         NUMBER(14,2) GENERATED ALWAYS AS (quantity * unit_price) VIRTUAL,
    CONSTRAINT fk_pi_purchase FOREIGN KEY (purchase_id) REFERENCES PURCHASES(purchase_id) ON DELETE CASCADE,
    CONSTRAINT fk_pi_material FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id) ON DELETE SET NULL,
    CONSTRAINT fk_pi_product FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id) ON DELETE SET NULL,
    CONSTRAINT chk_pi_material_or_product CHECK (
        (material_id IS NOT NULL AND product_id IS NULL) OR
        (material_id IS NULL AND product_id IS NOT NULL)
    )
);

COMMENT ON TABLE PURCHASE_ITEMS IS 'Individual items in a purchase - exactly one of material_id or product_id';

-- ============================================================================
-- 9. INVENTORY TABLE
-- ============================================================================
CREATE TABLE INVENTORY (
    inventory_id        NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id          NUMBER,
    material_id         NUMBER,
    quantity_available  NUMBER(12,4) DEFAULT 0,
    minimum_stock       NUMBER(12,4) DEFAULT 0,
    unit                VARCHAR2(20) NOT NULL,
    last_updated        TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_inv_product FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_inv_material FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id) ON DELETE CASCADE,
    CONSTRAINT chk_inv_product_or_material CHECK (
        (product_id IS NOT NULL AND material_id IS NULL) OR
        (product_id IS NULL AND material_id IS NOT NULL)
    )
);

COMMENT ON TABLE INVENTORY IS 'Inventory for raw materials and finished products - exactly one FK populated';

-- ============================================================================
-- 10. PRODUCTION TABLE
-- ============================================================================
CREATE TABLE PRODUCTION (
    production_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    production_number   VARCHAR2(50) NOT NULL UNIQUE,
    product_id          NUMBER NOT NULL,
    quantity_planned    NUMBER(12,4) NOT NULL,
    quantity_produced   NUMBER(12,4) DEFAULT 0,
    quantity_rejected   NUMBER(12,4) DEFAULT 0,
    production_date     DATE NOT NULL,
    production_status   VARCHAR2(20) DEFAULT 'PLANNED' CHECK (production_status IN ('PLANNED', 'IN_PROGRESS', 'COMPLETED', 'CANCELLED')),
    remarks             CLOB,
    created_by          NUMBER NOT NULL,
    created_at          TIMESTAMP DEFAULT CURRENT_TIMESTAMP NOT NULL,
    CONSTRAINT fk_prod_product FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    CONSTRAINT fk_prod_user FOREIGN KEY (created_by) REFERENCES USERS(user_id) ON DELETE CASCADE
);

COMMENT ON TABLE PRODUCTION IS 'Manufacturing activities - planned vs actual production';

-- ============================================================================
-- Schema Creation Complete
-- ============================================================================
PROMPT Schema creation completed successfully