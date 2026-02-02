
USE GameProjectsPMO;
GO

PRINT '============================================================================';
PRINT 'T01: SMOKE TESTS - Database Object Verification';
PRINT '============================================================================';
PRINT '';

-- ============================================================================
-- Test: Database Exists
-- ============================================================================
IF DB_ID('GameProjectsPMO') IS NOT NULL
    PRINT '✓ PASS: Database GameProjectsPMO exists'
ELSE
    PRINT '✗ FAIL: Database GameProjectsPMO does not exist';
GO

-- ============================================================================
-- Test: All Required Tables Exist
-- ============================================================================
DECLARE @ExpectedTables TABLE (TableName NVARCHAR(128));
INSERT INTO @ExpectedTables VALUES 
('Department'), ('Discipline'), ('Employee'), ('EmployeeSkill'),
('Publisher'), ('Platform'), ('Project'), ('ProjectPlatform'),
('Milestone'), ('Feature'), ('FeaturePlatform'), ('Task'),
('ProjectAssignment'), ('TimeEntry'), ('BudgetCategory'), ('Budget'),
('Risk'), ('AssetCategory'), ('Asset'), ('AssetVersion'),
('Stakeholder'), ('ProjectStakeholder'), ('AuditLog');

DECLARE @MissingTables INT;
SELECT @MissingTables = COUNT(*)
FROM @ExpectedTables et
WHERE NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.TABLES 
    WHERE TABLE_NAME = et.TableName AND TABLE_SCHEMA = 'dbo'
);

IF @MissingTables = 0
    PRINT '✓ PASS: All 23 required tables exist'
ELSE
    PRINT '✗ FAIL: ' + CAST(@MissingTables AS NVARCHAR(10)) + ' tables missing';
GO

-- ============================================================================
-- Test: All Required Views Exist
-- ============================================================================
DECLARE @ExpectedViews TABLE (ViewName NVARCHAR(128));
INSERT INTO @ExpectedViews VALUES 
('vw_ProjectBudgetSignals'),
('vw_EmployeeAllocationSummary'),
('vw_CriticalRisks'),
('vw_PlatformParityStatus'),
('vw_MilestoneProgress'),
('vw_OvertimeHotspots');

DECLARE @MissingViews INT;
SELECT @MissingViews = COUNT(*)
FROM @ExpectedViews ev
WHERE NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.VIEWS 
    WHERE TABLE_NAME = ev.ViewName AND TABLE_SCHEMA = 'dbo'
);

IF @MissingViews = 0
    PRINT '✓ PASS: All 6 required views exist'
ELSE
    PRINT '✗ FAIL: ' + CAST(@MissingViews AS NVARCHAR(10)) + ' views missing';
GO

-- ============================================================================
-- Test: All Required Stored Procedures Exist
-- ============================================================================
DECLARE @ExpectedProcs TABLE (ProcName NVARCHAR(128));
INSERT INTO @ExpectedProcs VALUES 
('sp_AssignResourceToProject'),
('sp_LogProjectRisk'),
('sp_SubmitAssetForReview'),
('sp_UpdateFeatureStatus'),
('sp_UpdateProjectBudget'),
('sp_LogTimeEntry'),
('sp_CompleteMilestone');

DECLARE @MissingProcs INT;
SELECT @MissingProcs = COUNT(*)
FROM @ExpectedProcs ep
WHERE NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.ROUTINES 
    WHERE ROUTINE_NAME = ep.ProcName AND ROUTINE_TYPE = 'PROCEDURE'
);

IF @MissingProcs = 0
    PRINT '✓ PASS: All 7 required stored procedures exist'
ELSE
    PRINT '✗ FAIL: ' + CAST(@MissingProcs AS NVARCHAR(10)) + ' procedures missing';
GO

-- ============================================================================
-- Test: All Required Functions Exist
-- ============================================================================
DECLARE @ExpectedFuncs TABLE (FuncName NVARCHAR(128));
INSERT INTO @ExpectedFuncs VALUES 
('fn_CalculateProjectCompletion'),
('fn_GetEmployeeAvailability'),
('fn_GetBudgetVariance'),
('fn_CalculateRiskScore'),
('fn_GetEmployeeCapacityHours'),
('fn_GetTeamMembersBySkill');

