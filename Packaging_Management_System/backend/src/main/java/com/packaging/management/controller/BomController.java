package com.packaging.management.controller;
import com.packaging.management.entity.BillOfMaterials;
import com.packaging.management.repository.BomRepository;
import org.springframework.web.bind.annotation.*;
import java.math.*; import java.util.*;
@RestController @RequestMapping("/api/bom")
public class BomController {
 private final BomRepository bom;
 public BomController(BomRepository bom){this.bom=bom;}
 @GetMapping("/{productId}") public List<BillOfMaterials> get(@PathVariable Long productId){return bom.findByProductId(productId);}
 @PostMapping public BillOfMaterials add(@RequestBody BillOfMaterials b){return bom.save(b);}
 @GetMapping("/{productId}/requirements")
 public List<Map<String,Object>> requirements(@PathVariable Long productId,@RequestParam(defaultValue="1") BigDecimal quantity){
  List<Map<String,Object>> result=new ArrayList<>();
  for(BillOfMaterials b:bom.findByProductId(productId)){
   BigDecimal wastage= b.getWastagePercentage()==null?BigDecimal.ZERO:b.getWastagePercentage();
   BigDecimal required=b.getQuantityRequired().multiply(quantity).multiply(BigDecimal.ONE.add(wastage.divide(new BigDecimal("100"))));
   result.add(Map.of("material",b.getMaterial().getMaterialName(),"materialCode",b.getMaterial().getMaterialCode(),
    "quantityRequired",required,"unit",b.getUnit()));
  } return result;
 }
}
