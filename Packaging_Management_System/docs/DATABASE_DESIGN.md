# Database Design - Packaging Manufacturing & Management System

## Overview

This system manages a packaging manufacturing company that manufactures and manages:
- PET Preforms
- Plastic Bottles
- Plastic Jars
- Bottle Caps
- Container Lids

The system handles manufacturing, suppliers, raw materials, product specifications, compatibility, purchases, inventory and production.

## The 10 Main Relational Tables

### 1. USERS
Stores system users with roles for authentication and authorization.
- **user_id**: Primary key, auto-generated
- **full_name**: User's full name
- **username**: Login username, unique
- **email**: User email, unique
- **password**: Hashed password (BCrypt)
- **role**: User role (ADMIN, MANAGER, INVENTORY_STAFF, PRODUCTION_STAFF)
- **created_at**: Account creation timestamp

### 2. SUPPLIERS
Manages companies supplying raw materials and packaging components.
- **supplier_id**: Primary key, auto-generated
- **supplier_name**: Company name
- **contact_person**: Primary contact at supplier
- **phone**: Contact phone number
- **email**: Supplier email
- **address**: Physical address
- **status**: Active/Inactive status

### 3. MATERIALS
Raw materials used in manufacturing.
- **material_id**: Primary key, auto-generated
- **material_name**: Material name (PET, HDPE, PP, LDPE, Color Masterbatch)
- **material_code**: Internal material code
- **material_type**: Type of material
- **unit**: Unit of measurement (kg, liters, pieces)
- **unit_cost**: Cost per unit
- **supplier_id**: Foreign key to SUPPLIERS
- **status**: Active/Inactive

### 4. PRODUCTS
Finished packaging products.
- **product_id**: Primary key, auto-generated
- **product_code**: Product code (e.g., "PREFORM-28MM")
- **product_name**: Product name
- **product_type**: Type (PREFORM, BOTTLE, JAR, CAP, LID)
- **material**: Material type reference
- **weight_g**: Weight in grams
- **capacity_ml**: Capacity in milliliters (for bottles/jars)
- **height_mm**: Height in millimeters
- **diameter_mm**: Diameter in millimeters
- **neck_finish**: Neck finish size (e.g., "28mm")
- **unit_cost**: Cost per unit
- **status**: Active/Inactive

### 5. PRODUCT_COMPATIBILITY
Manages which caps and lids fit which bottles and jars.
- **compatibility_id**: Primary key, auto-generated
- **container_product_id**: FK to PRODUCTS (the bottle/jar)
- **component_product_id**: FK to PRODUCTS (the cap/lid)
- **compatibility_type**: Type (CAP_FIT, LID_FIT, PREFORM_FIT)
- **notes**: Additional compatibility notes

**Constraint**: Unique combination of (container_product_id, component_product_id) to prevent duplicates.

### 6. BILL_OF_MATERIALS
Defines raw materials required to manufacture each product.
- **bom_id**: Primary key, auto-generated
- **product_id**: FK to PRODUCTS
- **material_id**: FK to MATERIALS
- **quantity_required**: Quantity needed per product
- **unit**: Unit of measurement
- **wastage_percentage**: Expected wastage percentage
- **created_at**: BOM creation timestamp

### 7. PURCHASES
Records raw material and component purchases from suppliers.
- **purchase_id**: Primary key, auto-generated
- **supplier_id**: FK to SUPPLIERS
- **purchase_number**: Purchase order number
- **purchase_date**: Purchase date
- **total_amount**: Total purchase amount
- **purchase_status**: Status (PENDING, COMPLETED, CANCELLED)
- **remarks**: Additional notes

### 8. PURCHASE_ITEMS
Individual items within each purchase.
- **purchase_item_id**: Primary key, auto-generated
- **purchase_id**: FK to PURCHASES
- **material_id**: FK to MATERIALS (nullable if purchasing finished component)
- **product_id**: FK to PRODUCTS (nullable if purchasing raw material)
- **quantity**: Purchase quantity
- **unit_price**: Price per unit
- **total_price**: Total price for this item

**Constraint**: Exactly one of material_id or product_id must be populated.

### 9. INVENTORY
Maintains inventory for both raw materials and finished products.
- **inventory_id**: Primary key, auto-generated
- **product_id**: FK to PRODUCTS (nullable if inventory is for material)
- **material_id**: FK to MATERIALS (nullable if inventory is for product)
- **quantity_available**: Available quantity
- **minimum_stock**: Minimum stock threshold
- **unit**: Unit of measurement
- **last_updated**: Last stock update timestamp

**Constraint**: Exactly one of product_id or material_id must be populated.

### 10. PRODUCTION
Records manufacturing activities.
- **production_id**: Primary key, auto-generated
- **production_number**: Production order number
- **product_id**: FK to PRODUCTS
- **quantity_planned**: Planned quantity
- **quantity_produced**: Actual produced quantity
- **quantity_rejected**: Rejected quantity
- **production_date**: Production date
- **production_status**: Status (PLANNED, IN_PROGRESS, COMPLETED, CANCELLED)
- **remarks**: Additional notes
- **created_by**: FK to USERS (who created the record)

## Entity-Relationship Summary

```
SUPPLIERS (1) ---- (n) MATERIALS
  |
  |---- (n) PURCHASES
  |       |
  |       |---- (n) PURCHASE_ITEMS
  |       |         |
  |       |         |---- (1) MATERIALS
  |       |         |
  |       |         |---- (1) PRODUCTS
  |
  |              (1) INVENTORY (for materials)

PRODUCTS (1) ---- (n) INVENTORY
  |
  |---- (n) BILL_OF_MATERIALS
  |         |
  |         |---- (1) MATERIALS
  |
  |---- (n) PURCHASE_ITEMS
  |
  |---- (n) PRODUCTION
  |
  |---- (n) PRODUCT_COMPATIBILITY (container)
  |
  |---- (n) PRODUCT_COMPATIBILITY (component)

USERS (1) ---- (n) PRODUCTION
```

## Key Business Rules

1. **Material-Supplier Relationship**: Each material is supplied by one supplier (optional), a supplier can supply many materials.
2. **Product-Material Relationship**: Each product is made from one or more materials via BOM.
3. **Purchase Workflow**: Purchase → Items (materials or products) → Inventory update.
4. **Inventory Dual Nature**: Inventory tracks both raw materials and finished products. Exactly one FK must be populated.
5. **BOM Calculation**: To produce N units of a product, multiply BOM quantities by N.
6. **Compatibility Validation**: Before production, verify that the component (cap/lid) fits the container (bottle/jar).
7. **Production Tracking**: Track planned vs actual production, including rejected quantities.
8. **User Accountability**: Each production record records who created it.