-- ============================================================================
-- Packaging Manufacturing & Management System - Oracle JSON (NoSQL)
-- Document-based NoSQL Concepts using Oracle JSON
-- ============================================================================

-- Drop existing tables if they exist
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE product_json_specs CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE material_json_properties CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================================
-- 1. TABLE WITH JSON COLUMN FOR PRODUCT SPECIFICATIONS
-- ============================================================================
CREATE TABLE product_json_specs (
    spec_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id      NUMBER NOT NULL,
    specifications  JSON,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pjs_product FOREIGN KEY (product_id) REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    CONSTRAINT chk_pjs_json CHECK (specifications IS JSON)
);

COMMENT ON TABLE product_json_specs IS 'Extended product specifications stored as JSON documents';

-- Create JSON search index for performance
CREATE SEARCH INDEX idx_pjs_specs ON product_json_specs(specifications) FOR JSON;

-- ============================================================================
-- 2. TABLE WITH JSON COLUMN FOR MATERIAL PROPERTIES
-- ============================================================================
CREATE TABLE material_json_properties (
    prop_id         NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    material_id     NUMBER NOT NULL,
    properties      JSON,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_mjp_material FOREIGN KEY (material_id) REFERENCES MATERIALS(material_id) ON DELETE CASCADE,
    CONSTRAINT chk_mjp_json CHECK (properties IS JSON)
);

COMMENT ON TABLE material_json_properties IS 'Extended material properties stored as JSON documents';

CREATE SEARCH INDEX idx_mjp_props ON material_json_properties(properties) FOR JSON;

-- ============================================================================
-- 3. SAMPLE JSON DATA FOR PRODUCTS
-- ============================================================================

-- Preform JSON specifications
INSERT INTO product_json_specs (product_id, specifications) VALUES (
    1,
    '{
        "product_type": "PREFORM",
        "neck_specifications": {
            "neck_finish": "28mm",
            "thread_type": "PC0_1810",
            "thread_pitch_mm": 3.18,
            "thread_start_angle": 0,
            "sealing_surface": "FLAT",
            "tamper_evident_band": true,
            "band_height_mm": 2.5
        },
        "body_specifications": {
            "weight_g": 25.5,
            "length_mm": 112.5,
            "outer_diameter_mm": 27.8,
            "inner_diameter_mm": 21.2,
            "wall_thickness_mm": 3.3,
            "base_type": "GATE_BASE",
            "gate_type": "HOT_RUNNER",
            "cavity_count": 32
        },
        "material_properties": {
            "material": "PET",
            "iv_dl_g": 0.82,
            "color": "CLEAR",
            "additives": ["UV_STABILIZER", "ACETALDEHYDE_SCAVENGER"],
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 1
        },
        "quality_parameters": {
            "dimensional_tolerance_mm": 0.1,
            "weight_tolerance_g": 0.5,
            "visual_defects_allowed": 0,
            "burst_pressure_bar": 55,
            "top_load_kg": 180
        },
        "packaging": {
            "units_per_box": 500,
            "boxes_per_pallet": 32,
            "pallet_dimensions_cm": {"length": 120, "width": 100, "height": 180}
        },
        "compatibility": {
            "compatible_caps": ["CAP-28MM-STANDARD", "CAP-28MM-SPORTS", "CAP-28MM-CHILD_RESISTANT"],
            "compatible_bottles": ["BOTTLE-500ML", "BOTTLE-1000ML"],
            "neck_finish_match": "28mm"
        }
    }'
);

INSERT INTO product_json_specs (product_id, specifications) VALUES (
    2,
    '{
        "product_type": "PREFORM",
        "neck_specifications": {
            "neck_finish": "38mm",
            "thread_type": "PC0_1881",
            "thread_pitch_mm": 3.18,
            "sealing_surface": "FLAT",
            "tamper_evident_band": true,
            "band_height_mm": 3.0
        },
        "body_specifications": {
            "weight_g": 38.2,
            "length_mm": 135.0,
            "outer_diameter_mm": 37.5,
            "inner_diameter_mm": 28.5,
            "wall_thickness_mm": 4.5,
            "base_type": "GATE_BASE",
            "gate_type": "HOT_RUNNER",
            "cavity_count": 24
        },
        "material_properties": {
            "material": "PET",
            "iv_dl_g": 0.84,
            "color": "CLEAR",
            "additives": ["UV_STABILIZER"],
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 1
        },
        "quality_parameters": {
            "dimensional_tolerance_mm": 0.15,
            "weight_tolerance_g": 0.8,
            "burst_pressure_bar": 50,
            "top_load_kg": 250
        },
        "compatibility": {
            "compatible_caps": ["CAP-38MM-STANDARD", "CAP-38MM-WIDE_MOUTH"],
            "compatible_bottles": ["BOTTLE-2000ML", "BOTTLE-5000ML"],
            "neck_finish_match": "38mm"
        }
    }'
);

