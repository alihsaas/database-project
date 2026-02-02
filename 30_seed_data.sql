
USE GameProjectsPMO;
GO

-- ============================================================================
-- Insert Departments
-- ============================================================================

SET IDENTITY_INSERT Department ON;
INSERT INTO Department (departmentID, departmentName, departmentType, budgetAllocated, createdBy, createdAt)
VALUES
(1, 'Programming', 'Programming', 2500000.00, 1, '2024-01-15'),
(2, 'Art & Animation', 'Art', 1800000.00, 1, '2024-01-15'),
(3, 'Game Design', 'Design', 1200000.00, 1, '2024-01-15'),
(4, 'Audio & Sound', 'Audio', 800000.00, 1, '2024-01-15'),
(5, 'Quality Assurance', 'QA', 600000.00, 1, '2024-01-15'),
(6, 'Production', 'Production', 900000.00, 1, '2024-01-15'),
(7, 'Executive', 'Executive', 0, 1, '2024-01-15');
SET IDENTITY_INSERT Department OFF;
GO

-- ============================================================================
-- Insert Disciplines
-- ============================================================================

SET IDENTITY_INSERT Discipline ON;
INSERT INTO Discipline (disciplineID, disciplineName, departmentID, description, createdBy)
VALUES
(1, 'Gameplay Programming', 1, 'Core gameplay systems and mechanics', 1),
(2, 'Engine Programming', 1, 'Engine architecture and optimization', 1),
(3, 'Graphics Programming', 1, 'Rendering and visual effects', 1),
(4, 'AI Programming', 1, 'NPC behavior and pathfinding', 1),
(5, 'Character Artist', 2, 'Character modeling and texturing', 1),
(6, 'Environment Artist', 2, 'Level art and world building', 1),
(7, 'Technical Artist', 2, 'Shaders, materials, pipeline tools', 1),
(8, 'Animator', 2, 'Character and object animation', 1),
(9, 'Level Designer', 3, 'Level layout and gameplay flow', 1),
(10, 'Systems Designer', 3, 'Game systems and balance', 1),
(11, 'Combat Designer', 3, 'Combat mechanics and feel', 1),
(12, 'Sound Designer', 4, 'Sound effects and implementation', 1),
(13, 'Composer', 4, 'Music composition', 1),
(14, 'QA Tester', 5, 'Testing and bug reporting', 1),
(15, 'QA Automation', 5, 'Automated testing frameworks', 1);
SET IDENTITY_INSERT Discipline OFF;
GO

-- ============================================================================
-- Insert Employees
-- ============================================================================

