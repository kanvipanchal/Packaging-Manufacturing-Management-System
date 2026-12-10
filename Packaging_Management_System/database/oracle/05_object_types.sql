-- ============================================================================
-- Packaging Manufacturing & Management System - Oracle Object Types (ODBMS)
-- Object-Relational Database Concepts Demonstration
-- ============================================================================

-- Drop existing types if they exist
BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE packaging_spec_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE preform_spec_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE bottle_spec_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE jar_spec_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE cap_spec_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE lid_spec_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TYPE material_properties_t FORCE';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -4043 THEN RAISE; END IF;
END;
/

-- ============================================================================
-- 1. BASE OBJECT TYPE: Packaging Product Specifications
-- ============================================================================
CREATE OR REPLACE TYPE packaging_spec_t AS OBJECT (
    -- Common attributes for all packaging products
    product_id          NUMBER,
    product_code        VARCHAR2(50),
    product_name        VARCHAR2(200),
    product_type        VARCHAR2(20),
    material            VARCHAR2(100),
    weight_g            NUMBER(10,3),
    unit_cost           NUMBER(12,4),
    -- Constructor
    CONSTRUCTOR FUNCTION packaging_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_product_type  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION get_display_name RETURN VARCHAR2,
    MEMBER FUNCTION get_weight_kg RETURN NUMBER,
    MEMBER FUNCTION calculate_cost(p_quantity NUMBER) RETURN NUMBER
) NOT FINAL;
/

CREATE OR REPLACE TYPE BODY packaging_spec_t AS
    CONSTRUCTOR FUNCTION packaging_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_product_type  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER
    ) RETURN SELF AS RESULT IS
    BEGIN
        self.product_id   := p_product_id;
        self.product_code := p_product_code;
        self.product_name := p_product_name;
        self.product_type := p_product_type;
        self.material     := p_material;
        self.weight_g     := p_weight_g;
        self.unit_cost    := p_unit_cost;
        RETURN;
    END;

    MEMBER FUNCTION get_display_name RETURN VARCHAR2 IS
    BEGIN
        RETURN product_code || ' - ' || product_name || ' (' || product_type || ')';
    END;

    MEMBER FUNCTION get_weight_kg RETURN NUMBER IS
    BEGIN
        RETURN weight_g / 1000;
    END;

    MEMBER FUNCTION calculate_cost(p_quantity NUMBER) RETURN NUMBER IS
    BEGIN
        RETURN unit_cost * p_quantity;
    END;
END;
/

-- ============================================================================
-- 2. PRESFORM SPECIFICATION - Extends packaging_spec_t
-- ============================================================================
CREATE OR REPLACE TYPE preform_spec_t UNDER packaging_spec_t (
    -- Preform-specific attributes
    neck_finish         VARCHAR2(50),
    thread_type         VARCHAR2(50),
    gate_type           VARCHAR2(50),
    cavity_count        NUMBER,
    -- Constructor
    CONSTRUCTOR FUNCTION preform_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_neck_finish   VARCHAR2,
        p_thread_type   VARCHAR2,
        p_gate_type     VARCHAR2,
        p_cavity_count  NUMBER
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2,
    MEMBER FUNCTION is_compatible_with_bottle(p_bottle_neck VARCHAR2) RETURN NUMBER
) NOT FINAL;
/

CREATE OR REPLACE TYPE BODY preform_spec_t AS
    CONSTRUCTOR FUNCTION preform_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_neck_finish   VARCHAR2,
        p_thread_type   VARCHAR2,
        p_gate_type     VARCHAR2,
        p_cavity_count  NUMBER
    ) RETURN SELF AS RESULT IS
    BEGIN
        -- Call parent constructor
        self := packaging_spec_t(p_product_id, p_product_code, p_product_name, 'PREFORM', p_material, p_weight_g, p_unit_cost);
        self.neck_finish   := p_neck_finish;
        self.thread_type   := p_thread_type;
        self.gate_type     := p_gate_type;
        self.cavity_count  := p_cavity_count;
        RETURN;
    END;

    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2 IS
    BEGIN
        RETURN neck_finish;
    END;

    MEMBER FUNCTION is_compatible_with_bottle(p_bottle_neck VARCHAR2) RETURN NUMBER IS
    BEGIN
        IF neck_finish = p_bottle_neck THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- ============================================================================
