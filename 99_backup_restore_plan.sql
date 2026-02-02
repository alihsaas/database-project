
USE master;
GO

-- ============================================================================
-- Backup Strategy Documentation
-- ============================================================================

/*
BACKUP STRATEGY FOR GameProjectsPMO DATABASE

1. FULL BACKUP: Daily at 2:00 AM
2. DIFFERENTIAL BACKUP: Every 6 hours (8 AM, 2 PM, 8 PM)
3. TRANSACTION LOG BACKUP: Every 30 minutes during business hours
4. RETENTION: 30 days for full, 7 days for differential, 3 days for log

Recovery Model: FULL (required for point-in-time recovery)
*/

-- Set database to FULL recovery model
ALTER DATABASE GameProjectsPMO SET RECOVERY FULL;
GO

PRINT 'Database recovery model set to FULL';
GO

-- ============================================================================
-- Full Backup Script
-- PURPOSE: Complete database backup
-- SCHEDULE: Daily at 2:00 AM
-- ============================================================================

/*
BACKUP DATABASE GameProjectsPMO
TO DISK = 'C:\SQLBackups\GameProjectsPMO_Full.bak'
WITH 
    INIT,
    NAME = N'GameProjectsPMO-Full Database Backup',
    DESCRIPTION = N'Full backup of GameProjectsPMO database',
    COMPRESSION,
    STATS = 10,
    CHECKSUM;
GO
*/

-- ============================================================================
-- Differential Backup Script
-- PURPOSE: Backup changes since last full backup
-- SCHEDULE: Every 6 hours
-- ============================================================================

/*
BACKUP DATABASE GameProjectsPMO
TO DISK = 'C:\SQLBackups\GameProjectsPMO_Diff.bak'
WITH 
    DIFFERENTIAL,
    INIT,
    NAME = N'GameProjectsPMO-Differential Backup',
    DESCRIPTION = N'Differential backup of GameProjectsPMO database',
    COMPRESSION,
    STATS = 10;
GO
*/

-- ============================================================================
-- Transaction Log Backup Script
-- PURPOSE: Backup transaction log for point-in-time recovery
-- SCHEDULE: Every 30 minutes during business hours
-- ============================================================================

/*
BACKUP LOG GameProjectsPMO
TO DISK = 'C:\SQLBackups\GameProjectsPMO_Log.trn'
WITH 
    INIT,
    NAME = N'GameProjectsPMO-Transaction Log Backup',
    DESCRIPTION = N'Transaction log backup of GameProjectsPMO database',
    COMPRESSION,
    STATS = 10;
GO
*/

-- ============================================================================
-- Restore Full Backup (Example)
-- PURPOSE: Restore database from full backup
-- ============================================================================

/*
USE master;
GO

-- Set database to single user mode
ALTER DATABASE GameProjectsPMO SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

-- Restore from full backup
RESTORE DATABASE GameProjectsPMO
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Full.bak'
WITH 
    REPLACE,
    RECOVERY,
    STATS = 10;
GO

-- Set back to multi-user
ALTER DATABASE GameProjectsPMO SET MULTI_USER;
GO
*/

-- ============================================================================
-- Restore with Differential (Example)
-- PURPOSE: Restore full + differential
-- ============================================================================

/*
USE master;
GO

ALTER DATABASE GameProjectsPMO SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

-- Restore full backup with NORECOVERY
RESTORE DATABASE GameProjectsPMO
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Full.bak'
WITH 
    REPLACE,
    NORECOVERY,
    STATS = 10;
GO

-- Restore differential backup
RESTORE DATABASE GameProjectsPMO
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Diff.bak'
WITH 
    RECOVERY,
    STATS = 10;
GO

ALTER DATABASE GameProjectsPMO SET MULTI_USER;
GO
*/

-- ============================================================================
-- Point-in-Time Recovery (Example)
-- PURPOSE: Restore to specific point in time
-- ============================================================================

/*
USE master;
GO

ALTER DATABASE GameProjectsPMO SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
GO

-- Restore full backup
RESTORE DATABASE GameProjectsPMO
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Full.bak'
WITH 
    REPLACE,
    NORECOVERY;
GO

-- Restore differential
RESTORE DATABASE GameProjectsPMO
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Diff.bak'
WITH 
    NORECOVERY;
GO

-- Restore log to specific point in time
RESTORE LOG GameProjectsPMO
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Log.trn'
WITH 
    RECOVERY,
    STOPAT = '2025-01-08 14:30:00';
GO

ALTER DATABASE GameProjectsPMO SET MULTI_USER;
GO
*/

-- ============================================================================
-- Verify Backup Integrity
-- PURPOSE: Check backup file is valid
-- ============================================================================

/*
RESTORE VERIFYONLY
FROM DISK = 'C:\SQLBackups\GameProjectsPMO_Full.bak';
GO
*/

-- ============================================================================
-- Backup History Query
-- PURPOSE: Check recent backups
-- ============================================================================

/*
SELECT 
    bs.database_name,
    bs.backup_start_date,
    bs.backup_finish_date,
    CASE bs.type
        WHEN 'D' THEN 'Full'
        WHEN 'I' THEN 'Differential'
        WHEN 'L' THEN 'Log'
    END AS backup_type,
    bs.backup_size / 1024 / 1024 AS backup_size_mb,
    bmf.physical_device_name
FROM msdb.dbo.backupset bs
INNER JOIN msdb.dbo.backupmediafamily bmf ON bs.media_set_id = bmf.media_set_id
WHERE bs.database_name = 'GameProjectsPMO'
ORDER BY bs.backup_start_date DESC;
*/

PRINT 'Backup and restore plan documentation complete';
PRINT 'NOTE: Backup scripts are commented out - configure paths and schedule as needed';
GO