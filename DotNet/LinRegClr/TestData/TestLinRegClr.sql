-- Runs test for the LinRegClr assembly
-- Run the script CreateTestTable.sql to create the table HgtWgtTest before running these tests.

SET NOCOUNT ON;
GO

USE LinRegClr;
GO

-- Slopes
DECLARE @TestValSlpA FLOAT(53);
DECLARE @TestValSlpF FLOAT(53);
DECLARE @TestValSlpM FLOAT(53);

-- Intercepts
DECLARE @TestValIntA FLOAT(53);
DECLARE @TestValIntF FLOAT(53);
DECLARE @TestValIntM FLOAT(53);

-- All others
DECLARE @TestValA FLOAT(53);
DECLARE @TestValF FLOAT(53);
DECLARE @TestValM FLOAT(53);

-- Make table for test results
DROP TABLE IF EXISTS #LinRegTestResult;

CREATE TABLE #LinRegTestResult
(
    Description VARCHAR(64),
    Src VARCHAR(8) NOT NULL,
    Sex CHAR(1) NOT NULL,
    Val FLOAT(53) NOT NULL,
    CONSTRAINT PK_LinRegTestResult_DescSrcSex PRIMARY KEY (Description, Src, Sex)
);

-- Load the Excel values we compare against
-- Sex 'A' = "All" - both male and female data
INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('Count', 'Excel', 'A', 10000), ('Count', 'Excel', 'M', 5000), ('Count', 'Excel', 'F', 5000),
    ('Slope', 'Excel', 'A', 7.71728764078537), ('Slope', 'Excel', 'M', 5.96177381202766), ('Slope', 'Excel', 'F', 5.99404661485448),
    ('Intercept', 'Excel', 'A', -350.73719181213400), ('Intercept', 'Excel', 'M', -224.49884070545700), ('Intercept', 'Excel', 'F', -246.01326574667100),
    ('StdErr', 'Excel', 'A', 12.21979331326240), ('StdErr', 'Excel', 'M', 9.99523124505901), ('StdErr', 'Excel', 'F', 10.03371429961900),
    ('R2', 'Excel', 'A', 0.855174212060997), ('R2', 'Excel', 'M', 0.744732493159137), ('R2', 'Excel', 'F', 0.721834758612299),
    ('Correl', 'Excel', 'A', 0.92475629874092), ('Correl', 'Excel', 'M', 0.86297884861631), ('Correl', 'Excel', 'F', 0.84960859141860),
    ('Covar', 'Excel', 'A', 114.23123218081800), ('Covar', 'Excel', 'M', 48.86987306199800), ('Covar', 'Excel', 'F', 43.56768888377030);

-- Show version of database we are running
SELECT @@VERSION DB_Version;

-- Show version of LinReg CLR we are testing
SELECT dbo.LinRegVer() LinRegClr_Version;

-- Get counts
SELECT @TestValA = COUNT(Id)
FROM HgtWgtTest;

SELECT @TestValF = COUNT(Id)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValM = COUNT(Id)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('Count', 'CLR', 'A', @TestValA), ('Count', 'CLR', 'F', @TestValF), ('Count', 'CLR', 'M', @TestValM);

-- Get slopes
SELECT @TestValSlpA = dbo.LinRegSlp(Hgt, Wgt)
FROM HgtWgtTest;

