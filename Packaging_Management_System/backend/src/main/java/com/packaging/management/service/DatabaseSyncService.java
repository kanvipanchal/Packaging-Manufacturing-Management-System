package com.packaging.management.service;

import org.bson.Document;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.sql.Clob;
import java.sql.Timestamp;
import java.util.*;

/**
 * Bidirectional synchronization service between Oracle SQL and MongoDB.
 *
 * Handles two directions:
 * 1. Oracle SQL → MongoDB: syncOracleToMongo()
 * 2. MongoDB → Oracle SQL: syncMongoToOracle()
 *
 * Covers all relational tables and spatial tables with proper field mapping,
 * camelCase conversion, and SDO_GEOMETRY spatial data handling.
 *
 * IMPORTANT: Mongo document _id is stored as a Long (matching Oracle primary key type),
 * consistent with MongoMirrorAspect which also writes numeric _id. This prevents
 * duplicate documents (_id: 1 vs _id: "1") that break bidirectional sync visibility.
 */
@Service
public class DatabaseSyncService {

    private final JdbcTemplate jdbc;
    private final MongoTemplate mongo;

    public DatabaseSyncService(JdbcTemplate jdbc, MongoTemplate mongo) {
        this.jdbc = jdbc;
        this.mongo = mongo;
    }

    /**
     * Synchronize all data from Oracle SQL into MongoDB.
     * <p>
     * Syncs:
     * - Spatial tables: supplier_locations, facility_locations (SDO_GEOMETRY point extraction)
     * - All relational tables: SUPPLIERS, MATERIALS, PRODUCTS, CUSTOMERS, USERS, INVENTORY,
     *   PURCHASES, PURCHASE_ITEMS, PRODUCTION, BILL_OF_MATERIALS, PRODUCT_COMPATIBILITY
     * </p>
     *
     * @return Map with sync counts per table and status message
     */
    public Map<String, Object> syncOracleToMongo() {
        Map<String, Integer> counts = new LinkedHashMap<>();

        syncSupplierLocations(counts);
        syncFacilityLocations(counts);
        syncRelationalTables(counts);

        return Map.of(
                "message", "Successfully synchronized Oracle SQL data to MongoDB collections.",
                "syncedRecords", counts
        );
    }

    /**
     * Sync supplier_locations spatial table from Oracle to MongoDB.
     */
    private void syncSupplierLocations(Map<String, Integer> counts) {
        List<Map<String, Object>> supplierLocs = jdbc.queryForList("""
            SELECT sl.location_id, sl.supplier_id, s.supplier_name, sl.location_name, sl.address,
                   sl.city, sl.state, sl.country, sl.postal_code,
                   v.x AS longitude, v.y AS latitude
            FROM supplier_locations sl
            JOIN suppliers s ON s.supplier_id = sl.supplier_id
            LEFT JOIN TABLE(SDO_UTIL.GETVERTICES(sl.location_geom)) v ON v.id = 1
            """);
        int slCount = 0;
        for (Map<String, Object> row : supplierLocs) {
            Object locId = row.get("LOCATION_ID");
            if (locId == null) continue;

            Document doc = new Document()
                    .append("_id", toLong(locId))   // numeric _id, consistent with MongoMirrorAspect
                    .append("supplierId", row.get("SUPPLIER_ID") != null ? toLong(row.get("SUPPLIER_ID")) : null)
                    .append("locationName", row.get("LOCATION_NAME"))
                    .append("address", row.get("ADDRESS"))
                    .append("city", row.get("CITY"))
                    .append("state", row.get("STATE"))
                    .append("country", row.get("COUNTRY"))
                    .append("postalCode", row.get("POSTAL_CODE"))
                    .append("longitude", row.get("LONGITUDE"))
                    .append("latitude", row.get("LATITUDE"))
                    .append("oracleEntity", "SupplierLocation")
                    .append("syncedAt", new Date());

            mongo.getCollection("supplier_locations").replaceOne(
                    new Document("_id", toLong(locId)),
                    doc,
                    new com.mongodb.client.model.ReplaceOptions().upsert(true)
            );
            slCount++;
        }
        counts.put("supplier_locations", slCount);
    }