-- 3. BOTTLE SPECIFICATION - Extends packaging_spec_t
-- ============================================================================
CREATE OR REPLACE TYPE bottle_spec_t UNDER packaging_spec_t (
    -- Bottle-specific attributes
    capacity_ml         NUMBER(10,2),
    height_mm           NUMBER(10,2),
    diameter_mm         NUMBER(10,2),
    neck_finish         VARCHAR2(50),
    base_type           VARCHAR2(50),
    -- Constructor
    CONSTRUCTOR FUNCTION bottle_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_capacity_ml   NUMBER,
        p_height_mm     NUMBER,
        p_diameter_mm   NUMBER,
        p_neck_finish   VARCHAR2,
        p_base_type     VARCHAR2
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION get_capacity_liters RETURN NUMBER,
    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2,
    MEMBER FUNCTION calculate_volume RETURN NUMBER,
    -- NEW OOPL/SQL FUNCTION: Calculate material cost based on weight and material density
    MEMBER FUNCTION calculate_material_cost(p_density_g_cm3 NUMBER DEFAULT 1.38) RETURN NUMBER
) NOT FINAL;
/

CREATE OR REPLACE TYPE BODY bottle_spec_t AS
    CONSTRUCTOR FUNCTION bottle_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_capacity_ml   NUMBER,
        p_height_mm     NUMBER,
        p_diameter_mm   NUMBER,
        p_neck_finish   VARCHAR2,
        p_base_type     VARCHAR2
    ) RETURN SELF AS RESULT IS
    BEGIN
        self := packaging_spec_t(p_product_id, p_product_code, p_product_name, 'BOTTLE', p_material, p_weight_g, p_unit_cost);
        self.capacity_ml := p_capacity_ml;
        self.height_mm   := p_height_mm;
        self.diameter_mm := p_diameter_mm;
        self.neck_finish := p_neck_finish;
        self.base_type   := p_base_type;
        RETURN;
    END;

    MEMBER FUNCTION get_capacity_liters RETURN NUMBER IS
    BEGIN
        RETURN capacity_ml / 1000;
    END;

    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2 IS
    BEGIN
        RETURN neck_finish;
    END;

    MEMBER FUNCTION calculate_volume RETURN NUMBER IS
    BEGIN
        -- Approximate volume calculation (cylinder)
        RETURN (3.14159 * POWER(diameter_mm/2, 2) * height_mm) / 1000; -- mL
    END;

    -- NEW OOPL/SQL FUNCTION: Calculate material cost based on weight and material density
    -- Uses the bottle's weight_g and material density to calculate material cost
    -- Default density is for PET (1.38 g/cm3), but can be overridden for other materials
    MEMBER FUNCTION calculate_material_cost(p_density_g_cm3 NUMBER DEFAULT 1.38) RETURN NUMBER IS
        v_volume_cm3     NUMBER;
        v_material_cost  NUMBER;
    BEGIN
        -- Calculate volume in cm3 from weight and density
        -- weight_g = volume_cm3 * density_g_cm3
        -- volume_cm3 = weight_g / density_g_cm3
        v_volume_cm3 := weight_g / p_density_g_cm3;

        -- Calculate material cost: volume * density * unit_cost_per_gram
        -- Assuming unit_cost is per gram of material
        v_material_cost := weight_g * unit_cost;

        RETURN v_material_cost;
    END;
END;
/

-- ============================================================================
-- 4. JAR SPECIFICATION - Extends packaging_spec_t
-- ============================================================================
CREATE OR REPLACE TYPE jar_spec_t UNDER packaging_spec_t (
    -- Jar-specific attributes
    capacity_ml         NUMBER(10,2),
    height_mm           NUMBER(10,2),
    diameter_mm         NUMBER(10,2),
    neck_finish         VARCHAR2(50),
    lid_type            VARCHAR2(50),
    -- Constructor
    CONSTRUCTOR FUNCTION jar_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_capacity_ml   NUMBER,
        p_height_mm     NUMBER,
        p_diameter_mm   NUMBER,
        p_neck_finish   VARCHAR2,
        p_lid_type      VARCHAR2
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION get_capacity_liters RETURN NUMBER,
    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2
) NOT FINAL;
/

