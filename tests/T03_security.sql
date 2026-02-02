
USE GameProjectsPMO;
GO

PRINT '============================================================================';
PRINT 'T03: SECURITY TESTS - Role-Based Access Control Validation';
PRINT '============================================================================';
PRINT '';

-- ============================================================================
-- Test Setup: Create Test Users
-- ============================================================================
PRINT 'Setting up test users...';

-- Create SQL logins and users for testing (if not exist)
IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'test_team_member')
BEGIN
    CREATE LOGIN test_team_member WITH PASSWORD = 'TestPass123!';
END
GO

USE GameProjectsPMO;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'test_team_member')
BEGIN
    CREATE USER test_team_member FOR LOGIN test_team_member;
    ALTER ROLE Team_Member ADD MEMBER test_team_member;
END
GO

IF NOT EXISTS (SELECT 1 FROM sys.server_principals WHERE name = 'test_project_manager')
BEGIN
    CREATE LOGIN test_project_manager WITH PASSWORD = 'TestPass123!';
END
GO

USE GameProjectsPMO;
IF NOT EXISTS (SELECT 1 FROM sys.database_principals WHERE name = 'test_project_manager')
BEGIN
    CREATE USER test_project_manager FOR LOGIN test_project_manager;
    ALTER ROLE Project_Manager ADD MEMBER test_project_manager;
END
GO

PRINT '✓ Test users created';
PRINT '';

-- ============================================================================
-- Test: Team Member Cannot Modify Budget
-- ============================================================================
PRINT 'TEST: Team Member cannot modify budget...';
EXECUTE AS USER = 'test_team_member';
BEGIN TRY
    EXEC dbo.sp_UpdateProjectBudget
        @ActorUserID = 30,
        @BudgetID = 1,
        @NewPlannedAmount = 5000000.00,
        @ChangeReason = 'Unauthorized test';
    
    REVERT;
    PRINT '✗ FAIL: Team Member was able to modify budget';
END TRY
BEGIN CATCH
    REVERT;
    IF ERROR_NUMBER() IN (229, 230) -- Permission denied
        PRINT '✓ PASS: Team Member blocked from modifying budget';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Team Member Can Log Own Time
-- ============================================================================
PRINT 'TEST: Team Member can log their own time...';
EXECUTE AS USER = 'test_team_member';
BEGIN TRY
    EXEC dbo.sp_LogTimeEntry
        @ActorUserID = 30,
        @EmployeeID = 30,
        @ProjectID = 3,
        @EntryDate = '2025-01-08',
        @HoursWorked = 8.0,
        @EntryDescription = 'Security test entry';
    
    REVERT;
    PRINT '✓ PASS: Team Member can log time';
END TRY
BEGIN CATCH
    REVERT;
    PRINT '✗ FAIL: Team Member blocked from logging time: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Team Member Cannot Access Executive Views
-- ============================================================================
PRINT 'TEST: Team Member has limited view access...';
EXECUTE AS USER = 'test_team_member';
BEGIN TRY
    -- Try to access budget signals view (should fail or return limited data)
    DECLARE @CanAccessBudget INT;
    SELECT @CanAccessBudget = COUNT(*) 
    FROM dbo.vw_ProjectBudgetSignals;
    
    REVERT;
    PRINT '✗ FAIL: Team Member accessed budget view (expected permission denied)';
END TRY
BEGIN CATCH
    REVERT;
    IF ERROR_NUMBER() IN (229, 230)
        PRINT '✓ PASS: Team Member blocked from budget view';
    ELSE
        PRINT '⚠ INFO: View access check completed with: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Project Manager Can Assign Resources
-- ============================================================================
PRINT 'TEST: Project Manager can assign resources...';
EXECUTE AS USER = 'test_project_manager';
BEGIN TRY
    -- Assign a resource with available capacity
    EXEC dbo.sp_AssignResourceToProject
        @ActorUserID = 4,
        @EmployeeID = 18, -- Artist with some availability
        @ProjectID = 2,
        @AssignmentRole = 'Additional Artist',
        @AllocationPercentage = 20.00,
        @StartDate = '2025-02-01';
    
    REVERT;
    PRINT '✓ PASS: Project Manager can assign resources';
