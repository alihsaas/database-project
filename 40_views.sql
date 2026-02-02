
USE GameProjectsPMO;
GO

-- ============================================================================
-- View: Project Budget Health
-- Purpose: Identify projects at risk of budget overrun
-- ============================================================================

CREATE OR ALTER VIEW dbo.vw_ProjectBudgetSignals AS
SELECT 
    p.projectID,
    p.projectName,
    p.projectStatus,
    p.totalBudget,
    SUM(b.actualSpent) AS totalSpent,
    SUM(b.plannedAmount) AS totalPlannedBudget,
    (SUM(b.actualSpent) / NULLIF(SUM(b.plannedAmount), 0)) * 100 AS budgetBurnPercentage,
    CASE 
        WHEN SUM(b.actualSpent) > SUM(b.plannedAmount) * 0.95 THEN 'Critical'
        WHEN SUM(b.actualSpent) > SUM(b.plannedAmount) * 0.85 THEN 'Warning'
        WHEN SUM(b.actualSpent) > SUM(b.plannedAmount) * 0.75 THEN 'Watch'
        ELSE 'Healthy'
    END AS budgetHealthStatus,
    SUM(b.plannedAmount) - SUM(b.actualSpent) AS remainingBudget
FROM Project p
LEFT JOIN Budget b ON p.projectID = b.projectID
WHERE p.projectStatus NOT IN ('Cancelled', 'Completed')
GROUP BY p.projectID, p.projectName, p.projectStatus, p.totalBudget;
GO

-- ============================================================================
-- View: Employee Allocation Summary
-- Purpose: Identify over-allocated team members
-- ============================================================================

CREATE OR ALTER VIEW dbo.vw_EmployeeAllocationSummary AS
SELECT 
    e.employeeID,
    e.firstName + ' ' + e.lastName AS employeeName,
    e.email,
    d.departmentName,
    e.employeeRole,
    SUM(pa.allocationPercentage) AS totalAllocationPercentage,
    COUNT(DISTINCT pa.projectID) AS activeProjectCount,
    CASE 
        WHEN SUM(pa.allocationPercentage) > 100 THEN 'Over-Allocated'
        WHEN SUM(pa.allocationPercentage) = 100 THEN 'Fully Allocated'
        WHEN SUM(pa.allocationPercentage) >= 80 THEN 'Near Capacity'
        ELSE 'Under-Allocated'
    END AS allocationStatus,
    e.hourlyRate,
    100 - SUM(pa.allocationPercentage) AS availablePercentage
FROM Employee e
INNER JOIN Department d ON e.departmentID = d.departmentID
LEFT JOIN ProjectAssignment pa ON e.employeeID = pa.employeeID AND pa.isActive = 1
WHERE e.isActive = 1
GROUP BY e.employeeID, e.firstName, e.lastName, e.email, d.departmentName, e.employeeRole, e.hourlyRate;
GO

-- ============================================================================
-- View: High-Risk Items Dashboard
-- Purpose: Show all critical and high-priority risks requiring attention
-- ============================================================================

CREATE OR ALTER VIEW dbo.vw_CriticalRisks AS
SELECT 
    r.riskID,
    r.riskTitle,
    p.projectName,
    f.featureName,
    r.riskCategory,
    r.probability,
    r.impact,
    r.riskStatus,
    CASE 
        WHEN r.probability = 'Critical' AND r.impact = 'Critical' THEN 100
        WHEN (r.probability = 'Critical' AND r.impact = 'High') OR (r.probability = 'High' AND r.impact = 'Critical') THEN 90
        WHEN r.probability = 'High' AND r.impact = 'High' THEN 80
        WHEN (r.probability = 'Critical' AND r.impact = 'Medium') OR (r.probability = 'Medium' AND r.impact = 'Critical') THEN 70
        ELSE 50
    END AS riskScore,
    e.firstName + ' ' + e.lastName AS riskOwner,
    r.identifiedDate,
    r.targetResolutionDate,
    DATEDIFF(DAY, GETDATE(), r.targetResolutionDate) AS daysUntilDue,
    CASE 
        WHEN r.targetResolutionDate < GETDATE() THEN 'Overdue'
        WHEN r.targetResolutionDate <= DATEADD(DAY, 7, GETDATE()) THEN 'Due Soon'
        ELSE 'On Track'
    END AS dueDateStatus
FROM Risk r
INNER JOIN Project p ON r.projectID = p.projectID
LEFT JOIN Feature f ON r.featureID = f.featureID
LEFT JOIN Employee e ON r.ownerEmployeeID = e.employeeID
WHERE r.riskStatus IN ('Identified', 'Analyzing', 'Mitigating', 'Monitoring')
    AND (r.probability IN ('High', 'Critical') OR r.impact IN ('High', 'Critical'));
GO

-- ============================================================================
-- View: Feature Completion by Platform
-- Purpose: Track platform parity for cross-platform features
-- ============================================================================