SET IDENTITY_INSERT Employee ON;
INSERT INTO Employee (employeeID, firstName, lastName, email, departmentID, employeeRole, hourlyRate, hireDate, isActive, createdBy)
VALUES
-- Executive
(1, 'Sarah', 'Chen', 'sarah.chen@studio.com', 7, 'Executive', 150.00, '2020-01-10', 1, 1),
(2, 'Marcus', 'Rodriguez', 'marcus.rodriguez@studio.com', 7, 'Executive', 140.00, '2020-02-15', 1, 1),
-- Production
(3, 'Emily', 'Thompson', 'emily.thompson@studio.com', 6, 'Director', 120.00, '2020-03-20', 1, 1),
(4, 'James', 'Wilson', 'james.wilson@studio.com', 6, 'Lead', 95.00, '2021-01-05', 1, 1),
(5, 'Lisa', 'Martinez', 'lisa.martinez@studio.com', 6, 'Senior', 85.00, '2021-06-10', 1, 1),
-- Programming
(6, 'David', 'Kim', 'david.kim@studio.com', 1, 'Director', 130.00, '2020-04-01', 1, 1),
(7, 'Rachel', 'Brown', 'rachel.brown@studio.com', 1, 'Lead', 110.00, '2020-08-15', 1, 1),
(8, 'Alex', 'Johnson', 'alex.johnson@studio.com', 1, 'Senior', 95.00, '2021-02-20', 1, 1),
(9, 'Chris', 'Lee', 'chris.lee@studio.com', 1, 'Senior', 95.00, '2021-03-10', 1, 1),
(10, 'Maya', 'Patel', 'maya.patel@studio.com', 1, 'Mid', 75.00, '2022-01-15', 1, 1),
(11, 'Tom', 'Davis', 'tom.davis@studio.com', 1, 'Mid', 75.00, '2022-05-20', 1, 1),
(12, 'Sophie', 'Anderson', 'sophie.anderson@studio.com', 1, 'Junior', 55.00, '2023-01-10', 1, 1),
-- Art
(13, 'Nina', 'Zhang', 'nina.zhang@studio.com', 2, 'Director', 125.00, '2020-05-15', 1, 1),
(14, 'Oscar', 'Hernandez', 'oscar.hernandez@studio.com', 2, 'Lead', 105.00, '2020-09-01', 1, 1),
(15, 'Zara', 'Williams', 'zara.williams@studio.com', 2, 'Senior', 90.00, '2021-04-12', 1, 1),
(16, 'Ethan', 'Moore', 'ethan.moore@studio.com', 2, 'Senior', 90.00, '2021-07-18', 1, 1),
(17, 'Ava', 'Taylor', 'ava.taylor@studio.com', 2, 'Mid', 70.00, '2022-02-25', 1, 1),
(18, 'Noah', 'Garcia', 'noah.garcia@studio.com', 2, 'Mid', 70.00, '2022-06-15', 1, 1),
-- Design
(19, 'Isabella', 'White', 'isabella.white@studio.com', 3, 'Director', 115.00, '2020-06-01', 1, 1),
(20, 'Liam', 'Harris', 'liam.harris@studio.com', 3, 'Lead', 100.00, '2020-10-20', 1, 1),
(21, 'Emma', 'Martin', 'emma.martin@studio.com', 3, 'Senior', 85.00, '2021-05-15', 1, 1),
(22, 'Oliver', 'Jackson', 'oliver.jackson@studio.com', 3, 'Mid', 68.00, '2022-03-10', 1, 1),
-- Audio
(23, 'Sophia', 'Lewis', 'sophia.lewis@studio.com', 4, 'Lead', 95.00, '2020-11-01', 1, 1),
(24, 'Mason', 'Walker', 'mason.walker@studio.com', 4, 'Senior', 80.00, '2021-08-20', 1, 1),
(25, 'Mia', 'Hall', 'mia.hall@studio.com', 4, 'Mid', 65.00, '2022-04-05', 1, 1),
-- QA
(26, 'Lucas', 'Allen', 'lucas.allen@studio.com', 5, 'Lead', 85.00, '2021-01-10', 1, 1),
(27, 'Amelia', 'Young', 'amelia.young@studio.com', 5, 'Senior', 72.00, '2021-09-15', 1, 1),
(28, 'Benjamin', 'King', 'benjamin.king@studio.com', 5, 'Mid', 58.00, '2022-07-20', 1, 1),
(29, 'Charlotte', 'Wright', 'charlotte.wright@studio.com', 5, 'Mid', 58.00, '2022-11-10', 1, 1),
(30, 'Henry', 'Lopez', 'henry.lopez@studio.com', 5, 'Junior', 45.00, '2023-02-15', 1, 1);
SET IDENTITY_INSERT Employee OFF;
GO

-- Update department managers
UPDATE Department SET managerEmployeeID = 6, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 1;
UPDATE Department SET managerEmployeeID = 13, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 2;
UPDATE Department SET managerEmployeeID = 19, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 3;
UPDATE Department SET managerEmployeeID = 23, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 4;
UPDATE Department SET managerEmployeeID = 26, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 5;
UPDATE Department SET managerEmployeeID = 3, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 6;
UPDATE Department SET managerEmployeeID = 1, updatedBy = 1, updatedAt = SYSDATETIME() WHERE departmentID = 7;
GO

-- ============================================================================
-- Insert Employee Skills
-- ============================================================================

INSERT INTO EmployeeSkill (employeeID, disciplineID, proficiencyLevel, yearsExperience, createdBy)
VALUES
(7, 1, 'Expert', 8.0, 1),
(7, 4, 'Advanced', 5.0, 1),
(8, 1, 'Expert', 6.0, 1),
(8, 2, 'Advanced', 4.0, 1),
(9, 3, 'Expert', 7.0, 1),
(10, 1, 'Advanced', 3.5, 1),
(11, 4, 'Advanced', 4.0, 1),
(12, 1, 'Intermediate', 1.5, 1),
(14, 5, 'Expert', 9.0, 1),
(15, 5, 'Expert', 5.5, 1),
(15, 7, 'Advanced', 4.0, 1),
(16, 6, 'Expert', 6.0, 1),
(17, 8, 'Advanced', 3.0, 1),
(18, 6, 'Advanced', 2.5, 1),
(20, 9, 'Expert', 7.5, 1),
(20, 11, 'Advanced', 5.0, 1),
(21, 10, 'Expert', 6.0, 1),
(22, 9, 'Advanced', 3.0, 1),
(24, 12, 'Expert', 8.0, 1),
(25, 12, 'Advanced', 3.5, 1);
GO

-- ============================================================================
-- Insert Publishers
-- ============================================================================

SET IDENTITY_INSERT Publisher ON;
INSERT INTO Publisher (publisherID, publisherName, contactName, contactEmail, contractValue, createdBy)
VALUES
(1, 'MegaPublish Interactive', 'Jennifer Stone', 'jennifer.stone@megapublish.com', 15000000.00, 1),
(2, 'Global Gaming Corp', 'Robert Chang', 'robert.chang@globalgaming.com', 8500000.00, 1);
SET IDENTITY_INSERT Publisher OFF;
GO

