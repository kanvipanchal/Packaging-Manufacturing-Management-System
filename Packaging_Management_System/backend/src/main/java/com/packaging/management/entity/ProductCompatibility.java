package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
@Entity @Table(name="PRODUCT_COMPATIBILITY")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class ProductCompatibility {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="compatibility_id") private Long id;
 @ManyToOne(optional=false) @JoinColumn(name="container_product_id") private Product container;
 @ManyToOne(optional=false) @JoinColumn(name="component_product_id") private Product component;
 @Column(name="compatibility_type") private String compatibilityType;
 @Lob private String notes;
}
