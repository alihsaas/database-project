
USE GameProjectsPMO;
GO

-- ============================================================================
-- Foreign Key Constraints
-- ============================================================================

-- Department
ALTER TABLE Department
ADD CONSTRAINT fk_department_manager 
FOREIGN KEY (managerEmployeeID) REFERENCES Employee(employeeID);
GO

-- Discipline
ALTER TABLE Discipline
ADD CONSTRAINT fk_discipline_department 
FOREIGN KEY (departmentID) REFERENCES Department(departmentID);
GO

-- Employee
ALTER TABLE Employee
ADD CONSTRAINT fk_employee_department 
FOREIGN KEY (departmentID) REFERENCES Department(departmentID);
GO

-- EmployeeSkill
ALTER TABLE EmployeeSkill
ADD CONSTRAINT fk_employeeskill_employee 
FOREIGN KEY (employeeID) REFERENCES Employee(employeeID) ON DELETE CASCADE,
CONSTRAINT fk_employeeskill_discipline 
FOREIGN KEY (disciplineID) REFERENCES Discipline(disciplineID);
GO

-- Project
ALTER TABLE Project
ADD CONSTRAINT fk_project_publisher 
FOREIGN KEY (publisherID) REFERENCES Publisher(publisherID),
CONSTRAINT fk_project_executive 
FOREIGN KEY (executiveProducerID) REFERENCES Employee(employeeID);
GO

-- ProjectPlatform
ALTER TABLE ProjectPlatform
ADD CONSTRAINT fk_projectplatform_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_projectplatform_platform 
FOREIGN KEY (platformID) REFERENCES Platform(platformID);
GO

-- Milestone
ALTER TABLE Milestone
ADD CONSTRAINT fk_milestone_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE;
GO

-- Feature
ALTER TABLE Feature
ADD CONSTRAINT fk_feature_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_feature_milestone 
FOREIGN KEY (assignedMilestoneID) REFERENCES Milestone(milestoneID);
GO

-- FeaturePlatform
ALTER TABLE FeaturePlatform
ADD CONSTRAINT fk_featureplatform_feature 
FOREIGN KEY (featureID) REFERENCES Feature(featureID) ON DELETE CASCADE,
CONSTRAINT fk_featureplatform_platform 
FOREIGN KEY (platformID) REFERENCES Platform(platformID);
GO

-- Task
ALTER TABLE Task
ADD CONSTRAINT fk_task_feature 
FOREIGN KEY (featureID) REFERENCES Feature(featureID),
CONSTRAINT fk_task_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_task_employee 
FOREIGN KEY (assignedToEmployeeID) REFERENCES Employee(employeeID),
CONSTRAINT fk_task_discipline 
FOREIGN KEY (assignedDisciplineID) REFERENCES Discipline(disciplineID);
GO

-- ProjectAssignment
ALTER TABLE ProjectAssignment
ADD CONSTRAINT fk_assignment_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_assignment_employee 
FOREIGN KEY (employeeID) REFERENCES Employee(employeeID);
GO

-- TimeEntry
ALTER TABLE TimeEntry
ADD CONSTRAINT fk_timeentry_employee 
FOREIGN KEY (employeeID) REFERENCES Employee(employeeID),
CONSTRAINT fk_timeentry_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_timeentry_task 
FOREIGN KEY (taskID) REFERENCES Task(taskID),
CONSTRAINT fk_timeentry_approver 
FOREIGN KEY (approvedByEmployeeID) REFERENCES Employee(employeeID);
GO

-- Budget
ALTER TABLE Budget
ADD CONSTRAINT fk_budget_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_budget_category 
FOREIGN KEY (budgetCategoryID) REFERENCES BudgetCategory(budgetCategoryID);
GO

-- Risk
ALTER TABLE Risk
ADD CONSTRAINT fk_risk_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_risk_feature 
FOREIGN KEY (featureID) REFERENCES Feature(featureID),
CONSTRAINT fk_risk_owner 
FOREIGN KEY (ownerEmployeeID) REFERENCES Employee(employeeID);
GO