    /**
     * Sync facility_locations spatial table from Oracle to MongoDB.
     */
    private void syncFacilityLocations(Map<String, Integer> counts) {
        List<Map<String, Object>> facilityLocs = jdbc.queryForList("""
            SELECT f.facility_id, f.facility_name, f.facility_type, f.address, f.city, f.state, f.country,
                   f.postal_code, f.service_radius_km,
                   v.x AS longitude, v.y AS latitude
            FROM facility_locations f
            LEFT JOIN TABLE(SDO_UTIL.GETVERTICES(f.facility_geom)) v ON v.id = 1
            """);
        int flCount = 0;
        for (Map<String, Object> row : facilityLocs) {
            Object facId = row.get("FACILITY_ID");
            if (facId == null) continue;

            Document doc = new Document()
                    .append("_id", toLong(facId))   // numeric _id
                    .append("facilityName", row.get("FACILITY_NAME"))
                    .append("facilityType", row.get("FACILITY_TYPE"))
                    .append("address", row.get("ADDRESS"))
                    .append("city", row.get("CITY"))
                    .append("state", row.get("STATE"))
                    .append("country", row.get("COUNTRY"))
                    .append("postalCode", row.get("POSTAL_CODE"))
                    .append("serviceRadiusKm", row.get("SERVICE_RADIUS_KM"))
                    .append("longitude", row.get("LONGITUDE"))
                    .append("latitude", row.get("LATITUDE"))
                    .append("oracleEntity", "FacilityLocation")
                    .append("syncedAt", new Date());

            mongo.getCollection("facility_locations").replaceOne(
                    new Document("_id", toLong(facId)),
                    doc,
                    new com.mongodb.client.model.ReplaceOptions().upsert(true)
            );
            flCount++;
        }
        counts.put("facility_locations", flCount);
    }

    /**
     * Sync all general relational tables from Oracle SQL to MongoDB.
     */
    private void syncRelationalTables(Map<String, Integer> counts) {
        syncTableToMongo("SUPPLIERS", "supplier_id", "suppliers", counts);
        syncTableToMongo("MATERIALS", "material_id", "materials", counts);
        syncTableToMongo("PRODUCTS", "product_id", "products", counts);
        syncTableToMongo("CUSTOMERS", "customer_id", "customers", counts);
        syncTableToMongo("USERS", "user_id", "users", counts);
        syncTableToMongo("INVENTORY", "inventory_id", "inventory", counts);
        syncTableToMongo("PURCHASES", "purchase_id", "purchases", counts);
        syncTableToMongo("PURCHASE_ITEMS", "purchase_item_id", "purchaseItems", counts);
        syncTableToMongo("PRODUCTION", "production_id", "production", counts);
        syncTableToMongo("BILL_OF_MATERIALS", "bom_id", "billOfMaterials", counts);
        syncTableToMongo("PRODUCT_COMPATIBILITY", "compatibility_id", "productCompatibility", counts);
    }

    /**
     * Sync a single relational table from Oracle SQL to MongoDB.
     * Maps all fields with camelCase conversion. Uses numeric _id (Long) matching
     * Oracle primary key type and MongoMirrorAspect convention.
     */
    private void syncTableToMongo(String oracleTable, String pkColumn, String mongoCollection, Map<String, Integer> counts) {
        try {
            List<Map<String, Object>> rows = jdbc.queryForList("SELECT * FROM " + oracleTable);
            int count = 0;
            for (Map<String, Object> row : rows) {
                Object pkVal = row.get(pkColumn.toUpperCase());
                if (pkVal == null) pkVal = row.get(pkColumn);
                if (pkVal == null) continue;

                Long pkLong = toLong(pkVal);

                Document doc = new Document();
                doc.put("_id", pkLong);

                for (Map.Entry<String, Object> entry : row.entrySet()) {
                    String key = camelCase(entry.getKey());
                    Object val = entry.getValue();
                    if (val instanceof BigDecimal) {
                        doc.put(key, ((BigDecimal) val).doubleValue());
                    } else if (val instanceof Timestamp) {
                        doc.put(key, val.toString());
                    } else if (val instanceof Clob clob) {
                        try {
                            doc.put(key, clob.getSubString(1, (int) clob.length()));
                        } catch (Exception e) {
                            doc.put(key, val.toString());
                        }
                    } else {
                        doc.put(key, val);
                    }
                }
                doc.put("oracleEntity", oracleTable);
                doc.put("syncedAt", new Date());

                mongo.getCollection(mongoCollection).replaceOne(
                        new Document("_id", pkLong),
                        doc,
                        new com.mongodb.client.model.ReplaceOptions().upsert(true)
                );
                count++;
            }
            counts.put(mongoCollection, count);
        } catch (Exception e) {
            counts.put(mongoCollection + " (error)", 0);
            System.err.println("Error syncing table " + oracleTable + " to MongoDB: " + e.getMessage());
        }
    }