-- Bottle JSON specifications
INSERT INTO product_json_specs (product_id, specifications) VALUES (
    3,
    '{
        "product_type": "BOTTLE",
        "dimensions": {
            "capacity_ml": 500,
            "height_mm": 210.5,
            "diameter_mm": 65.2,
            "weight_g": 24.8,
            "wall_thickness_mm": 0.45,
            "base_diameter_mm": 64.0,
            "label_panel_height_mm": 120,
            "label_panel_width_mm": 180
        },
        "neck_specifications": {
            "neck_finish": "28mm",
            "thread_type": "PC0_1810",
            "sealing_surface": "FLAT",
            "overflow_capacity_ml": 525
        },
        "base_specifications": {
            "base_type": "PETALOID",
            "number_of_petals": 5,
            "base_clearance_mm": 1.5,
            "standing_stability": "HIGH"
        },
        "material_properties": {
            "material": "PET",
            "color": "CLEAR",
            "additives": [],
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 1
        },
        "blow_molding_parameters": {
            "preform_id": 1,
            "stretch_ratio": 2.8,
            "blow_pressure_bar": 25,
            "cycle_time_seconds": 8.5,
            "cavity_count": 8
        },
        "quality_parameters": {
            "dimensional_tolerance_mm": 0.3,
            "weight_tolerance_g": 0.8,
            "top_load_kg": 45,
            "drop_test_height_mm": 1200,
            "leak_test_pressure_bar": 2.5
        },
        "packaging": {
            "units_per_box": 48,
            "boxes_per_pallet": 20,
            "orientation": "NECK_UP"
        },
        "compatibility": {
            "compatible_caps": ["CAP-28MM-STANDARD", "CAP-28MM-SPORTS", "CAP-28MM-CHILD_RESISTANT"],
            "required_cap": "28mm neck finish"
        }
    }'
);

INSERT INTO product_json_specs (product_id, specifications) VALUES (
    4,
    '{
        "product_type": "BOTTLE",
        "dimensions": {
            "capacity_ml": 1000,
            "height_mm": 285.0,
            "diameter_mm": 78.5,
            "weight_g": 38.5,
            "wall_thickness_mm": 0.55,
            "base_diameter_mm": 76.0,
            "label_panel_height_mm": 160,
            "label_panel_width_mm": 220
        },
        "neck_specifications": {
            "neck_finish": "28mm",
            "thread_type": "PC0_1810",
            "sealing_surface": "FLAT",
            "overflow_capacity_ml": 1050
        },
        "base_specifications": {
            "base_type": "PETALOID",
            "number_of_petals": 5,
            "base_clearance_mm": 2.0,
            "standing_stability": "HIGH"
        },
        "material_properties": {
            "material": "PET",
            "color": "CLEAR",
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 1
        },
        "blow_molding_parameters": {
            "preform_id": 1,
            "stretch_ratio": 3.2,
            "blow_pressure_bar": 28,
            "cycle_time_seconds": 10.2,
            "cavity_count": 6
        },
        "compatibility": {
            "compatible_caps": ["CAP-28MM-STANDARD", "CAP-28MM-SPORTS", "CAP-28MM-CHILD_RESISTANT"]
        }
    }'
);

