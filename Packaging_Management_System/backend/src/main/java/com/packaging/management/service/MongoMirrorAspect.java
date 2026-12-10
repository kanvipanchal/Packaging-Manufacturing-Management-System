package com.packaging.management.service;

import com.mongodb.client.MongoCollection;
import org.bson.Document;
import org.aspectj.lang.annotation.*;
import org.aspectj.lang.ProceedingJoinPoint;
import org.aspectj.lang.annotation.Around;
import org.aspectj.lang.annotation.Aspect;
import org.springframework.data.mongodb.core.MongoTemplate;
import org.springframework.stereotype.Component;
import jakarta.persistence.*;
import java.lang.reflect.*;
import java.util.*;

@Aspect
@Component
public class MongoMirrorAspect {
 private final MongoTemplate mongo;
 public MongoMirrorAspect(MongoTemplate mongo){this.mongo=mongo;}

 @Around("execution(* org.springframework.data.repository.CrudRepository+.save(..))")
 public Object mirrorSave(ProceedingJoinPoint jp) throws Throwable {
   Object saved=jp.proceed();
   if(saved!=null && saved.getClass().getPackageName().startsWith("com.packaging.management.entity")) {
     Document doc=toDocument(saved);
     Object id=doc.get("_id");
     if(id!=null) mongo.getCollection(collectionName(saved.getClass())).replaceOne(
       new Document("_id",id),doc,new com.mongodb.client.model.ReplaceOptions().upsert(true));
   }
   return saved;
 }
 @Around("execution(* org.springframework.data.repository.CrudRepository+.deleteById(..)) || execution(* org.springframework.data.repository.CrudRepository+.delete(..))")
 public Object mirrorDelete(ProceedingJoinPoint jp) throws Throwable {
   Object arg=jp.getArgs().length>0?jp.getArgs()[0]:null;
   Class<?> entityType=repositoryEntityType(jp.getThis().getClass());
   Object id=arg;
   if(arg!=null && !(arg instanceof Number) && !(arg instanceof String)) {
     try { Field f=field(arg.getClass(),"id"); f.setAccessible(true); id=f.get(arg); entityType=arg.getClass(); } catch(Exception ignored){}
   }
   Object result=jp.proceed();
   if(entityType!=null && id!=null) mongo.getCollection(collectionName(entityType)).deleteOne(new Document("_id",id));
   return result;
 }
 private Class<?> repositoryEntityType(Class<?> c){
   Class<?> found=fromTypes(c.getGenericInterfaces()); if(found!=null)return found;
   return c.getSuperclass()!=null?repositoryEntityType(c.getSuperclass()):null;
 }
 private Class<?> fromTypes(Type[] types){
   for(Type t:types){
     if(t instanceof ParameterizedType p){
       Type raw=p.getRawType();
       if(raw instanceof Class<?> rc){
         if(rc.getName().contains("Repository") && p.getActualTypeArguments().length>0 && p.getActualTypeArguments()[0] instanceof Class<?> entity)return entity;
         Class<?> nested=fromTypes(rc.getGenericInterfaces()); if(nested!=null)return nested;
       }
     } else if(t instanceof Class<?> cl){
       Class<?> nested=fromTypes(cl.getGenericInterfaces()); if(nested!=null)return nested;
     }
   }
   return null;
 }
 private Document toDocument(Object entity) {
   Document d=new Document();
   for(Field f:allFields(entity.getClass())){
     if(Modifier.isStatic(f.getModifiers()) || f.isSynthetic()) continue;
     try {
       f.setAccessible(true); Object v=f.get(entity);
       if(v==null) continue;
       if(f.isAnnotationPresent(Id.class) || f.getName().equals("id")) { d.put("_id",v); continue; }
       if(isScalar(v.getClass())) {
         if(v instanceof java.math.BigDecimal) d.put(f.getName(),v.toString());
         else if(v.getClass().getName().startsWith("java.time.")) d.put(f.getName(),v.toString());
         else d.put(f.getName(),v);
       }
       else if(f.isAnnotationPresent(ManyToOne.class) || f.isAnnotationPresent(OneToOne.class)) {
         Object rid=readId(v); if(rid!=null)d.put(f.getName()+"Id",rid);
       }
     } catch(Exception ignored){}
   }
   d.put("oracleEntity",entity.getClass().getSimpleName());
   d.put("syncedAt",new Date());
   return d;
 }
 private Object readId(Object obj){try{Field f=field(obj.getClass(),"id");f.setAccessible(true);return f.get(obj);}catch(Exception e){return null;}}
 private Field field(Class<?> c,String n)throws Exception{for(Class<?> x=c;x!=null;x=x.getSuperclass())try{return x.getDeclaredField(n);}catch(NoSuchFieldException ignored){}throw new NoSuchFieldException(n);}
 private List<Field> allFields(Class<?> c){List<Field> r=new ArrayList<>();for(Class<?> x=c;x!=null&&x!=Object.class;x=x.getSuperclass())r.addAll(Arrays.asList(x.getDeclaredFields()));return r;}
 private boolean isScalar(Class<?> c){return c.isPrimitive()||Number.class.isAssignableFrom(c)||c==String.class||c==Boolean.class||c.isEnum()||Date.class.isAssignableFrom(c)||c.getName().startsWith("java.time.");}
 private String collectionName(Class<?> c){
   String n=c.getSimpleName();
   return switch(n){
     case "BillOfMaterials" -> "billOfMaterials";
     case "ProductCompatibility" -> "productCompatibility";
     case "Inventory" -> "inventory";
     case "Production" -> "production";
     case "Customer" -> "customers";
     case "Supplier" -> "suppliers";
     case "Material" -> "materials";
     case "Product" -> "products";
     case "Purchase" -> "purchases";
     case "PurchaseItem" -> "purchaseItems";
     case "User" -> "users";
     default -> n.substring(0,1).toLowerCase()+n.substring(1);
   };
 }
}