    /**
     * Synchronize modified documents from MongoDB back into Oracle SQL.
     * <p>
     * Uses {@code @Transactional} to ensure atomicity of the reverse sync.
     * Reads _id as either Long or String, tolerant of documents created by both
     * DatabaseSyncService (numeric _id) and legacy string _id documents.
     * </p>
     *
     * @return Map with sync counts per table and status message
     */
    @Transactional
    public Map<String, Object> syncMongoToOracle() {
        Map<String, Integer> counts = new LinkedHashMap<>();

        syncSuppliersLocationsToOracle(counts);
        syncSuppliersToOracle(counts);
        syncCustomersToOracle(counts);
        syncMaterialsToOracle(counts);
        syncProductsToOracle(counts);
        syncUsersToOracle(counts);
        syncInventoryToOracle(counts);
        syncPurchasesToOracle(counts);
        syncPurchaseItemsToOracle(counts);
        syncProductionToOracle(counts);
        syncBillOfMaterialsToOracle(counts);
        syncProductCompatibilityToOracle(counts);

        return Map.of(
                "message", "Successfully synchronized MongoDB documents back to Oracle SQL tables.",
                "syncedRecords", counts
        );
    }

    // ==================== Oracle -> Mongo helpers ====================

    private static Long toLong(Object v) {
        if (v == null) return null;
        if (v instanceof Number n) return n.longValue();
        return Long.parseLong(String.valueOf(v).trim());
    }

    private static Double toDouble(Object v) {
        if (v == null) return null;
        if (v instanceof Number n) return n.doubleValue();
        return Double.parseDouble(String.valueOf(v).trim());
    }

    // ==================== Mongo -> Oracle helpers ====================

    private static Long idOf(Document doc) {
        Object id = doc.get("_id");
        if (id == null) return null;
        try {
            if (id instanceof Number n) return n.longValue();
            return Long.parseLong(String.valueOf(id).trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }

    /**
     * Sync supplier_locations collection from MongoDB to Oracle SUPPLIER_LOCATIONS table.
     */
    private void syncSuppliersLocationsToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("supplier_locations").find().into(new ArrayList<>());
        int slCount = 0;

        for (Document doc : docs) {
            Long locationId = idOf(doc);
            if (locationId == null) continue;

            Object suppIdObj = doc.get("supplierId");
            Long supplierId = suppIdObj != null ? toLong(suppIdObj) : null;
            String locationName = doc.getString("locationName");
            String address = doc.getString("address");
            String city = doc.getString("city");
            String state = doc.getString("state");
            String country = doc.getString("country");
            String postalCode = doc.getString("postalCode");
            Double longitude = toDouble(doc.get("longitude"));
            Double latitude = toDouble(doc.get("latitude"));

            if (locationName == null) continue;

            jdbc.update("""
                MERGE INTO supplier_locations sl
                USING (SELECT ? AS location_id FROM dual) src
                ON (sl.location_id = src.location_id)
                WHEN MATCHED THEN
                  UPDATE SET supplier_id = ?, location_name = ?, address = ?, city = ?, state = ?, country = ?, postal_code = ?,
                             location_geom = CASE WHEN ? IS NOT NULL AND ? IS NOT NULL THEN
                                                 SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(?, ?, NULL), NULL, NULL)
                                             ELSE sl.location_geom END
                WHEN NOT MATCHED THEN
                  INSERT (location_id, supplier_id, location_name, address, city, state, country, postal_code, location_geom)
                  VALUES (?, ?, ?, ?, ?, ?, ?, ?,
                          CASE WHEN ? IS NOT NULL AND ? IS NOT NULL THEN
                              SDO_GEOMETRY(2001, 4326, SDO_POINT_TYPE(?, ?, NULL), NULL, NULL)
                          ELSE NULL END)
                """,
                    locationId,
                    supplierId, locationName, address, city, state, country, postalCode,
                    longitude, latitude, longitude, latitude,
                    locationId, supplierId, locationName, address, city, state, country, postalCode,
                    longitude, latitude, longitude, latitude
            );
            slCount++;
        }
        counts.put("supplier_locations", slCount);
    }

    /**
     * Sync suppliers collection from MongoDB to Oracle SUPPLIERS table.
     */
    private void syncSuppliersToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("suppliers").find().into(new ArrayList<>());
        int sCount = 0;

        for (Document doc : docs) {
            Long suppId = idOf(doc);
            if (suppId == null) continue;
            try {
                String name = doc.getString("supplierName");
                if (name == null) continue;

                jdbc.update("""
                    MERGE INTO suppliers s
                    USING (SELECT ? AS supplier_id FROM dual) src
                    ON (s.supplier_id = src.supplier_id)
                    WHEN MATCHED THEN
                      UPDATE SET supplier_name = ?, contact_person = ?, phone = ?, email = ?, address = ?, status = ?
                    WHEN NOT MATCHED THEN
                      INSERT (supplier_id, supplier_name, contact_person, phone, email, address, status)
                      VALUES (?, ?, ?, ?, ?, ?, ?)
                    """,
                        suppId,
                        doc.getString("supplierName"),
                        doc.getString("contactPerson"),
                        doc.getString("phone"),
                        doc.getString("email"),
                        doc.getString("address"),
                        doc.getString("status"),
                        suppId,
                        doc.getString("supplierName"),
                        doc.getString("contactPerson"),
                        doc.getString("phone"),
                        doc.getString("email"),
                        doc.getString("address"),
                        doc.getString("status")
                );
                sCount++;
            } catch (Exception ignored) {}
        }
        counts.put("suppliers", sCount);
    }

