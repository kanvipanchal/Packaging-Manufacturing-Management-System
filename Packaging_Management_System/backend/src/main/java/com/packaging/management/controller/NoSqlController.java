package com.packaging.management.controller;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.web.bind.annotation.*;
import org.bson.Document;
import java.util.*;
@RestController
@RequestMapping("/api/nosql")
public class NoSqlController {
 private final MongoTemplate mongo;
 private static final List<String> COLLECTIONS=List.of("customers","suppliers","materials","products","inventory","purchases","production","billOfMaterials","productCompatibility","purchaseItems","users");
 public NoSqlController(MongoTemplate mongo){this.mongo=mongo;}
 @GetMapping("/collections") public List<String> collections(){
   Set<String> actual=new TreeSet<>(mongo.getCollectionNames()); actual.retainAll(COLLECTIONS); return new ArrayList<>(actual);
 }
 @GetMapping("/{name}") public List<Document> documents(@PathVariable String name){
   if(!COLLECTIONS.contains(name)) throw new IllegalArgumentException("Collection is not available");
   return mongo.getCollection(name).find().limit(500).into(new ArrayList<>());
 }
}
