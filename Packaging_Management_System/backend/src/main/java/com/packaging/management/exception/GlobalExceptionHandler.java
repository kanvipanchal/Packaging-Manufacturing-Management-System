package com.packaging.management.exception;
import org.springframework.http.*; import org.springframework.web.bind.annotation.*;
import java.util.Map;
@RestControllerAdvice
public class GlobalExceptionHandler {
 @ExceptionHandler(IllegalArgumentException.class)
 ResponseEntity<Map<String,String>> badRequest(IllegalArgumentException ex){ return ResponseEntity.badRequest().body(Map.of("error",ex.getMessage())); }
 @ExceptionHandler(jakarta.persistence.EntityNotFoundException.class)
 ResponseEntity<Map<String,String>> notFound(jakarta.persistence.EntityNotFoundException ex){ return ResponseEntity.status(HttpStatus.NOT_FOUND).body(Map.of("error",ex.getMessage())); }
}
