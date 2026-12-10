# Oracle Spatial Demonstration Guide

This guide walks through the Oracle Spatial demo in the web application and lists the expected values for the sample locations in `database/oracle/06_spatial.sql`.

## What the demo shows

- `SDO_GEOMETRY` points using WGS 84 / SRID 4326.
- Spatial metadata and `MDSYS.SPATIAL_INDEX_V2` indexes.
- Distance measurement with `SDO_GEOM.SDO_DISTANCE`.
- Radius filtering with `SDO_WITHIN_DISTANCE`.
- Nearest-neighbour search with `SDO_NN`.
- Bounding-box filtering with `SDO_FILTER`.
- Facility coverage and supplier-location aggregate examples.

Coordinates are entered in decimal degrees, with **longitude first** and **latitude second**. Distances below are kilometres.

## Before the demonstration

1. Make sure Oracle is running and the schema scripts have been installed. The Spatial objects and sample data are in `database/oracle/06_spatial.sql`.
2. Start the backend from the `backend` directory:

   ```powershell
   .\run-backend.ps1
   ```

3. Open `http://localhost:8081/` and sign in. The seeded account is `admin` / `Admin@123`.
4. Open **Spatial & PL/SQL demos** and click **Load facilities and locations**.

The sample script inserts 15 supplier points and 15 facilities. If the supplier-location table is empty, rerun `06_spatial.sql` only when a clean Spatial schema rebuild is acceptable because that script drops and recreates the Spatial tables.

## Frontend walkthrough

### 1. Load and inspect the facilities

Click **Load facilities and locations**. The facilities should be:

| Facility ID | Facility | Type | City | Service radius | Longitude | Latitude |
|---:|---|---|---|---:|---:|---:|
| 1 | Main Manufacturing Plant | MAIN_PLANT | Pune | 100 km | 73.8478 | 18.5967 |
| 2 | Mumbai Distribution Warehouse | WAREHOUSE | Thane | 50 km | 73.0500 | 19.2800 |
| 3 | Gujarat Manufacturing Unit | MAIN_PLANT | Ahmedabad | 150 km | 72.6289 | 22.9623 |
| 4 | Delhi Distribution Center | DISTRIBUTION_CENTER | New Delhi | 125 km | 77.1063 | 28.8527 |
| 5 | Hyderabad Production Plant | MAIN_PLANT | Hyderabad | 175 km | 78.3960 | 17.4933 |

The script also seeds 10 more facilities: Bengaluru Warehouse, Chennai Quality Lab, Kolkata Distribution Center, Surat Warehouse, Coimbatore Manufacturing Unit, Nagpur Distribution Warehouse, Jaipur Distribution Center, Lucknow Packaging Center, Indore Production Plant, and Visakhapatnam Quality Lab.

The supplier location table starts with 15 records. The supplier list is populated from the application database; the first three suppliers are the default owners.

| Supplier ID | Supplier | Location name | City | Longitude | Latitude |
|---:|---|---|---|---:|---:|
| 1 | Petro Polymers Ltd | Mumbai Raw Material Hub | Mumbai | 72.8777 | 19.0760 |
| 2 | ColorTech Masterbatches | Gujarat Polymer Supply | Bharuch | 73.0000 | 21.6000 |
| 3 | PackComponents India | Pune Plastics Depot | Pune | 73.8567 | 18.5204 |

The address, state, country, and postal code are optional for spatial search. The sample script uses India and the corresponding state/postal-code values.

The saved point is stored as:

```sql
SDO_GEOMETRY(
    2001,
    4326,
    SDO_POINT_TYPE(longitude, latitude, NULL),
    NULL,
    NULL
)
```

### 2. Find suppliers within a radius

Select **Main Manufacturing Plant**, enter **50** km, and click **Find within radius**.

Expected result:

| Supplier | Location | City | Distance (km) |
|---|---|---|---:|
| PackComponents India | Pune Plastics Depot | Pune | 8.50 |

Only the Pune supplier is within 50 km of the main plant.

### 3. Find the nearest suppliers

Keep **Main Manufacturing Plant** selected and click **Find nearest 5**. The sample dataset has 15 supplier points, so the result contains five nearest locations:

| Rank | Supplier | Location | City | Distance (km) |
|---:|---|---|---|---:|
| 1 | PackComponents India | Pune Plastics Depot | Pune | 8.50 |
| 2 | Petro Polymers Ltd | Mumbai Raw Material Hub | Mumbai | 115.19 |
| 3 | ColorTech Masterbatches | Gujarat Polymer Supply | Bharuch | 344.10 |

To demonstrate the warehouse radius, select **Mumbai Distribution Warehouse**, set the radius to **50** km, and click **Find within radius**. The expected result is **Petro Polymers Ltd / Mumbai Raw Material Hub / Mumbai / 28.95 km**.

## SQL*Plus verification

Connect as the application schema owner:

```sql
sqlplus PACKAGING_ADMIN/<your-password>@localhost:1521/FREEPDB1
```

### Check metadata and indexes

