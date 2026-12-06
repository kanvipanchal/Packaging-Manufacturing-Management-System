package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
@Entity @Table(name="MATERIALS")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Material {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="material_id") private Long id;
 @Column(name="material_name", nullable=false) private String materialName;
 @Column(name="material_code", nullable=false, unique=true) private String materialCode;
 @Column(name="material_type") private String materialType;
 private String unit;
 @Column(name="unit_cost") private BigDecimal unitCost;
 @ManyToOne(fetch = FetchType.EAGER)
 @JoinColumn(name="supplier_id")
 private Supplier supplier;
 private String status;
}