-- ============================================================================
-- Insert Platforms
-- ============================================================================

SET IDENTITY_INSERT Platform ON;
INSERT INTO Platform (platformID, platformName, manufacturer, releaseDate, isActive)
VALUES
(1, 'PlayStation 5', 'Sony', '2020-11-12', 1),
(2, 'Xbox Series X|S', 'Microsoft', '2020-11-10', 1),
(3, 'PC (Steam)', 'Valve', NULL, 1),
(4, 'Nintendo Switch', 'Nintendo', '2017-03-03', 1),
(5, 'PC (Epic Games)', 'Epic Games', NULL, 1);
SET IDENTITY_INSERT Platform OFF;
GO

-- ============================================================================
-- Insert Projects
-- ============================================================================

SET IDENTITY_INSERT Project ON;
INSERT INTO Project (projectID, projectName, projectCode, publisherID, projectStatus, projectType, plannedStartDate, plannedEndDate, actualStartDate, totalBudget, executiveProducerID, createdBy)
VALUES
(1, 'Shadowfall Chronicles', 'SFC-001', 1, 'Production', 'AAA', '2023-06-01', '2025-11-30', '2023-06-01', 12000000.00, 3, 1),
(2, 'Velocity Racer X', 'VRX-002', 2, 'PreProduction', 'AA', '2024-09-01', '2026-03-31', '2024-09-01', 5500000.00, 4, 1),
(3, 'Mystic Realms DLC', 'MRD-003', NULL, 'Alpha', 'DLC', '2024-03-15', '2025-06-30', '2024-03-15', 1200000.00, 5, 1);
SET IDENTITY_INSERT Project OFF;
GO

-- ============================================================================
-- Insert Project Platforms
-- ============================================================================

INSERT INTO ProjectPlatform (projectID, platformID, priority, targetReleaseDate, createdBy)
VALUES
(1, 1, 'Primary', '2025-11-30', 1),
(1, 2, 'Primary', '2025-11-30', 1),
(1, 3, 'Primary', '2025-11-30', 1),
(2, 3, 'Primary', '2026-03-31', 1),
(2, 5, 'Secondary', '2026-03-31', 1),
(3, 1, 'Primary', '2025-06-30', 1),
(3, 2, 'Primary', '2025-06-30', 1);
GO

-- ============================================================================
-- Insert Milestones
-- ============================================================================

SET IDENTITY_INSERT Milestone ON;
INSERT INTO Milestone (milestoneID, projectID, milestoneName, milestoneType, plannedDate, milestoneStatus, requiresPublisherApproval, description, createdBy)
VALUES
(1, 1, 'Project Kickoff', 'Kickoff', '2023-06-01', 'Completed', 0, 'Initial team assembly and planning', 1),
(2, 1, 'Vertical Slice', 'VerticalSlice', '2023-12-15', 'Completed', 1, 'Playable demo of core gameplay loop', 1),
(3, 1, 'Alpha Milestone', 'Alpha', '2024-09-30', 'Completed', 1, 'Feature complete, all systems functional', 1),
(4, 1, 'Beta Milestone', 'Beta', '2025-06-30', 'InProgress', 1, 'Content complete, polish and optimization', 1),
(5, 1, 'Gold Master', 'GoldMaster', '2025-10-31', 'Planned', 1, 'Final build ready for manufacturing', 1),
(6, 2, 'Pre-Production Kickoff', 'Kickoff', '2024-09-01', 'Completed', 0, 'Concept and prototype phase', 1),
(7, 2, 'Prototype Complete', 'VerticalSlice', '2025-02-28', 'InProgress', 1, 'Core racing mechanics proven', 1),
(8, 3, 'DLC Planning', 'Kickoff', '2024-03-15', 'Completed', 0, 'Scope and design approved', 1),
(9, 3, 'Alpha', 'Alpha', '2025-02-28', 'Completed', 0, 'New content integrated', 1),
(10, 3, 'Beta', 'Beta', '2025-05-15', 'InProgress', 0, 'Final testing and balancing', 1);
SET IDENTITY_INSERT Milestone OFF;
GO

-- ============================================================================
-- Insert Budget Categories
-- ============================================================================

SET IDENTITY_INSERT BudgetCategory ON;
INSERT INTO BudgetCategory (budgetCategoryID, categoryName, categoryType)
VALUES
(1, 'Salaries & Wages', 'Personnel'),
(2, 'Hardware & Software', 'Technology'),
(3, 'Outsourcing - Art', 'Outsourcing'),
(4, 'Outsourcing - Audio', 'Outsourcing'),
(5, 'Marketing & PR', 'Marketing'),
(6, 'Office & Infrastructure', 'Infrastructure'),
(7, 'Middleware Licensing', 'Licensing'),
(8, 'Miscellaneous', 'Miscellaneous');
SET IDENTITY_INSERT BudgetCategory OFF;
GO

