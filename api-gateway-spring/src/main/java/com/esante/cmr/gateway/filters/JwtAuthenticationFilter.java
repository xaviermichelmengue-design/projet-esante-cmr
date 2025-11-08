package com.esante.cmr.gateway.filters;

import io.jsonwebtoken.Claims;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import lombok.extern.slf4j.Slf4j;
import org.springframework.cloud.gateway.filter.GatewayFilter;
import org.springframework.cloud.gateway.filter.factory.AbstractGatewayFilterFactory;
import org.springframework.http.HttpStatus;
import org.springframework.http.server.reactive.ServerHttpRequest;
import org.springframework.stereotype.Component;
import org.springframework.web.server.ServerWebExchange;
import reactor.core.publisher.Mono;

import javax.crypto.SecretKey;
import java.util.List;

@Slf4j
@Component
public class JwtAuthenticationFilter extends AbstractGatewayFilterFactory<JwtAuthenticationFilter.Config> {
    
    private final SecretKey secretKey;
    
    public JwtAuthenticationFilter() {
        super(Config.class);
        this.secretKey = Keys.hmacShaKeyFor("eSantéCmr2024SuperSecuriteMedicaleConfidentielleAuCameroon".getBytes());
    }
    
    @Override
    public GatewayFilter apply(Config config) {
        return (exchange, chain) -> {
            ServerHttpRequest request = exchange.getRequest();
            
            // Routes publiques qui ne nécessitent pas d'authentification
            if (isPublicRoute(request.getPath().toString())) {
                return chain.filter(exchange);
            }
            
            // Vérifier le header Authorization
            List<String> authHeaders = request.getHeaders().getOrEmpty("Authorization");
            if (authHeaders.isEmpty() || !authHeaders.get(0).startsWith("Bearer ")) {
                return onError(exchange, "Token JWT manquant", HttpStatus.UNAUTHORIZED);
            }
            
            String token = authHeaders.get(0).substring(7);
            
            try {
                // Valider le token JWT
                Claims claims = Jwts.parserBuilder()
                        .setSigningKey(secretKey)
                        .build()
                        .parseClaimsJws(token)
                        .getBody();
                
                // Ajouter les informations utilisateur aux headers
                ServerHttpRequest modifiedRequest = request.mutate()
                        .header("X-User-Id", claims.get("userId", String.class))
                        .header("X-User-Role", claims.get("role", String.class))
                        .header("X-User-Email", claims.getSubject())
                        .build();
                
                return chain.filter(exchange.mutate().request(modifiedRequest).build());
                
            } catch (Exception e) {
                log.error("Token JWT invalide: {}", e.getMessage());
                return onError(exchange, "Token JWT invalide", HttpStatus.UNAUTHORIZED);
            }
        };
    }
    
    private boolean isPublicRoute(String path) {
        return path.startsWith("/api/auth/") || 
               path.equals("/actuator/health") || 
               path.equals("/health") ||
               path.equals("/fallback/");
    }
    
    private Mono<Void> onError(ServerWebExchange exchange, String error, HttpStatus status) {
        exchange.getResponse().setStatusCode(status);
        return exchange.getResponse().setComplete();
    }
    
    public static class Config {
        // Configuration properties if needed
    }
}
