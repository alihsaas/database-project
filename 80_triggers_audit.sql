
USE GameProjectsPMO;
GO

-- ============================================================================
-- Audit Trigger: Project Status Changes
-- Purpose: Log all project status transitions
-- ============================================================================

CREATE OR ALTER TRIGGER tr_Project_StatusChange
ON Project
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changedAt)
    SELECT 
        'Project',
        i.projectID,
        'STATUS_CHANGE',
        d.projectStatus,
        i.projectStatus,
        i.updatedBy,
        SYSDATETIME()
    FROM inserted i
    INNER JOIN deleted d ON i.projectID = d.projectID
    WHERE i.projectStatus <> d.projectStatus;
END;
GO

-- ============================================================================
-- Audit Trigger: Budget Changes
-- Purpose: Log all budget modifications
-- ============================================================================

CREATE OR ALTER TRIGGER tr_Budget_Change
ON Budget
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changedAt)
    SELECT 
        'Budget',
        i.budgetID,
        'UPDATE',
        'Planned: ' + CAST(d.plannedAmount AS NVARCHAR(20)) + ', Spent: ' + CAST(d.actualSpent AS NVARCHAR(20)),
        'Planned: ' + CAST(i.plannedAmount AS NVARCHAR(20)) + ', Spent: ' + CAST(i.actualSpent AS NVARCHAR(20)),
        i.updatedBy,
        SYSDATETIME()
    FROM inserted i
    INNER JOIN deleted d ON i.budgetID = d.budgetID
    WHERE i.plannedAmount <> d.plannedAmount 
       OR i.actualSpent <> d.actualSpent;
END;
GO

-- ============================================================================
-- Audit Trigger: Risk Status Changes
-- Purpose: Track risk lifecycle
-- ============================================================================

CREATE OR ALTER TRIGGER tr_Risk_StatusChange
ON Risk
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changedAt)
    SELECT 
        'Risk',
        i.riskID,
        'STATUS_CHANGE',
        d.riskStatus + ' (P:' + d.probability + ', I:' + d.impact + ')',
        i.riskStatus + ' (P:' + i.probability + ', I:' + i.impact + ')',
        i.updatedBy,
        SYSDATETIME()
    FROM inserted i
    INNER JOIN deleted d ON i.riskID = d.riskID
    WHERE i.riskStatus <> d.riskStatus 
       OR i.probability <> d.probability 
       OR i.impact <> d.impact;
END;
GO

-- ============================================================================
-- Audit Trigger: Milestone Completion
-- Purpose: Track milestone achievement
-- ============================================================================

CREATE OR ALTER TRIGGER tr_Milestone_Complete
ON Milestone
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changedAt)
    SELECT 
        'Milestone',
        i.milestoneID,
        'STATUS_CHANGE',
        d.milestoneStatus,
        i.milestoneStatus,
        i.updatedBy,
        SYSDATETIME()
    FROM inserted i
    INNER JOIN deleted d ON i.milestoneID = d.milestoneID
    WHERE i.milestoneStatus = 'Completed' 
      AND d.milestoneStatus <> 'Completed';
END;
GO

-- ============================================================================
-- Audit Trigger: Employee Deactivation
-- Purpose: Log when employees are deactivated
-- ============================================================================

CREATE OR ALTER TRIGGER tr_Employee_Deactivate
ON Employee
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO AuditLog (tableName, recordID, actionType, oldValue, newValue, changedByEmployeeID, changedAt, changeReason)
    SELECT 
        'Employee',
        i.employeeID,
        'UPDATE',
        'Active',
        'Inactive',
        i.updatedBy,
        SYSDATETIME(),
        'Employee ' + i.firstName + ' ' + i.lastName + ' deactivated'
    FROM inserted i
    INNER JOIN deleted d ON i.employeeID = d.employeeID
    WHERE i.isActive = 0 
      AND d.isActive = 1;
END;
GO

PRINT 'All audit triggers created successfully';
GO