SELECT @TestValSlpF = dbo.LinRegSlp(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValSlpM = dbo.LinRegSlp(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('Slope', 'CLR', 'A', @TestValSlpA), ('Slope', 'CLR', 'F', @TestValSlpF), ('Slope', 'CLR', 'M', @TestValSlpM);

-- Get intercepts
SELECT @TestValIntA = dbo.LinRegInt(Hgt, Wgt)
FROM HgtWgtTest;

SELECT @TestValIntF = dbo.LinRegInt(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValIntM = dbo.LinRegInt(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('Intercept', 'CLR', 'A', @TestValIntA), ('Intercept', 'CLR', 'F', @TestValIntF), ('Intercept', 'CLR', 'M', @TestValIntM);

-- Get standard errors
SELECT @TestValA = dbo.LinRegStdErr(Hgt, Wgt, @TestValSlpA, @TestValIntA)
FROM HgtWgtTest;

SELECT @TestValF = dbo.LinRegStdErr(Hgt, Wgt, @TestValSlpF, @TestValIntF)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValM = dbo.LinRegStdErr(Hgt, Wgt, @TestValSlpM, @TestValIntM)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('StdErr', 'CLR', 'A', @TestValA), ('StdErr', 'CLR', 'F', @TestValF), ('StdErr', 'CLR', 'M', @TestValM);

-- Get R-squared
SELECT @TestValA = dbo.LinRegR2(Hgt, Wgt)
FROM HgtWgtTest;

SELECT @TestValF = dbo.LinRegR2(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValM = dbo.LinRegR2(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('R2', 'CLR', 'A', @TestValA), ('R2', 'CLR', 'F', @TestValF), ('R2', 'CLR', 'M', @TestValM);

-- Get correlation coefficients
SELECT @TestValA = dbo.Correl(Hgt, Wgt)
FROM HgtWgtTest;

SELECT @TestValF = dbo.Correl(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValM = dbo.Correl(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('Correl', 'CLR', 'A', @TestValA), ('Correl', 'CLR', 'F', @TestValF), ('Correl', 'CLR', 'M', @TestValM);

-- Get covariance
SELECT @TestValA = dbo.Covar(Hgt, Wgt)
FROM HgtWgtTest;

SELECT @TestValF = dbo.Covar(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'F';

SELECT @TestValM = dbo.Covar(Hgt, Wgt)
FROM HgtWgtTest
WHERE Sex = 'M';

INSERT #LinRegTestResult(Description, Src, Sex, Val)
VALUES ('Covar', 'CLR', 'A', @TestValA), ('Covar', 'CLR', 'F', @TestValF), ('Covar', 'CLR', 'M', @TestValM);

-- Display test results
WITH Excel (Description, Sex, Val)
AS
(
    SELECT Description, Sex, Val
    FROM #LinRegTestResult
    WHERE Src = 'Excel'
),
Clr (Description, Sex, Val)
AS
(
    SELECT Description, Sex, Val
    FROM #LinRegTestResult
    WHERE Src = 'CLR'
)
SELECT e.Description,
    e.Sex,
    c.Val ClrValue,
    e.Val ExcelValue,
    (c.Val - e.Val) Diff,
    (((c.Val - e.Val) / e.Val) * 100) PctDiff
FROM Excel AS e
    JOIN Clr AS c
        ON e.Description = c.Description
            AND e.Sex = c.Sex
ORDER BY e.Description;

-- Create table for edge-case tests
DROP TABLE IF EXISTS SmallTest;
GO

-- Small data set for testing edge cases and error-handling
CREATE TABLE SmallTest
(
    Id INT IDENTITY(0, 1) CONSTRAINT PK_SmallTest_Id PRIMARY KEY,
    X DECIMAL(6, 3),
    Y DECIMAL(6, 3)
);
GO

CREATE OR ALTER PROCEDURE dbo.ShowResult @TestName VARCHAR(128), @Success BIT
AS
BEGIN
    DECLARE @PassFail VARCHAR(16);

    IF (@Success = 1)
        SET @PassFail = 'passed!';
    ELSE
        SET @PassFail = 'FAILED!';

    PRINT @TestName + ' test ' + @PassFail;
END
GO

CREATE OR ALTER FUNCTION dbo.ApproxEq(@X FLOAT(53), @Y FLOAT(53), @Epsilon FLOAT(53))
RETURNS BIT
BEGIN
    DECLARE @Diff FLOAT(53);

    SET @Diff = ABS(@X - @Y);

    IF (@Diff <= @Epsilon)
        RETURN 1;

    RETURN 0;
END;
GO

DECLARE @Slope FLOAT(53);
DECLARE @Inter FLOAT(53);
DECLARE @Result FLOAT(53);
DECLARE @InParam BIT;

DECLARE @Epsilon FLOAT(53);

SET @Epsilon = 0.000001;

--
-- Test with zero data points
--

PRINT 'Tests with no data *****';

-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Slope IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Zero-data slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Inter IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Zero-data intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, 1, 1)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Zero-data standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Zero-data R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Zero-data correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Zero-data covariance', @Success = @InParam;

--
-- Test with one data point - (0, 0)
--

INSERT
INTO SmallTest (X, Y)
VALUES (0, 0);

PRINT 'Tests with one data point at origin: (0, 0) *****';

-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Slope IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Origin-point slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Inter IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Origin-point intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, 1, 1)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Origin-point standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Origin-point R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Origin-point correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result = 0), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Origin-point covariance', @Success = @InParam;

--
-- Test with one data point - (1, 2)
--
UPDATE SmallTest
SET X = 1,
    Y = 2;

PRINT 'Tests with one data point, not at origin *****';

-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Slope IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'One-point slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Inter IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'One-point intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, 1, 1)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'One-point standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'One-point R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'One-point correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result = 0), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'One-point covariance', @Success = @InParam;

-- Test with two data points
INSERT
INTO SmallTest (X, Y)
VALUES (2, 3);

PRINT 'Tests with two data points *****';

-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Slope = 1), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Two-point slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Inter = 1), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Two-point intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, @Slope, @Inter)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result IS NULL), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Two-point standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result = 1), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Two-point R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result = 1), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Two-point correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = CAST(IIF((@Result = 0.25), 1, 0) AS BIT);

EXEC ShowResult @TestName = 'Two-point covariance', @Success = @InParam;

--
-- Test with three data points
--
UPDATE SmallTest
SET Y = 3.5
WHERE X = 2;

INSERT
INTO SmallTest (X, Y)
VALUES (3, 4);

PRINT 'Tests with three data points *****';

