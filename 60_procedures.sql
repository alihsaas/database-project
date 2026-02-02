
USE GameProjectsPMO;
GO

-- ============================================================================
-- Procedure: Assign Resource to Project
-- Purpose: Allocate employee to project with validation
-- Roles: PMO_Admin, Project_Manager
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_AssignResourceToProject
    @ActorUserID INT,
    @EmployeeID INT,
    @ProjectID INT,
    @AssignmentRole NVARCHAR(100),
    @AllocationPercentage DECIMAL(5,2),
    @StartDate DATE,
    @EndDate DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate employee exists and is active
        IF NOT EXISTS (SELECT 1 FROM Employee WHERE employeeID = @EmployeeID AND isActive = 1)
        BEGIN
            RAISERROR('Employee not found or inactive', 16, 1);
            RETURN;
        END
        
        -- 2) Validate project exists and is not cancelled/completed
        IF NOT EXISTS (SELECT 1 FROM Project WHERE projectID = @ProjectID AND projectStatus NOT IN ('Cancelled', 'Completed'))
        BEGIN
            RAISERROR('Project not found or already closed', 16, 1);
            RETURN;
        END
        
        -- 3) Check total allocation doesn't exceed 100%
        DECLARE @CurrentAllocation DECIMAL(5,2);
        SELECT @CurrentAllocation = ISNULL(SUM(allocationPercentage), 0)
        FROM ProjectAssignment
        WHERE employeeID = @EmployeeID
            AND isActive = 1
            AND startDate <= ISNULL(@EndDate, '9999-12-31')
            AND (endDate IS NULL OR endDate >= @StartDate);
            
        IF (@CurrentAllocation + @AllocationPercentage) > 100
        BEGIN
            DECLARE @ErrorMsg NVARCHAR(200) = 'Over-allocation detected. Current: ' + 
                CAST(@CurrentAllocation AS NVARCHAR(10)) + '%, Requested: ' + 
                CAST(@AllocationPercentage AS NVARCHAR(10)) + '%';
            RAISERROR(@ErrorMsg, 16, 1);
            RETURN;
        END
        
        -- 4) Insert assignment
        INSERT INTO ProjectAssignment (projectID, employeeID, assignmentRole, allocationPercentage, startDate, endDate, isActive, createdBy, createdAt)
        VALUES (@ProjectID, @EmployeeID, @AssignmentRole, @AllocationPercentage, @StartDate, @EndDate, 1, @ActorUserID, SYSDATETIME());
        
        -- 5) Audit log
        INSERT INTO AuditLog (tableName, recordID, actionType, newValue, changedByEmployeeID, changeReason)
        VALUES ('ProjectAssignment', SCOPE_IDENTITY(), 'INSERT', 
                'Assigned ' + CAST(@EmployeeID AS NVARCHAR(10)) + ' to project ' + CAST(@ProjectID AS NVARCHAR(10)), 
                @ActorUserID, 'Resource allocation');
        
        COMMIT;
        PRINT 'Assignment successful';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

-- ============================================================================
-- Procedure: Log Risk or Issue
-- Purpose: Create a new risk entry with automatic owner assignment
-- Roles: PMO_Admin, Project_Manager, Team_Member (for their projects)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_LogProjectRisk
    @ActorUserID INT,
    @ProjectID INT,
    @FeatureID INT = NULL,
    @RiskTitle NVARCHAR(200),
    @RiskDescription NVARCHAR(2000),
    @RiskCategory NVARCHAR(50),
    @Probability NVARCHAR(20),
    @Impact NVARCHAR(20),
    @MitigationPlan NVARCHAR(2000) = NULL,
    @OwnerEmployeeID INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate project
        IF NOT EXISTS (SELECT 1 FROM Project WHERE projectID = @ProjectID)
        BEGIN
            RAISERROR('Project not found', 16, 1);
            RETURN;
        END
        
        -- 2) Validate feature if provided
        IF @FeatureID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM Feature WHERE featureID = @FeatureID AND projectID = @ProjectID)
        BEGIN
            RAISERROR('Feature not found or does not belong to project', 16, 1);
            RETURN;
        END
        
        -- 3) Auto-assign owner if not provided (assign to project lead)
        IF @OwnerEmployeeID IS NULL
        BEGIN
            SELECT TOP 1 @OwnerEmployeeID = employeeID
            FROM ProjectAssignment
            WHERE projectID = @ProjectID
                AND isActive = 1
                AND assignmentRole LIKE '%Lead%'
            ORDER BY createdAt;
        END
        
        -- 4) Insert risk
        INSERT INTO Risk (projectID, featureID, riskTitle, riskDescription, riskCategory, probability, impact, 
                         riskStatus, mitigationPlan, ownerEmployeeID, identifiedDate, createdBy, createdAt)
        VALUES (@ProjectID, @FeatureID, @RiskTitle, @RiskDescription, @RiskCategory, @Probability, @Impact,
                'Identified', @MitigationPlan, @OwnerEmployeeID, CAST(GETDATE() AS DATE), @ActorUserID, SYSDATETIME());
        
        -- 5) Audit log
        DECLARE @RiskID INT = SCOPE_IDENTITY();
        INSERT INTO AuditLog (tableName, recordID, actionType, newValue, changedByEmployeeID, changeReason)
        VALUES ('Risk', @RiskID, 'INSERT', @RiskTitle, @ActorUserID, 'Risk identified');
        
        -- 6) Auto-escalate critical risks (notification simulation)
        IF (@Probability = 'Critical' OR @Impact = 'Critical')
        BEGIN
            PRINT 'ALERT: Critical risk logged - ID: ' + CAST(@RiskID AS NVARCHAR(10));
        END
        
        COMMIT;
        SELECT @RiskID AS newRiskID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

