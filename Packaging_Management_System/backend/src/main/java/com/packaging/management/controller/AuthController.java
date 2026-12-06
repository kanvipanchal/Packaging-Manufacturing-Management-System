package com.packaging.management.controller;
import com.packaging.management.entity.User; import com.packaging.management.repository.UserRepository; import com.packaging.management.security.JwtService;
import org.springframework.security.crypto.password.PasswordEncoder; import org.springframework.web.bind.annotation.*;
import java.util.Map;
record LoginRequest(String username,String password){}
@RestController @RequestMapping("/api/auth")
public class AuthController {
 private final UserRepository users; private final PasswordEncoder encoder; private final JwtService jwt;
 public AuthController(UserRepository users,PasswordEncoder encoder,JwtService jwt){this.users=users;this.encoder=encoder;this.jwt=jwt;}
 @PostMapping("/login") public Map<String,Object> login(@RequestBody LoginRequest r){
  User u=users.findByUsername(r.username()).orElseThrow(()->new IllegalArgumentException("Invalid credentials"));
  if(!encoder.matches(r.password(),u.getPassword())) throw new IllegalArgumentException("Invalid credentials");
  return Map.of("token",jwt.generate(u.getUsername()),"role",u.getRole(),"username",u.getUsername());
 }
 @PostMapping("/register") public User register(@RequestBody User u){
  u.setPassword(encoder.encode(u.getPassword()));
  if(u.getRole()==null) u.setRole("INVENTORY_STAFF");
  u.setCreatedAt(java.time.LocalDateTime.now()); return users.save(u);
 }
}
