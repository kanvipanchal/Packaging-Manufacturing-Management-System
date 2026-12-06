package com.packaging.management.controller;

import org.springframework.jdbc.core.ConnectionCallback;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.math.BigDecimal;
import java.sql.CallableStatement;
import java.sql.ResultSet;
import java.sql.ResultSetMetaData;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.sql.Types;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;

@RestController
@RequestMapping("/api/plsql")
public class PlsqlDemoController {
    private final JdbcTemplate jdbc;

    public PlsqlDemoController(JdbcTemplate jdbc) {
        this.jdbc = jdbc;
    }

    @GetMapping("/product-analysis")
    public Map<String, Object> productAnalysis(
            @RequestParam long productId,
            @RequestParam BigDecimal quantity) {
        validateProductRequest(productId, quantity);
        return jdbc.queryForMap("""
                SELECT get_material_cost_for_production(?, ?) AS material_cost,
                       check_material_availability(?, ?) AS material_availability,
                       validate_bom_completeness(?) AS bom_completeness,
                       pkg_packaging_management.get_material_requirement(?, ?) AS package_material_requirement
                FROM dual
                """, productId, quantity, productId, quantity, productId, productId, quantity);
    }

    @GetMapping("/production-materials")
    public List<Map<String, Object>> productionMaterials(
            @RequestParam long productId,
            @RequestParam BigDecimal quantity) {
        validateProductRequest(productId, quantity);
        return callCursor("{call calculate_production_materials(?, ?, ?)}", 3, statement -> {
            statement.setLong(1, productId);
            statement.setBigDecimal(2, quantity);
        });
    }

    @GetMapping("/inventory-value")
    public Map<String, Object> inventoryValue() {
        return jdbc.queryForMap("""
                SELECT get_inventory_value_by_category('PRODUCT') AS product_value,
                       get_inventory_value_by_category('MATERIAL') AS material_value,
                       get_inventory_value_by_category('ALL') AS total_value,
                       pkg_packaging_management.get_inventory_value() AS package_total_value
                FROM dual
                """);
    }

    @GetMapping("/inventory-valuation")
    public List<Map<String, Object>> inventoryValuation() {
        return callCursor("{call calculate_inventory_value(?)}", 1, statement -> {});
    }

    @GetMapping("/available-stock")
    public List<Map<String, Object>> availableStock() {
        return callCursor("{call calculate_available_stock(?, ?, ?)}", 3, statement -> {
            statement.setNull(1, Types.NUMERIC);
            statement.setNull(2, Types.NUMERIC);
        });
    }

    @GetMapping("/low-stock")
    public List<Map<String, Object>> lowStock(
            @RequestParam(defaultValue = "100") BigDecimal thresholdPct) {
        if (thresholdPct == null || thresholdPct.compareTo(BigDecimal.ZERO) < 0
                || thresholdPct.compareTo(BigDecimal.valueOf(1000)) > 0) {
            throw new IllegalArgumentException("Low-stock threshold must be between 0 and 1000 percent.");
        }
        return callCursor("{call identify_low_stock(?, ?)}", 2,
                statement -> statement.setBigDecimal(1, thresholdPct));
    }

    private List<Map<String, Object>> callCursor(String sql, int cursorIndex, SqlBinder binder) {
        return jdbc.execute((ConnectionCallback<List<Map<String, Object>>>) connection -> {
            try (CallableStatement statement = connection.prepareCall(sql)) {
                binder.bind(statement);
                statement.registerOutParameter(cursorIndex, Types.REF_CURSOR);
                statement.execute();
                try (ResultSet resultSet = (ResultSet) statement.getObject(cursorIndex)) {
                    return readRows(resultSet);
                }
            }
        });
    }

    private List<Map<String, Object>> readRows(ResultSet resultSet) throws SQLException {
        List<Map<String, Object>> rows = new ArrayList<>();
        ResultSetMetaData metadata = resultSet.getMetaData();
        while (resultSet.next()) {
            Map<String, Object> row = new LinkedHashMap<>();
            for (int column = 1; column <= metadata.getColumnCount(); column++) {
                Object value = resultSet.getObject(column);
                String typeName = metadata.getColumnTypeName(column).toUpperCase(Locale.ROOT);
                int sqlType = metadata.getColumnType(column);
                if (sqlType == Types.DATE || sqlType == Types.TIMESTAMP
                        || sqlType == Types.TIMESTAMP_WITH_TIMEZONE || typeName.startsWith("TIMESTAMP")) {
                    value = resultSet.getString(column);
                } else if (value instanceof java.sql.Date || value instanceof Timestamp) {
                    value = value.toString();
                }
                row.put(toPropertyName(metadata.getColumnLabel(column)), value);
            }
            rows.add(row);
        }
        return rows;
    }

    private String toPropertyName(String columnLabel) {
        String[] parts = columnLabel.toLowerCase(Locale.ROOT).split("_");
        StringBuilder propertyName = new StringBuilder(parts[0]);
        for (int i = 1; i < parts.length; i++) {
            if (!parts[i].isEmpty()) {
                propertyName.append(Character.toUpperCase(parts[i].charAt(0))).append(parts[i].substring(1));
            }
        }
        return propertyName.toString();
    }

    private void validateProductRequest(long productId, BigDecimal quantity) {
        if (productId <= 0) {
            throw new IllegalArgumentException("Choose a product.");
        }
        if (quantity == null || quantity.compareTo(BigDecimal.ZERO) <= 0) {
            throw new IllegalArgumentException("Production quantity must be greater than zero.");
        }
    }

    @FunctionalInterface
    private interface SqlBinder {
        void bind(CallableStatement statement) throws SQLException;
    }
}