-- ============================================================================
-- Procedure: Submit Asset for Review
-- Purpose: Submit a new asset version for review
-- Roles: Team_Member (artists, developers)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_SubmitAssetForReview
    @ActorUserID INT,
    @AssetID INT,
    @SubmittedByEmployeeID INT
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate asset exists
        IF NOT EXISTS (SELECT 1 FROM Asset WHERE assetID = @AssetID)
        BEGIN
            RAISERROR('Asset not found', 16, 1);
            RETURN;
        END
        
        -- 2) Validate submitter is active
        IF NOT EXISTS (SELECT 1 FROM Employee WHERE employeeID = @SubmittedByEmployeeID AND isActive = 1)
        BEGIN
            RAISERROR('Employee not found or inactive', 16, 1);
            RETURN;
        END
        
        -- 3) Get next version number
        DECLARE @NextVersion INT;
        SELECT @NextVersion = ISNULL(MAX(versionNumber), 0) + 1
        FROM AssetVersion
        WHERE assetID = @AssetID;
        
        -- 4) Insert new version
        INSERT INTO AssetVersion (assetID, versionNumber, submittedByEmployeeID, versionStatus, submittedAt)
        VALUES (@AssetID, @NextVersion, @SubmittedByEmployeeID, 'Submitted', SYSDATETIME());
        
        -- 5) Update asset status
        UPDATE Asset
        SET assetStatus = 'Review',
            currentVersion = @NextVersion,
            updatedBy = @ActorUserID,
            updatedAt = SYSDATETIME()
        WHERE assetID = @AssetID;
        
        -- 6) Audit log
        INSERT INTO AuditLog (tableName, recordID, actionType, newValue, changedByEmployeeID, changeReason)
        VALUES ('AssetVersion', SCOPE_IDENTITY(), 'INSERT', 
                'Version ' + CAST(@NextVersion AS NVARCHAR(10)) + ' submitted for review', 
                @ActorUserID, 'Asset version submission');
        
        COMMIT;
        PRINT 'Asset version submitted for review';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

-- ============================================================================
-- Procedure: Update Feature Status
-- Purpose: Transition feature to new status with validation
-- Roles: PMO_Admin, Project_Manager, Discipline_Lead
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_UpdateFeatureStatus
    @ActorUserID INT,
    @FeatureID INT,
    @NewStatus NVARCHAR(30),
    @CompletionPercentage DECIMAL(5,2) = NULL,
    @StatusNote NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate feature exists
        DECLARE @CurrentStatus NVARCHAR(30);
        DECLARE @ProjectID INT;
        
        SELECT @CurrentStatus = featureStatus, @ProjectID = projectID
        FROM Feature
        WHERE featureID = @FeatureID;
        
        IF @CurrentStatus IS NULL
        BEGIN
            RAISERROR('Feature not found', 16, 1);
            RETURN;
        END
        
        -- 2) Validate status transition logic
        IF @CurrentStatus = 'Complete' AND @NewStatus NOT IN ('Complete', 'Review')
        BEGIN
            RAISERROR('Cannot reopen completed feature without review', 16, 1);
            RETURN;
        END
        
        -- 3) Auto-set completion percentage based on status
        IF @CompletionPercentage IS NULL
        BEGIN
            SET @CompletionPercentage = CASE @NewStatus
                WHEN 'Complete' THEN 100.00
                WHEN 'Review' THEN 95.00
                WHEN 'Cancelled' THEN 0.00
                ELSE NULL
            END;
        END
        
        -- 4) Update feature
        UPDATE Feature
        SET featureStatus = @NewStatus,
            completionPercentage = ISNULL(@CompletionPercentage, completionPercentage),
            updatedBy = @ActorUserID,
            updatedAt = SYSDATETIME()
        WHERE featureID = @FeatureID;
        
        -- 5) Audit log
        INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changeReason)
        VALUES ('Feature', @FeatureID, 'STATUS_CHANGE', @CurrentStatus, @NewStatus, @ActorUserID, @StatusNote);
        
        COMMIT;
        PRINT 'Feature status updated';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

