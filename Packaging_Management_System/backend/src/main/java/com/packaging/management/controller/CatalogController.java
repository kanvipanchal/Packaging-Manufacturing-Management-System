package com.packaging.management.controller;
import com.packaging.management.entity.*;
import com.packaging.management.repository.*;
import jakarta.persistence.EntityNotFoundException;
import org.springframework.web.bind.annotation.*;
import java.util.List;

@RestController
public class CatalogController {
 private final SupplierRepository suppliers; private final MaterialRepository materials; private final ProductRepository products;
 private final UserRepository users; private final CompatibilityRepository compatibility;
 public CatalogController(SupplierRepository suppliers,MaterialRepository materials,ProductRepository products,UserRepository users,CompatibilityRepository compatibility){
  this.suppliers=suppliers;this.materials=materials;this.products=products;this.users=users;this.compatibility=compatibility;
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
 @DeleteMapping("/api/materials/{id}") public void deleteMaterial(@PathVariable Long id){materials.deleteById(id);}
 @GetMapping("/api/products") public List<Product> products(){return products.findAll();}
 @PostMapping("/api/products") public Product addProduct(@RequestBody Product p){return products.save(p);}
 @PutMapping("/api/products/{id}") public Product updateProduct(@PathVariable Long id,@RequestBody Product p){p.setId(id);return products.save(p);}
 @DeleteMapping("/api/products/{id}") public void deleteProduct(@PathVariable Long id){products.deleteById(id);}
 @GetMapping("/api/compatibility") public List<ProductCompatibility> compatibility(){return compatibility.findAll();}
 @PostMapping("/api/compatibility") public ProductCompatibility addCompatibility(@RequestBody ProductCompatibility c){return compatibility.save(c);}
}