-- Jar JSON specifications
INSERT INTO product_json_specs (product_id, specifications) VALUES (
    5,
    '{
        "product_type": "JAR",
        "dimensions": {
            "capacity_ml": 500,
            "height_mm": 95.0,
            "diameter_mm": 92.5,
            "weight_g": 42.0,
            "wall_thickness_mm": 0.8,
            "base_diameter_mm": 90.0,
            "label_panel_height_mm": 60,
            "label_panel_width_mm": 270
        },
        "neck_specifications": {
            "neck_finish": "89mm",
            "thread_type": "CONTINUOUS_THREAD",
            "thread_pitch_mm": 4.0,
            "thread_turns": 1.5,
            "sealing_surface": "BEVELED",
            "overflow_capacity_ml": 535
        },
        "base_specifications": {
            "base_type": "FLAT",
            "base_clearance_mm": 1.0,
            "stacking_feature": true,
            "max_stack_height": 5
        },
        "material_properties": {
            "material": "PP",
            "color": "WHITE",
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 5,
            "temperature_resistance_c": 100
        },
        "injection_molding_parameters": {
            "cycle_time_seconds": 15.0,
            "cavity_count": 4,
            "injection_pressure_bar": 1200,
            "mold_temperature_c": 40
        },
        "compatibility": {
            "compatible_lids": ["LID-89MM-SNAP", "LID-89MM-SCREW", "LID-89MM-TAMPER_EVIDENT"]
        }
    }'
);

-- Cap JSON specifications
INSERT INTO product_json_specs (product_id, specifications) VALUES (
    6,
    '{
        "product_type": "CAP",
        "dimensions": {
            "diameter_mm": 31.5,
            "height_mm": 16.8,
            "weight_g": 2.1,
            "wall_thickness_mm": 0.6
        },
        "neck_specifications": {
            "neck_finish": "28mm",
            "thread_type": "PC0_1810",
            "thread_pitch_mm": 3.18,
            "thread_turns": 1.25,
            "sealing_method": "LINER"
        },
        "cap_features": {
            "cap_type": "SCREW",
            "liner_type": "FOAM_PE",
            "liner_thickness_mm": 0.8,
            "tamper_evident": true,
            "tear_band_type": "FULL_CIRCLE",
            "grip_pattern": "RIBBED",
            "top_design": "FLAT"
        },
        "material_properties": {
            "material": "PP",
            "color": "BLUE",
            "additives": ["UV_STABILIZER"],
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 5
        },
        "injection_molding_parameters": {
            "cycle_time_seconds": 4.5,
            "cavity_count": 48,
            "injection_pressure_bar": 900
        },
        "torque_specifications": {
            "application_torque_nm": 1.8,
            "removal_torque_nm_min": 0.5,
            "removal_torque_nm_max": 1.5
        },
        "compatibility": {
            "fits_neck_finish": "28mm",
            "compatible_bottles": ["BOTTLE-500ML", "BOTTLE-1000ML"]
        }
    }'
);

-- Lid JSON specifications
INSERT INTO product_json_specs (product_id, specifications) VALUES (
    7,
    '{
        "product_type": "LID",
        "dimensions": {
            "outer_diameter_mm": 94.5,
            "inner_diameter_mm": 88.2,
            "height_mm": 12.5,
            "weight_g": 8.5,
            "wall_thickness_mm": 1.2
        },
        "neck_specifications": {
            "neck_finish": "89mm",
            "thread_type": "CONTINUOUS_THREAD",
            "thread_pitch_mm": 4.0,
            "thread_turns": 1.5,
            "sealing_method": "GASKET"
        },
        "lid_features": {
            "lid_type": "SCREW",
            "gasket_material": "EPDM",
            "gasket_thickness_mm": 1.5,
            "gasket_shore_a": 60,
            "tamper_evident": true,
            "tear_strip": true,
            "grip_pattern": "SMOOTH",
            "top_design": "FLAT_WITH_LOGO_AREA"
        },
        "material_properties": {
            "material": "PP",
            "color": "WHITE",
            "food_grade": true,
            "recyclable": true,
            "recycle_code": 5
        },
        "injection_molding_parameters": {
            "cycle_time_seconds": 8.0,
            "cavity_count": 12,
            "injection_pressure_bar": 800
        },
        "compatibility": {
            "fits_neck_finish": "89mm",
            "compatible_jars": ["JAR-500ML", "JAR-1000ML"]
        }
    }'
);

COMMIT;

-- ============================================================================
-- 4. SAMPLE JSON DATA FOR MATERIALS
-- ============================================================================

