package com.packaging.management.controller;

import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/spatial")
public class SpatialDemoController {
    private final JdbcTemplate jdbc;

    public SpatialDemoController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/facilities")
    public List<FacilityLocation> facilities() {
        return jdbc.query("""
                SELECT f.facility_id, f.facility_name, f.facility_type, f.city, f.service_radius_km,
                       v.x AS longitude, v.y AS latitude
                FROM facility_locations f
                LEFT JOIN TABLE(SDO_UTIL.GETVERTICES(f.facility_geom)) v ON v.id = 1
                ORDER BY f.facility_name
                """, (rs, rowNum) -> new FacilityLocation(
                rs.getLong("facility_id"),
                rs.getString("facility_name"),
                rs.getString("facility_type"),
                rs.getString("city"),
                rs.getBigDecimal("service_radius_km"),
                rs.getBigDecimal("longitude"),
                rs.getBigDecimal("latitude")));
    }

    @GetMapping("/locations")
    public List<SupplierLocation> locations() {
        return jdbc.query("""
                SELECT sl.location_id, sl.supplier_id, s.supplier_name, sl.location_name, sl.city,
                       v.x AS longitude, v.y AS latitude
                FROM supplier_locations sl
                JOIN suppliers s ON s.supplier_id = sl.supplier_id
                LEFT JOIN TABLE(SDO_UTIL.GETVERTICES(sl.location_geom)) v ON v.id = 1
                ORDER BY sl.location_name
                """, (rs, rowNum) -> new SupplierLocation(
                rs.getLong("location_id"),
                rs.getLong("supplier_id"),
                rs.getString("supplier_name"),
                rs.getString("location_name"),
                rs.getString("city"),
                rs.getBigDecimal("longitude"),
                rs.getBigDecimal("latitude")));
    }

    @PostMapping("/locations")
    public Map<String, String> addLocation(@RequestBody SupplierLocationRequest request) {
        if (request.supplierId() <= 0) {
            throw new IllegalArgumentException("Choose a supplier.");
        }
        if (request.locationName() == null || request.locationName().isBlank()) {
            throw new IllegalArgumentException("Location name is required.");
        }
        if (request.longitude() == null || request.longitude().compareTo(BigDecimal.valueOf(-180)) < 0
                || request.longitude().compareTo(BigDecimal.valueOf(180)) > 0) {
            throw new IllegalArgumentException("Longitude must be between -180 and 180.");
        }
        if (request.latitude() == null || request.latitude().compareTo(BigDecimal.valueOf(-90)) < 0
                || request.latitude().compareTo(BigDecimal.valueOf(90)) > 0) {
            throw new IllegalArgumentException("Latitude must be between -90 and 90.");
        }

        jdbc.update(connection -> {
            var statement = connection.prepareStatement("""
                INSERT INTO supplier_locations
                    (supplier_id, location_name, address, city, state, country, postal_code, location_geom)
                VALUES (?, ?, ?, ?, ?, ?, ?, SDO_GEOMETRY(2001, 4326,
                    SDO_POINT_TYPE(?, ?, NULL), NULL, NULL))
                """);
            statement.setLong(1, request.supplierId());
            statement.setString(2, request.locationName());
            statement.setString(3, request.address());
            statement.setString(4, request.city());
            statement.setString(5, request.state());
            statement.setString(6, request.country());
            statement.setString(7, request.postalCode());
            statement.setBigDecimal(8, request.longitude());
            statement.setBigDecimal(9, request.latitude());
            return statement;
        });
        return Map.of("message", "Supplier location saved as an SDO_GEOMETRY point (SRID 4326).");
    }

    @GetMapping("/suppliers-within")
    public List<NearbySupplier> suppliersWithin(
            @RequestParam long facilityId,
            @RequestParam(defaultValue = "50") BigDecimal distanceKm) {
        if (facilityId <= 0) {
            throw new IllegalArgumentException("Choose a facility.");
        }
        validateDistance(distanceKm);
        return jdbc.query("""
                SELECT s.supplier_id, s.supplier_name, sl.location_name, sl.city,
                       ROUND(SDO_GEOM.SDO_DISTANCE(sl.location_geom, f.facility_geom, 0.005, 'unit=KM'), 2)
                           AS distance_km,
                       (SELECT v.x FROM TABLE(SDO_UTIL.GETVERTICES(sl.location_geom)) v WHERE v.id = 1) AS supplier_longitude,
                       (SELECT v.y FROM TABLE(SDO_UTIL.GETVERTICES(sl.location_geom)) v WHERE v.id = 1) AS supplier_latitude,
                       (SELECT v.x FROM TABLE(SDO_UTIL.GETVERTICES(f.facility_geom)) v WHERE v.id = 1) AS facility_longitude,
                       (SELECT v.y FROM TABLE(SDO_UTIL.GETVERTICES(f.facility_geom)) v WHERE v.id = 1) AS facility_latitude
                FROM supplier_locations sl
                JOIN suppliers s ON s.supplier_id = sl.supplier_id
                JOIN facility_locations f ON f.facility_id = ?
                WHERE SDO_WITHIN_DISTANCE(sl.location_geom, f.facility_geom, ?) = 'TRUE'
                ORDER BY distance_km, s.supplier_name
                """,
                (rs, rowNum) -> nearbySupplierFrom(rs),
                facilityId, "distance=" + distanceKm.stripTrailingZeros().toPlainString() + " unit=KM");
    }

