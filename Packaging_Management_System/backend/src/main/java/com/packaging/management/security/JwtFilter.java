package com.packaging.management.security;
import jakarta.servlet.*; import jakarta.servlet.http.*; import org.springframework.security.authentication.*; import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.core.authority.SimpleGrantedAuthority; import org.springframework.stereotype.Component; import org.springframework.web.filter.OncePerRequestFilter;
import com.packaging.management.repository.UserRepository;
import java.io.IOException; import java.util.List;
@Component
public class JwtFilter extends OncePerRequestFilter {
 private final JwtService jwt; private final UserRepository users;
 public JwtFilter(JwtService jwt, UserRepository users){ this.jwt=jwt; this.users=users; }
 @Override protected void doFilterInternal(HttpServletRequest req,HttpServletResponse res,FilterChain chain)throws ServletException,IOException{
  String header=req.getHeader("Authorization");
  if(header!=null && header.startsWith("Bearer ")){
   try{
    String username=jwt.extractUsername(header.substring(7));
    users.findByUsername(username).ifPresent(u->SecurityContextHolder.getContext().setAuthentication(
     new UsernamePasswordAuthenticationToken(username,null,List.of(new SimpleGrantedAuthority("ROLE_"+u.getRole())))));
   }catch(Exception ignored){}
  }
  chain.doFilter(req,res);
 }
}