INSERT INTO material_json_properties (material_id, properties) VALUES (
    1,
    '{
        "material_code": "PET-001",
        "material_name": "PET Resin",
        "material_type": "POLYMER",
        "chemical_name": "Polyethylene Terephthalate",
        "cas_number": "25038-59-9",
        "physical_properties": {
            "density_g_cm3": 1.38,
            "melting_point_c": 260,
            "glass_transition_c": 78,
            "tensile_strength_mpa": 55,
            "elongation_at_break_percent": 300,
            "flexural_modulus_mpa": 2800,
            "impact_strength_kj_m2": 4.5,
            "water_absorption_percent": 0.15,
            "mold_shrinkage_percent": 0.2
        },
        "thermal_properties": {
            "heat_deflection_temp_c": 70,
            "vicat_softening_point_c": 82,
            "continuous_service_temp_c": 100,
            "thermal_conductivity_w_mk": 0.24,
            "specific_heat_j_kgk": 1170
        },
        "optical_properties": {
            "haze_percent": 1.0,
            "transmittance_percent": 90,
            "refractive_index": 1.57
        },
        "barrier_properties": {
            "o2_permeability_cc_mil_100in2_24atm": 5.0,
            "co2_permeability_cc_mil_100in2_24atm": 25.0,
            "water_vapor_transmission_g_mil_100in2_24h": 2.0
        },
        "processing_parameters": {
            "drying_temp_c": 160,
            "drying_time_hours": 4,
            "melt_temp_range_c": "270-290",
            "mold_temp_range_c": "10-20",
            "injection_pressure_mpa": "80-120",
            "back_pressure_mpa": "0.5-2.0",
            "screw_speed_rpm": "50-100"
        },
        "certifications": {
            "food_grade": "FDA_21CFR177.1630",
            "eu_regulation": "EU_10_2011",
            "iso_certifications": ["ISO_9001", "ISO_14001", "ISO_22000"],
            "recycle_code": 1,
            "bisphenol_a_free": true,
            "phthalate_free": true
        },
        "supplier_info": {
            "primary_supplier_id": 1,
            "alternate_suppliers": [2, 3],
            "lead_time_days": 7,
            "minimum_order_kg": 1000,
            "packaging": "25kg bags, 1000kg bulk bags"
        },
        "cost_info": {
            "base_price_per_kg": 85.50,
            "currency": "INR",
            "price_validity_date": "2024-12-31",
            "volume_discounts": [
                {"min_kg": 5000, "discount_percent": 2},
                {"min_kg": 10000, "discount_percent": 4},
                {"min_kg": 25000, "discount_percent": 6}
            ]
        }
    }'
);

INSERT INTO material_json_properties (material_id, properties) VALUES (
    2,
    '{
        "material_code": "HDPE-001",
        "material_name": "HDPE Resin",
        "material_type": "POLYMER",
        "chemical_name": "High Density Polyethylene",
        "cas_number": "9002-88-4",
        "physical_properties": {
            "density_g_cm3": 0.955,
            "melting_point_c": 130,
            "tensile_strength_mpa": 28,
            "elongation_at_break_percent": 500,
            "flexural_modulus_mpa": 1200,
            "impact_strength_kj_m2": 15.0,
            "water_absorption_percent": 0.01,
            "mold_shrinkage_percent": 1.5
        },
        "processing_parameters": {
            "melt_temp_range_c": "200-280",
            "mold_temp_range_c": "20-60",
            "injection_pressure_mpa": "70-100"
        },
        "certifications": {
            "food_grade": "FDA_21CFR177.1520",
            "recycle_code": 2
        },
        "supplier_info": {
            "primary_supplier_id": 2,
            "lead_time_days": 5
        },
        "cost_info": {
            "base_price_per_kg": 72.00,
            "currency": "INR"
        }
    }'
);

INSERT INTO material_json_properties (material_id, properties) VALUES (
    3,
    '{
        "material_code": "PP-001",
        "material_name": "PP Resin",
        "material_type": "POLYMER",
        "chemical_name": "Polypropylene",
        "cas_number": "9003-07-0",
        "physical_properties": {
            "density_g_cm3": 0.905,
            "melting_point_c": 165,
            "tensile_strength_mpa": 35,
            "elongation_at_break_percent": 400,
            "flexural_modulus_mpa": 1500,
            "impact_strength_kj_m2": 8.0,
            "water_absorption_percent": 0.01,
            "mold_shrinkage_percent": 1.2
        },
        "processing_parameters": {
            "melt_temp_range_c": "220-280",
            "mold_temp_range_c": "30-70",
            "injection_pressure_mpa": "80-110"
        },
        "certifications": {
            "food_grade": "FDA_21CFR177.1520",
            "recycle_code": 5,
            "temperature_resistance_c": 100
        },
        "supplier_info": {
            "primary_supplier_id": 2,
            "lead_time_days": 5
        },
        "cost_info": {
            "base_price_per_kg": 78.50,
            "currency": "INR"
        }
    }'
);