    @GetMapping("/nearest-suppliers")
    public List<NearbySupplier> nearestSuppliers(
            @RequestParam long facilityId,
            @RequestParam(defaultValue = "5") int limit) {
        if (facilityId <= 0) {
            throw new IllegalArgumentException("Choose a facility.");
        }
        if (limit < 1 || limit > 25) {
            throw new IllegalArgumentException("Nearest supplier limit must be between 1 and 25.");
        }
        return jdbc.query("""
                SELECT s.supplier_id, s.supplier_name, sl.location_name, sl.city,
                       ROUND(SDO_NN_DISTANCE(1), 2) AS distance_km,
                       (SELECT v.x FROM TABLE(SDO_UTIL.GETVERTICES(sl.location_geom)) v WHERE v.id = 1) AS supplier_longitude,
                       (SELECT v.y FROM TABLE(SDO_UTIL.GETVERTICES(sl.location_geom)) v WHERE v.id = 1) AS supplier_latitude,
                       (SELECT v.x FROM TABLE(SDO_UTIL.GETVERTICES(f.facility_geom)) v WHERE v.id = 1) AS facility_longitude,
                       (SELECT v.y FROM TABLE(SDO_UTIL.GETVERTICES(f.facility_geom)) v WHERE v.id = 1) AS facility_latitude
                FROM supplier_locations sl
                JOIN suppliers s ON s.supplier_id = sl.supplier_id
                JOIN facility_locations f ON f.facility_id = ?
                WHERE SDO_NN(sl.location_geom, f.facility_geom, ?, 1) = 'TRUE'
                ORDER BY distance_km, s.supplier_name
                """,
                (rs, rowNum) -> nearbySupplierFrom(rs),
                facilityId, "sdo_num_res=" + limit + " unit=KM");
    }

    private void validateDistance(BigDecimal distanceKm) {
        if (distanceKm == null || distanceKm.compareTo(BigDecimal.ZERO) <= 0
                || distanceKm.compareTo(BigDecimal.valueOf(5000)) > 0) {
            throw new IllegalArgumentException("Distance must be greater than 0 and no more than 5000 km.");
        }
    }

    public record FacilityLocation(
            long id, String name, String type, String city, BigDecimal serviceRadiusKm,
            BigDecimal longitude, BigDecimal latitude) {}

    public record SupplierLocation(
            long id, long supplierId, String supplierName, String locationName, String city,
            BigDecimal longitude, BigDecimal latitude) {}

    private NearbySupplier nearbySupplierFrom(java.sql.ResultSet rs) throws java.sql.SQLException {
        String direction = compassDirection(
                rs.getDouble("facility_latitude"), rs.getDouble("facility_longitude"),
                rs.getDouble("supplier_latitude"), rs.getDouble("supplier_longitude"));
        return new NearbySupplier(rs.getLong("supplier_id"), rs.getString("supplier_name"),
                rs.getString("location_name"), rs.getString("city"), rs.getBigDecimal("distance_km"), direction);
    }

    /** Returns the 8-point compass direction from the selected facility to the supplier. */
    static String compassDirection(double fromLat, double fromLon, double toLat, double toLon) {
        double phi1 = Math.toRadians(fromLat);
        double phi2 = Math.toRadians(toLat);
        double deltaLambda = Math.toRadians(toLon - fromLon);
        double y = Math.sin(deltaLambda) * Math.cos(phi2);
        double x = Math.cos(phi1) * Math.sin(phi2)
                - Math.sin(phi1) * Math.cos(phi2) * Math.cos(deltaLambda);
        double bearing = (Math.toDegrees(Math.atan2(y, x)) + 360.0) % 360.0;
        String[] directions = {"N", "NE", "E", "SE", "S", "SW", "W", "NW"};
        int index = ((int) Math.floor((bearing + 22.5) / 45.0)) % 8;
        return directions[index];
    }

    public record NearbySupplier(
            long supplierId, String supplierName, String locationName, String city,
            BigDecimal distanceKm, String direction) {}

    public record SupplierLocationRequest(
            long supplierId, String locationName, String address, String city, String state,
            String country, String postalCode, BigDecimal longitude, BigDecimal latitude) {}
}