```sql
SELECT table_name, column_name, srid
FROM user_sdo_geom_metadata
WHERE table_name IN ('SUPPLIER_LOCATIONS', 'FACILITY_LOCATIONS')
ORDER BY table_name;

SELECT table_name, index_name, status, ityp_name
FROM user_indexes
WHERE table_name IN ('SUPPLIER_LOCATIONS', 'FACILITY_LOCATIONS')
  AND ityp_name = 'SPATIAL_INDEX_V2'
ORDER BY table_name;
```

Expected metadata: two rows, `LOCATION_GEOM` and `FACILITY_GEOM`, both with SRID `4326`. Expected indexes: two rows, both with status `VALID` and index type `SPATIAL_INDEX_V2`.

### Calculate supplier distances from the main plant

```sql
SELECT s.supplier_id,
       s.supplier_name,
       sl.location_name,
       ROUND(
           SDO_GEOM.SDO_DISTANCE(
               sl.location_geom,
               f.facility_geom,
               0.005,
               'unit=KM'
           ),
           2
       ) AS distance_km
FROM supplier_locations sl
JOIN suppliers s ON s.supplier_id = sl.supplier_id
JOIN facility_locations f ON f.facility_id = 1
ORDER BY distance_km;
```

Expected values:

| Supplier ID | Supplier | Distance from main plant (km) |
|---:|---|---:|
| 3 | PackComponents India | 8.50 |
| 1 | Petro Polymers Ltd | 115.19 |
| 2 | ColorTech Masterbatches | 344.10 |

### Run the spatial operators

Run the following radius search:

```sql
SELECT s.supplier_id, s.supplier_name, sl.location_name, sl.city,
       ROUND(SDO_GEOM.SDO_DISTANCE(sl.location_geom, f.facility_geom, 0.005, 'unit=KM'), 2)
           AS distance_km
FROM supplier_locations sl
JOIN suppliers s ON s.supplier_id = sl.supplier_id
JOIN facility_locations f ON f.facility_id = 1
WHERE SDO_WITHIN_DISTANCE(
    sl.location_geom,
    f.facility_geom,
    'distance=50 unit=KM'
) = 'TRUE'
ORDER BY distance_km;
```

Expected: one row, **PackComponents India**, **Pune Plastics Depot**, **Pune**, **8.50 km**.

Run nearest-neighbour search:

```sql
SELECT s.supplier_id, s.supplier_name, sl.location_name, sl.city,
       ROUND(SDO_NN_DISTANCE(1), 2) AS distance_km
FROM supplier_locations sl
JOIN suppliers s ON s.supplier_id = sl.supplier_id
JOIN facility_locations f ON f.facility_id = 1
WHERE SDO_NN(
    sl.location_geom,
    f.facility_geom,
    'sdo_num_res=5 unit=KM',
    1
) = 'TRUE'
ORDER BY distance_km;
```

Expected: the five nearest suppliers listed above or the nearest five returned by the current Oracle SDO_NN implementation.

### Other sample query final values

The remaining read-only examples in `06_spatial.sql` produce these results for the supplied sample points:

| Query | Expected result |
|---|---|
| Distance between Mumbai and Gujarat supplier points | 279.72 km |
| Distance between Mumbai and Pune supplier points | 120.14 km |
| Distance between Gujarat and Pune supplier points | 352.51 km |
| `SDO_FILTER` rectangle from (72.7, 18.9) to (73.1, 19.3) | Mumbai Raw Material Hub only |
| Supplier 1 within facility service radii | Mumbai Distribution Warehouse, 28.95 km |
| Main Manufacturing Plant service-radius coverage (100 km) | Recalculate with all 15 supplier points |
| Mumbai Distribution Warehouse service-radius coverage (50 km) | Recalculate with all 15 supplier points |
| Centroid of the 15 supplier points | Use SDO_AGGR_UNION and SDO_CENTROID |
| Supplier-point minimum bounding rectangle | Use SDO_AGGR_UNION and SDO_MBR |

The practical supplier-distance report classifies the sample suppliers from the main plant as:

| Supplier | Distance (km) | Category |
|---|---:|---|
| PackComponents India | 8.50 | LOCAL |
| Petro Polymers Ltd | 115.19 | REGIONAL |
| ColorTech Masterbatches | 344.10 | DISTANT |

The optional `SDO_GEOM.SDO_BUFFER` example returns a polygon geometry for a 50 km facility buffer. The SQL script notes that buffer use may depend on the Oracle Spatial licensing available in the installation.
The area/length example in the SQL script is commented out because the sample data contains points, not facility boundary polygons.

## Troubleshooting

- **No supplier rows:** add the sample points through the frontend; the facilities may still load when supplier locations are empty.
- **Wrong distance:** check coordinate order. `SDO_POINT_TYPE` uses `(longitude, latitude)`, not `(latitude, longitude)`.
- **Spatial index or metadata errors:** verify both metadata rows and valid spatial indexes using the checks above.
- **Different last decimal places:** Oracle version, coordinate-system implementation, and tolerance can cause small rounding differences. The tables here show the values returned by this project’s Oracle database, rounded to two decimals.


### Compass direction in nearby supplier results

The nearby and nearest supplier APIs calculate the initial bearing from the selected facility to each supplier point and return an eight-point compass direction (`N`, `NE`, `E`, `SE`, `S`, `SW`, `W`, `NW`). The Spatial Search results table displays this as the Direction column. It is calculated from the stored WGS 84 coordinates and does not require an additional database column.