-- ============================================================================
-- Insert Budgets
-- ============================================================================

INSERT INTO Budget (projectID, budgetCategoryID, budgetPhase, plannedAmount, actualSpent, fiscalYear, fiscalQuarter, createdBy)
VALUES
-- Shadowfall Chronicles (Project 1)
(1, 1, 'Production', 4500000.00, 3200000.00, 2024, 4, 1),
(1, 2, 'Production', 800000.00, 650000.00, 2024, 4, 1),
(1, 3, 'Production', 1200000.00, 980000.00, 2024, 4, 1),
(1, 7, 'Production', 500000.00, 500000.00, 2024, 3, 1),
(1, 1, 'Beta', 2800000.00, 850000.00, 2025, 2, 1),
(1, 5, 'Beta', 1500000.00, 200000.00, 2025, 3, 1),
-- Velocity Racer X (Project 2)
(2, 1, 'PreProduction', 1800000.00, 520000.00, 2024, 4, 1),
(2, 2, 'PreProduction', 400000.00, 180000.00, 2024, 4, 1),
(2, 7, 'PreProduction', 250000.00, 250000.00, 2024, 3, 1),
-- Mystic Realms DLC (Project 3)
(3, 1, 'Alpha', 650000.00, 580000.00, 2024, 4, 1),
(3, 3, 'Alpha', 200000.00, 150000.00, 2024, 3, 1);
GO

-- ============================================================================
-- Insert Features
-- ============================================================================

SET IDENTITY_INSERT Feature ON;
INSERT INTO Feature (featureID, projectID, featureName, featureCategory, assignedMilestoneID, featureStatus, priority, estimatedEffortHours, actualEffortHours, completionPercentage, createdBy)
VALUES
-- Shadowfall Chronicles
(1, 1, 'Third-Person Camera System', 'Gameplay', 3, 'Complete', 'Critical', 480, 520, 100.00, 1),
(2, 1, 'Combat System - Melee', 'Gameplay', 3, 'Complete', 'Critical', 800, 850, 100.00, 1),
(3, 1, 'Combat System - Ranged', 'Gameplay', 4, 'InProgress', 'Critical', 650, 480, 75.00, 1),
(4, 1, 'Character Progression & Skills', 'Gameplay', 4, 'InProgress', 'High', 720, 580, 80.00, 1),
(5, 1, 'Real-Time Lighting System', 'Graphics', 3, 'Complete', 'High', 600, 640, 100.00, 1),
(6, 1, 'Dynamic Weather System', 'Graphics', 4, 'Review', 'Medium', 450, 430, 95.00, 1),
(7, 1, 'Enemy AI - Basic Behaviors', 'AI', 3, 'Complete', 'Critical', 720, 760, 100.00, 1),
(8, 1, 'Enemy AI - Advanced Tactics', 'AI', 4, 'InProgress', 'High', 540, 380, 70.00, 1),
(9, 1, 'Main Menu & UI Framework', 'UI', 3, 'Complete', 'Critical', 320, 340, 100.00, 1),
(10, 1, 'In-Game HUD', 'UI', 4, 'InProgress', 'High', 280, 210, 75.00, 1),
(11, 1, 'Orchestral Music Score', 'Audio', 4, 'InProgress', 'High', 600, 450, 75.00, 1),
(12, 1, 'Sound Effects Library', 'Audio', 3, 'Complete', 'High', 480, 490, 100.00, 1),
(13, 1, 'Multiplayer Networking Foundation', 'Network', 5, 'Planned', 'Medium', 1200, 0, 0.00, 1),
-- Velocity Racer X
(14, 2, 'Vehicle Physics System', 'Physics', 7, 'InProgress', 'Critical', 800, 520, 65.00, 1),
(15, 2, 'Track Editor Tool', 'Tools', 7, 'InProgress', 'High', 600, 380, 63.00, 1),
(16, 2, 'Arcade Racing AI', 'AI', 7, 'Planned', 'Critical', 700, 0, 0.00, 1),
-- Mystic Realms DLC
(17, 3, 'New Character Class - Necromancer', 'Gameplay', 10, 'InProgress', 'Critical', 400, 320, 80.00, 1),
(18, 3, 'New Zone - Shadowlands', 'Gameplay', 10, 'InProgress', 'Critical', 600, 520, 87.00, 1),
(19, 3, 'New Boss Encounters (3)', 'Gameplay', 10, 'Review', 'High', 480, 460, 96.00, 1),
(20, 3, 'Additional Story Quests', 'Design', 10, 'InProgress', 'High', 320, 250, 78.00, 1);
SET IDENTITY_INSERT Feature OFF;
GO

