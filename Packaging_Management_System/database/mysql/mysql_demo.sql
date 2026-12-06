CREATE DATABASE IF NOT EXISTS packaging_mysql_demo;
USE packaging_mysql_demo;

CREATE TABLE suppliers (
    supplier_id INT PRIMARY KEY AUTO_INCREMENT,
    supplier_name VARCHAR(200) NOT NULL,
    status VARCHAR(20) DEFAULT 'ACTIVE'
);

CREATE TABLE materials (
    material_id INT PRIMARY KEY AUTO_INCREMENT,
    material_code VARCHAR(50) UNIQUE,
    material_name VARCHAR(200) NOT NULL,
    unit VARCHAR(20),
    unit_cost DECIMAL(12,4),
    supplier_id INT,
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id)
);

CREATE TABLE inventory (
    inventory_id INT PRIMARY KEY AUTO_INCREMENT,
    material_id INT,
    quantity_available DECIMAL(12,4),
    minimum_stock DECIMAL(12,4),
    FOREIGN KEY (material_id) REFERENCES materials(material_id)
);

START TRANSACTION;
INSERT INTO suppliers (supplier_name) VALUES ('Petro Polymers Ltd'), ('ColorTech Masterbatches'), ('PackComponents India');
INSERT INTO materials (material_code, material_name, unit, unit_cost, supplier_id)
VALUES ('MAT-PET-001','Virgin PET Resin','KG',95.5000,1),
       ('MAT-HDPE-001','HDPE Resin','KG',112.0000,1),
       ('MAT-PP-001','Polypropylene Resin','KG',118.0000,1),
       ('MAT-MB-CLR','Clear Masterbatch','KG',180.0000,2);
INSERT INTO inventory (material_id, quantity_available, minimum_stock)
VALUES (1,500,100),(2,300,75),(3,200,50),(4,80,20);
COMMIT;

SELECT m.material_name, s.supplier_name
FROM materials m INNER JOIN suppliers s ON m.supplier_id = s.supplier_id;

SELECT s.supplier_name, COUNT(m.material_id) AS material_count
FROM suppliers s LEFT JOIN materials m ON s.supplier_id = m.supplier_id
GROUP BY s.supplier_name
HAVING COUNT(m.material_id) >= 1;

SELECT material_name, unit_cost
FROM materials
WHERE unit_cost > (SELECT AVG(unit_cost) FROM materials);

UPDATE inventory SET quantity_available = quantity_available + 100 WHERE material_id = 1;
DELETE FROM inventory WHERE quantity_available < 0;

DELIMITER //
CREATE PROCEDURE sp_add_material_stock(
    IN p_material_id INT,
    IN p_quantity DECIMAL(12,4)
)
BEGIN
    UPDATE inventory
    SET quantity_available = quantity_available + p_quantity
    WHERE material_id = p_material_id;
END //
DELIMITER ;

CALL sp_add_material_stock(1, 50);
