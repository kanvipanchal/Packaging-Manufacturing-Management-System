package com.packaging.management.controller;

import com.packaging.management.service.DatabaseSyncService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.Map;

/**
 * REST endpoints for manually triggering bidirectional synchronization
 * between Oracle SQL and MongoDB.
 */
@RestController
@RequestMapping("/api/sync")
public class SyncController {

    private final DatabaseSyncService syncService;

    public SyncController(DatabaseSyncService syncService) {
        this.syncService = syncService;
    }

    /**
     * Trigger Oracle SQL → MongoDB synchronization.
     */
    @PostMapping("/oracle-to-mongo")
    public ResponseEntity<Map<String, Object>> syncOracleToMongo() {
        try {
            Map<String, Object> result = syncService.syncOracleToMongo();
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Sync failed: " + e.getMessage()));
        }
    }

    /**
     * Trigger MongoDB → Oracle SQL synchronization.
     */
    @PostMapping("/mongo-to-oracle")
    public ResponseEntity<Map<String, Object>> syncMongoToOracle() {
        try {
            Map<String, Object> result = syncService.syncMongoToOracle();
            return ResponseEntity.ok(result);
        } catch (Exception e) {
            return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR)
                    .body(Map.of("message", "Sync failed: " + e.getMessage()));
        }
    }
}