-- ============================================================================
-- Insert Tasks
-- ============================================================================

SET IDENTITY_INSERT Task ON;
INSERT INTO Task (taskID, featureID, projectID, taskName, taskDescription, taskType, assignedToEmployeeID, assignedDisciplineID, taskStatus, priority, estimatedHours, actualHours, plannedStartDate, plannedEndDate, createdBy)
VALUES
(1, 2, 1, 'Implement Combo System', 'Create base combo attack system with timing windows', 'Development', 8, 1, 'Complete', 'Critical', 120, 135, '2024-01-15', '2024-02-15', 1),
(2, 2, 1, 'Melee Weapon Assets', 'Model and texture 12 melee weapons', 'Art', 15, 5, 'Complete', 'High', 180, 175, '2024-01-20', '2024-03-10', 1),
(3, 3, 1, 'Projectile Physics', 'Implement arrow/magic projectile physics', 'Development', 10, 1, 'InProgress', 'Critical', 80, 58, '2024-11-01', '2024-12-15', 1),
(4, 4, 1, 'Skill Tree UI', 'Design and implement skill tree interface', 'Development', 11, 1, 'InProgress', 'High', 60, 42, '2024-10-15', '2024-11-30', 1),
(5, 4, 1, 'Balance 30 Skills', 'Tune skill costs and effects', 'Design', 21, 10, 'InProgress', 'High', 120, 95, '2024-11-01', '2025-01-15', 1),
(6, 5, 1, 'Global Illumination', 'Implement GI solution for dynamic lighting', 'Development', 9, 3, 'Complete', 'High', 200, 220, '2024-02-01', '2024-04-30', 1),
(7, 8, 1, 'Advanced Cover System', 'AI uses cover and flanking tactics', 'Development', 11, 4, 'InProgress', 'High', 160, 110, '2024-09-15', '2024-12-30', 1),
(8, 10, 1, 'HUD Layout Design', 'Design HUD mockups for all game states', 'Design', 22, 9, 'Complete', 'High', 40, 38, '2024-08-01', '2024-08-31', 1),
(9, 11, 1, 'Compose Battle Theme', 'Create dynamic battle music system', 'Audio', 24, 12, 'InProgress', 'High', 80, 52, '2024-10-01', '2024-12-15', 1),
(10, 11, 1, 'Implement Audio Engine Integration', 'Integrate music with game events', 'Development', 10, 1, 'InProgress', 'Medium', 60, 38, '2024-11-15', '2025-01-10', 1),
(11, 14, 2, 'Vehicle Suspension Model', 'Realistic suspension physics', 'Development', 8, 1, 'InProgress', 'Critical', 100, 68, '2024-10-15', '2024-12-31', 1),
(12, 15, 2, 'Track Editor UI', 'Create track editor interface', 'Development', 12, 1, 'InProgress', 'High', 120, 75, '2024-11-01', '2025-01-31', 1),
(13, 17, 3, 'Necromancer Ability Design', 'Design 15 unique necromancer abilities', 'Design', 21, 10, 'Complete', 'Critical', 80, 82, '2024-04-01', '2024-05-15', 1),
(14, 17, 3, 'Necromancer Model & Animations', 'Create character model and animation set', 'Art', 17, 8, 'InProgress', 'Critical', 120, 95, '2024-05-20', '2024-12-31', 1),
(15, 18, 3, 'Shadowlands Environment Art', 'Create zone environment assets', 'Art', 16, 6, 'InProgress', 'Critical', 200, 175, '2024-06-01', '2025-02-28', 1);
SET IDENTITY_INSERT Task OFF;
GO

-- ============================================================================
-- Insert Project Assignments
-- ============================================================================

