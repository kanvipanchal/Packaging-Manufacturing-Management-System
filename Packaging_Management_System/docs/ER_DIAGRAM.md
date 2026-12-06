# ER Diagram - Packaging Manufacturing & Management System

```mermaid
erDiagram
    USERS {
        int user_id PK
        string full_name
        string username
        string email
        string password
        string role
        datetime created_at
    }
    SUPPLIERS {
        int supplier_id PK
        string supplier_name
        string contact_person
        string phone
        string email
        text address
        string status
    }
    MATERIALS {
        int material_id PK
        string material_name
        string material_code
        string material_type
        string unit
        decimal unit_cost
        int supplier_id FK
        string status
    }
    PRODUCTS {
        int product_id PK
        string product_code
        string product_name
        string product_type
        string material
        decimal weight_g
        decimal capacity_ml
        decimal height_mm
        decimal diameter_mm
        string neck_finish
        decimal unit_cost
        string status
    }
    PRODUCT_COMPATIBILITY {
        int compatibility_id PK
        int container_product_id FK
        int component_product_id FK
        string compatibility_type
        text notes
    }
    BILL_OF_MATERIALS {
        int bom_id PK
        int product_id FK
        int material_id FK
        int quantity_required
        string unit
        decimal wastage_percentage
        datetime created_at
    }
    PURCHASES {
        int purchase_id PK
        int supplier_id FK
        string purchase_number
        datetime purchase_date
        decimal total_amount
        string purchase_status
        text remarks
    }
    PURCHASE_ITEMS {
        int purchase_item_id PK
        int purchase_id FK
        int material_id FK
        int product_id FK
        int quantity
        decimal unit_price
        decimal total_price
    }
    INVENTORY {
        int inventory_id PK
        int product_id FK
        int material_id FK
        int quantity_available
        int minimum_stock
        string unit
        datetime last_updated
    }
    PRODUCTION {
        int production_id PK
        string production_number
        int product_id FK
        int quantity_planned
        int quantity_produced
        int quantity_rejected
        datetime production_date
        string production_status
        text remarks
        int created_by FK
    }

    USERS ||--o{ PRODUCTION : creates
    SUPPLIERS ||--o{ MATERIALS : supplies
    SUPPLIERS ||--o{ PURCHASES : supplies
    PURCHASES ||--o{ PURCHASE_ITEMS : contains
    MATERIALS ||--o{ PURCHASE_ITEMS : in
    PRODUCTS ||--o{ PURCHASE_ITEMS : purchased
    PRODUCTS ||--o{ INVENTORY : tracked
    MATERIALS ||--o{ INVENTORY : tracked
    PRODUCTS ||--o{ BILL_OF_MATERIALS : requires
    MATERIALS ||--o{ BILL_OF_MATERIALS : requires
    PRODUCTS ||--o{ PRODUCT_COMPATIBILITY : container
    PRODUCTS ||--o{ PRODUCT_COMPATIBILITY : component
    PRODUCTS ||--o{ PRODUCTION : manufactures
```

## Table Relationships Explained

1. **USERS → PRODUCTION**: One user can create many production records
2. **SUPPLIERS → MATERIALS**: One supplier supplies many materials
3. **SUPPLIERS → PURCHASES**: One supplier has many purchases
4. **PURCHASES → PURCHASE_ITEMS**: One purchase contains many items
5. **MATERIALS → PURCHASE_ITEMS**: Many materials can be purchase items
6. **PRODUCTS → PURCHASE_ITEMS**: Many products can be purchase items
7. **PRODUCTS → INVENTORY**: One product has inventory records (or materials)
8. **MATERIALS → INVENTORY**: One material has inventory records (or products)
9. **PRODUCTS → BILL_OF_MATERIALS**: One product has BOM entries
10. **MATERIALS → BILL_OF_MATERIALS**: One material appears in many BOMs
11. **PRODUCTS → PRODUCT_COMPATIBILITY**: Products can be container or component
12. **PRODUCTS → PRODUCTION**: One product has many production records

## Key Constraints

- **PURCHASE_ITEMS**: Exactly one of material_id or product_id must be populated
- **INVENTORY**: Exactly one of product_id or material_id must be populated
- **PRODUCT_COMPATIBILITY**: Prevent duplicate records (container_product_id + component_product_id must be unique)
- All FK relationships use CASCADE on delete where appropriate