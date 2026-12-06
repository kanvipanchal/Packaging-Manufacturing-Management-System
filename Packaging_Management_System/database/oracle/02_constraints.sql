-- ============================================================================
-- Packaging Manufacturing & Management System - Oracle Constraints
-- Additional Constraints and Check Constraints
-- ============================================================================

-- Additional check constraints for data integrity

-- USERS: Email format validation
ALTER TABLE USERS ADD CONSTRAINT chk_users_email CHECK (
    REGEXP_LIKE(email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- USERS: Username format (alphanumeric and underscore, 3-50 chars)
ALTER TABLE USERS ADD CONSTRAINT chk_users_username CHECK (
    REGEXP_LIKE(username, '^[A-Za-z0-9_]{3,50}$')
);

-- SUPPLIERS: Phone format validation
ALTER TABLE SUPPLIERS ADD CONSTRAINT chk_suppliers_phone CHECK (
    phone IS NULL OR REGEXP_LIKE(phone, '^[+]?[0-9 ()-]{7,20}$')
);

-- SUPPLIERS: Email format validation
ALTER TABLE SUPPLIERS ADD CONSTRAINT chk_suppliers_email CHECK (
    email IS NULL OR REGEXP_LIKE(email, '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- MATERIALS: Unit cost must be non-negative
ALTER TABLE MATERIALS ADD CONSTRAINT chk_materials_cost CHECK (unit_cost >= 0);

-- MATERIALS: Unit validation
ALTER TABLE MATERIALS ADD CONSTRAINT chk_materials_unit CHECK (
    UPPER(unit) IN ('KG', 'GRAM', 'LITER', 'ML', 'PIECE', 'METER', 'CM', 'MM', 'TON')
);

-- PRODUCTS: Weight must be non-negative
ALTER TABLE PRODUCTS ADD CONSTRAINT chk_products_weight CHECK (weight_g IS NULL OR weight_g >= 0);

-- PRODUCTS: Capacity must be non-negative
ALTER TABLE PRODUCTS ADD CONSTRAINT chk_products_capacity CHECK (capacity_ml IS NULL OR capacity_ml >= 0);

-- PRODUCTS: Height must be non-negative
ALTER TABLE PRODUCTS ADD CONSTRAINT chk_products_height CHECK (height_mm IS NULL OR height_mm >= 0);

-- PRODUCTS: Diameter must be non-negative
ALTER TABLE PRODUCTS ADD CONSTRAINT chk_products_diameter CHECK (diameter_mm IS NULL OR diameter_mm >= 0);

-- PRODUCTS: Unit cost must be non-negative
ALTER TABLE PRODUCTS ADD CONSTRAINT chk_products_unit_cost CHECK (unit_cost >= 0);

-- BILL_OF_MATERIALS: Quantity required must be positive
ALTER TABLE BILL_OF_MATERIALS ADD CONSTRAINT chk_bom_quantity CHECK (quantity_required > 0);

-- BILL_OF_MATERIALS: Wastage percentage between 0 and 100
ALTER TABLE BILL_OF_MATERIALS ADD CONSTRAINT chk_bom_wastage CHECK (wastage_percentage >= 0 AND wastage_percentage <= 100);

-- BILL_OF_MATERIALS: Unit validation
ALTER TABLE BILL_OF_MATERIALS ADD CONSTRAINT chk_bom_unit CHECK (
    UPPER(unit) IN ('KG', 'GRAM', 'LITER', 'ML', 'PIECE', 'METER', 'CM', 'MM', 'TON')
);

-- PURCHASES: Total amount must be non-negative
ALTER TABLE PURCHASES ADD CONSTRAINT chk_purchases_amount CHECK (total_amount >= 0);

-- Purchase date is application/database transaction validated by workflow status.

-- PURCHASE_ITEMS: Quantity must be positive
ALTER TABLE PURCHASE_ITEMS ADD CONSTRAINT chk_pi_quantity CHECK (quantity > 0);

-- PURCHASE_ITEMS: Unit price must be non-negative
ALTER TABLE PURCHASE_ITEMS ADD CONSTRAINT chk_pi_unit_price CHECK (unit_price >= 0);

-- INVENTORY: Quantity available must be non-negative
ALTER TABLE INVENTORY ADD CONSTRAINT chk_inv_quantity CHECK (quantity_available >= 0);

-- INVENTORY: Minimum stock must be non-negative
ALTER TABLE INVENTORY ADD CONSTRAINT chk_inv_min_stock CHECK (minimum_stock >= 0);

-- INVENTORY: Unit validation
ALTER TABLE INVENTORY ADD CONSTRAINT chk_inv_unit CHECK (
    UPPER(unit) IN ('KG', 'GRAM', 'LITER', 'ML', 'PIECE', 'METER', 'CM', 'MM', 'TON')
);

-- PRODUCTION: Quantity planned must be positive
ALTER TABLE PRODUCTION ADD CONSTRAINT chk_prod_planned CHECK (quantity_planned > 0);

-- PRODUCTION: Quantity produced must be non-negative
ALTER TABLE PRODUCTION ADD CONSTRAINT chk_prod_produced CHECK (quantity_produced >= 0);

-- PRODUCTION: Quantity rejected must be non-negative
ALTER TABLE PRODUCTION ADD CONSTRAINT chk_prod_rejected CHECK (quantity_rejected >= 0);

-- PRODUCTION: Produced + rejected cannot exceed planned by a large margin (allow some tolerance for overproduction)
ALTER TABLE PRODUCTION ADD CONSTRAINT chk_prod_totals CHECK (
    (quantity_produced + quantity_rejected) <= quantity_planned * 1.1
);

-- Production date is application/database transaction validated by workflow status.

-- One inventory row per material or product
ALTER TABLE INVENTORY ADD CONSTRAINT uk_inventory_product UNIQUE (product_id);
ALTER TABLE INVENTORY ADD CONSTRAINT uk_inventory_material UNIQUE (material_id);

-- ============================================================================
-- Constraint Creation Complete
-- ============================================================================
PROMPT Additional constraints created successfully