INSERT INTO material_json_properties (material_id, properties) VALUES (
    4,
    '{
        "material_code": "MB-RED-001",
        "material_name": "Red Color Masterbatch",
        "material_type": "MASTERBATCH",
        "carrier_resin": "PET",
        "pigment_content_percent": 30,
        "physical_properties": {
            "density_g_cm3": 1.45,
            "melt_flow_index_g_10min": 25,
            "pigment_type": "ORGANIC",
            "lightfastness_blue_wool_scale": 7,
            "heat_stability_c": 290
        },
        "processing_parameters": {
            "let_down_ratio_percent": "1-4",
            "mixing_temperature_c": 280
        },
        "certifications": {
            "food_grade": "FDA_21CFR178.3297",
            "eu_regulation": "EU_10_2011"
        },
        "supplier_info": {
            "primary_supplier_id": 3,
            "lead_time_days": 3
        },
        "cost_info": {
            "base_price_per_kg": 285.00,
            "currency": "INR"
        }
    }'
);

COMMIT;

-- ============================================================================
-- 5. JSON QUERIES - JSON_VALUE, JSON_QUERY, JSON_EXISTS, JSON_TABLE
-- ============================================================================

-- JSON_VALUE: Extract scalar value from JSON (returns VARCHAR2 by default)
-- Get product type from specifications
SELECT
    p.product_code,
    JSON_VALUE(pjs.specifications, '$.product_type') AS product_type
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id;

-- Get neck finish for bottles
SELECT
    p.product_code,
    JSON_VALUE(pjs.specifications, '$.neck_specifications.neck_finish') AS neck_finish
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
WHERE JSON_VALUE(pjs.specifications, '$.product_type') = 'BOTTLE';

-- Get material base price
SELECT
    m.material_code,
    JSON_VALUE(mjp.properties, '$.cost_info.base_price_per_kg') AS base_price
FROM MATERIALS m
JOIN material_json_properties mjp ON m.material_id = mjp.material_id;

-- JSON_VALUE with type conversion (RETURNING clause)
SELECT
    p.product_code,
    JSON_VALUE(pjs.specifications, '$.dimensions.capacity_ml' RETURNING NUMBER) AS capacity_ml,
    JSON_VALUE(pjs.specifications, '$.dimensions.weight_g' RETURNING NUMBER) AS weight_g
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
WHERE JSON_VALUE(pjs.specifications, '$.product_type') = 'BOTTLE';

-- JSON_QUERY: Extract object or array from JSON (returns JSON)
-- Get full neck specifications object
SELECT
    p.product_code,
    JSON_QUERY(pjs.specifications, '$.neck_specifications') AS neck_specs
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id;

-- Get compatible caps array
SELECT
    p.product_code,
    JSON_QUERY(pjs.specifications, '$.compatibility.compatible_caps') AS compatible_caps
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
WHERE JSON_VALUE(pjs.specifications, '$.product_type') = 'BOTTLE';

-- Get material processing parameters
SELECT
    m.material_code,
    JSON_QUERY(mjp.properties, '$.processing_parameters') AS processing_params
FROM MATERIALS m
JOIN material_json_properties mjp ON m.material_id = mjp.material_id;

-- JSON_EXISTS: Check if path exists in JSON
-- Find products with tamper evident caps
SELECT
    p.product_code,
    JSON_VALUE(pjs.specifications, '$.cap_features.cap_type') AS cap_type
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
WHERE JSON_EXISTS(pjs.specifications, '$.cap_features.tamper_evident')
AND JSON_VALUE(pjs.specifications, '$.cap_features.tamper_evident') = 'true';

-- Find materials with food grade certification
SELECT
    m.material_code,
    JSON_VALUE(mjp.properties, '$.certifications.food_grade') AS food_grade_cert
FROM MATERIALS m
JOIN material_json_properties mjp ON m.material_id = mjp.material_id
WHERE JSON_EXISTS(mjp.properties, '$.certifications.food_grade');

-- Find products with specific additive
SELECT
    p.product_code,
    JSON_QUERY(pjs.specifications, '$.material_properties.additives') AS additives
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
WHERE JSON_EXISTS(pjs.specifications, '$.material_properties.additives[*]')
AND JSON_EXISTS(pjs.specifications, '$?(@.material_properties.additives[*]=="UV_STABILIZER")');

