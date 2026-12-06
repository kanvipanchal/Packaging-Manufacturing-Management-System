package com.packaging.management.repository;
import com.packaging.management.entity.Supplier; import org.springframework.data.jpa.repository.JpaRepository;
public interface SupplierRepository extends JpaRepository<Supplier,Long>{}
