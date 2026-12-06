package com.packaging.management.repository;
import com.packaging.management.entity.Product; import org.springframework.data.jpa.repository.JpaRepository;
public interface ProductRepository extends JpaRepository<Product,Long>{}
