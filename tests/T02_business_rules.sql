
USE GameProjectsPMO;
GO

PRINT '============================================================================';
PRINT 'T02: BUSINESS RULES TESTS - Constraint and Logic Validation';
PRINT '============================================================================';
PRINT '';

-- ============================================================================
-- Test: Prevent Over-Allocation (> 100%)
-- ============================================================================
PRINT 'TEST: Prevent employee over-allocation...';
BEGIN TRY
    -- Try to assign employee 8 (already 100% allocated) to another project at 50%
    EXEC dbo.sp_AssignResourceToProject 
        @ActorUserID = 1,
        @EmployeeID = 8,
        @ProjectID = 2,
        @AssignmentRole = 'Test Role',
        @AllocationPercentage = 50.00,
        @StartDate = '2025-01-01';
    
    PRINT '✗ FAIL: Over-allocation was allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50003
        PRINT '✓ PASS: Over-allocation blocked correctly';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Budget Amount Must Be Positive
-- ============================================================================
PRINT 'TEST: Enforce positive budget amounts...';
BEGIN TRY
    INSERT INTO Budget (projectID, budgetCategoryID, budgetPhase, plannedAmount, fiscalYear, fiscalQuarter, createdBy)
    VALUES (1, 1, 'Production', -1000.00, 2025, 1, 1);
    
    PRINT '✗ FAIL: Negative budget allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 -- CHECK constraint violation
        PRINT '✓ PASS: Negative budget blocked by constraint';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: End Date Must Be After Start Date
-- ============================================================================
PRINT 'TEST: Enforce valid date ranges...';
BEGIN TRY
    INSERT INTO Project (projectName, projectCode, projectStatus, projectType, plannedStartDate, plannedEndDate, totalBudget, createdBy)
    VALUES ('Invalid Project', 'INV-999', 'Planning', 'AAA', '2025-12-31', '2025-01-01', 1000000.00, 1);
    
    PRINT '✗ FAIL: Invalid date range allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547 -- CHECK constraint violation
        PRINT '✓ PASS: Invalid date range blocked';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Unique Email Constraint
-- ============================================================================
PRINT 'TEST: Enforce unique employee emails...';
BEGIN TRY
    INSERT INTO Employee (firstName, lastName, email, departmentID, employeeRole, hourlyRate, hireDate, createdBy)
    VALUES ('John', 'Duplicate', 'sarah.chen@studio.com', 1, 'Junior', 50.00, '2025-01-01', 1);
    
    PRINT '✗ FAIL: Duplicate email allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 2627 -- UNIQUE constraint violation
        PRINT '✓ PASS: Duplicate email blocked';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Hours Worked Must Be Reasonable (≤ 24)
-- ============================================================================
PRINT 'TEST: Enforce reasonable daily hours...';
BEGIN TRY
    INSERT INTO TimeEntry (employeeID, projectID, entryDate, hoursWorked, createdBy)
    VALUES (8, 1, '2025-01-07', 30.0, 8);
    
    PRINT '✗ FAIL: Unrealistic hours (>24) allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
        PRINT '✓ PASS: Unrealistic hours blocked';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Invalid Status Transition Detection
-- ============================================================================
PRINT 'TEST: Detect invalid feature status transition...';
BEGIN TRY
    -- Try to reopen a completed feature directly
    DECLARE @TestFeatureID INT = 1; -- Feature that's complete
    
    -- First ensure feature is complete
    UPDATE Feature SET featureStatus = 'Complete', updatedBy = 1 WHERE featureID = @TestFeatureID;
    
    -- Try invalid transition
    EXEC dbo.sp_UpdateFeatureStatus 
        @ActorUserID = 1,
        @FeatureID = @TestFeatureID,
        @NewStatus = 'InProgress',
        @StatusNote = 'Test invalid transition';
    
    PRINT '✗ FAIL: Invalid status transition allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50002
        PRINT '✓ PASS: Invalid status transition blocked';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Allocation Percentage Within Valid Range
-- ============================================================================
PRINT 'TEST: Enforce allocation percentage bounds (0-100)...';
BEGIN TRY
    INSERT INTO ProjectAssignment (projectID, employeeID, assignmentRole, allocationPercentage, startDate, isActive, createdBy)
    VALUES (1, 12, 'Test', 150.00, '2025-01-01', 1, 1);
    
    PRINT '✗ FAIL: Invalid allocation percentage allowed';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 547
        PRINT '✓ PASS: Invalid allocation percentage blocked';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Risk Requires Valid Project
-- ============================================================================
PRINT 'TEST: Risk must reference valid project...';
BEGIN TRY
    EXEC dbo.sp_LogProjectRisk
        @ActorUserID = 1,
        @ProjectID = 99999, -- Non-existent project
        @RiskTitle = 'Test Risk',
        @RiskDescription = 'Test Description',
        @RiskCategory = 'Technical',
        @Probability = 'High',
        @Impact = 'High';
    
    PRINT '✗ FAIL: Risk created for non-existent project';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50001
        PRINT '✓ PASS: Risk creation blocked for invalid project';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Task Assignment Requires Active Employee
-- ============================================================================
PRINT 'TEST: Cannot assign inactive employee to task...';
BEGIN TRY
    -- Deactivate a test employee
    UPDATE Employee SET isActive = 0, updatedBy = 1 WHERE employeeID = 30;
    
    -- Try to log time for inactive employee
    EXEC dbo.sp_LogTimeEntry
        @ActorUserID = 1,
        @EmployeeID = 30,
        @ProjectID = 1,
        @EntryDate = '2025-01-08',
        @HoursWorked = 8.0;
    
    PRINT '✗ FAIL: Inactive employee allowed to log time';
    
    -- Reactivate
    UPDATE Employee SET isActive = 1, updatedBy = 1 WHERE employeeID = 30;
END TRY
BEGIN CATCH
    PRINT '✓ PASS: Inactive employee blocked from logging time';
    -- Reactivate even on error
    UPDATE Employee SET isActive = 1, updatedBy = 1 WHERE employeeID = 30;
END CATCH
GO

-- ============================================================================
-- Test: Milestone Completion Validation
-- ============================================================================
PRINT 'TEST: Publisher approval required for certain milestones...';
BEGIN TRY
    EXEC dbo.sp_CompleteMilestone
        @ActorUserID = 1,
        @MilestoneID = 4, -- Beta milestone requires approval
        @ActualCompletionDate = '2025-06-30',
        @PublisherApprovedBy = NULL; -- No approval provided
    
    PRINT '✗ FAIL: Milestone completed without required publisher approval';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50002
        PRINT '✓ PASS: Milestone completion blocked without publisher approval';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

-- ============================================================================
-- Test: Budget Change Authorization (> 10% requires Executive)
-- ============================================================================
PRINT 'TEST: Large budget changes require executive approval...';
BEGIN TRY
    -- Try to increase budget by 20% as non-executive (employee 12 is junior)
    EXEC dbo.sp_UpdateProjectBudget
        @ActorUserID = 12,
        @BudgetID = 1,
        @NewPlannedAmount = 5400000.00, -- 20% increase from 4500000
        @ChangeReason = 'Test large increase';
    
    PRINT '✗ FAIL: Large budget increase allowed without executive approval';
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 50002
        PRINT '✓ PASS: Large budget change blocked for non-executive';
    ELSE
        PRINT '✗ FAIL: Unexpected error: ' + ERROR_MESSAGE();
END CATCH
GO

PRINT '';
PRINT '============================================================================';
PRINT 'T02: BUSINESS RULES TESTS COMPLETE';
PRINT '============================================================================';
GO