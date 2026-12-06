package com.packaging.management.repository;
import com.packaging.management.entity.BillOfMaterials; import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface BomRepository extends JpaRepository<BillOfMaterials,Long>{ List<BillOfMaterials> findByProductId(Long productId); }
