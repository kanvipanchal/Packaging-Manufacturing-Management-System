package com.packaging.management.repository;
import com.packaging.management.entity.Purchase; import org.springframework.data.jpa.repository.JpaRepository;
public interface PurchaseRepository extends JpaRepository<Purchase,Long>{}
