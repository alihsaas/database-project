
USE GameProjectsPMO;
GO

-- ============================================================================
-- Function: Calculate Project Completion Percentage
-- Purpose: Returns overall project completion based on weighted features
-- ============================================================================

CREATE OR ALTER FUNCTION dbo.fn_CalculateProjectCompletion
(
    @ProjectID INT
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @CompletionPercentage DECIMAL(5,2);
    
    SELECT @CompletionPercentage = AVG(f.completionPercentage)
    FROM Feature f
    WHERE f.projectID = @ProjectID
        AND f.featureStatus NOT IN ('Cancelled', 'Deferred');
    
    RETURN ISNULL(@CompletionPercentage, 0.00);
END;
GO

-- ============================================================================
-- Function: Calculate Employee Availability
-- Purpose: Returns available allocation percentage for an employee
-- ============================================================================

CREATE OR ALTER FUNCTION dbo.fn_GetEmployeeAvailability
(
    @EmployeeID INT,
    @AsOfDate DATE
)
RETURNS DECIMAL(5,2)
AS
BEGIN
    DECLARE @TotalAllocated DECIMAL(5,2);
    DECLARE @Available DECIMAL(5,2);
    
    SELECT @TotalAllocated = SUM(pa.allocationPercentage)
    FROM ProjectAssignment pa
    WHERE pa.employeeID = @EmployeeID
        AND pa.isActive = 1
        AND pa.startDate <= @AsOfDate
        AND (pa.endDate IS NULL OR pa.endDate >= @AsOfDate);
    
    SET @Available = 100 - ISNULL(@TotalAllocated, 0);
    
    RETURN @Available;
END;
GO

-- ============================================================================
-- Function: Get Budget Variance
-- Purpose: Calculate budget variance (positive = under budget, negative = over)
-- ============================================================================

CREATE OR ALTER FUNCTION dbo.fn_GetBudgetVariance
(
    @ProjectID INT,
    @BudgetPhase NVARCHAR(40)
)
RETURNS DECIMAL(12,2)
AS
BEGIN
    DECLARE @Variance DECIMAL(12,2);
    
    SELECT @Variance = SUM(b.plannedAmount - b.actualSpent)
    FROM Budget b
    WHERE b.projectID = @ProjectID
        AND (@BudgetPhase IS NULL OR b.budgetPhase = @BudgetPhase);
    
    RETURN ISNULL(@Variance, 0.00);
END;
GO

-- ============================================================================
-- Function: Get Risk Score
-- Purpose: Calculate numerical risk score based on probability and impact
-- ============================================================================

CREATE OR ALTER FUNCTION dbo.fn_CalculateRiskScore
(
    @Probability NVARCHAR(20),
    @Impact NVARCHAR(20)
)
RETURNS INT
AS
BEGIN
    DECLARE @ProbScore INT;
    DECLARE @ImpactScore INT;
    
    SET @ProbScore = CASE @Probability
        WHEN 'Critical' THEN 4
        WHEN 'High' THEN 3
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 1
        ELSE 0
    END;
    
    SET @ImpactScore = CASE @Impact
        WHEN 'Critical' THEN 4
        WHEN 'High' THEN 3
        WHEN 'Medium' THEN 2
        WHEN 'Low' THEN 1
        ELSE 0
    END;
    
    RETURN (@ProbScore * @ImpactScore * 6.25); -- Scale to 0-100
END;
GO

-- ============================================================================
-- Function: Get Employee Capacity (Hours) for Date Range
-- Purpose: Calculate available work hours for an employee
-- ============================================================================

CREATE OR ALTER FUNCTION dbo.fn_GetEmployeeCapacityHours
(
    @EmployeeID INT,
    @StartDate DATE,
    @EndDate DATE
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        @EmployeeID AS employeeID,
        e.firstName + ' ' + e.lastName AS employeeName,
        @StartDate AS startDate,
        @EndDate AS endDate,
        DATEDIFF(DAY, @StartDate, @EndDate) AS totalDays,
        (DATEDIFF(DAY, @StartDate, @EndDate) * 8) AS maxPotentialHours, -- 8 hours/day
        ISNULL(SUM(pa.allocationPercentage), 0) AS totalAllocatedPercentage,
        ((DATEDIFF(DAY, @StartDate, @EndDate) * 8) * (100 - ISNULL(SUM(pa.allocationPercentage), 0)) / 100.0) AS availableHours
    FROM Employee e
    LEFT JOIN ProjectAssignment pa ON e.employeeID = pa.employeeID 
        AND pa.isActive = 1
        AND pa.startDate <= @EndDate
        AND (pa.endDate IS NULL OR pa.endDate >= @StartDate)
    WHERE e.employeeID = @EmployeeID
        AND e.isActive = 1
    GROUP BY e.employeeID, e.firstName, e.lastName
);
GO

-- ============================================================================
-- Function: Get Team Members by Skill
-- Purpose: Find employees with specific skill and proficiency
-- ============================================================================

CREATE OR ALTER FUNCTION dbo.fn_GetTeamMembersBySkill
(
    @DisciplineID INT,
    @MinProficiency NVARCHAR(20)
)
RETURNS TABLE
AS
RETURN
(
    SELECT 
        e.employeeID,
        e.firstName + ' ' + e.lastName AS employeeName,
        e.email,
        d.departmentName,
        e.employeeRole,
        es.proficiencyLevel,
        es.yearsExperience,
        dbo.fn_GetEmployeeAvailability(e.employeeID, GETDATE()) AS currentAvailability,
        e.hourlyRate
    FROM Employee e
    INNER JOIN EmployeeSkill es ON e.employeeID = es.employeeID
    INNER JOIN Department d ON e.departmentID = d.departmentID
    WHERE es.disciplineID = @DisciplineID
        AND e.isActive = 1
        AND (
            (@MinProficiency = 'Beginner') OR
            (@MinProficiency = 'Intermediate' AND es.proficiencyLevel IN ('Intermediate', 'Advanced', 'Expert')) OR
            (@MinProficiency = 'Advanced' AND es.proficiencyLevel IN ('Advanced', 'Expert')) OR
            (@MinProficiency = 'Expert' AND es.proficiencyLevel = 'Expert')
        )
);
GO

PRINT 'All functions created successfully';
GO