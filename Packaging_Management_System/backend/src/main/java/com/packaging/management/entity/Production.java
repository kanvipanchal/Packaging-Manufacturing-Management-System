package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal; import java.time.LocalDate;
@Entity @Table(name="PRODUCTION")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Production {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="production_id") private Long id;
 @Column(name="production_number", unique=true) private String productionNumber;
 @ManyToOne(optional=false) @JoinColumn(name="product_id") private Product product;
 @Column(name="quantity_planned") private BigDecimal quantityPlanned;
 @Column(name="quantity_produced") private BigDecimal quantityProduced;
 @Column(name="quantity_rejected") private BigDecimal quantityRejected;
 @Column(name="production_date") private LocalDate productionDate;
 @Column(name="production_status") private String productionStatus;
 @Lob private String remarks;
 @ManyToOne(optional=false) @JoinColumn(name="created_by") private User createdBy;
}
