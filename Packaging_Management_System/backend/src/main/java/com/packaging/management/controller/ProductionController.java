package com.packaging.management.controller;
import com.packaging.management.entity.*;
import com.packaging.management.repository.*;
import org.springframework.transaction.annotation.Transactional; import org.springframework.web.bind.annotation.*;
import java.math.*; import java.time.*; import java.util.*;

record ProductionRequest(Long productId,BigDecimal quantityPlanned,LocalDate productionDate,String remarks,Long createdBy){}
record CompletionRequest(BigDecimal quantityProduced,BigDecimal quantityRejected,String remarks){}

@RestController @RequestMapping("/api/production")
public class ProductionController {
 private final ProductionRepository productions; private final ProductRepository products; private final UserRepository users;
 private final BomRepository bom; private final InventoryRepository inventory;
 public ProductionController(ProductionRepository productions,ProductRepository products,UserRepository users,BomRepository bom,InventoryRepository inventory){
  this.productions=productions;this.products=products;this.users=users;this.bom=bom;this.inventory=inventory;
 }
 @GetMapping public List<Production> all(){return productions.findAll();}
 @PostMapping @Transactional
 public Production add(@RequestBody ProductionRequest r){
  Product p=products.findById(r.productId()).orElseThrow(()->new NoSuchElementException("Product not found"));
  User u=users.findById(r.createdBy()).orElseThrow(()->new NoSuchElementException("User not found"));
  Production pr=new Production();pr.setProductionNumber("PROD-"+System.currentTimeMillis());pr.setProduct(p);pr.setQuantityPlanned(r.quantityPlanned());
  pr.setQuantityProduced(BigDecimal.ZERO);pr.setQuantityRejected(BigDecimal.ZERO);pr.setProductionDate(r.productionDate()==null?LocalDate.now():r.productionDate());
  pr.setProductionStatus("PLANNED");pr.setRemarks(r.remarks());pr.setCreatedBy(u);return productions.save(pr);
 }
 @PostMapping("/{id}/complete") @Transactional
 public Production complete(@PathVariable Long id,@RequestBody CompletionRequest r){
  Production pr=productions.findById(id).orElseThrow(()->new NoSuchElementException("Production not found"));
  if(!List.of("PLANNED","IN_PROGRESS").contains(pr.getProductionStatus())) throw new IllegalArgumentException("Production cannot be completed");
  for(BillOfMaterials b:bom.findByProductId(pr.getProduct().getId())){
   BigDecimal waste=b.getWastagePercentage()==null?BigDecimal.ZERO:b.getWastagePercentage();
   BigDecimal required=b.getQuantityRequired().multiply(r.quantityProduced()).multiply(BigDecimal.ONE.add(waste.divide(new BigDecimal("100"))));
   Inventory inv=inventory.findByMaterialId(b.getMaterial().getId()).orElseThrow(()->new NoSuchElementException("Material inventory not found"));
   if(inv.getQuantityAvailable().compareTo(required)<0) throw new IllegalArgumentException("Insufficient material: "+b.getMaterial().getMaterialName());
   inv.setQuantityAvailable(inv.getQuantityAvailable().subtract(required));inv.setLastUpdated(LocalDateTime.now());inventory.save(inv);
  }
  Inventory finished=inventory.findByProductId(pr.getProduct().getId()).orElseGet(()->{Inventory n=new Inventory();n.setProduct(pr.getProduct());n.setQuantityAvailable(BigDecimal.ZERO);n.setMinimumStock(BigDecimal.ZERO);n.setUnit("PIECE");return n;});
  finished.setQuantityAvailable(finished.getQuantityAvailable().add(r.quantityProduced()));finished.setLastUpdated(LocalDateTime.now());inventory.save(finished);
  pr.setQuantityProduced(r.quantityProduced());pr.setQuantityRejected(r.quantityRejected()==null?BigDecimal.ZERO:r.quantityRejected());pr.setProductionStatus("COMPLETED");pr.setRemarks(r.remarks());return productions.save(pr);
 }
}
