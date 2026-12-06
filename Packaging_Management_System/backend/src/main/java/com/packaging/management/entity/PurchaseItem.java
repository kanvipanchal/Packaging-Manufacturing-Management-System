package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal;
@Entity @Table(name="PURCHASE_ITEMS")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class PurchaseItem {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="purchase_item_id") private Long id;
 @ManyToOne(optional=false) @JoinColumn(name="purchase_id") private Purchase purchase;
 @ManyToOne @JoinColumn(name="material_id") private Material material;
 @ManyToOne @JoinColumn(name="product_id") private Product product;
 private BigDecimal quantity;
 @Column(name="unit_price") private BigDecimal unitPrice;
 @Column(name="total_price", insertable=false, updatable=false) private BigDecimal totalPrice;
}