-- Asset
ALTER TABLE Asset
ADD CONSTRAINT fk_asset_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_asset_feature 
FOREIGN KEY (featureID) REFERENCES Feature(featureID),
CONSTRAINT fk_asset_category 
FOREIGN KEY (assetCategoryID) REFERENCES AssetCategory(assetCategoryID),
CONSTRAINT fk_asset_creator 
FOREIGN KEY (createdByEmployeeID) REFERENCES Employee(employeeID);
GO

-- AssetVersion
ALTER TABLE AssetVersion
ADD CONSTRAINT fk_assetversion_asset 
FOREIGN KEY (assetID) REFERENCES Asset(assetID) ON DELETE CASCADE,
CONSTRAINT fk_assetversion_submitter 
FOREIGN KEY (submittedByEmployeeID) REFERENCES Employee(employeeID),
CONSTRAINT fk_assetversion_reviewer 
FOREIGN KEY (reviewedByEmployeeID) REFERENCES Employee(employeeID);
GO

-- ProjectStakeholder
ALTER TABLE ProjectStakeholder
ADD CONSTRAINT fk_projectstakeholder_project 
FOREIGN KEY (projectID) REFERENCES Project(projectID) ON DELETE CASCADE,
CONSTRAINT fk_projectstakeholder_stakeholder 
FOREIGN KEY (stakeholderID) REFERENCES Stakeholder(stakeholderID);
GO

-- ============================================================================
-- Performance Indexes
-- ============================================================================

-- Employee lookups
CREATE NONCLUSTERED INDEX idx_employee_department 
ON Employee(departmentID, isActive) 
INCLUDE (firstName, lastName, employeeRole);
GO

CREATE NONCLUSTERED INDEX idx_employee_email 
ON Employee(email) 
WHERE isActive = 1;
GO

-- Project queries
CREATE NONCLUSTERED INDEX idx_project_status 
ON Project(projectStatus, projectType) 
INCLUDE (projectName, totalBudget);
GO

CREATE NONCLUSTERED INDEX idx_project_dates 
ON Project(plannedStartDate, plannedEndDate) 
INCLUDE (projectName, projectStatus);
GO

-- Task management
CREATE NONCLUSTERED INDEX idx_task_assigned 
ON Task(assignedToEmployeeID, taskStatus) 
INCLUDE (taskName, priority, estimatedHours);
GO

CREATE NONCLUSTERED INDEX idx_task_feature 
ON Task(featureID, taskStatus);
GO

-- Time entry reporting
CREATE NONCLUSTERED INDEX idx_timeentry_employee_date 
ON TimeEntry(employeeID, entryDate) 
INCLUDE (projectID, hoursWorked, isOvertime);
GO

CREATE NONCLUSTERED INDEX idx_timeentry_project_date 
ON TimeEntry(projectID, entryDate) 
INCLUDE (employeeID, hoursWorked);
GO

-- Budget tracking
CREATE NONCLUSTERED INDEX idx_budget_project_phase 
ON Budget(projectID, budgetPhase) 
INCLUDE (plannedAmount, actualSpent);
GO

-- Risk monitoring
CREATE NONCLUSTERED INDEX idx_risk_project_status 
ON Risk(projectID, riskStatus, probability, impact);
GO

-- Asset pipeline
CREATE NONCLUSTERED INDEX idx_asset_project_status 
ON Asset(projectID, assetStatus) 
INCLUDE (assetName, assetCategoryID);
GO

CREATE NONCLUSTERED INDEX idx_assetversion_status 
ON AssetVersion(assetID, versionStatus) 
INCLUDE (versionNumber, submittedAt);
GO

-- Milestone tracking
CREATE NONCLUSTERED INDEX idx_milestone_project_date 
ON Milestone(projectID, plannedDate) 
INCLUDE (milestoneName, milestoneStatus);
GO

-- Feature tracking
CREATE NONCLUSTERED INDEX idx_feature_project_status 
ON Feature(projectID, featureStatus, priority);
GO

-- Assignment queries
CREATE NONCLUSTERED INDEX idx_assignment_employee_active 
ON ProjectAssignment(employeeID, isActive, startDate, endDate) 
INCLUDE (projectID, allocationPercentage);
GO

PRINT 'All foreign keys and indexes created successfully';
GO