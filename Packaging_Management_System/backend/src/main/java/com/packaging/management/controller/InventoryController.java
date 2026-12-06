package com.packaging.management.controller;
import com.packaging.management.entity.Inventory; import com.packaging.management.repository.InventoryRepository;
import jakarta.persistence.EntityManager; import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal; import java.util.*;
@RestController @RequestMapping("/api/inventory")
public class InventoryController {
 private final InventoryRepository inventory; private final EntityManager entityManager;
 public InventoryController(InventoryRepository inventory,EntityManager entityManager){this.inventory=inventory;this.entityManager=entityManager;}
 @GetMapping public List<Inventory> all(){return inventory.findAll();}
 @GetMapping("/low-stock") public List<Inventory> low(){
  return entityManager.createQuery("SELECT i FROM Inventory i WHERE i.quantityAvailable <= i.minimumStock",Inventory.class).getResultList();
 }
 @GetMapping("/value") public Map<String,BigDecimal> value(){
  BigDecimal value=inventory.findAll().stream().map(i->{
   if(i.getProduct()!=null)return i.getQuantityAvailable().multiply(i.getProduct().getUnitCost());
   if(i.getMaterial()!=null)return i.getQuantityAvailable().multiply(i.getMaterial().getUnitCost());
   return BigDecimal.ZERO;
  }).reduce(BigDecimal.ZERO,BigDecimal::add);
  return Map.of("inventoryValue",value);
 }
 @GetMapping("/products/{id}") public Inventory product(@PathVariable Long id){return inventory.findByProductId(id).orElseThrow(()->new NoSuchElementException("Product inventory not found")); }
}