INSERT INTO ProjectAssignment (projectID, employeeID, assignmentRole, allocationPercentage, startDate, endDate, isActive, createdBy)
VALUES
-- Shadowfall Chronicles (Project 1)
(1, 3, 'Executive Producer', 30.00, '2023-06-01', NULL, 1, 1),
(1, 4, 'Lead Producer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 7, 'Lead Gameplay Programmer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 8, 'Senior Gameplay Programmer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 9, 'Senior Graphics Programmer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 10, 'Mid Programmer', 100.00, '2023-08-01', NULL, 1, 1),
(1, 11, 'Mid Programmer', 100.00, '2023-08-01', NULL, 1, 1),
(1, 14, 'Lead Character Artist', 100.00, '2023-06-01', NULL, 1, 1),
(1, 15, 'Senior Character Artist', 100.00, '2023-06-01', NULL, 1, 1),
(1, 16, 'Senior Environment Artist', 100.00, '2023-06-01', NULL, 1, 1),
(1, 17, 'Mid Animator', 100.00, '2023-09-01', NULL, 1, 1),
(1, 20, 'Lead Level Designer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 21, 'Senior Systems Designer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 24, 'Senior Sound Designer', 100.00, '2023-06-01', NULL, 1, 1),
(1, 27, 'Senior QA', 80.00, '2024-01-01', NULL, 1, 1),
(1, 28, 'Mid QA', 80.00, '2024-03-01', NULL, 1, 1),
-- Velocity Racer X (Project 2)
(2, 4, 'Executive Producer', 40.00, '2024-09-01', NULL, 1, 1),
(2, 5, 'Producer', 100.00, '2024-09-01', NULL, 1, 1),
(2, 8, 'Lead Programmer', 80.00, '2024-09-01', NULL, 1, 1),
(2, 12, 'Junior Programmer', 100.00, '2024-09-01', NULL, 1, 1),
(2, 18, 'Mid Artist', 100.00, '2024-09-01', NULL, 1, 1),
(2, 22, 'Mid Designer', 100.00, '2024-09-01', NULL, 1, 1),
-- Mystic Realms DLC (Project 3)
(3, 5, 'Producer', 60.00, '2024-03-15', NULL, 1, 1),
(3, 10, 'Programmer', 50.00, '2024-03-15', NULL, 1, 1),
(3, 17, 'Animator', 80.00, '2024-05-01', NULL, 1, 1),
(3, 16, 'Environment Artist', 60.00, '2024-06-01', NULL, 1, 1),
(3, 21, 'Systems Designer', 70.00, '2024-04-01', NULL, 1, 1),
(3, 29, 'QA Tester', 100.00, '2024-08-01', NULL, 1, 1);
GO

-- ============================================================================
-- Insert Time Entries
-- ============================================================================

INSERT INTO TimeEntry (employeeID, projectID, taskID, entryDate, hoursWorked, entryDescription, isOvertime, approvedByEmployeeID, approvedAt, createdBy)
VALUES
(8, 1, 1, '2024-12-02', 8.0, 'Combat system refinement', 0, 7, '2024-12-03 09:00:00', 8),
(8, 1, 1, '2024-12-03', 8.5, 'Bug fixing in combo transitions', 0, 7, '2024-12-04 09:00:00', 8),
(8, 1, 1, '2024-12-04', 9.0, 'Final polish and code review', 1, 7, '2024-12-05 09:00:00', 8),
(10, 1, 3, '2024-12-02', 8.0, 'Projectile collision detection', 0, 7, '2024-12-03 09:00:00', 10),
(10, 1, 3, '2024-12-03', 7.5, 'Trajectory calculation', 0, 7, '2024-12-04 09:00:00', 10),
(10, 1, 10, '2024-12-04', 6.0, 'Audio middleware integration', 0, 7, '2024-12-05 09:00:00', 10),
(11, 1, 4, '2024-12-02', 8.0, 'Skill tree data structures', 0, 7, '2024-12-03 09:00:00', 11),
(11, 1, 7, '2024-12-03', 8.0, 'AI cover system logic', 0, 7, '2024-12-04 09:00:00', 11),
(11, 1, 7, '2024-12-04', 10.0, 'AI pathfinding optimization', 1, 7, '2024-12-05 09:00:00', 11),
(15, 1, 2, '2024-12-02', 8.0, 'Sword asset texturing', 0, 14, '2024-12-03 09:00:00', 15),
(15, 1, 2, '2024-12-03', 8.0, 'Weapon LOD optimization', 0, 14, '2024-12-04 09:00:00', 15),
(21, 1, 5, '2024-12-02', 8.0, 'Skill balancing spreadsheet updates', 0, 20, '2024-12-03 09:00:00', 21),
(21, 1, 5, '2024-12-03', 7.0, 'Playtesting skill combinations', 0, 20, '2024-12-04 09:00:00', 21),
(24, 1, 9, '2024-12-02', 8.0, 'Battle music composition', 0, 23, '2024-12-03 09:00:00', 24),
(24, 1, 9, '2024-12-03', 9.0, 'Music implementation and mixing', 1, 23, '2024-12-04 09:00:00', 24),
(8, 2, 11, '2024-12-02', 6.5, 'Vehicle physics tuning', 0, 7, '2024-12-03 09:00:00', 8),
(8, 2, 11, '2024-12-03', 7.0, 'Suspension model implementation', 0, 7, '2024-12-04 09:00:00', 8),
(12, 2, 12, '2024-12-02', 8.0, 'Track editor UI wireframes', 0, 8, '2024-12-03 09:00:00', 12),
(17, 3, 14, '2024-12-02', 6.5, 'Necromancer animation rigging', 0, 14, '2024-12-03 09:00:00', 17),
(16, 3, 15, '2024-12-03', 8.0, 'Shadowlands texture work', 0, 14, '2024-12-04 09:00:00', 16);
GO

-- ============================================================================
-- Insert Risks
-- ============================================================================

