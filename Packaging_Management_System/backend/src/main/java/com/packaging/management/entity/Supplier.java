package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
@Entity @Table(name="SUPPLIERS")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Supplier {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="supplier_id") private Long id;
 @Column(name="supplier_name", nullable=false) private String supplierName;
 @Column(name="contact_person") private String contactPerson;
 private String phone; private String email;
 @Lob private String address;
 private String status;
}