CREATE OR REPLACE TYPE BODY jar_spec_t AS
    CONSTRUCTOR FUNCTION jar_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_capacity_ml   NUMBER,
        p_height_mm     NUMBER,
        p_diameter_mm   NUMBER,
        p_neck_finish   VARCHAR2,
        p_lid_type      VARCHAR2
    ) RETURN SELF AS RESULT IS
    BEGIN
        self := packaging_spec_t(p_product_id, p_product_code, p_product_name, 'JAR', p_material, p_weight_g, p_unit_cost);
        self.capacity_ml := p_capacity_ml;
        self.height_mm   := p_height_mm;
        self.diameter_mm := p_diameter_mm;
        self.neck_finish := p_neck_finish;
        self.lid_type    := p_lid_type;
        RETURN;
    END;

    MEMBER FUNCTION get_capacity_liters RETURN NUMBER IS
    BEGIN
        RETURN capacity_ml / 1000;
    END;

    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2 IS
    BEGIN
        RETURN neck_finish;
    END;
END;
/

-- ============================================================================
-- 5. CAP SPECIFICATION - Extends packaging_spec_t
-- ============================================================================
CREATE OR REPLACE TYPE cap_spec_t UNDER packaging_spec_t (
    -- Cap-specific attributes
    neck_finish         VARCHAR2(50),
    thread_type         VARCHAR2(50),
    cap_type            VARCHAR2(50),  -- SCREW, FLIP_TOP, DISPENSING, CHILD_RESISTANT
    liner_type          VARCHAR2(50),
    -- Constructor
    CONSTRUCTOR FUNCTION cap_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_neck_finish   VARCHAR2,
        p_thread_type   VARCHAR2,
        p_cap_type      VARCHAR2,
        p_liner_type    VARCHAR2
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2,
    MEMBER FUNCTION fits_bottle(p_bottle_neck VARCHAR2) RETURN NUMBER
) NOT FINAL;
/

CREATE OR REPLACE TYPE BODY cap_spec_t AS
    CONSTRUCTOR FUNCTION cap_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_neck_finish   VARCHAR2,
        p_thread_type   VARCHAR2,
        p_cap_type      VARCHAR2,
        p_liner_type    VARCHAR2
    ) RETURN SELF AS RESULT IS
    BEGIN
        self := packaging_spec_t(p_product_id, p_product_code, p_product_name, 'CAP', p_material, p_weight_g, p_unit_cost);
        self.neck_finish := p_neck_finish;
        self.thread_type := p_thread_type;
        self.cap_type    := p_cap_type;
        self.liner_type  := p_liner_type;
        RETURN;
    END;

    MEMBER FUNCTION get_neck_finish RETURN VARCHAR2 IS
    BEGIN
        RETURN neck_finish;
    END;

    MEMBER FUNCTION fits_bottle(p_bottle_neck VARCHAR2) RETURN NUMBER IS
    BEGIN
        IF neck_finish = p_bottle_neck THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- ============================================================================
-- 6. LID SPECIFICATION - Extends packaging_spec_t
-- ============================================================================
CREATE OR REPLACE TYPE lid_spec_t UNDER packaging_spec_t (
    -- Lid-specific attributes
    diameter_mm         NUMBER(10,2),
    lid_type            VARCHAR2(50),  -- SNAP_ON, SCREW, PRESS_FIT
    gasket_material     VARCHAR2(50),
    -- Constructor
    CONSTRUCTOR FUNCTION lid_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_diameter_mm   NUMBER,
        p_lid_type      VARCHAR2,
        p_gasket_material VARCHAR2
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION get_diameter_mm RETURN NUMBER,
    MEMBER FUNCTION fits_jar(p_jar_diameter NUMBER) RETURN NUMBER
) NOT FINAL;
/

CREATE OR REPLACE TYPE BODY lid_spec_t AS
    CONSTRUCTOR FUNCTION lid_spec_t(
        p_product_id    NUMBER,
        p_product_code  VARCHAR2,
        p_product_name  VARCHAR2,
        p_material      VARCHAR2,
        p_weight_g      NUMBER,
        p_unit_cost     NUMBER,
        p_diameter_mm   NUMBER,
        p_lid_type      VARCHAR2,
        p_gasket_material VARCHAR2
    ) RETURN SELF AS RESULT IS
    BEGIN
        self := packaging_spec_t(p_product_id, p_product_code, p_product_name, 'LID', p_material, p_weight_g, p_unit_cost);
        self.diameter_mm      := p_diameter_mm;
        self.lid_type         := p_lid_type;
        self.gasket_material  := p_gasket_material;
        RETURN;
    END;

    MEMBER FUNCTION get_diameter_mm RETURN NUMBER IS
    BEGIN
        RETURN diameter_mm;
    END;

    MEMBER FUNCTION fits_jar(p_jar_diameter NUMBER) RETURN NUMBER IS
    BEGIN
        -- Allow 1mm tolerance
        IF ABS(diameter_mm - p_jar_diameter) <= 1 THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;
