package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal; import java.time.LocalDateTime;
@Entity @Table(name="INVENTORY")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Inventory {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="inventory_id") private Long id;
 @ManyToOne @JoinColumn(name="product_id") private Product product;
 @ManyToOne @JoinColumn(name="material_id") private Material material;
 @Column(name="quantity_available") private BigDecimal quantityAvailable;
 @Column(name="minimum_stock") private BigDecimal minimumStock;
 private String unit;
 @Column(name="last_updated") private LocalDateTime lastUpdated;
}