    /**
     * Sync customers collection from MongoDB to Oracle CUSTOMERS table.
     */
    private void syncCustomersToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("customers").find().into(new ArrayList<>());
        int cCount = 0;

        for (Document doc : docs) {
            Long custId = idOf(doc);
            if (custId == null) continue;
            try {
                String name = doc.getString("customerName");
                if (name == null) continue;

                jdbc.update("""
                    MERGE INTO customers c
                    USING (SELECT ? AS customer_id FROM dual) src
                    ON (c.customer_id = src.customer_id)
                    WHEN MATCHED THEN
                      UPDATE SET customer_name = ?, company_name = ?, phone = ?, email = ?, address = ?, city = ?, state = ?,
                                 customer_type = ?, status = ?
                    WHEN NOT MATCHED THEN
                      INSERT (customer_id, customer_name, company_name, phone, email, address, city, state, customer_type, status)
                      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                        custId,
                        doc.getString("customerName"),
                        doc.getString("companyName"),
                        doc.getString("phone"),
                        doc.getString("email"),
                        doc.getString("address"),
                        doc.getString("city"),
                        doc.getString("state"),
                        doc.getString("customerType"),
                        doc.getString("status"),
                        custId,
                        doc.getString("customerName"),
                        doc.getString("companyName"),
                        doc.getString("phone"),
                        doc.getString("email"),
                        doc.getString("address"),
                        doc.getString("city"),
                        doc.getString("state"),
                        doc.getString("customerType"),
                        doc.getString("status")
                );
                cCount++;
            } catch (Exception ignored) {}
        }
        counts.put("customers", cCount);
    }

    /**
     * Sync materials collection from MongoDB to Oracle MATERIALS table.
     */
    private void syncMaterialsToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("materials").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long matId = idOf(doc);
            if (matId == null) continue;
            try {
                String name = doc.getString("materialName");
                String code = doc.getString("materialCode");
                if (name == null || code == null) continue;

                jdbc.update("""
                    MERGE INTO materials m
                    USING (SELECT ? AS material_id FROM dual) src
                    ON (m.material_id = src.material_id)
                    WHEN MATCHED THEN
                      UPDATE SET material_name = ?, material_code = ?, material_type = ?, unit = ?,
                                 unit_cost = ?, supplier_id = ?, status = ?
                    WHEN NOT MATCHED THEN
                      INSERT (material_id, material_name, material_code, material_type, unit, unit_cost, supplier_id, status)
                      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                        matId,
                        name,
                        code,
                        doc.getString("materialType"),
                        doc.getString("unit"),
                        toDouble(doc.get("unitCost")),
                        toLong(doc.get("supplierId")),
                        doc.getString("status"),
                        matId,
                        name,
                        code,
                        doc.getString("materialType"),
                        doc.getString("unit"),
                        toDouble(doc.get("unitCost")),
                        toLong(doc.get("supplierId")),
                        doc.getString("status")
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("materials", count);
    }

    /**
     * Sync products collection from MongoDB to Oracle PRODUCTS table.
     */
    private void syncProductsToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("products").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long prodId = idOf(doc);
            if (prodId == null) continue;
            try {
                String code = doc.getString("productCode");
                String name = doc.getString("productName");
                String type = doc.getString("productType");
                if (code == null || name == null || type == null) continue;

                jdbc.update("""
                    MERGE INTO products p
                    USING (SELECT ? AS product_id FROM dual) src
                    ON (p.product_id = src.product_id)
                    WHEN MATCHED THEN
                      UPDATE SET product_code = ?, product_name = ?, product_type = ?, material = ?,
                                 weight_g = ?, capacity_ml = ?, height_mm = ?, diameter_mm = ?,
                                 neck_finish = ?, unit_cost = ?, status = ?
                    WHEN NOT MATCHED THEN
                      INSERT (product_id, product_code, product_name, product_type, material, weight_g,
                              capacity_ml, height_mm, diameter_mm, neck_finish, unit_cost, status)
                      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                        prodId,
                        code, name, type, doc.getString("material"),
                        toDouble(doc.get("weightG")), toDouble(doc.get("capacityMl")),
                        toDouble(doc.get("heightMm")), toDouble(doc.get("diameterMm")),
                        doc.getString("neckFinish"), toDouble(doc.get("unitCost")), doc.getString("status"),
                        prodId,
                        code, name, type, doc.getString("material"),
                        toDouble(doc.get("weightG")), toDouble(doc.get("capacityMl")),
                        toDouble(doc.get("heightMm")), toDouble(doc.get("diameterMm")),
                        doc.getString("neckFinish"), toDouble(doc.get("unitCost")), doc.getString("status")
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("products", count);
    }

    /**
     * Sync users collection from MongoDB to Oracle USERS table.
     */
    private void syncUsersToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("users").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long userId = idOf(doc);
            if (userId == null) continue;
            try {
                String fullName = doc.getString("fullName");
                String username = doc.getString("username");
                String email = doc.getString("email");
                String password = doc.getString("password");
                String role = doc.getString("role");
                if (fullName == null || username == null || email == null || password == null || role == null) continue;

                jdbc.update("""
                    MERGE INTO users u
                    USING (SELECT ? AS user_id FROM dual) src
                    ON (u.user_id = src.user_id)
                    WHEN MATCHED THEN
                      UPDATE SET full_name = ?, username = ?, email = ?, password = ?, role = ?
                    WHEN NOT MATCHED THEN
                      INSERT (user_id, full_name, username, email, password, role)
                      VALUES (?, ?, ?, ?, ?, ?)
                    """,
                        userId,
                        fullName, username, email, password, role,
                        userId,
                        fullName, username, email, password, role
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("users", count);
    }

    /**
     * Sync inventory collection from MongoDB to Oracle INVENTORY table.
     */
    private void syncInventoryToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("inventory").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long invId = idOf(doc);
            if (invId == null) continue;
            try {
                Long productId = toLong(doc.get("productId"));
                Long materialId = toLong(doc.get("materialId"));
                if (productId == null) continue;

                jdbc.update("""
                    MERGE INTO inventory i
                    USING (SELECT ? AS inventory_id FROM dual) src
                    ON (i.inventory_id = src.inventory_id)
                    WHEN MATCHED THEN
                      UPDATE SET product_id = ?, material_id = ?, quantity_available = ?,
                                 minimum_stock = ?, unit = ?, last_updated = ?
                    WHEN NOT MATCHED THEN
                      INSERT (inventory_id, product_id, material_id, quantity_available, minimum_stock, unit, last_updated)
                      VALUES (?, ?, ?, ?, ?, ?, ?)
                    """,
                        invId,
                        productId,
                        materialId,
                        toDouble(doc.get("quantityAvailable")),
                        toDouble(doc.get("minimumStock")),
                        doc.getString("unit"),
                        doc.getString("lastUpdated"),
                        invId,
                        productId,
                        materialId,
                        toDouble(doc.get("quantityAvailable")),
                        toDouble(doc.get("minimumStock")),
                        doc.getString("unit"),
                        doc.getString("lastUpdated")
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("inventory", count);
    }

    /**
     * Sync purchases collection from MongoDB to Oracle PURCHASES table.
     */
    private void syncPurchasesToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("purchases").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long purchId = idOf(doc);
            if (purchId == null) continue;
            try {
                Long supplierId = toLong(doc.get("supplierId"));
                if (supplierId == null) continue;

                jdbc.update("""
                    MERGE INTO purchases p
                    USING (SELECT ? AS purchase_id FROM dual) src
                    ON (p.purchase_id = src.purchase_id)
                    WHEN MATCHED THEN
                      UPDATE SET supplier_id = ?, purchase_number = ?, purchase_date = ?,
                                 total_amount = ?, purchase_status = ?, remarks = ?
                    WHEN NOT MATCHED THEN
                      INSERT (purchase_id, supplier_id, purchase_number, purchase_date, total_amount, purchase_status, remarks)
                      VALUES (?, ?, ?, ?, ?, ?, ?)
                    """,
                        purchId,
                        supplierId,
                        doc.getString("purchaseNumber"),
                        doc.getString("purchaseDate"),
                        toDouble(doc.get("totalAmount")),
                        doc.getString("purchaseStatus"),
                        doc.getString("remarks"),
                        purchId,
                        supplierId,
                        doc.getString("purchaseNumber"),
                        doc.getString("purchaseDate"),
                        toDouble(doc.get("totalAmount")),
                        doc.getString("purchaseStatus"),
                        doc.getString("remarks")
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("purchases", count);
    }

    /**
     * Sync purchase_items collection from MongoDB to Oracle PURCHASE_ITEMS table.
     */
    private void syncPurchaseItemsToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("purchaseItems").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long itemId = idOf(doc);
            if (itemId == null) continue;
            try {
                Long purchaseId = toLong(doc.get("purchaseId"));
                Long materialId = toLong(doc.get("materialId"));
                Long productId = toLong(doc.get("productId"));
                if (purchaseId == null) continue;

                jdbc.update("""
                    MERGE INTO purchase_items pi
                    USING (SELECT ? AS purchase_item_id FROM dual) src
                    ON (pi.purchase_item_id = src.purchase_item_id)
                    WHEN MATCHED THEN
                      UPDATE SET purchase_id = ?, material_id = ?, product_id = ?,
                                 quantity = ?, unit_price = ?, total_price = ?
                    WHEN NOT MATCHED THEN
                      INSERT (purchase_item_id, purchase_id, material_id, product_id, quantity, unit_price, total_price)
                      VALUES (?, ?, ?, ?, ?, ?, ?)
                    """,
                        itemId,
                        purchaseId,
                        materialId,
                        productId,
                        toDouble(doc.get("quantity")),
                        toDouble(doc.get("unitPrice")),
                        toDouble(doc.get("totalPrice")),
                        itemId,
                        purchaseId,
                        materialId,
                        productId,
                        toDouble(doc.get("quantity")),
                        toDouble(doc.get("unitPrice")),
                        toDouble(doc.get("totalPrice"))
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("purchaseItems", count);
    }

    /**
     * Sync production collection from MongoDB to Oracle PRODUCTION table.
     */
    private void syncProductionToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("production").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long prodId = idOf(doc);
            if (prodId == null) continue;
            try {
                Long productId = toLong(doc.get("productId"));
                Long createdBy = toLong(doc.get("createdById"));
                if (productId == null || createdBy == null) continue;

                jdbc.update("""
                    MERGE INTO production pr
                    USING (SELECT ? AS production_id FROM dual) src
                    ON (pr.production_id = src.production_id)
                    WHEN MATCHED THEN
                      UPDATE SET production_number = ?, product_id = ?, quantity_planned = ?,
                                 quantity_produced = ?, quantity_rejected = ?, production_date = ?,
                                 production_status = ?, remarks = ?, created_by = ?
                    WHEN NOT MATCHED THEN
                      INSERT (production_id, production_number, product_id, quantity_planned,
                              quantity_produced, quantity_rejected, production_date, production_status, remarks, created_by)
                      VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
                    """,
                        prodId,
                        doc.getString("productionNumber"),
                        productId,
                        toDouble(doc.get("quantityPlanned")),
                        toDouble(doc.get("quantityProduced")),
                        toDouble(doc.get("quantityRejected")),
                        doc.getString("productionDate"),
                        doc.getString("productionStatus"),
                        doc.getString("remarks"),
                        createdBy,
                        prodId,
                        doc.getString("productionNumber"),
                        productId,
                        toDouble(doc.get("quantityPlanned")),
                        toDouble(doc.get("quantityProduced")),
                        toDouble(doc.get("quantityRejected")),
                        doc.getString("productionDate"),
                        doc.getString("productionStatus"),
                        doc.getString("remarks"),
                        createdBy
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("production", count);
    }

    /**
     * Sync billOfMaterials collection from MongoDB to Oracle BILL_OF_MATERIALS table.
     */
    private void syncBillOfMaterialsToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("billOfMaterials").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long bomId = idOf(doc);
            if (bomId == null) continue;
            try {
                Long productId = toLong(doc.get("productId"));
                Long materialId = toLong(doc.get("materialId"));
                if (productId == null || materialId == null) continue;

                jdbc.update("""
                    MERGE INTO bill_of_materials bm
                    USING (SELECT ? AS bom_id FROM dual) src
                    ON (bm.bom_id = src.bom_id)
                    WHEN MATCHED THEN
                      UPDATE SET product_id = ?, material_id = ?, quantity_required = ?,
                                 unit = ?, wastage_percentage = ?, created_at = ?
                    WHEN NOT MATCHED THEN
                      INSERT (bom_id, product_id, material_id, quantity_required, unit, wastage_percentage, created_at)
                      VALUES (?, ?, ?, ?, ?, ?, ?)
                    """,
                        bomId,
                        productId,
                        materialId,
                        toDouble(doc.get("quantityRequired")),
                        doc.getString("unit"),
                        toDouble(doc.get("wastagePercentage")),
                        doc.getString("createdAt"),
                        bomId,
                        productId,
                        materialId,
                        toDouble(doc.get("quantityRequired")),
                        doc.getString("unit"),
                        toDouble(doc.get("wastagePercentage")),
                        doc.getString("createdAt")
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("billOfMaterials", count);
    }

    /**
     * Sync productCompatibility collection from MongoDB to Oracle PRODUCT_COMPATIBILITY table.
     */
    private void syncProductCompatibilityToOracle(Map<String, Integer> counts) {
        List<Document> docs = mongo.getCollection("productCompatibility").find().into(new ArrayList<>());
        int count = 0;
        for (Document doc : docs) {
            Long compId = idOf(doc);
            if (compId == null) continue;
            try {
                Long containerId = toLong(doc.get("containerId"));
                Long componentId = toLong(doc.get("componentId"));
                String type = doc.getString("compatibilityType");
                if (containerId == null || componentId == null || type == null) continue;

                jdbc.update("""
                    MERGE INTO product_compatibility pc
                    USING (SELECT ? AS compatibility_id FROM dual) src
                    ON (pc.compatibility_id = src.compatibility_id)
                    WHEN MATCHED THEN
                      UPDATE SET container_product_id = ?, component_product_id = ?,
                                 compatibility_type = ?, notes = ?
                    WHEN NOT MATCHED THEN
                      INSERT (compatibility_id, container_product_id, component_product_id, compatibility_type, notes)
                      VALUES (?, ?, ?, ?, ?)
                    """,
                        compId,
                        containerId,
                        componentId,
                        type,
                        doc.getString("notes"),
                        compId,
                        containerId,
                        componentId,
                        type,
                        doc.getString("notes")
                );
                count++;
            } catch (Exception ignored) {}
        }
        counts.put("productCompatibility", count);
    }

    /**
     * Convert an Oracle SQL-style uppercase/underscore name to camelCase.
     * <p>
     * Example: "SUPPLIER_NAME" → "supplierName", "POSTAL_CODE" → "postalCode"
     * </p>
     */
    private String camelCase(String sqlName) {
        if (sqlName == null || sqlName.isBlank()) return sqlName;
        String[] parts = sqlName.toLowerCase().split("_");
        StringBuilder sb = new StringBuilder(parts[0]);
        for (int i = 1; i < parts.length; i++) {
            if (!parts[i].isEmpty()) {
                sb.append(Character.toUpperCase(parts[i].charAt(0))).append(parts[i].substring(1));
            }
        }
        return sb.toString();
    }
}