END;
/

-- ============================================================================
-- 7. MATERIAL PROPERTIES OBJECT TYPE
-- ============================================================================
CREATE OR REPLACE TYPE material_properties_t AS OBJECT (
    material_id         NUMBER,
    material_code       VARCHAR2(50),
    material_name       VARCHAR2(200),
    material_type       VARCHAR2(100),
    density_g_cm3       NUMBER(6,3),
    melting_point_c     NUMBER(6,2),
    tensile_strength_mpa NUMBER(8,2),
    color               VARCHAR2(50),
    food_grade          VARCHAR2(3) CHECK (food_grade IN ('YES', 'NO')),
    recyclable          VARCHAR2(3) CHECK (recyclable IN ('YES', 'NO')),
    -- Constructor
    CONSTRUCTOR FUNCTION material_properties_t(
        p_material_id       NUMBER,
        p_material_code     VARCHAR2,
        p_material_name     VARCHAR2,
        p_material_type     VARCHAR2,
        p_density_g_cm3     NUMBER,
        p_melting_point_c   NUMBER,
        p_tensile_strength  NUMBER,
        p_color             VARCHAR2,
        p_food_grade        VARCHAR2,
        p_recyclable        VARCHAR2
    ) RETURN SELF AS RESULT,
    -- Member functions
    MEMBER FUNCTION is_food_grade RETURN NUMBER,
    MEMBER FUNCTION get_density_kg_m3 RETURN NUMBER
);
/

CREATE OR REPLACE TYPE BODY material_properties_t AS
    CONSTRUCTOR FUNCTION material_properties_t(
        p_material_id       NUMBER,
        p_material_code     VARCHAR2,
        p_material_name     VARCHAR2,
        p_material_type     VARCHAR2,
        p_density_g_cm3     NUMBER,
        p_melting_point_c   NUMBER,
        p_tensile_strength  NUMBER,
        p_color             VARCHAR2,
        p_food_grade        VARCHAR2,
        p_recyclable        VARCHAR2
    ) RETURN SELF AS RESULT IS
    BEGIN
        self.material_id        := p_material_id;
        self.material_code      := p_material_code;
        self.material_name      := p_material_name;
        self.material_type      := p_material_type;
        self.density_g_cm3      := p_density_g_cm3;
        self.melting_point_c    := p_melting_point_c;
        self.tensile_strength_mpa := p_tensile_strength;
        self.color              := p_color;
        self.food_grade         := p_food_grade;
        self.recyclable         := p_recyclable;
        RETURN;
    END;

    MEMBER FUNCTION is_food_grade RETURN NUMBER IS
    BEGIN
        IF food_grade = 'YES' THEN
            RETURN 1;
        ELSE
            RETURN 0;
        END IF;
    END;

    MEMBER FUNCTION get_density_kg_m3 RETURN NUMBER IS
    BEGIN
        RETURN density_g_cm3 * 1000;
    END;
END;
/

-- ============================================================================
-- 8. OBJECT TABLES AND OBJECT COLUMNS DEMONSTRATION
-- ============================================================================

-- Create object table for packaging specifications
CREATE TABLE packaging_specs_obj OF packaging_spec_t (
    product_id PRIMARY KEY
);

-- Create object table for material properties
CREATE TABLE material_properties_obj OF material_properties_t (
    material_id PRIMARY KEY
);