-- JSON_TABLE: Convert JSON to relational rows/columns
-- Expand compatible caps array into rows
SELECT
    p.product_code,
    jt.cap_model
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
JOIN JSON_TABLE(
    pjs.specifications,
    '$.compatibility.compatible_caps[*]'
    COLUMNS (
        cap_model VARCHAR2(100) PATH '$'
    )
) jt
WHERE JSON_VALUE(pjs.specifications, '$.product_type') = 'BOTTLE';

-- Expand material additives
SELECT
    m.material_code,
    jt.additive
FROM MATERIALS m
JOIN material_json_properties mjp ON m.material_id = mjp.material_id
JOIN JSON_TABLE(
    mjp.properties,
    '$.physical_properties.additives[*]'
    COLUMNS (
        additive VARCHAR2(100) PATH '$'
    )
) jt;

-- Expand volume discounts
SELECT
    m.material_code,
    jt.min_kg,
    jt.discount_percent
FROM MATERIALS m
JOIN material_json_properties mjp ON m.material_id = mjp.material_id
JOIN JSON_TABLE(
    mjp.properties,
    '$.cost_info.volume_discounts[*]'
    COLUMNS (
        min_kg NUMBER PATH '$.min_kg',
        discount_percent NUMBER PATH '$.discount_percent'
    )
) jt;

-- Complex JSON_TABLE with multiple columns
SELECT
    p.product_code,
    jt.neck_finish,
    jt.thread_type,
    jt.cap_type,
    jt.tamper_evident
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
JOIN JSON_TABLE(
    pjs.specifications,
    '$'
    COLUMNS (
        neck_finish VARCHAR2(50) PATH '$.neck_specifications.neck_finish',
        thread_type VARCHAR2(50) PATH '$.neck_specifications.thread_type',
        cap_type VARCHAR2(50) PATH '$.cap_features.cap_type',
        tamper_evident VARCHAR2(5) PATH '$.cap_features.tamper_evident'
    )
) jt
WHERE JSON_VALUE(pjs.specifications, '$.product_type') = 'CAP';

-- ============================================================================
-- 6. JSON UPDATE OPERATIONS
-- ============================================================================

-- JSON_MERGEPATCH: Partial update (Oracle 21c+)
-- UPDATE product_json_specs
-- SET specifications = JSON_MERGEPATCH(specifications, '{"quality_parameters": {"top_load_kg": 50}}')
-- WHERE product_id = 3;

-- JSON_TRANSFORM: More complex transformations (Oracle 21c+)
-- UPDATE product_json_specs
-- SET specifications = JSON_TRANSFORM(specifications,
--     SET '$.dimensions.weight_g' = 25.5,
--     APPEND '$.quality_parameters.test_notes' = 'Updated after Q3 review'
-- )
-- WHERE product_id = 3;

-- ============================================================================
-- 7. PRACTICAL BUSINESS QUERIES
-- ============================================================================

-- Report: All bottle specifications with key dimensions
SELECT
    p.product_code,
    p.product_name,
    JSON_VALUE(pjs.specifications, '$.dimensions.capacity_ml' RETURNING NUMBER) AS capacity_ml,
    JSON_VALUE(pjs.specifications, '$.dimensions.height_mm' RETURNING NUMBER) AS height_mm,
    JSON_VALUE(pjs.specifications, '$.dimensions.diameter_mm' RETURNING NUMBER) AS diameter_mm,
    JSON_VALUE(pjs.specifications, '$.dimensions.weight_g' RETURNING NUMBER) AS weight_g,
    JSON_VALUE(pjs.specifications, '$.neck_specifications.neck_finish') AS neck_finish,
    JSON_QUERY(pjs.specifications, '$.compatibility.compatible_caps') AS compatible_caps
FROM PRODUCTS p
JOIN product_json_specs pjs ON p.product_id = pjs.product_id
WHERE JSON_VALUE(pjs.specifications, '$.product_type') = 'BOTTLE'
ORDER BY capacity_ml;

-- Report: Material cost analysis with volume discounts
SELECT
    m.material_code,
    m.material_name,
    JSON_VALUE(mjp.properties, '$.cost_info.base_price_per_kg' RETURNING NUMBER) AS base_price,
    JSON_VALUE(mjp.properties, '$.cost_info.currency') AS currency,
    jt.min_kg,
    jt.discount_percent