CREATE OR ALTER VIEW dbo.vw_PlatformParityStatus AS
SELECT 
    p.projectID,
    p.projectName,
    pl.platformName,
    COUNT(DISTINCT f.featureID) AS totalFeatures,
    SUM(CASE WHEN fp.platformStatus = 'Complete' THEN 1 ELSE 0 END) AS completedFeatures,
    SUM(CASE WHEN fp.platformStatus = 'InProgress' THEN 1 ELSE 0 END) AS inProgressFeatures,
    SUM(CASE WHEN fp.platformStatus = 'Blocked' THEN 1 ELSE 0 END) AS blockedFeatures,
    (SUM(CASE WHEN fp.platformStatus = 'Complete' THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(DISTINCT f.featureID), 0) AS completionPercentage,
    CASE 
        WHEN SUM(CASE WHEN fp.platformStatus = 'Blocked' THEN 1 ELSE 0 END) > 0 THEN 'Has Blockers'
        WHEN (SUM(CASE WHEN fp.platformStatus = 'Complete' THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(DISTINCT f.featureID), 0) >= 90 THEN 'Near Complete'
        WHEN (SUM(CASE WHEN fp.platformStatus = 'Complete' THEN 1 ELSE 0 END) * 100.0) / NULLIF(COUNT(DISTINCT f.featureID), 0) >= 70 THEN 'On Track'
        ELSE 'At Risk'
    END AS platformHealthStatus
FROM Project p
INNER JOIN ProjectPlatform pp ON p.projectID = pp.projectID
INNER JOIN Platform pl ON pp.platformID = pl.platformID
INNER JOIN Feature f ON p.projectID = f.projectID
LEFT JOIN FeaturePlatform fp ON f.featureID = fp.featureID AND pl.platformID = fp.platformID
WHERE p.projectStatus NOT IN ('Cancelled', 'Completed')
GROUP BY p.projectID, p.projectName, pl.platformName;
GO

-- ============================================================================
-- View: Milestone Progress Tracker
-- Purpose: Track upcoming milestones and their readiness
-- ============================================================================

CREATE OR ALTER VIEW dbo.vw_MilestoneProgress AS
SELECT 
    m.milestoneID,
    m.milestoneName,
    m.milestoneType,
    p.projectName,
    m.plannedDate,
    m.actualDate,
    m.milestoneStatus,
    m.requiresPublisherApproval,
    m.publisherApprovedDate,
    DATEDIFF(DAY, GETDATE(), m.plannedDate) AS daysUntilPlanned,
    COUNT(DISTINCT f.featureID) AS totalFeatures,
    SUM(CASE WHEN f.featureStatus = 'Complete' THEN 1 ELSE 0 END) AS completedFeatures,
    AVG(f.completionPercentage) AS avgFeatureCompletion,
    CASE 
        WHEN m.milestoneStatus = 'Completed' THEN 'Complete'
        WHEN AVG(f.completionPercentage) >= 95 AND DATEDIFF(DAY, GETDATE(), m.plannedDate) > 7 THEN 'On Track'
        WHEN AVG(f.completionPercentage) >= 80 AND DATEDIFF(DAY, GETDATE(), m.plannedDate) > 14 THEN 'On Track'
        WHEN DATEDIFF(DAY, GETDATE(), m.plannedDate) <= 0 THEN 'Missed'
        ELSE 'At Risk'
    END AS milestoneHealthStatus
FROM Milestone m
INNER JOIN Project p ON m.projectID = p.projectID
LEFT JOIN Feature f ON m.milestoneID = f.assignedMilestoneID
WHERE m.milestoneStatus IN ('Planned', 'InProgress')
GROUP BY m.milestoneID, m.milestoneName, m.milestoneType, p.projectName, m.plannedDate, m.actualDate, 
         m.milestoneStatus, m.requiresPublisherApproval, m.publisherApprovedDate;
GO

-- ============================================================================
-- View: Overtime Hotspots
-- Purpose: Identify teams and individuals working excessive overtime
-- ============================================================================

CREATE OR ALTER VIEW dbo.vw_OvertimeHotspots AS
SELECT 
    e.employeeID,
    e.firstName + ' ' + e.lastName AS employeeName,
    d.departmentName,
    e.employeeRole,
    COUNT(DISTINCT te.entryDate) AS totalDaysWorked,
    SUM(te.hoursWorked) AS totalHoursWorked,
    SUM(CASE WHEN te.isOvertime = 1 THEN te.hoursWorked ELSE 0 END) AS overtimeHours,
    (SUM(CASE WHEN te.isOvertime = 1 THEN te.hoursWorked ELSE 0 END) * 100.0) / NULLIF(SUM(te.hoursWorked), 0) AS overtimePercentage,
    AVG(te.hoursWorked) AS avgDailyHours,
    CASE 
        WHEN AVG(te.hoursWorked) > 10 THEN 'Critical Burnout Risk'
        WHEN AVG(te.hoursWorked) > 9 THEN 'High Burnout Risk'
        WHEN (SUM(CASE WHEN te.isOvertime = 1 THEN te.hoursWorked ELSE 0 END) * 100.0) / NULLIF(SUM(te.hoursWorked), 0) > 20 THEN 'Moderate Risk'
        ELSE 'Healthy'
    END AS burnoutRiskLevel
FROM Employee e
INNER JOIN Department d ON e.departmentID = d.departmentID
INNER JOIN TimeEntry te ON e.employeeID = te.employeeID
WHERE te.entryDate >= DATEADD(DAY, -30, GETDATE())
    AND e.isActive = 1
GROUP BY e.employeeID, e.firstName, e.lastName, d.departmentName, e.employeeRole
HAVING AVG(te.hoursWorked) > 8.5 OR 
       (SUM(CASE WHEN te.isOvertime = 1 THEN te.hoursWorked ELSE 0 END) * 100.0) / NULLIF(SUM(te.hoursWorked), 0) > 15;
GO

PRINT 'All views created successfully';
GO