DECLARE @MissingFuncs INT;
SELECT @MissingFuncs = COUNT(*)
FROM @ExpectedFuncs ef
WHERE NOT EXISTS (
    SELECT 1 FROM INFORMATION_SCHEMA.ROUTINES 
    WHERE ROUTINE_NAME = ef.FuncName AND ROUTINE_TYPE = 'FUNCTION'
);

IF @MissingFuncs = 0
    PRINT '✓ PASS: All 6 required functions exist'
ELSE
    PRINT '✗ FAIL: ' + CAST(@MissingFuncs AS NVARCHAR(10)) + ' functions missing';
GO

-- ============================================================================
-- Test: Seed Data Loaded
-- ============================================================================
DECLARE @ProjectCount INT, @EmployeeCount INT, @FeatureCount INT;
SELECT @ProjectCount = COUNT(*) FROM Project;
SELECT @EmployeeCount = COUNT(*) FROM Employee;
SELECT @FeatureCount = COUNT(*) FROM Feature;

IF @ProjectCount >= 3 AND @EmployeeCount >= 30 AND @FeatureCount >= 15
    PRINT '✓ PASS: Seed data loaded (Projects: ' + CAST(@ProjectCount AS NVARCHAR(10)) + 
          ', Employees: ' + CAST(@EmployeeCount AS NVARCHAR(10)) + 
          ', Features: ' + CAST(@FeatureCount AS NVARCHAR(10)) + ')'
ELSE
    PRINT '✗ FAIL: Insufficient seed data';
GO

-- ============================================================================
-- Test: Foreign Key Constraints Exist
-- ============================================================================
DECLARE @FKCount INT;
SELECT @FKCount = COUNT(*)
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
WHERE CONSTRAINT_TYPE = 'FOREIGN KEY';

IF @FKCount >= 25
    PRINT '✓ PASS: Foreign key constraints exist (' + CAST(@FKCount AS NVARCHAR(10)) + ' total)'
ELSE
    PRINT '✗ FAIL: Insufficient foreign key constraints';
GO

-- ============================================================================
-- Test: Indexes Exist
-- ============================================================================
DECLARE @IndexCount INT;
SELECT @IndexCount = COUNT(*)
FROM sys.indexes i
INNER JOIN sys.tables t ON i.object_id = t.object_id
WHERE i.type > 0 -- Exclude heaps
    AND t.is_ms_shipped = 0
    AND i.is_primary_key = 0; -- Exclude PK indexes

IF @IndexCount >= 15
    PRINT '✓ PASS: Performance indexes exist (' + CAST(@IndexCount AS NVARCHAR(10)) + ' non-PK indexes)'
ELSE
    PRINT '✗ FAIL: Insufficient performance indexes';
GO

-- ============================================================================
-- Test: Triggers Exist
-- ============================================================================
DECLARE @TriggerCount INT;
SELECT @TriggerCount = COUNT(*)
FROM sys.triggers
WHERE is_ms_shipped = 0;

IF @TriggerCount >= 4
    PRINT '✓ PASS: Audit triggers exist (' + CAST(@TriggerCount AS NVARCHAR(10)) + ' triggers)'
ELSE
    PRINT '✗ FAIL: Audit triggers missing';
GO

-- ============================================================================
-- Test: Security Roles Exist
-- ============================================================================
DECLARE @RoleCount INT;
SELECT @RoleCount = COUNT(*)
FROM sys.database_principals
WHERE type = 'R'
    AND name IN ('PMO_Admin', 'Project_Manager', 'Discipline_Lead', 'Team_Member', 'Publisher_Viewer', 'Executive');

IF @RoleCount = 6
    PRINT '✓ PASS: All 6 security roles configured'
ELSE
    PRINT '✗ FAIL: Security roles incomplete (' + CAST(@RoleCount AS NVARCHAR(10)) + '/6)';
GO

PRINT '';
PRINT '============================================================================';
PRINT 'T01: SMOKE TESTS COMPLETE';
PRINT '============================================================================';
GO
