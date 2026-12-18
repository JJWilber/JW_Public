/*
Script to enable CLR integration in SQL Server
Run this in SQLCMD mode with the -v DatabaseName="<your_database>" option, or
uncomment the :setvar command for the DatabaseName variable.
*/

/* CLR integration will be enabled on this database - Update manually as needed */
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

EXECUTE sp_configure 'clr enabled', 1;
RECONFIGURE;
GO
