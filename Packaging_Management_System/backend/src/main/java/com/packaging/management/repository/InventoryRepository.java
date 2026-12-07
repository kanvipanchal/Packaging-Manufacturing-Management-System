package com.packaging.management.repository;
import com.packaging.management.entity.Inventory; import org.springframework.data.jpa.repository.JpaRepository;
import java.util.*;
public interface InventoryRepository extends JpaRepository<Inventory,Long>{
 Optional<Inventory> findByProductId(Long productId);
 Optional<Inventory> findByMaterialId(Long materialId);
 void deleteByProductId(Long productId);
 void deleteByMaterialId(Long materialId);
}
