package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
@Entity @Table(name="PRODUCTS")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Product {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="product_id") private Long id;
 @Column(name="product_code", nullable=false, unique=true) private String productCode;
 @Column(name="product_name", nullable=false) private String productName;
 @Column(name="product_type", nullable=false) private String productType;
 private String material;
 @Column(name="weight_g") private BigDecimal weightG;
 @Column(name="capacity_ml") private BigDecimal capacityMl;
 @Column(name="height_mm") private BigDecimal heightMm;
 @Column(name="diameter_mm") private BigDecimal diameterMm;
 @Column(name="neck_finish") private String neckFinish;
 @Column(name="unit_cost") private BigDecimal unitCost;
 private String status;
}
