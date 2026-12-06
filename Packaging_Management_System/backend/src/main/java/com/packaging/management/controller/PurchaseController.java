package com.packaging.management.controller;
import com.packaging.management.entity.*;
import com.packaging.management.repository.*;
import jakarta.persistence.EntityManager;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal; import java.time.LocalDate; import java.util.*;

record PurchaseItemRequest(Long materialId,Long productId,BigDecimal quantity,BigDecimal unitPrice){}
record PurchaseRequest(Long supplierId,String purchaseNumber,LocalDate purchaseDate,String remarks,List<PurchaseItemRequest> items){}

@RestController @RequestMapping("/api/purchases")
public class PurchaseController {
 private final PurchaseRepository purchases; private final PurchaseItemRepository purchaseItems;
 private final SupplierRepository suppliers; private final MaterialRepository materials; private final ProductRepository products;
 private final InventoryRepository inventory;
 public PurchaseController(PurchaseRepository purchases,PurchaseItemRepository purchaseItems,SupplierRepository suppliers,MaterialRepository materials,ProductRepository products,InventoryRepository inventory){
  this.purchases=purchases;this.purchaseItems=purchaseItems;this.suppliers=suppliers;this.materials=materials;this.products=products;this.inventory=inventory;
 }
 @GetMapping public List<Purchase> all(){return purchases.findAll();}
 @GetMapping("/{id}") public Purchase get(@PathVariable Long id){return purchases.findById(id).orElseThrow(()->new NoSuchElementException("Purchase not found")); }
 @PostMapping @Transactional
 public Purchase add(@RequestBody PurchaseRequest r){
  Supplier supplier=suppliers.findById(r.supplierId()).orElseThrow(()->new NoSuchElementException("Supplier not found"));
  Purchase p=new Purchase();p.setSupplier(supplier);p.setPurchaseNumber(r.purchaseNumber());p.setPurchaseDate(r.purchaseDate());p.setPurchaseStatus("COMPLETED");p.setRemarks(r.remarks());
  p.setTotalAmount(BigDecimal.ZERO);p=purchases.save(p);
  BigDecimal total=BigDecimal.ZERO;
  for(PurchaseItemRequest item:r.items()){
   if((item.materialId()==null)==(item.productId()==null)) throw new IllegalArgumentException("Exactly one material or product is required");
   PurchaseItem pi=new PurchaseItem();pi.setPurchase(p);pi.setQuantity(item.quantity());pi.setUnitPrice(item.unitPrice());
   if(item.materialId()!=null){
    Material m=materials.findById(item.materialId()).orElseThrow(()->new NoSuchElementException("Material not found"));pi.setMaterial(m);
    Inventory inv=inventory.findByMaterialId(m.getId()).orElseGet(()->{Inventory n=new Inventory();n.setMaterial(m);n.setQuantityAvailable(BigDecimal.ZERO);n.setMinimumStock(BigDecimal.ZERO);n.setUnit(m.getUnit());return n;});
    inv.setQuantityAvailable(inv.getQuantityAvailable().add(item.quantity()));inv.setLastUpdated(java.time.LocalDateTime.now());inventory.save(inv);
   }else{
    Product pr=products.findById(item.productId()).orElseThrow(()->new NoSuchElementException("Product not found"));pi.setProduct(pr);
    Inventory inv=inventory.findByProductId(pr.getId()).orElseGet(()->{Inventory n=new Inventory();n.setProduct(pr);n.setQuantityAvailable(BigDecimal.ZERO);n.setMinimumStock(BigDecimal.ZERO);n.setUnit("PIECE");return n;});
    inv.setQuantityAvailable(inv.getQuantityAvailable().add(item.quantity()));inv.setLastUpdated(java.time.LocalDateTime.now());inventory.save(inv);
   }
   purchaseItems.save(pi);total=total.add(item.quantity().multiply(item.unitPrice()));
  }
  p.setTotalAmount(total);return purchases.save(p);
 }
}
