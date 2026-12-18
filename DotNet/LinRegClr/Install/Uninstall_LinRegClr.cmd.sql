/*
Uninstall script for LinRegClr
Run this in SQLCMD mode with the -v DatabaseName="<your_database>" option, or
uncomment the :setvar command for the DatabaseName variable.
*/

/* Uninstallation will be done in this database - Update manually as needed */
:setvar DatabaseName "LinRegClr"
GO

:on error exit
GO

/*
Detect SQLCMD mode and disable script execution if SQLCMD mode is not supported.
To re-enable the script after enabling SQLCMD mode, execute the following:
SET NOEXEC OFF;
*/
:setvar __IsSqlCmdEnabled "True"
GO

IF N'$(__IsSqlCmdEnabled)' NOT LIKE N'True'
BEGIN
    PRINT N'SQLCMD mode must be enabled to successfully execute this script.';
    SET NOEXEC ON;
END
GO

USE $(DatabaseName);
GO

PRINT N'Uninstalling Assembly LinRegClr...';
GO

IF EXISTS (SELECT TOP 1 [hash]
            FROM sys.trusted_assemblies
            WHERE LEFT(description, 9) = 'LinRegClr')
BEGIN
    PRINT N'Removing old LinRegClr assemblies from trusted assemblies list...';

    DECLARE @AssemblyHash AS VARBINARY(64);

    WHILE (EXISTS (SELECT TOP 1 [hash]
                    FROM sys.trusted_assemblies
                    WHERE LEFT(description, 9) = 'LinRegClr'))
    BEGIN
        SELECT TOP 1 @AssemblyHash = [hash]
        FROM sys.trusted_assemblies
        WHERE LEFT(description, 9) = 'LinRegClr';

        EXECUTE sys.sp_drop_trusted_assembly @hash = @AssemblyHash;
    END;

    PRINT N'Old LinRegClr assemblies removed from trusted assemblies.';
END
GO

IF EXISTS (SELECT 1 FROM sys.assemblies WHERE name = N'LinRegClr')
BEGIN
    PRINT N'Dropping old version of LinRegClr assembly...';

    DROP FUNCTION IF EXISTS dbo.LinRegVer;

    DROP AGGREGATE IF EXISTS dbo.LinRegSlp;
    DROP AGGREGATE IF EXISTS dbo.LinRegInt;
    DROP AGGREGATE IF EXISTS dbo.LinRegStdErr;
    DROP AGGREGATE IF EXISTS dbo.LinRegR2;
    DROP AGGREGATE IF EXISTS dbo.Correl;
    DROP AGGREGATE IF EXISTS dbo.Covar;

    DROP ASSEMBLY LinRegClr;

    PRINT N'Dropped old version.';
END
GO

PRINT 'Done.';
GO
