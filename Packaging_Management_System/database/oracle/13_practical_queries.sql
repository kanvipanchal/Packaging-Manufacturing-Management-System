-- Packaging Manufacturing & Management System - 30+ practical Oracle queries

-- 1. List all active products
SELECT * FROM PRODUCTS WHERE status = 'ACTIVE';
-- 2. Bottle products
SELECT product_code, product_name, capacity_ml FROM PRODUCTS WHERE product_type = 'BOTTLE';
-- 3. Codes beginning with BOT
SELECT product_code FROM PRODUCTS WHERE product_code LIKE 'BOT-%';
-- 4. Products between 500 and 1000ml
SELECT product_name, capacity_ml FROM PRODUCTS WHERE capacity_ml BETWEEN 500 AND 1000;
-- 5. Products in a type list
SELECT * FROM PRODUCTS WHERE product_type IN ('BOTTLE','JAR');
-- 6. Distinct product types
SELECT DISTINCT product_type FROM PRODUCTS;
-- 7. Count products by type
SELECT product_type, COUNT(*) AS product_count FROM PRODUCTS GROUP BY product_type;
-- 8. Types with at least 3 products
SELECT product_type, COUNT(*) AS product_count FROM PRODUCTS GROUP BY product_type HAVING COUNT(*) >= 3;
-- 9. Product average unit cost
SELECT AVG(unit_cost) AS average_cost FROM PRODUCTS;
-- 10. Maximum weight
SELECT MAX(weight_g) AS max_weight FROM PRODUCTS;
-- 11. Minimum stock threshold
SELECT MIN(minimum_stock) AS min_threshold FROM INVENTORY;
-- 12. Sum purchase amount
SELECT SUM(total_amount) AS purchase_value FROM PURCHASES;
-- 13. Material and supplier join
SELECT m.material_name, m.material_code, s.supplier_name
FROM MATERIALS m INNER JOIN SUPPLIERS s ON m.supplier_id = s.supplier_id;
-- 14. Product inventory left join
SELECT p.product_code, i.quantity_available
FROM PRODUCTS p LEFT JOIN INVENTORY i ON i.product_id = p.product_id;
-- 15. Supplier purchase join
SELECT s.supplier_name, p.purchase_number, p.total_amount
FROM SUPPLIERS s JOIN PURCHASES p ON s.supplier_id = p.supplier_id;
-- 16. Three-table purchase report
SELECT s.supplier_name, p.purchase_number, pi.quantity, pi.total_price
FROM SUPPLIERS s JOIN PURCHASES p ON s.supplier_id = p.supplier_id
JOIN PURCHASE_ITEMS pi ON pi.purchase_id = p.purchase_id;
-- 17. Low stock subquery
SELECT * FROM INVENTORY
WHERE inventory_id IN (SELECT inventory_id FROM INVENTORY WHERE quantity_available <= minimum_stock);
-- 18. Correlated low-stock supplier report
SELECT m.material_name,
       (SELECT s.supplier_name FROM SUPPLIERS s WHERE s.supplier_id = m.supplier_id) AS supplier
FROM MATERIALS m
WHERE EXISTS (SELECT 1 FROM INVENTORY i WHERE i.material_id = m.material_id
AND i.quantity_available <= i.minimum_stock);
-- 19. Purchase above average
SELECT purchase_number, total_amount FROM PURCHASES
WHERE total_amount > (SELECT AVG(total_amount) FROM PURCHASES);
-- 20. Exist compatibility
SELECT product_code, product_name FROM PRODUCTS b
WHERE EXISTS (SELECT 1 FROM PRODUCT_COMPATIBILITY pc
              WHERE pc.container_product_id = b.product_id);
-- 21. UNION product identifiers
SELECT product_code AS code FROM PRODUCTS WHERE product_type = 'BOTTLE'
UNION
SELECT product_code FROM PRODUCTS WHERE product_type = 'JAR';
-- 22. Create stock summary view
CREATE OR REPLACE VIEW v_stock_summary AS
SELECT COALESCE(p.product_code, m.material_code) AS item_code,
       COALESCE(p.product_name, m.material_name) AS item_name,
       i.quantity_available, i.minimum_stock, i.unit
FROM INVENTORY i
LEFT JOIN PRODUCTS p ON i.product_id = p.product_id
LEFT JOIN MATERIALS m ON i.material_id = m.material_id;
-- 23. Read stock summary view
SELECT * FROM v_stock_summary;
-- 24. Low stock
SELECT * FROM v_stock_summary WHERE quantity_available <= minimum_stock;
-- 25. Inventory valuation
SELECT SUM(i.quantity_available * COALESCE(p.unit_cost, m.unit_cost)) AS inventory_value
FROM INVENTORY i
LEFT JOIN PRODUCTS p ON i.product_id = p.product_id
LEFT JOIN MATERIALS m ON i.material_id = m.material_id;
-- 26. BOM requirement for 1000 bottles
SELECT m.material_name, ROUND(b.quantity_required * 1000 * (1 + b.wastage_percentage / 100), 4) AS required_qty
FROM BILL_OF_MATERIALS b JOIN MATERIALS m ON b.material_id = m.material_id
WHERE b.product_id = 6;
-- 27. Production summary
SELECT production_status, COUNT(*) AS records, SUM(quantity_produced) AS produced,
       SUM(quantity_rejected) AS rejected
FROM PRODUCTION GROUP BY production_status;
-- 28. Product production
SELECT p.product_name, SUM(pr.quantity_produced) AS produced
FROM PRODUCTION pr JOIN PRODUCTS p ON pr.product_id = p.product_id
GROUP BY p.product_name;
-- 29. Supplier purchase summary
SELECT s.supplier_name, COUNT(p.purchase_id) AS purchase_count, SUM(p.total_amount) AS total_value
FROM SUPPLIERS s LEFT JOIN PURCHASES p ON s.supplier_id = p.supplier_id
GROUP BY s.supplier_name;
-- 30. Compatibility report
SELECT c.product_name AS container, k.product_name AS component, pc.compatibility_type, pc.notes
FROM PRODUCT_COMPATIBILITY pc
JOIN PRODUCTS c ON pc.container_product_id = c.product_id
JOIN PRODUCTS k ON pc.component_product_id = k.product_id;
-- 31. Material consumption
SELECT m.material_name, SUM(b.quantity_required * pr.quantity_produced *
       (1 + b.wastage_percentage / 100)) AS consumed
FROM PRODUCTION pr JOIN BILL_OF_MATERIALS b ON pr.product_id = b.product_id
JOIN MATERIALS m ON b.material_id = m.material_id
WHERE pr.production_status = 'COMPLETED'
GROUP BY m.material_name;
-- 32. Available raw material stock
SELECT m.material_name, i.quantity_available, i.unit
FROM INVENTORY i JOIN MATERIALS m ON i.material_id = m.material_id;
-- 33. Available finished stock
SELECT p.product_name, i.quantity_available, i.unit
FROM INVENTORY i JOIN PRODUCTS p ON i.product_id = p.product_id;
-- 34. Right join supplier and material
SELECT s.supplier_name, m.material_name
FROM MATERIALS m RIGHT JOIN SUPPLIERS s ON m.supplier_id = s.supplier_id;
