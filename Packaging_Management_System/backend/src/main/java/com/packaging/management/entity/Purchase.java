package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.math.BigDecimal; import java.time.LocalDate;
@Entity @Table(name="PURCHASES")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Purchase {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="purchase_id") private Long id;
 @ManyToOne(optional=false) @JoinColumn(name="supplier_id") private Supplier supplier;
 @Column(name="purchase_number", unique=true) private String purchaseNumber;
 @Column(name="purchase_date") private LocalDate purchaseDate;
 @Column(name="total_amount") private BigDecimal totalAmount;
 @Column(name="purchase_status") private String purchaseStatus;
 @Lob private String remarks;
}
