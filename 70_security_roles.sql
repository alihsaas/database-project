
USE GameProjectsPMO;
GO

-- ============================================================================
-- Create Database Roles
-- ============================================================================

-- Drop roles if they exist
IF DATABASE_PRINCIPAL_ID('PMO_Admin') IS NOT NULL DROP ROLE PMO_Admin;
IF DATABASE_PRINCIPAL_ID('Project_Manager') IS NOT NULL DROP ROLE Project_Manager;
IF DATABASE_PRINCIPAL_ID('Discipline_Lead') IS NOT NULL DROP ROLE Discipline_Lead;
IF DATABASE_PRINCIPAL_ID('Team_Member') IS NOT NULL DROP ROLE Team_Member;
IF DATABASE_PRINCIPAL_ID('Publisher_Viewer') IS NOT NULL DROP ROLE Publisher_Viewer;
IF DATABASE_PRINCIPAL_ID('Executive') IS NOT NULL DROP ROLE Executive;
GO

CREATE ROLE PMO_Admin;
CREATE ROLE Project_Manager;
CREATE ROLE Discipline_Lead;
CREATE ROLE Team_Member;
CREATE ROLE Publisher_Viewer;
CREATE ROLE Executive;
GO

-- ============================================================================
-- PMO_Admin: Full access to all tables and operations
-- ============================================================================

GRANT SELECT, INSERT, UPDATE, DELETE ON SCHEMA::dbo TO PMO_Admin;
GRANT EXECUTE ON SCHEMA::dbo TO PMO_Admin;
GO

-- ============================================================================
-- Executive: Read all, update budgets and high-level project data
-- ============================================================================

-- Read access to all tables
GRANT SELECT ON SCHEMA::dbo TO Executive;

-- Write access to strategic tables
GRANT INSERT, UPDATE ON Project TO Executive;
GRANT INSERT, UPDATE ON Budget TO Executive;
GRANT INSERT, UPDATE ON Milestone TO Executive;
GRANT INSERT, UPDATE ON Risk TO Executive;

-- Execute permissions
GRANT EXECUTE ON dbo.sp_UpdateProjectBudget TO Executive;
GRANT EXECUTE ON dbo.sp_LogProjectRisk TO Executive;
GRANT EXECUTE ON dbo.sp_CompleteMilestone TO Executive;
GO

-- ============================================================================
-- Project_Manager: Manage assigned projects, resources, risks
-- ============================================================================

-- Read access
GRANT SELECT ON Employee TO Project_Manager;
GRANT SELECT ON Department TO Project_Manager;
GRANT SELECT ON Discipline TO Project_Manager;
GRANT SELECT ON EmployeeSkill TO Project_Manager;
GRANT SELECT ON Project TO Project_Manager;
GRANT SELECT ON ProjectPlatform TO Project_Manager;
GRANT SELECT ON ProjectAssignment TO Project_Manager;
GRANT SELECT ON Milestone TO Project_Manager;
GRANT SELECT ON Feature TO Project_Manager;
GRANT SELECT ON FeaturePlatform TO Project_Manager;
GRANT SELECT ON Task TO Project_Manager;
GRANT SELECT ON TimeEntry TO Project_Manager;
GRANT SELECT ON Budget TO Project_Manager;
GRANT SELECT ON Risk TO Project_Manager;
GRANT SELECT ON Asset TO Project_Manager;
GRANT SELECT ON AssetVersion TO Project_Manager;
GRANT SELECT ON Stakeholder TO Project_Manager;
GRANT SELECT ON ProjectStakeholder TO Project_Manager;
GRANT SELECT ON Platform TO Project_Manager;
GRANT SELECT ON Publisher TO Project_Manager;
GRANT SELECT ON BudgetCategory TO Project_Manager;
GRANT SELECT ON AssetCategory TO Project_Manager;

-- Write access
GRANT INSERT, UPDATE ON ProjectAssignment TO Project_Manager;
GRANT INSERT, UPDATE ON Task TO Project_Manager;
GRANT INSERT, UPDATE ON Feature TO Project_Manager;
GRANT INSERT, UPDATE ON FeaturePlatform TO Project_Manager;
GRANT INSERT, UPDATE ON Risk TO Project_Manager;
GRANT INSERT, UPDATE ON Milestone TO Project_Manager;
GRANT INSERT, UPDATE, DELETE ON TimeEntry TO Project_Manager;

-- Execute permissions
GRANT EXECUTE ON dbo.sp_AssignResourceToProject TO Project_Manager;
GRANT EXECUTE ON dbo.sp_LogProjectRisk TO Project_Manager;
GRANT EXECUTE ON dbo.sp_UpdateFeatureStatus TO Project_Manager;
GRANT EXECUTE ON dbo.sp_LogTimeEntry TO Project_Manager;
GRANT EXECUTE ON dbo.sp_CompleteMilestone TO Project_Manager;

