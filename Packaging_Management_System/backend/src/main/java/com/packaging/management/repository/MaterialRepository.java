package com.packaging.management.repository;
import com.packaging.management.entity.Material; import org.springframework.data.jpa.repository.JpaRepository;
public interface MaterialRepository extends JpaRepository<Material,Long>{}