FROM MATERIALS m
JOIN material_json_properties mjp ON m.material_id = mjp.material_id
LEFT JOIN JSON_TABLE(
    mjp.properties,
    '$.cost_info.volume_discounts[*]'
    COLUMNS (
        min_kg NUMBER PATH '$.min_kg',
        discount_percent NUMBER PATH '$.discount_percent'
    )
) jt ON 1=1
ORDER BY m.material_code, jt.min_kg;

-- Report: Preform-to-bottle production mapping
SELECT
    preform.product_code AS preform_code,
    preform.product_name AS preform_name,
    JSON_VALUE(pfs.specifications, '$.body_specifications.weight_g' RETURNING NUMBER) AS preform_weight_g,
    JSON_VALUE(pfs.specifications, '$.neck_specifications.neck_finish') AS preform_neck,
    bottle.product_code AS bottle_code,
    bottle.product_name AS bottle_name,
    JSON_VALUE(pfs.specifications, '$.blow_molding_parameters.stretch_ratio' RETURNING NUMBER) AS stretch_ratio,
    JSON_VALUE(pfs.specifications, '$.blow_molding_parameters.cycle_time_seconds' RETURNING NUMBER) AS cycle_time_sec
FROM PRODUCTS preform
JOIN product_json_specs pfs ON preform.product_id = pfs.product_id
JOIN PRODUCTS bottle ON JSON_VALUE(pfs.specifications, '$.blow_molding_parameters.preform_id' RETURNING NUMBER) = bottle.product_id
WHERE JSON_VALUE(pfs.specifications, '$.product_type') = 'PREFORM'
AND JSON_EXISTS(pfs.specifications, '$.blow_molding_parameters.preform_id');

-- Report: Cap compatibility matrix
SELECT
    cap.product_code AS cap_code,
    JSON_VALUE(caps.specifications, '$.neck_specifications.neck_finish') AS cap_neck_finish,
    JSON_VALUE(caps.specifications, '$.cap_features.cap_type') AS cap_type,
    JSON_VALUE(caps.specifications, '$.cap_features.liner_type') AS liner_type,
    JSON_QUERY(caps.specifications, '$.compatibility.compatible_bottles') AS compatible_bottles
FROM PRODUCTS cap
JOIN product_json_specs caps ON cap.product_id = caps.product_id
WHERE JSON_VALUE(caps.specifications, '$.product_type') = 'CAP';

-- ============================================================================
-- 8. NOSQL VS RELATIONAL COMPARISON
-- ============================================================================

/*
DOCUMENT-BASED NOSQL (MongoDB, Couchbase, Oracle JSON):
- Schema-less / flexible schema
- Hierarchical data storage (documents)
- Natural fit for nested, variable attributes
- Horizontal scaling
- Eventual consistency (often)
- Query by document structure

RELATIONAL DATABASE (Traditional SQL):
- Fixed schema (DDL required)
- Normalized tables
- ACID transactions
- Strong consistency
- Complex JOINs
- Mature tooling, SQL standard

ORACLE JSON (Hybrid Approach):
- Best of both worlds
- Relational tables for core structured data
- JSON columns for flexible, variable attributes
- ACID transactions across relational + JSON
- SQL + JSON path queries
- JSON indexes for performance
- No separate NoSQL database needed

WHEN TO USE JSON IN ORACLE:
1. Variable attributes per product type (preform vs bottle vs cap)
2. Nested specifications that don't fit relational model
3. Rapidly evolving schemas
4. Integration with document-based systems
5. Storing API payloads, configurations
6. Semi-structured data from IoT, logs

WHEN TO STICK WITH RELATIONAL:
1. Fixed, well-defined attributes
2. Heavy JOINs across entities
3. Complex reporting with aggregations
4. Strict data integrity requirements
5. Existing relational schema works well

KEY ORACLE JSON FUNCTIONS:
- IS JSON / IS NOT JSON: Validation
- JSON_VALUE: Extract scalar (VARCHAR2, NUMBER, DATE, etc.)
- JSON_QUERY: Extract object/array
- JSON_EXISTS: Boolean path existence check
- JSON_TABLE: Relational view of JSON data
- JSON_MERGEPATCH: Partial update (RFC 7396)
- JSON_TRANSFORM: Complex transformations
- JSON_ARRAYAGG / JSON_OBJECTAGG: Aggregate to JSON
- SEARCH INDEX: Full-text + path indexing
*/

PROMPT Oracle JSON (NoSQL) demonstration created successfully