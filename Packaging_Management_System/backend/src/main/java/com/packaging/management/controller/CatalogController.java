package com.packaging.management.controller;
import com.packaging.management.entity.*;
import com.packaging.management.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.http.HttpStatus;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;
import java.math.BigDecimal;
import java.util.List;

@RestController
public class CatalogController {
 private final SupplierRepository suppliers; private final MaterialRepository materials; private final ProductRepository products;
 private final UserRepository users; private final CompatibilityRepository compatibility; private final InventoryRepository inventory;
 private final EntityManager entityManager;
 public CatalogController(SupplierRepository suppliers,MaterialRepository materials,ProductRepository products,UserRepository users,CompatibilityRepository compatibility,InventoryRepository inventory,EntityManager entityManager){
  this.suppliers=suppliers;this.materials=materials;this.products=products;this.users=users;this.compatibility=compatibility;this.inventory=inventory;this.entityManager=entityManager;
 }
 @GetMapping("/api/users") public List<User> users(){return users.findAll();}
 @GetMapping("/api/users/{id}") public User user(@PathVariable Long id){return users.findById(id).orElseThrow(()->new EntityNotFoundException("User not found")); }
 @GetMapping("/api/suppliers") public List<Supplier> suppliers(){return suppliers.findAll();}
 @PostMapping("/api/suppliers") public Supplier addSupplier(@RequestBody Supplier s){return suppliers.save(s);}
 @PutMapping("/api/suppliers/{id}") public Supplier updateSupplier(@PathVariable Long id,@RequestBody Supplier s){s.setId(id);return suppliers.save(s);}
 @DeleteMapping("/api/suppliers/{id}") public void deleteSupplier(@PathVariable Long id){suppliers.deleteById(id);}
 @GetMapping("/api/materials") public List<Material> materials(){return materials.findAll();}
 @PostMapping("/api/materials") public Material addMaterial(@RequestBody Material m){return materials.save(m);}
 @PutMapping("/api/materials/{id}") public Material updateMaterial(@PathVariable Long id,@RequestBody Material m){m.setId(id);return materials.save(m);}
 @DeleteMapping("/api/materials/{id}") @Transactional
 public void deleteMaterial(@PathVariable Long id){
  if(referenced("SELECT COUNT(b) FROM BillOfMaterials b WHERE b.material.id = :id",id)
   ||referenced("SELECT COUNT(i) FROM PurchaseItem i WHERE i.material.id = :id",id))
   throw new ResponseStatusException(HttpStatus.CONFLICT,"Cannot delete material referenced by a BOM or purchase item");
  removeZeroStock(inventory.findByMaterialId(id).orElse(null),"material");
  inventory.deleteByMaterialId(id);
  materials.deleteById(id);
 }
 @GetMapping("/api/products") public List<Product> products(){return products.findAll();}
 @PostMapping("/api/products") public Product addProduct(@RequestBody Product p){return products.save(p);}
 @PutMapping("/api/products/{id}") public Product updateProduct(@PathVariable Long id,@RequestBody Product p){p.setId(id);return products.save(p);}
 @DeleteMapping("/api/products/{id}") @Transactional
 public void deleteProduct(@PathVariable Long id){
  if(referenced("SELECT COUNT(b) FROM BillOfMaterials b WHERE b.product.id = :id",id)
   ||referenced("SELECT COUNT(c) FROM ProductCompatibility c WHERE c.container.id = :id OR c.component.id = :id",id)
   ||referenced("SELECT COUNT(p) FROM Production p WHERE p.product.id = :id",id)
   ||referenced("SELECT COUNT(i) FROM PurchaseItem i WHERE i.product.id = :id",id))
   throw new ResponseStatusException(HttpStatus.CONFLICT,"Cannot delete product referenced by BOM, compatibility, production, or purchase data");
  removeZeroStock(inventory.findByProductId(id).orElse(null),"product");
  inventory.deleteByProductId(id);
  products.deleteById(id);
 }
 @GetMapping("/api/compatibility") public List<ProductCompatibility> compatibility(){return compatibility.findAll();}
 @PostMapping("/api/compatibility") public ProductCompatibility addCompatibility(@RequestBody ProductCompatibility c){return compatibility.save(c);}

 private boolean referenced(String query,Long id){
  return entityManager.createQuery(query,Long.class).setParameter("id",id).getSingleResult()>0;
 }
 private void removeZeroStock(Inventory record,String itemType){
  if(record!=null&&record.getQuantityAvailable()!=null&&record.getQuantityAvailable().compareTo(BigDecimal.ZERO)>0)
   throw new ResponseStatusException(HttpStatus.CONFLICT,"Cannot delete "+itemType+" with available inventory stock");
 }
}