SET IDENTITY_INSERT Risk ON;
INSERT INTO Risk (riskID, projectID, featureID, riskTitle, riskDescription, riskCategory, probability, impact, riskStatus, mitigationPlan, ownerEmployeeID, identifiedDate, targetResolutionDate, createdBy)
VALUES
(1, 1, 3, 'Ranged Combat Performance Issues', 'Large number of active projectiles causing frame rate drops on consoles', 'Technical', 'High', 'Critical', 'Mitigating', 'Implement object pooling and LOD system for projectiles', 9, '2024-11-15', '2025-01-15', 1),
(2, 1, 8, 'AI Complexity Exceeds Budget', 'Advanced AI behaviors taking 30% longer than estimated', 'Schedule', 'High', 'High', 'Mitigating', 'Cut non-critical AI features, outsource basic behaviors', 11, '2024-10-20', '2024-12-31', 1),
(3, 1, 13, 'Multiplayer Networking Scope Creep', 'Stakeholder requesting features beyond original scope', 'External', 'Medium', 'High', 'Analyzing', 'Document change request process, schedule review with publisher', 4, '2024-12-01', '2025-01-31', 1),
(4, 1, NULL, 'Key Programmer Departure Risk', 'Senior graphics programmer considering external offer', 'Resource', 'Medium', 'Critical', 'Monitoring', 'Retention package proposed, knowledge transfer plan in place', 6, '2024-11-28', '2025-01-10', 1),
(5, 2, 14, 'Vehicle Physics Not Meeting Quality Bar', 'Physics feel is not arcade enough per creative direction', 'Quality', 'High', 'Critical', 'Analyzing', 'External consultant engagement, additional prototyping sprint', 5, '2024-11-25', '2025-02-15', 1),
(6, 2, NULL, 'Small Team Capacity Constraint', 'Only 6 team members for AA scope project', 'Resource', 'Critical', 'High', 'Identified', 'Requesting 3 additional hires or extending timeline by 3 months', 5, '2024-10-15', '2024-12-31', 1),
(7, 3, 19, 'Boss Encounter Balance Issues', 'Difficulty spike too high in testing feedback', 'Quality', 'Medium', 'Medium', 'Mitigating', 'Additional playtesting sessions scheduled, difficulty options added', 21, '2024-11-10', '2025-01-30', 1);
SET IDENTITY_INSERT Risk OFF;
GO

-- ============================================================================
-- Insert Asset Categories
-- ============================================================================

SET IDENTITY_INSERT AssetCategory ON;
INSERT INTO AssetCategory (assetCategoryID, categoryName, categoryType, requiresReview)
VALUES
(1, 'Character Model', '3DModel', 1),
(2, 'Environment Prop', '3DModel', 1),
(3, 'Texture - Diffuse', 'Texture', 1),
(4, 'Texture - Normal', 'Texture', 1),
(5, 'Character Animation', 'Animation', 1),
(6, 'Level Geometry', 'Level', 1),
(7, 'Sound Effect', 'Audio', 1),
(8, 'Music Track', 'Audio', 1),
(9, 'UI Element', 'UI', 1),
(10, 'Visual Effect', 'VFX', 1);
SET IDENTITY_INSERT AssetCategory OFF;
GO

-- ============================================================================
-- Insert Assets
-- ============================================================================

SET IDENTITY_INSERT Asset ON;
INSERT INTO Asset (assetID, projectID, featureID, assetName, assetCategoryID, assetStatus, createdByEmployeeID, currentVersion, fileSizeMB, createdBy)
VALUES
(1, 1, 2, 'Longsword_Tier1', 1, 'Approved', 15, 3, 12.5, 1),
(2, 1, 2, 'Battleaxe_Tier2', 1, 'Final', 15, 2, 15.8, 1),
(3, 1, 8, 'Enemy_Grunt_Model', 1, 'Approved', 15, 4, 18.3, 1),
(4, 1, 5, 'Castle_Interior_Pillar', 2, 'Final', 16, 2, 8.7, 1),
(5, 1, 11, 'Battle_Theme_Main', 8, 'Review', 24, 2, 35.2, 1),
(6, 1, 12, 'SFX_Sword_Swing_01', 7, 'Approved', 24, 1, 0.8, 1),
(7, 3, 17, 'Necromancer_Base_Model', 1, 'InProgress', 17, 2, 22.4, 1),
(8, 3, 18, 'Shadowlands_Terrain_Texture_Set', 3, 'Review', 16, 3, 145.6, 1),
(9, 3, 19, 'Boss_Lich_Model', 1, 'Approved', 15, 5, 28.9, 1),
(10, 2, 14, 'RaceCar_Prototype_Model', 1, 'InProgress', 18, 1, 19.2, 1);
SET IDENTITY_INSERT Asset OFF;
GO