-- ============================================================================
-- Procedure: Update Project Budget
-- Purpose: Adjust budget allocation with authorization check
-- Roles: PMO_Admin, Executive (for amounts > threshold)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_UpdateProjectBudget
    @ActorUserID INT,
    @BudgetID INT,
    @NewPlannedAmount DECIMAL(12,2) = NULL,
    @ActualSpent DECIMAL(12,2) = NULL,
    @ChangeReason NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate budget exists
        DECLARE @OldPlannedAmount DECIMAL(12,2);
        DECLARE @CurrentSpent DECIMAL(12,2);
        DECLARE @ProjectID INT;
        
        SELECT @OldPlannedAmount = plannedAmount, 
               @CurrentSpent = actualSpent,
               @ProjectID = projectID
        FROM Budget
        WHERE budgetID = @BudgetID;
        
        IF @OldPlannedAmount IS NULL
        BEGIN
            RAISERROR('Budget entry not found', 16, 1);
            RETURN;
        END
        
        -- 2) Check authorization for large budget changes (> 10% increase)
        IF @NewPlannedAmount IS NOT NULL
        BEGIN
            DECLARE @PercentChange DECIMAL(5,2) = ((@NewPlannedAmount - @OldPlannedAmount) / @OldPlannedAmount) * 100;
            
            IF @PercentChange > 10
            BEGIN
                -- Check if actor is Executive or Director
                IF NOT EXISTS (
                    SELECT 1 FROM Employee 
                    WHERE employeeID = @ActorUserID 
                    AND employeeRole IN ('Executive', 'Director')
                )
                BEGIN
                    RAISERROR('Budget increase >10% requires Executive approval', 16, 1);
                    RETURN;
                END
            END
        END
        
        -- 3) Update budget
        UPDATE Budget
        SET plannedAmount = ISNULL(@NewPlannedAmount, plannedAmount),
            actualSpent = ISNULL(@ActualSpent, actualSpent),
            updatedBy = @ActorUserID,
            updatedAt = SYSDATETIME()
        WHERE budgetID = @BudgetID;
        
        -- 4) Audit log
        INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changeReason)
        VALUES ('Budget', @BudgetID, 'UPDATE', 
                CAST(@OldPlannedAmount AS NVARCHAR(50)), 
                CAST(ISNULL(@NewPlannedAmount, @OldPlannedAmount) AS NVARCHAR(50)), 
                @ActorUserID, @ChangeReason);
        
        COMMIT;
        PRINT 'Budget updated successfully';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