-- Create a relational table with object column
CREATE TABLE product_specifications (
    spec_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id      NUMBER NOT NULL,
    spec            packaging_spec_t,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create table with preform-specific object column
CREATE TABLE preform_specifications (
    spec_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id      NUMBER NOT NULL,
    spec            preform_spec_t,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Create table with bottle-specific object column
CREATE TABLE bottle_specifications (
    spec_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id      NUMBER NOT NULL,
    spec            bottle_spec_t,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ============================================================================
-- 9. ACCESSING OBJECT ATTRIBUTES AND METHODS
-- ============================================================================

-- Example: Insert into object table
-- INSERT INTO packaging_specs_obj VALUES (
--     packaging_spec_t(1, 'PREFORM-28MM', '28mm PET Preform', 'PREFORM', 'PET', 25.5, 0.50)
-- );

-- Example: Insert with subtype
-- INSERT INTO preform_specifications (product_id, spec) VALUES (
--     1,
--     preform_spec_t(1, 'PREFORM-28MM', '28mm PET Preform', 'PET', 25.5, 0.50, '28mm', 'PC0', 'HOT_RUNNER', 32)
-- );

-- Query object attributes
-- SELECT p.spec.product_code, p.spec.product_name, p.spec.get_display_name()
-- FROM packaging_specs_obj p;

-- Query subtype-specific attributes (TREAT)
-- SELECT TREAT(spec AS preform_spec_t).neck_finish
-- FROM preform_specifications;

-- Call member functions
-- SELECT p.spec.get_display_name(), p.spec.calculate_cost(1000)
-- FROM packaging_specs_obj p;

-- Use IS OF to check type
-- SELECT * FROM packaging_specs_obj p
-- WHERE p.spec IS OF (preform_spec_t);

-- ============================================================================
-- 10. OBJECT-RELATIONAL QUERIES
-- ============================================================================

-- Query with method calls
-- SELECT
--     p.spec.product_code,
--     p.spec.product_name,
--     p.spec.get_weight_kg() as weight_kg,
--     p.spec.calculate_cost(5000) as total_cost
-- FROM packaging_specs_obj p
-- WHERE p.spec.product_type = 'PREFORM';

-- Polymorphic query - works for all subtypes
-- SELECT
--     p.spec.product_code,
--     p.spec.get_display_name() as display_name,
--     p.spec.unit_cost,
--     CASE
--         WHEN p.spec IS OF (preform_spec_t) THEN TREAT(p.spec AS preform_spec_t).neck_finish
--         WHEN p.spec IS OF (bottle_spec_t) THEN TREAT(p.spec AS bottle_spec_t).neck_finish
--         WHEN p.spec IS OF (cap_spec_t) THEN TREAT(p.spec AS cap_spec_t).neck_finish
--     END as neck_finish
-- FROM packaging_specs_obj p;

-- Material properties queries
-- SELECT m.material_name, m.get_density_kg_m3() as density_kg_m3, m.is_food_grade()
-- FROM material_properties_obj m
-- WHERE m.is_food_grade() = 1;

-- ============================================================================
-- COMPARISON: Relational vs Object-Relational vs ODBMS
-- ============================================================================

/*
RELATIONAL DATABASE (Traditional):
- Data stored in tables with rows and columns
- Relationships via foreign keys
- No behavior/methods attached to data
- Normalization to reduce redundancy
- Example: PRODUCTS table with columns for all attributes

OBJECT-RELATIONAL DATABASE (Oracle):
- Extends relational model with object-oriented features
- User-defined types (objects) with attributes AND methods
- Supports inheritance (UNDER keyword)
- Object tables and object columns
- Polymorphism via TREAT, IS OF
- Can mix relational and object approaches
- Backward compatible with SQL

ODBMS (Object Database Management System):
- Pure object-oriented database
- Objects stored directly with identity, state, behavior
- No impedance mismatch with OOP languages
- Complex object graphs, inheritance, polymorphism
- Examples: ObjectDB, db4o, GemStone
- Less common in enterprise, more in niche applications

KEY DIFFERENCES:
| Feature              | Relational | Object-Relational | ODBMS |
|---------------------|------------|-------------------|-------|
| Data Model          | Tables     | Tables + Objects  | Objects |
| Methods/Behavior    | No         | Yes               | Yes   |
| Inheritance         | No         | Yes (UNDER)       | Yes   |
| Polymorphism        | No         | Yes (TREAT)       | Yes   |
| SQL Support         | Full       | Full + Extensions | Limited |
| Impedance Mismatch  | High       | Low               | None  |
| Maturity/Tooling    | Highest    | High              | Lower |
*/

PROMPT Object types and ODBMS demonstration created successfully