-- Function access
GRANT EXECUTE ON dbo.fn_CalculateProjectCompletion TO Project_Manager;
GRANT EXECUTE ON dbo.fn_GetEmployeeAvailability TO Project_Manager;
GRANT EXECUTE ON dbo.fn_GetBudgetVariance TO Project_Manager;
GRANT EXECUTE ON dbo.fn_CalculateRiskScore TO Project_Manager;
GRANT SELECT ON dbo.fn_GetEmployeeCapacityHours TO Project_Manager;
GRANT SELECT ON dbo.fn_GetTeamMembersBySkill TO Project_Manager;

-- View access
GRANT SELECT ON dbo.vw_ProjectBudgetSignals TO Project_Manager;
GRANT SELECT ON dbo.vw_EmployeeAllocationSummary TO Project_Manager;
GRANT SELECT ON dbo.vw_CriticalRisks TO Project_Manager;
GRANT SELECT ON dbo.vw_PlatformParityStatus TO Project_Manager;
GRANT SELECT ON dbo.vw_MilestoneProgress TO Project_Manager;
GRANT SELECT ON dbo.vw_OvertimeHotspots TO Project_Manager;
GO

-- ============================================================================
-- Discipline_Lead: Manage team members in their discipline
-- ============================================================================

-- Read access (same as Project_Manager for most)
GRANT SELECT ON Employee TO Discipline_Lead;
GRANT SELECT ON Department TO Discipline_Lead;
GRANT SELECT ON Discipline TO Discipline_Lead;
GRANT SELECT ON EmployeeSkill TO Discipline_Lead;
GRANT SELECT ON Project TO Discipline_Lead;
GRANT SELECT ON Task TO Discipline_Lead;
GRANT SELECT ON TimeEntry TO Discipline_Lead;
GRANT SELECT ON Asset TO Discipline_Lead;
GRANT SELECT ON AssetVersion TO Discipline_Lead;
GRANT SELECT ON Feature TO Discipline_Lead;

-- Write access (limited to their scope)
GRANT INSERT, UPDATE ON Task TO Discipline_Lead;
GRANT INSERT, UPDATE ON Asset TO Discipline_Lead;
GRANT UPDATE ON TimeEntry TO Discipline_Lead; -- For approval
GRANT INSERT ON AssetVersion TO Discipline_Lead;
GRANT UPDATE ON AssetVersion TO Discipline_Lead; -- For review

-- Execute permissions
GRANT EXECUTE ON dbo.sp_SubmitAssetForReview TO Discipline_Lead;
GRANT EXECUTE ON dbo.sp_LogTimeEntry TO Discipline_Lead;

-- View access
GRANT SELECT ON dbo.vw_EmployeeAllocationSummary TO Discipline_Lead;
GRANT SELECT ON dbo.vw_OvertimeHotspots TO Discipline_Lead;
GO

-- ============================================================================
-- Team_Member: View assigned tasks, log time, submit assets
-- ============================================================================

-- Read access (limited to assigned work)
GRANT SELECT ON Employee TO Team_Member;
GRANT SELECT ON Department TO Team_Member;
GRANT SELECT ON Discipline TO Team_Member;
GRANT SELECT ON Project TO Team_Member;
GRANT SELECT ON Task TO Team_Member;
GRANT SELECT ON TimeEntry TO Team_Member;
GRANT SELECT ON Asset TO Team_Member;
GRANT SELECT ON AssetVersion TO Team_Member;
GRANT SELECT ON Feature TO Team_Member;

-- Write access (self-service)
GRANT INSERT ON TimeEntry TO Team_Member;
GRANT INSERT ON Asset TO Team_Member;
GRANT UPDATE ON Asset TO Team_Member;
GRANT INSERT ON AssetVersion TO Team_Member;
GRANT UPDATE ON Task TO Team_Member; -- For status updates

-- Execute permissions
GRANT EXECUTE ON dbo.sp_LogTimeEntry TO Team_Member;
GRANT EXECUTE ON dbo.sp_SubmitAssetForReview TO Team_Member;

-- Function access
GRANT EXECUTE ON dbo.fn_GetEmployeeAvailability TO Team_Member;
GO

-- ============================================================================
-- Publisher_Viewer: Read-only access to milestones, budgets, high-level status
-- ============================================================================

GRANT SELECT ON Project TO Publisher_Viewer;
GRANT SELECT ON Milestone TO Publisher_Viewer;
GRANT SELECT ON Budget TO Publisher_Viewer;
GRANT SELECT ON Feature TO Publisher_Viewer;
GRANT SELECT ON Risk TO Publisher_Viewer;
GRANT SELECT ON Publisher TO Publisher_Viewer;
GRANT SELECT ON ProjectPlatform TO Publisher_Viewer;
GRANT SELECT ON Platform TO Publisher_Viewer;

-- View access
GRANT SELECT ON dbo.vw_ProjectBudgetSignals TO Publisher_Viewer;
GRANT SELECT ON dbo.vw_MilestoneProgress TO Publisher_Viewer;
GRANT SELECT ON dbo.vw_PlatformParityStatus TO Publisher_Viewer;
GRANT SELECT ON dbo.vw_CriticalRisks TO Publisher_Viewer;

-- Function access
GRANT EXECUTE ON dbo.fn_CalculateProjectCompletion TO Publisher_Viewer;
GO

PRINT 'All security roles and permissions configured successfully';
GO