-- Points to test are now (1, 2), (2, 3.5), (3, 4)
-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Slope, 1, @Epsilon);

EXEC ShowResult @TestName = 'Three-point slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Inter, 1.166667, @Epsilon);

EXEC ShowResult @TestName = 'Three-point intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, @Slope, @Inter)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.408248, @Epsilon);

EXEC ShowResult @TestName = 'Three-point standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.923077, @Epsilon);

EXEC ShowResult @TestName = 'Three-point R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.960769, @Epsilon);

EXEC ShowResult @TestName = 'Three-point correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.666667, @Epsilon);

EXEC ShowResult @TestName = 'Three-point covariance', @Success = @InParam;

--
-- Test with four data points
--
INSERT
INTO SmallTest (X, Y)
VALUES (2.5, 3.75);

PRINT 'Tests with four data points *****';

-- Points to test are now (1, 2), (2, 3.5), (2.5, 3.75), (3, 4)
-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Slope, 1.014286, @Epsilon);

EXEC ShowResult @TestName = 'Four-point slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Inter, 1.157143, @Epsilon);

EXEC ShowResult @TestName = 'Four-point intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, @Slope, @Inter)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.292770, @Epsilon);

EXEC ShowResult @TestName = 'Four-point standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.929217, @Epsilon);

EXEC ShowResult @TestName = 'Four-point R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.963959, @Epsilon);

EXEC ShowResult @TestName = 'Four-point correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.554688, @Epsilon);

EXEC ShowResult @TestName = 'Four-point covariance', @Success = @InParam;

--
-- Test with nulls
--

-- NULL in X
UPDATE SmallTest
SET X = NULL
WHERE X = 2.5;

PRINT 'Tests with NULL in X column *****';

-- Points to test are now (1, 2), (2, 3.5), (NULL, 3.75), (3, 4)
-- Results should be the same as the three-point test
-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Slope, 1, @Epsilon);

EXEC ShowResult @TestName = 'Null-X slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Inter, 1.166667, @Epsilon);

EXEC ShowResult @TestName = 'Null-X intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, @Slope, @Inter)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.408248, @Epsilon);

EXEC ShowResult @TestName = 'Null-X standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.923077, @Epsilon);

EXEC ShowResult @TestName = 'Null-X R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.960769, @Epsilon);

EXEC ShowResult @TestName = 'Null-X correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.666667, @Epsilon);

EXEC ShowResult @TestName = 'Null-X covariance', @Success = @InParam;

-- NULL in Y
UPDATE SmallTest
SET X = 2.5,
    Y = NULL
WHERE X = NULL;

PRINT 'Tests with NULL in Y column *****';

-- Points to test are now (1, 2), (2, 3.5), (2.5, NULL), (3, 4)
-- Results should be the same as the three-point test
-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Slope, 1, @Epsilon);

EXEC ShowResult @TestName = 'Null-Y slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Inter, 1.166667, @Epsilon);

EXEC ShowResult @TestName = 'Null-Y intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, @Slope, @Inter)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.408248, @Epsilon);

EXEC ShowResult @TestName = 'Null-Y standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.923077, @Epsilon);

EXEC ShowResult @TestName = 'Null-Y R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.960769, @Epsilon);

EXEC ShowResult @TestName = 'Null-Y correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.666667, @Epsilon);

EXEC ShowResult @TestName = 'Null-Y covariance', @Success = @InParam;


-- NULL point
UPDATE SmallTest
SET X = NULL
WHERE X = 2.5;

PRINT 'Tests with NULL in X and Y columns *****';

-- Points to test are now (1, 2), (2, 3.5), (NULL, NULL), (3, 4)
-- Results should be the same as the three-point test
-- Slope
SELECT @Slope = dbo.LinRegSlp(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Slope, 1, @Epsilon);

EXEC ShowResult @TestName = 'Null-point slope', @Success = @InParam;

-- Intercept
SELECT @Inter = dbo.LinRegInt(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Inter, 1.166667, @Epsilon);

EXEC ShowResult @TestName = 'Null-point intercept', @Success = @InParam;

-- StdErr
SELECT @Result = dbo.LinRegStdErr(X, Y, @Slope, @Inter)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.408248, @Epsilon);

EXEC ShowResult @TestName = 'Null-point standard error', @Success = @InParam;

-- R2
SELECT @Result = dbo.LinRegR2(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.923077, @Epsilon);

EXEC ShowResult @TestName = 'Null-point R-squared', @Success = @InParam;

-- Correl
SELECT @Result = dbo.Correl(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.960769, @Epsilon);

EXEC ShowResult @TestName = 'Null-point correlation', @Success = @InParam;

-- Covar
SELECT @Result = dbo.Covar(X, Y)
FROM SmallTest;

SET @InParam = dbo.ApproxEq(@Result, 0.666667, @Epsilon);

EXEC ShowResult @TestName = 'Null-point covariance', @Success = @InParam;
