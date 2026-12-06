package com.packaging.management.controller;
import jakarta.persistence.EntityManager; import org.springframework.web.bind.annotation.*;
import java.util.*;
@RestController @RequestMapping("/api/reports")
public class ReportController {
 private final EntityManager em; public ReportController(EntityManager em){this.em=em;}
 @GetMapping("/stock-summary") public List<?> stock(){return em.createNativeQuery("SELECT COALESCE(p.product_code,m.material_code),COALESCE(p.product_name,m.material_name),i.quantity_available,i.minimum_stock,i.unit FROM INVENTORY i LEFT JOIN PRODUCTS p ON i.product_id=p.product_id LEFT JOIN MATERIALS m ON i.material_id=m.material_id").getResultList();}
 @GetMapping("/production-summary") public List<?> production(){return em.createNativeQuery("SELECT production_status,COUNT(*),SUM(quantity_produced),SUM(quantity_rejected) FROM PRODUCTION GROUP BY production_status").getResultList();}
 @GetMapping("/purchase-summary") public List<?> purchase(){return em.createNativeQuery("SELECT purchase_status,SUM(total_amount),COUNT(*) FROM PURCHASES GROUP BY purchase_status").getResultList();}
 @GetMapping("/material-consumption") public List<?> consumption(){return em.createNativeQuery("SELECT m.material_name,SUM(b.quantity_required*pr.quantity_produced*(1+b.wastage_percentage/100)) FROM PRODUCTION pr JOIN BILL_OF_MATERIALS b ON pr.product_id=b.product_id JOIN MATERIALS m ON b.material_id=m.material_id WHERE pr.production_status='COMPLETED' GROUP BY m.material_name").getResultList();}
}
