package com.packaging.management.entity;
import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;
@Entity @Table(name="CUSTOMERS")
@Getter @Setter @NoArgsConstructor @AllArgsConstructor
public class Customer {
 @Id @GeneratedValue(strategy=GenerationType.IDENTITY) @Column(name="customer_id") private Long id;
 @Column(name="customer_name", nullable=false) private String customerName;
 @Column(name="company_name") private String companyName;
 private String phone;
 @Column(unique=true) private String email;
 @Lob private String address;
 private String city;
 private String state;
 @Column(name="customer_type") private String customerType;
 private String status;
 @Column(name="created_at") private LocalDateTime createdAt=LocalDateTime.now();
}
