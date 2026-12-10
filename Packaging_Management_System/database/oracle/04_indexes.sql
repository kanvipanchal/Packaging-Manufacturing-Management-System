-- ============================================================================
-- Packaging Manufacturing & Management System - Oracle Indexes
-- Performance optimization indexes
-- ============================================================================

-- USERS indexes
CREATE INDEX idx_users_role ON USERS(role);

-- SUPPLIERS indexes
CREATE INDEX idx_suppliers_name ON SUPPLIERS(supplier_name);
CREATE INDEX idx_suppliers_status ON SUPPLIERS(status);

-- MATERIALS indexes
CREATE INDEX idx_materials_supplier ON MATERIALS(supplier_id);
CREATE INDEX idx_materials_status ON MATERIALS(status);
CREATE INDEX idx_materials_type ON MATERIALS(material_type);

-- PRODUCTS indexes
CREATE INDEX idx_products_type ON PRODUCTS(product_type);
CREATE INDEX idx_products_status ON PRODUCTS(status);
CREATE INDEX idx_products_neck_finish ON PRODUCTS(neck_finish);
CREATE INDEX idx_products_material ON PRODUCTS(material);

-- PRODUCT_COMPATIBILITY indexes
CREATE INDEX idx_compat_container ON PRODUCT_COMPATIBILITY(container_product_id);
CREATE INDEX idx_compat_component ON PRODUCT_COMPATIBILITY(component_product_id);
CREATE INDEX idx_compat_type ON PRODUCT_COMPATIBILITY(compatibility_type);

-- BILL_OF_MATERIALS indexes
CREATE INDEX idx_bom_product ON BILL_OF_MATERIALS(product_id);
CREATE INDEX idx_bom_material ON BILL_OF_MATERIALS(material_id);
CREATE INDEX idx_bom_product_material ON BILL_OF_MATERIALS(product_id, material_id);

-- PURCHASES indexes
CREATE INDEX idx_purchases_supplier ON PURCHASES(supplier_id);
CREATE INDEX idx_purchases_date ON PURCHASES(purchase_date);
CREATE INDEX idx_purchases_status ON PURCHASES(purchase_status);

-- PURCHASE_ITEMS indexes
CREATE INDEX idx_pi_purchase ON PURCHASE_ITEMS(purchase_id);
CREATE INDEX idx_pi_material ON PURCHASE_ITEMS(material_id);
CREATE INDEX idx_pi_product ON PURCHASE_ITEMS(product_id);

-- INVENTORY indexes
CREATE INDEX idx_inv_quantity ON INVENTORY(quantity_available);
CREATE INDEX idx_inv_min_stock ON INVENTORY(minimum_stock);

-- PRODUCTION indexes
CREATE INDEX idx_prod_product ON PRODUCTION(product_id);
CREATE INDEX idx_prod_user ON PRODUCTION(created_by);
CREATE INDEX idx_prod_date ON PRODUCTION(production_date);
CREATE INDEX idx_prod_status ON PRODUCTION(production_status);

-- Composite indexes for common queries
CREATE INDEX idx_inventory_low_stock ON INVENTORY(quantity_available, minimum_stock);

CREATE INDEX idx_production_date_status ON PRODUCTION(production_date, production_status);

CREATE INDEX idx_purchases_supplier_date ON PURCHASES(supplier_id, purchase_date);

-- ============================================================================
-- Index Creation Complete
-- ============================================================================
PROMPT Indexes created successfully