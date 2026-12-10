package com.packaging.management.controller;
import com.packaging.management.entity.Customer;
import com.packaging.management.repository.CustomerRepository;
import org.springframework.web.bind.annotation.*;
import jakarta.persistence.EntityNotFoundException;
import java.util.List;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.bson.Document;
@RestController
@RequestMapping("/api/customers")
public class CustomerController {
 private final CustomerRepository customers; private final MongoTemplate mongo;
 public CustomerController(CustomerRepository customers, MongoTemplate mongo){this.customers=customers;this.mongo=mongo;}
 @GetMapping public List<Customer> all(){return customers.findAll();}
 @PostMapping public Customer create(@RequestBody Customer c){c.setId(null);return customers.save(c);}
 @PutMapping("/{id}") public Customer update(@PathVariable Long id,@RequestBody Customer c){
   Customer old=customers.findById(id).orElseThrow(()->new EntityNotFoundException("Customer not found"));
   old.setCustomerName(c.getCustomerName()); old.setCompanyName(c.getCompanyName()); old.setPhone(c.getPhone());
   old.setEmail(c.getEmail()); old.setAddress(c.getAddress()); old.setCity(c.getCity()); old.setState(c.getState());
   old.setCustomerType(c.getCustomerType()); old.setStatus(c.getStatus()); return customers.save(old);
 }
 @DeleteMapping("/{id}") public void delete(@PathVariable Long id){customers.deleteById(id);mongo.getCollection("customers").deleteOne(new Document("_id",id));}
}
