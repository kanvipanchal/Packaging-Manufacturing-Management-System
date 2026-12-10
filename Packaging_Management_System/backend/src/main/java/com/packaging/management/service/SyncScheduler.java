package com.packaging.management.service;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;

/**
 * Scheduled jobs for automatic bidirectional synchronization between Oracle SQL and MongoDB.
 *
 * The sync jobs run periodically to ensure data consistency between the two databases.
 * Manual triggers are available via SyncController endpoints if immediate sync is needed.
 */
@Component
public class SyncScheduler {

    private static final Logger log = LoggerFactory.getLogger(SyncScheduler.class);
    private final DatabaseSyncService syncService;

    public SyncScheduler(DatabaseSyncService syncService) {
        this.syncService = syncService;
    }

    /**
     * Automatically synchronizes data from Oracle SQL to MongoDB every 30 seconds.
     * Uses JdbcTemplate directly, bypassing the JPA repository layer.
     */
    @Scheduled(fixedRate = 30000) // 30 seconds
    public void scheduledOracleToMongoSync() {
        try {
            syncService.syncOracleToMongo();
            log.debug("Scheduled Oracle → MongoDB sync completed successfully");
        } catch (Exception e) {
            log.error("Scheduled Oracle → MongoDB sync failed", e);
        }
    }

    /**
     * Automatically synchronizes data from MongoDB to Oracle every 30 seconds.
     * Uses transactional updates to Oracle via MERGE statements.
     */
    @Scheduled(fixedRate = 30000) // 30 seconds
    public void scheduledMongoToOracleSync() {
        try {
            syncService.syncMongoToOracle();
            log.debug("Scheduled MongoDB → Oracle sync completed successfully");
        } catch (Exception e) {
            log.error("Scheduled MongoDB → Oracle sync failed", e);
        }
    }
}
