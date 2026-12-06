package com.packaging.management.repository;
import com.packaging.management.entity.ProductCompatibility; import org.springframework.data.jpa.repository.JpaRepository;
public interface CompatibilityRepository extends JpaRepository<ProductCompatibility,Long>{}
