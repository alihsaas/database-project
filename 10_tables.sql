
USE GameProjectsPMO;
GO

-- ============================================================================
-- Core Organizational Entities
-- ============================================================================

CREATE TABLE Department (
    departmentID INT IDENTITY(1,1) PRIMARY KEY,
    departmentName NVARCHAR(100) NOT NULL UNIQUE,
    departmentType NVARCHAR(50) NOT NULL CHECK (departmentType IN ('Programming', 'Art', 'Design', 'Audio', 'QA', 'Production', 'Executive')),
    managerEmployeeID INT NULL,
    budgetAllocated DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (budgetAllocated >= 0),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

CREATE TABLE Discipline (
    disciplineID INT IDENTITY(1,1) PRIMARY KEY,
    disciplineName NVARCHAR(100) NOT NULL UNIQUE,
    departmentID INT NOT NULL,
    description NVARCHAR(500) NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE Employee (
    employeeID INT IDENTITY(1,1) PRIMARY KEY,
    firstName NVARCHAR(60) NOT NULL,
    lastName NVARCHAR(60) NOT NULL,
    email NVARCHAR(120) NOT NULL UNIQUE,
    departmentID INT NOT NULL,
    employeeRole NVARCHAR(50) NOT NULL CHECK (employeeRole IN ('Junior', 'Mid', 'Senior', 'Lead', 'Director', 'Executive')),
    hourlyRate DECIMAL(10,2) NOT NULL CHECK (hourlyRate > 0),
    hireDate DATE NOT NULL,
    isActive BIT NOT NULL DEFAULT 1,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

CREATE TABLE EmployeeSkill (
    employeeSkillID INT IDENTITY(1,1) PRIMARY KEY,
    employeeID INT NOT NULL,
    disciplineID INT NOT NULL,
    proficiencyLevel NVARCHAR(20) NOT NULL CHECK (proficiencyLevel IN ('Beginner', 'Intermediate', 'Advanced', 'Expert')),
    yearsExperience DECIMAL(4,1) NOT NULL CHECK (yearsExperience >= 0),
    lastAssessedDate DATE NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (employeeID, disciplineID)
);
GO

-- ============================================================================
-- Project & Game-Specific Entities
-- ============================================================================

CREATE TABLE Publisher (
    publisherID INT IDENTITY(1,1) PRIMARY KEY,
    publisherName NVARCHAR(150) NOT NULL UNIQUE,
    contactName NVARCHAR(120) NULL,
    contactEmail NVARCHAR(120) NULL,
    contractValue DECIMAL(14,2) NULL CHECK (contractValue >= 0),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE Platform (
    platformID INT IDENTITY(1,1) PRIMARY KEY,
    platformName NVARCHAR(50) NOT NULL UNIQUE,
    manufacturer NVARCHAR(60) NOT NULL,
    releaseDate DATE NULL,
    isActive BIT NOT NULL DEFAULT 1,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE Project (
    projectID INT IDENTITY(1,1) PRIMARY KEY,
    projectName NVARCHAR(150) NOT NULL UNIQUE,
    projectCode NVARCHAR(20) NOT NULL UNIQUE,
    publisherID INT NULL,
    projectStatus NVARCHAR(30) NOT NULL CHECK (projectStatus IN ('Planning', 'PreProduction', 'Production', 'Alpha', 'Beta', 'Gold', 'PostLaunch', 'Cancelled', 'Completed')),
    projectType NVARCHAR(30) NOT NULL CHECK (projectType IN ('AAA', 'AA', 'Indie', 'DLC', 'Update')),
    plannedStartDate DATE NOT NULL,
    plannedEndDate DATE NOT NULL,
    actualStartDate DATE NULL,
    actualEndDate DATE NULL,
    totalBudget DECIMAL(14,2) NOT NULL CHECK (totalBudget > 0),
    executiveProducerID INT NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL,
    CONSTRAINT chk_project_dates CHECK (plannedEndDate > plannedStartDate)
);
GO

CREATE TABLE ProjectPlatform (
    projectPlatformID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    platformID INT NOT NULL,
    priority NVARCHAR(20) NOT NULL CHECK (priority IN ('Primary', 'Secondary', 'Future')),
    targetReleaseDate DATE NULL,
    actualReleaseDate DATE NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (projectID, platformID)
);
GO

CREATE TABLE Milestone (
    milestoneID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    milestoneName NVARCHAR(100) NOT NULL,
    milestoneType NVARCHAR(40) NOT NULL CHECK (milestoneType IN ('Kickoff', 'VerticalSlice', 'PreAlpha', 'Alpha', 'Beta', 'GoldMaster', 'Launch', 'PostLaunch')),
    plannedDate DATE NOT NULL,
    actualDate DATE NULL,
    milestoneStatus NVARCHAR(30) NOT NULL CHECK (milestoneStatus IN ('Planned', 'InProgress', 'Completed', 'Missed', 'Cancelled')) DEFAULT 'Planned',
    requiresPublisherApproval BIT NOT NULL DEFAULT 0,
    publisherApprovedDate DATE NULL,
    publisherApprovedBy NVARCHAR(120) NULL,
    description NVARCHAR(1000) NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

CREATE TABLE Feature (
    featureID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    featureName NVARCHAR(150) NOT NULL,
    featureCategory NVARCHAR(60) NOT NULL CHECK (featureCategory IN ('Gameplay', 'Graphics', 'Audio', 'UI', 'Network', 'AI', 'Physics', 'Animation', 'Tools')),
    assignedMilestoneID INT NULL,
    featureStatus NVARCHAR(30) NOT NULL CHECK (featureStatus IN ('Planned', 'InProgress', 'Review', 'Complete', 'Deferred', 'Cancelled')) DEFAULT 'Planned',
    priority NVARCHAR(20) NOT NULL CHECK (priority IN ('Critical', 'High', 'Medium', 'Low')),
    estimatedEffortHours DECIMAL(10,2) NOT NULL CHECK (estimatedEffortHours >= 0),
    actualEffortHours DECIMAL(10,2) NULL CHECK (actualEffortHours >= 0),
    completionPercentage DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (completionPercentage BETWEEN 0 AND 100),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

CREATE TABLE FeaturePlatform (
    featurePlatformID INT IDENTITY(1,1) PRIMARY KEY,
    featureID INT NOT NULL,
    platformID INT NOT NULL,
    platformStatus NVARCHAR(30) NOT NULL CHECK (platformStatus IN ('NotStarted', 'InProgress', 'Testing', 'Complete', 'Blocked')) DEFAULT 'NotStarted',
    platformSpecificNotes NVARCHAR(1000) NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (featureID, platformID)
);
GO

CREATE TABLE Task (
    taskID INT IDENTITY(1,1) PRIMARY KEY,
    featureID INT NULL,
    projectID INT NOT NULL,
    taskName NVARCHAR(200) NOT NULL,
    taskDescription NVARCHAR(2000) NULL,
    taskType NVARCHAR(40) NOT NULL CHECK (taskType IN ('Development', 'Art', 'Design', 'Audio', 'QA', 'Documentation', 'Research')),
    assignedToEmployeeID INT NULL,
    assignedDisciplineID INT NULL,
    taskStatus NVARCHAR(30) NOT NULL CHECK (taskStatus IN ('NotStarted', 'InProgress', 'Blocked', 'Review', 'Complete', 'Cancelled')) DEFAULT 'NotStarted',
    priority NVARCHAR(20) NOT NULL CHECK (priority IN ('Critical', 'High', 'Medium', 'Low')),
    estimatedHours DECIMAL(10,2) NOT NULL CHECK (estimatedHours >= 0),
    actualHours DECIMAL(10,2) NULL CHECK (actualHours >= 0),
    plannedStartDate DATE NULL,
    plannedEndDate DATE NULL,
    actualStartDate DATE NULL,
    actualEndDate DATE NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

-- ============================================================================
-- Resource & Time Tracking
-- ============================================================================

CREATE TABLE ProjectAssignment (
    assignmentID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    employeeID INT NOT NULL,
    assignmentRole NVARCHAR(100) NOT NULL,
    allocationPercentage DECIMAL(5,2) NOT NULL CHECK (allocationPercentage BETWEEN 0 AND 100),
    startDate DATE NOT NULL,
    endDate DATE NULL,
    isActive BIT NOT NULL DEFAULT 1,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL,
    CONSTRAINT chk_assignment_dates CHECK (endDate IS NULL OR endDate >= startDate)
);
GO

CREATE TABLE TimeEntry (
    timeEntryID INT IDENTITY(1,1) PRIMARY KEY,
    employeeID INT NOT NULL,
    projectID INT NOT NULL,
    taskID INT NULL,
    entryDate DATE NOT NULL,
    hoursWorked DECIMAL(5,2) NOT NULL CHECK (hoursWorked > 0 AND hoursWorked <= 24),
    entryDescription NVARCHAR(500) NULL,
    isOvertime BIT NOT NULL DEFAULT 0,
    approvedByEmployeeID INT NULL,
    approvedAt DATETIME2(3) NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

-- ============================================================================
-- Budget & Financial Tracking
-- ============================================================================

CREATE TABLE BudgetCategory (
    budgetCategoryID INT IDENTITY(1,1) PRIMARY KEY,
    categoryName NVARCHAR(80) NOT NULL UNIQUE,
    categoryType NVARCHAR(40) NOT NULL CHECK (categoryType IN ('Personnel', 'Technology', 'Marketing', 'Outsourcing', 'Infrastructure', 'Licensing', 'Miscellaneous')),
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE Budget (
    budgetID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    budgetCategoryID INT NOT NULL,
    budgetPhase NVARCHAR(40) NOT NULL CHECK (budgetPhase IN ('PreProduction', 'Production', 'Alpha', 'Beta', 'PostLaunch')),
    plannedAmount DECIMAL(12,2) NOT NULL CHECK (plannedAmount >= 0),
    actualSpent DECIMAL(12,2) NOT NULL DEFAULT 0 CHECK (actualSpent >= 0),
    fiscalYear INT NOT NULL,
    fiscalQuarter INT NOT NULL CHECK (fiscalQuarter BETWEEN 1 AND 4),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

-- ============================================================================
-- Risk & Issue Management
-- ============================================================================

CREATE TABLE Risk (
    riskID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    featureID INT NULL,
    riskTitle NVARCHAR(200) NOT NULL,
    riskDescription NVARCHAR(2000) NOT NULL,
    riskCategory NVARCHAR(50) NOT NULL CHECK (riskCategory IN ('Technical', 'Resource', 'Schedule', 'Budget', 'Quality', 'External', 'Creative')),
    probability NVARCHAR(20) NOT NULL CHECK (probability IN ('Low', 'Medium', 'High', 'Critical')),
    impact NVARCHAR(20) NOT NULL CHECK (impact IN ('Low', 'Medium', 'High', 'Critical')),
    riskStatus NVARCHAR(30) NOT NULL CHECK (riskStatus IN ('Identified', 'Analyzing', 'Mitigating', 'Monitoring', 'Closed', 'Realized')) DEFAULT 'Identified',
    mitigationPlan NVARCHAR(2000) NULL,
    ownerEmployeeID INT NULL,
    identifiedDate DATE NOT NULL,
    targetResolutionDate DATE NULL,
    closedDate DATE NULL,
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

-- ============================================================================
-- Asset Management
-- ============================================================================

CREATE TABLE AssetCategory (
    assetCategoryID INT IDENTITY(1,1) PRIMARY KEY,
    categoryName NVARCHAR(80) NOT NULL UNIQUE,
    categoryType NVARCHAR(40) NOT NULL CHECK (categoryType IN ('3DModel', 'Texture', 'Animation', 'Audio', 'Level', 'UI', 'VFX', 'Script')),
    requiresReview BIT NOT NULL DEFAULT 1,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE Asset (
    assetID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    featureID INT NULL,
    assetName NVARCHAR(150) NOT NULL,
    assetCategoryID INT NOT NULL,
    assetStatus NVARCHAR(30) NOT NULL CHECK (assetStatus IN ('Planned', 'InProgress', 'Review', 'Approved', 'Rejected', 'Final')) DEFAULT 'Planned',
    createdByEmployeeID INT NOT NULL,
    currentVersion INT NOT NULL DEFAULT 1,
    filePathReference NVARCHAR(500) NULL,
    fileSizeMB DECIMAL(10,2) NULL CHECK (fileSizeMB >= 0),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    updatedBy INT NULL,
    updatedAt DATETIME2(3) NULL
);
GO

CREATE TABLE AssetVersion (
    assetVersionID INT IDENTITY(1,1) PRIMARY KEY,
    assetID INT NOT NULL,
    versionNumber INT NOT NULL,
    submittedByEmployeeID INT NOT NULL,
    reviewedByEmployeeID INT NULL,
    versionStatus NVARCHAR(30) NOT NULL CHECK (versionStatus IN ('Submitted', 'InReview', 'Approved', 'Rejected')) DEFAULT 'Submitted',
    submittedAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    reviewedAt DATETIME2(3) NULL,
    reviewNotes NVARCHAR(2000) NULL,
    UNIQUE (assetID, versionNumber)
);
GO

-- ============================================================================
-- Stakeholder Management
-- ============================================================================

CREATE TABLE Stakeholder (
    stakeholderID INT IDENTITY(1,1) PRIMARY KEY,
    stakeholderName NVARCHAR(120) NOT NULL,
    organization NVARCHAR(150) NULL,
    email NVARCHAR(120) NOT NULL UNIQUE,
    phone NVARCHAR(30) NULL,
    stakeholderRole NVARCHAR(80) NOT NULL,
    stakeholderType NVARCHAR(40) NOT NULL CHECK (stakeholderType IN ('Internal', 'Publisher', 'Partner', 'Vendor', 'Consultant')),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME()
);
GO

CREATE TABLE ProjectStakeholder (
    projectStakeholderID INT IDENTITY(1,1) PRIMARY KEY,
    projectID INT NOT NULL,
    stakeholderID INT NOT NULL,
    influenceLevel NVARCHAR(20) NOT NULL CHECK (influenceLevel IN ('Low', 'Medium', 'High', 'Critical')),
    communicationFrequency NVARCHAR(30) NOT NULL CHECK (communicationFrequency IN ('Daily', 'Weekly', 'Biweekly', 'Monthly', 'Quarterly', 'AsNeeded')),
    createdBy INT NOT NULL,
    createdAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    UNIQUE (projectID, stakeholderID)
);
GO

-- ============================================================================
-- Audit Trail
-- ============================================================================

CREATE TABLE AuditLog (
    auditID BIGINT IDENTITY(1,1) PRIMARY KEY,
    tableName NVARCHAR(100) NOT NULL,
    recordID INT NOT NULL,
    actionType NVARCHAR(20) NOT NULL CHECK (actionType IN ('INSERT', 'UPDATE', 'DELETE', 'STATUS_CHANGE')),
    oldValue NVARCHAR(MAX) NULL,
    newValue NVARCHAR(MAX) NULL,
    changedByEmployeeID INT NOT NULL,
    changedAt DATETIME2(3) NOT NULL DEFAULT SYSDATETIME(),
    changeReason NVARCHAR(500) NULL
);
GO

PRINT 'All tables created successfully';
GO