-- ============================================================================
-- Insert Asset Versions
-- ============================================================================

INSERT INTO AssetVersion (assetID, versionNumber, submittedByEmployeeID, reviewedByEmployeeID, versionStatus, submittedAt, reviewedAt, reviewNotes)
VALUES
(1, 1, 15, 14, 'Rejected', '2024-08-10 14:30:00', '2024-08-11 10:00:00', 'Poly count too high, reduce by 30%'),
(1, 2, 15, 14, 'Rejected', '2024-08-15 16:00:00', '2024-08-16 11:00:00', 'Normal map seams visible, needs fixing'),
(1, 3, 15, 14, 'Approved', '2024-08-20 13:00:00', '2024-08-21 09:00:00', 'Looks great, approved for production'),
(2, 1, 15, 14, 'Approved', '2024-09-05 15:00:00', '2024-09-06 10:00:00', 'Good quality, minor texture adjustment requested'),
(2, 2, 15, 14, 'Approved', '2024-09-08 14:00:00', '2024-09-08 16:30:00', 'Perfect, moving to final'),
(3, 1, 15, 14, 'Rejected', '2024-07-20 11:00:00', '2024-07-21 09:00:00', 'Silhouette unclear, needs stronger read'),
(3, 2, 15, 14, 'Rejected', '2024-07-28 14:00:00', '2024-07-29 10:00:00', 'Better, but rigging has issues'),
(3, 3, 15, 14, 'Approved', '2024-08-05 13:00:00', '2024-08-06 09:00:00', 'Rigging fixed, good to go'),
(3, 4, 15, 14, 'Approved', '2024-08-12 15:00:00', '2024-08-12 17:00:00', 'LOD optimization applied, approved'),
(5, 1, 24, 23, 'Rejected', '2024-11-18 16:00:00', '2024-11-19 11:00:00', 'Tempo too slow for combat intensity'),
(5, 2, 24, 23, 'InReview', '2024-11-28 14:00:00', NULL, NULL),
(7, 1, 17, 14, 'Rejected', '2024-10-15 14:00:00', '2024-10-16 10:00:00', 'Proportions off, hands too large'),
(7, 2, 17, 14, 'InReview', '2024-11-20 15:00:00', NULL, NULL),
(8, 1, 16, 14, 'Rejected', '2024-09-10 13:00:00', '2024-09-11 09:00:00', 'Tiling too obvious'),
(8, 2, 16, 14, 'Rejected', '2024-09-25 14:00:00', '2024-09-26 10:00:00', 'Better but color palette needs adjustment'),
(8, 3, 16, 14, 'InReview', '2024-10-20 16:00:00', NULL, NULL);
GO

-- ============================================================================
-- Insert Stakeholders
-- ============================================================================

SET IDENTITY_INSERT Stakeholder ON;
INSERT INTO Stakeholder (stakeholderID, stakeholderName, organization, email, phone, stakeholderRole, stakeholderType, createdBy)
VALUES
(1, 'Jennifer Stone', 'MegaPublish Interactive', 'jennifer.stone@megapublish.com', '+1-555-0101', 'Executive Producer', 'Publisher', 1),
(2, 'Michael Torres', 'MegaPublish Interactive', 'michael.torres@megapublish.com', '+1-555-0102', 'Marketing Director', 'Publisher', 1),
(3, 'Lisa Chang', 'MegaPublish Interactive', 'lisa.chang@megapublish.com', '+1-555-0103', 'QA Manager', 'Publisher', 1),
(4, 'David Nakamura', 'SoundWorks Studio', 'david@soundworksstudio.com', '+1-555-0201', 'Audio Director', 'Vendor', 1),
(5, 'Sarah Williams', 'PixelForge Outsourcing', 'sarah.williams@pixelforge.com', '+1-555-0301', 'Art Director', 'Vendor', 1),
(6, 'Robert Chen', 'Platform Certification', 'robert.chen@studio.com', '+1-555-0401', 'Certification Lead', 'Internal', 1);
SET IDENTITY_INSERT Stakeholder OFF;
GO

-- ============================================================================
-- Insert Project Stakeholders
-- ============================================================================

INSERT INTO ProjectStakeholder (projectID, stakeholderID, influenceLevel, communicationFrequency, createdBy)
VALUES
(1, 1, 'Critical', 'Weekly', 1),
(1, 2, 'High', 'Monthly', 1),
(1, 3, 'High', 'Biweekly', 1),
(1, 4, 'Medium', 'AsNeeded', 1),
(1, 5, 'Medium', 'Weekly', 1),
(1, 6, 'High', 'Monthly', 1),
(2, 1, 'High', 'Monthly', 1),
(2, 6, 'Medium', 'Quarterly', 1),
(3, 6, 'Low', 'AsNeeded', 1);
GO

PRINT 'All seed data inserted successfully';
GO