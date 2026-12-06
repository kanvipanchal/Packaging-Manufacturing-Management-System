-- ============================================================================
-- Packaging Manufacturing & Management System - Oracle Spatial
-- Spatial Database Demonstration using SDO_GEOMETRY
-- ============================================================================

-- Enable Spatial (if not already enabled)
-- Note: Oracle AI Database 26ai includes Spatial by default

-- Drop existing tables/columns if they exist
BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE supplier_locations CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

BEGIN
    EXECUTE IMMEDIATE 'DROP TABLE facility_locations CASCADE CONSTRAINTS';
    EXCEPTION WHEN OTHERS THEN IF SQLCODE != -942 THEN RAISE; END IF;
END;
/

-- ============================================================================
-- 1. SUPPLIER LOCATIONS TABLE WITH SDO_GEOMETRY
-- ============================================================================
CREATE TABLE supplier_locations (
    location_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    supplier_id       NUMBER NOT NULL,
    location_name     VARCHAR2(200),
    address           VARCHAR2(500),
    city              VARCHAR2(100),
    state             VARCHAR2(100),
    country           VARCHAR2(100),
    postal_code       VARCHAR2(20),
    -- Spatial geometry column
    location_geom     SDO_GEOMETRY,
    -- Metadata
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_sloc_supplier FOREIGN KEY (supplier_id) REFERENCES SUPPLIERS(supplier_id) ON DELETE CASCADE
);

COMMENT ON TABLE supplier_locations IS 'Geographical locations of suppliers using Oracle Spatial';

-- ============================================================================
-- 2. MANUFACTURING FACILITY LOCATIONS TABLE
-- ============================================================================
CREATE TABLE facility_locations (
    facility_id       NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    facility_name     VARCHAR2(200) NOT NULL,
    facility_type     VARCHAR2(50) CHECK (facility_type IN ('MAIN_PLANT', 'WAREHOUSE', 'DISTRIBUTION_CENTER', 'QUALITY_LAB')),
    address           VARCHAR2(500),
    city              VARCHAR2(100),
    state             VARCHAR2(100),
    country           VARCHAR2(100),
    postal_code       VARCHAR2(20),
    -- Spatial geometry column
    facility_geom     SDO_GEOMETRY,
    -- Operating radius in km (for delivery/service area)
    service_radius_km NUMBER(8,2) DEFAULT 50,
    created_at        TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

COMMENT ON TABLE facility_locations IS 'Manufacturing facility locations with spatial data';

-- ============================================================================
-- 3. SPATIAL METADATA REGISTRATION
-- ============================================================================

DELETE FROM USER_SDO_GEOM_METADATA
WHERE TABLE_NAME IN ('SUPPLIER_LOCATIONS', 'FACILITY_LOCATIONS');

-- Register supplier_locations geometry column in USER_SDO_GEOM_METADATA
INSERT INTO USER_SDO_GEOM_METADATA (TABLE_NAME, COLUMN_NAME, DIMINFO, SRID)
VALUES (
    'SUPPLIER_LOCATIONS',
    'LOCATION_GEOM',
    SDO_DIM_ARRAY(
        SDO_DIM_ELEMENT('LONGITUDE', -180, 180, 0.5),
        SDO_DIM_ELEMENT('LATITUDE', -90, 90, 0.5)
    ),
    4326  -- WGS 84 coordinate system (GPS coordinates)
);

-- Register facility_locations geometry column
INSERT INTO USER_SDO_GEOM_METADATA (TABLE_NAME, COLUMN_NAME, DIMINFO, SRID)
VALUES (
    'FACILITY_LOCATIONS',
    'FACILITY_GEOM',
    SDO_DIM_ARRAY(
        SDO_DIM_ELEMENT('LONGITUDE', -180, 180, 0.5),
        SDO_DIM_ELEMENT('LATITUDE', -90, 90, 0.5)
    ),
    4326
);

COMMIT;

-- ============================================================================
-- 4. SPATIAL INDEXES
-- ============================================================================

-- Create spatial index on supplier locations
CREATE INDEX idx_supplier_loc_geom ON supplier_locations(location_geom)
    INDEXTYPE IS MDSYS.SPATIAL_INDEX_V2
    PARAMETERS ('LAYER_GTYPE=POINT');

-- Create spatial index on facility locations
CREATE INDEX idx_facility_loc_geom ON facility_locations(facility_geom)
    INDEXTYPE IS MDSYS.SPATIAL_INDEX_V2
    PARAMETERS ('LAYER_GTYPE=POINT');

-- ============================================================================
-- 5. SAMPLE DATA INSERTION
-- ============================================================================

-- Insert sample supplier locations (using SDO_GEOMETRY point constructor)
-- Format: SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(longitude, latitude, NULL), NULL, NULL)
-- SRID 4326 = WGS 84 (GPS coordinates)

INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(1, 'Mumbai Raw Material Hub', 'Industrial Area, MIDC', 'Mumbai', 'Maharashtra', 'India', '400071', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(72.8777, 19.0760, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(2, 'Gujarat Polymer Supply', 'GIDC Estate, Ankleshwar', 'Bharuch', 'Gujarat', 'India', '393002', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(73.0000, 21.6000, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(3, 'Pune Plastics Depot', 'Chakan Industrial Area', 'Pune', 'Maharashtra', 'India', '410501', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(73.8567, 18.5204, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(1, 'Delhi Packaging Supply', 'Okhla Industrial Area', 'New Delhi', 'Delhi', 'India', '110020', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(77.2738, 28.5277, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(2, 'Ahmedabad Resin Centre', 'Naroda Industrial Estate', 'Ahmedabad', 'Gujarat', 'India', '382330', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(72.6416, 23.0700, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(3, 'Surat Masterbatch Hub', 'Sachin GIDC', 'Surat', 'Gujarat', 'India', '394230', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(72.8504, 21.1702, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(1, 'Hyderabad Polymer Depot', 'IDA Bollaram', 'Hyderabad', 'Telangana', 'India', '502325', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(78.3587, 17.5385, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(2, 'Bengaluru Packaging Supply', 'Peenya Industrial Area', 'Bengaluru', 'Karnataka', 'India', '560058', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(77.4975, 13.0274, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(3, 'Chennai Materials Hub', 'Ambattur Industrial Estate', 'Chennai', 'Tamil Nadu', 'India', '600058', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(80.1600, 13.0980, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(1, 'Kolkata Resin Warehouse', 'Dankuni Industrial Area', 'Kolkata', 'West Bengal', 'India', '712311', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(88.2846, 22.6708, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(2, 'Coimbatore Component Centre', 'SIDCO Industrial Estate', 'Coimbatore', 'Tamil Nadu', 'India', '641021', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(77.0034, 11.0168, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(3, 'Nagpur Distribution Point', 'Hingna Industrial Estate', 'Nagpur', 'Maharashtra', 'India', '440028', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(79.0420, 21.1070, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(1, 'Jaipur Packaging Supply', 'Sitapura Industrial Area', 'Jaipur', 'Rajasthan', 'India', '302022', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(75.8230, 26.7850, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(2, 'Lucknow Resin Depot', 'Udyog Nagar', 'Lucknow', 'Uttar Pradesh', 'India', '226022', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(80.9100, 26.8525, NULL), NULL, NULL));
INSERT INTO supplier_locations (supplier_id, location_name, address, city, state, country, postal_code, location_geom) VALUES
(3, 'Indore Polymers Centre', 'Sanwer Road Industrial Area', 'Indore', 'Madhya Pradesh', 'India', '453551', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(75.8577, 22.7196, NULL), NULL, NULL));

INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Main Manufacturing Plant', 'MAIN_PLANT', 'Bhosari Industrial Area', 'Pune', 'Maharashtra', 'India', '411026', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(73.8478, 18.5967, NULL), NULL, NULL), 100);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Mumbai Distribution Warehouse', 'WAREHOUSE', 'Bhiwandi Warehousing Complex', 'Thane', 'Maharashtra', 'India', '421302', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(73.0500, 19.2800, NULL), NULL, NULL), 50);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Gujarat Manufacturing Unit', 'MAIN_PLANT', 'GIDC Vatva', 'Ahmedabad', 'Gujarat', 'India', '382445', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(72.6289, 22.9623, NULL), NULL, NULL), 150);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Delhi Distribution Center', 'DISTRIBUTION_CENTER', 'Narela Industrial Area', 'New Delhi', 'Delhi', 'India', '110040', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(77.1063, 28.8527, NULL), NULL, NULL), 125);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Hyderabad Production Plant', 'MAIN_PLANT', 'Kukatpally Industrial Estate', 'Hyderabad', 'Telangana', 'India', '500072', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(78.3960, 17.4933, NULL), NULL, NULL), 175);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Bengaluru Warehouse', 'WAREHOUSE', 'Whitefield Industrial Area', 'Bengaluru', 'Karnataka', 'India', '560048', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(77.7500, 12.9698, NULL), NULL, NULL), 80);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Chennai Quality Lab', 'QUALITY_LAB', 'Guindy Industrial Estate', 'Chennai', 'Tamil Nadu', 'India', '600032', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(80.2200, 13.0100, NULL), NULL, NULL), 60);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Kolkata Distribution Center', 'DISTRIBUTION_CENTER', 'Uluberia Industrial Area', 'Howrah', 'West Bengal', 'India', '711316', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(88.0785, 22.4908, NULL), NULL, NULL), 130);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Surat Warehouse', 'WAREHOUSE', 'Hazira Industrial Zone', 'Surat', 'Gujarat', 'India', '394510', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(72.6725, 21.1220, NULL), NULL, NULL), 70);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Coimbatore Manufacturing Unit', 'MAIN_PLANT', 'Kurichi Industrial Area', 'Coimbatore', 'Tamil Nadu', 'India', '641021', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(76.9943, 10.9902, NULL), NULL, NULL), 140);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Nagpur Distribution Warehouse', 'WAREHOUSE', 'Butibori Industrial Area', 'Nagpur', 'Maharashtra', 'India', '441108', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(79.0167, 20.9310, NULL), NULL, NULL), 110);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Jaipur Distribution Center', 'DISTRIBUTION_CENTER', 'VKIA Block 14', 'Jaipur', 'Rajasthan', 'India', '302013', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(75.7900, 26.9200, NULL), NULL, NULL), 120);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Lucknow Packaging Center', 'DISTRIBUTION_CENTER', 'Chinhat Industrial Area', 'Lucknow', 'Uttar Pradesh', 'India', '226028', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(81.0497, 26.8797, NULL), NULL, NULL), 100);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Indore Production Plant', 'MAIN_PLANT', 'Pithampur Industrial Area', 'Indore', 'Madhya Pradesh', 'India', '454775', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(75.6478, 22.6142, NULL), NULL, NULL), 160);
INSERT INTO facility_locations (facility_name, facility_type, address, city, state, country, postal_code, facility_geom, service_radius_km) VALUES
('Visakhapatnam Quality Lab', 'QUALITY_LAB', 'Autonagar Industrial Estate', 'Visakhapatnam', 'Andhra Pradesh', 'India', '530012', SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(83.2900, 17.7120, NULL), NULL, NULL), 75);

COMMIT;

-- ============================================================================
-- 6. SPATIAL QUERIES
-- ============================================================================

-- Query 1: Find all suppliers within 50km of the main plant
-- Using SDO_WITHIN_DISTANCE
SELECT
    s.supplier_id,
    s.supplier_name,
    sl.location_name,
    sl.city,
    sl.state,
    SDO_GEOM.SDO_DISTANCE(
        sl.location_geom,
        (SELECT facility_geom FROM facility_locations WHERE facility_name = 'Main Manufacturing Plant'),
        0.005,  -- tolerance
        'unit=KM'
    ) AS distance_km
FROM SUPPLIERS s
JOIN supplier_locations sl ON s.supplier_id = sl.supplier_id
WHERE SDO_WITHIN_DISTANCE(
    sl.location_geom,
    (SELECT facility_geom FROM facility_locations WHERE facility_name = 'Main Manufacturing Plant'),
    'distance=50 unit=KM'
) = 'TRUE'
ORDER BY distance_km;

-- Query 2: Find nearest suppliers to a facility (K-Nearest Neighbors)
SELECT
    s.supplier_name,
    sl.location_name,
    sl.city,
    SDO_NN_DISTANCE(1) AS distance_km
FROM SUPPLIERS s
JOIN supplier_locations sl ON s.supplier_id = sl.supplier_id
WHERE SDO_NN(
    sl.location_geom,
    (SELECT facility_geom FROM facility_locations WHERE facility_name = 'Main Manufacturing Plant'),
    'sdo_num_res=5 unit=KM', 1
) = 'TRUE'
ORDER BY distance_km;

-- Query 3: Calculate distance between two points
SELECT
    SDO_GEOM.SDO_DISTANCE(
        sl1.location_geom,
        sl2.location_geom,
        0.005,
        'unit=KM'
    ) AS distance_km
FROM supplier_locations sl1
JOIN supplier_locations sl2 ON sl1.location_id < sl2.location_id;

-- Query 4: Find suppliers within a rectangular bounding box (Mumbai region)
SELECT
    s.supplier_name,
    sl.location_name,
    sl.city
FROM SUPPLIERS s
JOIN supplier_locations sl ON s.supplier_id = sl.supplier_id
WHERE SDO_FILTER(
    sl.location_geom,
    SDO_GEOMETRY(
        2003, 4326, NULL,
        SDO_ELEM_INFO_ARRAY(1, 1003, 3),
        SDO_ORDINATE_ARRAY(72.7, 18.9, 73.1, 19.3)
    )
) = 'TRUE';

-- Query 5: Find all facilities within service radius of a supplier
SELECT
    f.facility_name,
    f.facility_type,
    f.city,
    SDO_GEOM.SDO_DISTANCE(
        sl.location_geom,
        f.facility_geom,
        0.005,
        'unit=KM'
    ) AS distance_km
FROM supplier_locations sl
JOIN facility_locations f
    ON SDO_WITHIN_DISTANCE(sl.location_geom, f.facility_geom, 'distance=' || f.service_radius_km || ' unit=KM') = 'TRUE'
WHERE sl.supplier_id = 1;

-- Query 6: Buffer zone analysis - create a buffer around facility
-- Note: Requires Spatial license for SDO_GEOM.SDO_BUFFER
SELECT
    f.facility_name,
    SDO_GEOM.SDO_BUFFER(f.facility_geom, 50, 0.005, 'unit=KM') AS service_area
FROM facility_locations f
WHERE f.facility_name = 'Main Manufacturing Plant';

-- Query 7: Area and length calculations
-- For polygon geometries (if we had facility boundaries)
-- SELECT SDO_GEOM.SDO_AREA(polygon_geom, 0.005, 'unit=SQ_KM') FROM ...

-- ============================================================================
-- 7. COORDINATE TRANSFORMATION (if needed)
-- ============================================================================

-- Transform from WGS84 (4326) to UTM Zone 43N (32643) for accurate distance in meters
-- SELECT SDO_CS.TRANSFORM(location_geom, 32643) FROM supplier_locations;

-- ============================================================================
-- 8. SPATIAL AGGREGATES
-- ============================================================================

-- Centroid of all supplier locations
SELECT
    SDO_GEOM.SDO_CENTROID(
        SDO_AGGR_UNION(SDOAGGRTYPE(location_geom, 0.005)),
        0.005
    ) AS centroid
FROM supplier_locations;

-- Minimum bounding rectangle of all suppliers
SELECT
    SDO_GEOM.SDO_MBR(
        SDO_AGGR_UNION(SDOAGGRTYPE(location_geom, 0.005))
    ) AS mbr
FROM supplier_locations;

-- ============================================================================
-- 9. PRACTICAL BUSINESS QUERIES
-- ============================================================================

-- Report: Suppliers sorted by distance from main plant
SELECT
    s.supplier_name,
    sl.city,
    sl.state,
    ROUND(
        SDO_GEOM.SDO_DISTANCE(
            sl.location_geom,
            (SELECT facility_geom FROM facility_locations WHERE facility_name = 'Main Manufacturing Plant'),
            0.005,
            'unit=KM'
        ), 2
    ) AS distance_km,
    CASE
        WHEN SDO_GEOM.SDO_DISTANCE(
            sl.location_geom,
            (SELECT facility_geom FROM facility_locations WHERE facility_name = 'Main Manufacturing Plant'),
            0.005,
            'unit=KM'
        ) <= 50 THEN 'LOCAL'
        WHEN SDO_GEOM.SDO_DISTANCE(
            sl.location_geom,
            (SELECT facility_geom FROM facility_locations WHERE facility_name = 'Main Manufacturing Plant'),
            0.005,
            'unit=KM'
        ) <= 200 THEN 'REGIONAL'
        ELSE 'DISTANT'
    END AS supplier_category
FROM SUPPLIERS s
JOIN supplier_locations sl ON s.supplier_id = sl.supplier_id
ORDER BY distance_km;

-- Report: Facility coverage analysis
SELECT
    f.facility_name,
    f.facility_type,
    f.service_radius_km,
    COUNT(sl.supplier_id) AS suppliers_in_range
FROM facility_locations f
LEFT JOIN supplier_locations sl
    ON SDO_WITHIN_DISTANCE(sl.location_geom, f.facility_geom, 'distance=' || f.service_radius_km || ' unit=KM') = 'TRUE'
GROUP BY f.facility_id, f.facility_name, f.facility_type, f.service_radius_km;

-- ============================================================================
-- KEY SPATIAL CONCEPTS DEMONSTRATED
-- ============================================================================

/*
1. SDO_GEOMETRY - Core spatial data type
   - 2001 = Point (2D)
   - 2003 = Polygon (2D)
   - 4326 = SRID for WGS 84 (GPS lat/long)

2. USER_SDO_GEOM_METADATA - Spatial metadata registration
   - Required for spatial indexes
   - Defines coordinate system, bounds, tolerance

3. Spatial Indexes (MDSYS.SPATIAL_INDEX_V2)
   - R-tree based indexing for fast spatial queries
   - LAYER_GTYPE=POINT for point data

4. Spatial Operators:
   - SDO_WITHIN_DISTANCE: Find objects within distance
   - SDO_NN: Nearest neighbor search
   - SDO_FILTER: Primary filter using bounding box
   - SDO_RELATE: Topological relationships

5. Spatial Functions:
   - SDO_GEOM.SDO_DISTANCE: Calculate distance
   - SDO_GEOM.SDO_BUFFER: Create buffer zone
   - SDO_GEOM.SDO_AREA: Calculate area
   - SDO_GEOM.SDO_CENTROID: Find centroid
   - SDO_GEOM.SDO_MBR: Minimum bounding rectangle
   - SDO_CS.TRANSFORM: Coordinate system transformation

6. Spatial Aggregates:
   - SDO_AGGR_UNION: Combine geometries
   - SDOAGGRTYPE: Aggregate wrapper with tolerance

BUSINESS APPLICATION:
- Find nearest raw material suppliers
- Optimize logistics and delivery routes
- Define facility service areas
- Analyze supplier geographic distribution
- Plan new facility locations
*/

PROMPT Oracle Spatial demonstration created successfully