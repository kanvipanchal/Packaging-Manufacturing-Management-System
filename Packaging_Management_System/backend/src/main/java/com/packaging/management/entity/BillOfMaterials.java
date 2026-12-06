package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal; import java.time.LocalDateTime;
@Entity @Table(name="BILL_OF_MATERIALS")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class BillOfMaterials {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="bom_id") private Long id;
 @ManyToOne(optional=false) @JoinColumn(name="product_id") private Product product;
 @ManyToOne(optional=false) @JoinColumn(name="material_id") private Material material;
 @Column(name="quantity_required") private BigDecimal quantityRequired;
 private String unit;
 @Column(name="wastage_percentage") private BigDecimal wastagePercentage;
 @Column(name="created_at") private LocalDateTime createdAt = LocalDateTime.now();
}