-- ============================================================================
-- Procedure: Log Time Entry
-- Purpose: Record employee time with validation
-- Roles: Team_Member (for self), Project_Manager (for team)
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_LogTimeEntry
    @ActorUserID INT,
    @EmployeeID INT,
    @ProjectID INT,
    @TaskID INT = NULL,
    @EntryDate DATE,
    @HoursWorked DECIMAL(5,2),
    @EntryDescription NVARCHAR(500) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate employee and project
        IF NOT EXISTS (SELECT 1 FROM Employee WHERE employeeID = @EmployeeID AND isActive = 1)
        BEGIN
            RAISERROR('Employee not found or inactive', 16, 1);
            RETURN;
        END
        
        IF NOT EXISTS (SELECT 1 FROM Project WHERE projectID = @ProjectID)
        BEGIN
            RAISERROR('Project not found', 16, 1);
            RETURN;
        END
        
        -- 2) Check if employee is assigned to project
        IF NOT EXISTS (
            SELECT 1 FROM ProjectAssignment 
            WHERE employeeID = @EmployeeID 
            AND projectID = @ProjectID 
            AND isActive = 1
            AND startDate <= @EntryDate
            AND (endDate IS NULL OR endDate >= @EntryDate)
        )
        BEGIN
            RAISERROR('Employee not assigned to this project', 16, 1);
            RETURN;
        END
        
        -- 3) Determine if overtime (> 8 hours)
        DECLARE @IsOvertime BIT = CASE WHEN @HoursWorked > 8 THEN 1 ELSE 0 END;
        
        -- 4) Check for duplicate entry
        IF EXISTS (
            SELECT 1 FROM TimeEntry 
            WHERE employeeID = @EmployeeID 
            AND projectID = @ProjectID 
            AND entryDate = @EntryDate
            AND (taskID = @TaskID OR (taskID IS NULL AND @TaskID IS NULL))
        )
        BEGIN
            RAISERROR('Time entry already exists for this date and task', 16, 1);
            RETURN;
        END
        
        -- 5) Insert time entry
        INSERT INTO TimeEntry (employeeID, projectID, taskID, entryDate, hoursWorked, entryDescription, isOvertime, createdBy, createdAt)
        VALUES (@EmployeeID, @ProjectID, @TaskID, @EntryDate, @HoursWorked, @EntryDescription, @IsOvertime, @ActorUserID, SYSDATETIME());
        
        -- 6) Update task actual hours if task specified
        IF @TaskID IS NOT NULL
        BEGIN
            UPDATE Task
            SET actualHours = ISNULL(actualHours, 0) + @HoursWorked,
                updatedBy = @ActorUserID,
                updatedAt = SYSDATETIME()
            WHERE taskID = @TaskID;
        END
        
        COMMIT;
        PRINT 'Time entry logged successfully';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

-- ============================================================================
-- Procedure: Complete Milestone
-- Purpose: Mark milestone as complete with validation
-- Roles: PMO_Admin, Project_Manager
-- ============================================================================

CREATE OR ALTER PROCEDURE dbo.sp_CompleteMilestone
    @ActorUserID INT,
    @MilestoneID INT,
    @ActualCompletionDate DATE,
    @PublisherApprovedBy NVARCHAR(120) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRY
        BEGIN TRAN;
        
        -- 1) Validate milestone
        DECLARE @RequiresApproval BIT;
        DECLARE @MilestoneName NVARCHAR(100);
        DECLARE @ProjectID INT;
        
        SELECT @RequiresApproval = requiresPublisherApproval,
               @MilestoneName = milestoneName,
               @ProjectID = projectID
        FROM Milestone
        WHERE milestoneID = @MilestoneID;
        
        IF @MilestoneName IS NULL
        BEGIN
            RAISERROR('Milestone not found', 16, 1);
            RETURN;
        END
        
        -- 2) Check publisher approval if required
        IF @RequiresApproval = 1 AND @PublisherApprovedBy IS NULL
        BEGIN
            RAISERROR('Milestone requires publisher approval', 16, 1);
            RETURN;
        END
        
        -- 3) Check all assigned features are complete
        DECLARE @IncompleteFeatures INT;
        SELECT @IncompleteFeatures = COUNT(*)
        FROM Feature
        WHERE assignedMilestoneID = @MilestoneID
        AND featureStatus NOT IN ('Complete', 'Cancelled', 'Deferred');
        
        IF @IncompleteFeatures > 0
        BEGIN
            DECLARE @WarningMsg NVARCHAR(200) = CAST(@IncompleteFeatures AS NVARCHAR(10)) + 
                ' features incomplete. Milestone marked as complete with exceptions.';
            PRINT @WarningMsg;
        END
        
        -- 4) Update milestone
        UPDATE Milestone
        SET milestoneStatus = 'Completed',
            actualDate = @ActualCompletionDate,
            publisherApprovedDate = CASE WHEN @RequiresApproval = 1 THEN @ActualCompletionDate ELSE NULL END,
            publisherApprovedBy = @PublisherApprovedBy,
            updatedBy = @ActorUserID,
            updatedAt = SYSDATETIME()
        WHERE milestoneID = @MilestoneID;
        
        -- 5) Audit log
        INSERT INTO AuditLog (tableName, recordID, actionType, newValue, changedByEmployeeID, changeReason)
        VALUES ('Milestone', @MilestoneID, 'STATUS_CHANGE', 'Milestone completed', @ActorUserID, 
                'Milestone: ' + @MilestoneName);
        
        COMMIT;
        PRINT 'Milestone marked as complete';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK;
        DECLARE @ErrMsg NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrState INT = ERROR_STATE();
        RAISERROR(@ErrMsg, @ErrSeverity, @ErrState);
    END CATCH
END;
GO

PRINT 'All stored procedures created successfully';
GO