END TRY
BEGIN CATCH
    REVERT;
    PRINT '✗ FAIL: Project Manager blocked from assigning resources: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Project Manager Can Log Risks
-- ============================================================================
PRINT 'TEST: Project Manager can log project risks...';
EXECUTE AS USER = 'test_project_manager';
BEGIN TRY
    EXEC dbo.sp_LogProjectRisk
        @ActorUserID = 4,
        @ProjectID = 2,
        @RiskTitle = 'Security Test Risk',
        @RiskDescription = 'Testing PM risk logging capability',
        @RiskCategory = 'Technical',
        @Probability = 'Low',
        @Impact = 'Low';
    
    REVERT;
    PRINT '✓ PASS: Project Manager can log risks';
END TRY
BEGIN CATCH
    REVERT;
    PRINT '✗ FAIL: Project Manager blocked from logging risks: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Project Manager Cannot Delete Core Data
-- ============================================================================
PRINT 'TEST: Project Manager cannot delete employee records...';
EXECUTE AS USER = 'test_project_manager';
BEGIN TRY
    DELETE FROM Employee WHERE employeeID = 30;
    
    REVERT;
    PRINT '✗ FAIL: Project Manager was able to delete employee';
END TRY
BEGIN CATCH
    REVERT;
    IF ERROR_NUMBER() IN (229, 230)
        PRINT '✓ PASS: Project Manager blocked from deleting employees';
    ELSE
        PRINT '⚠ INFO: Delete blocked with: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: View Permissions Are Scoped Correctly
-- ============================================================================
PRINT 'TEST: Project Manager has access to operational views...';
EXECUTE AS USER = 'test_project_manager';
BEGIN TRY
    DECLARE @ViewCount INT;
    
    -- Should have access to these views
    SELECT @ViewCount = COUNT(*) FROM dbo.vw_EmployeeAllocationSummary;
    SELECT @ViewCount = COUNT(*) FROM dbo.vw_CriticalRisks;
    SELECT @ViewCount = COUNT(*) FROM dbo.vw_MilestoneProgress;
    
    REVERT;
    PRINT '✓ PASS: Project Manager can access operational views';
END TRY
BEGIN CATCH
    REVERT;
    PRINT '✗ FAIL: Project Manager blocked from views: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Function Execution Permissions
-- ============================================================================
PRINT 'TEST: Project Manager can execute utility functions...';
EXECUTE AS USER = 'test_project_manager';
BEGIN TRY
    DECLARE @Availability DECIMAL(5,2);
    DECLARE @Variance DECIMAL(12,2);
    
    SET @Availability = dbo.fn_GetEmployeeAvailability(10, '2025-01-08');
    SET @Variance = dbo.fn_GetBudgetVariance(1, 'Production');
    
    REVERT;
    PRINT '✓ PASS: Project Manager can execute functions';
END TRY
BEGIN CATCH
    REVERT;
    PRINT '✗ FAIL: Project Manager blocked from functions: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test Cleanup
-- ============================================================================
PRINT '';
PRINT 'Cleaning up test data...';

-- Remove test time entry
DELETE FROM TimeEntry WHERE entryDescription = 'Security test entry';

-- Remove test risk
DELETE FROM Risk WHERE riskTitle = 'Security Test Risk';

-- Remove test assignment
DELETE FROM ProjectAssignment WHERE assignmentRole = 'Additional Artist' AND employeeID = 18 AND projectID = 2;

PRINT '✓ Test cleanup complete';
PRINT '';

PRINT '============================================================================';
PRINT 'T03: SECURITY TESTS COMPLETE';
PRINT '============================================================================';
PRINT '';
PRINT 'NOTE: Test users (test_team_member, test_project_manager) remain in database';
PRINT 'To remove: DROP USER test_team_member; DROP LOGIN test_team_member;';
GO