# LinRegClr

## Common-Language Runtime Assembly for Linear Regressions on Microsoft SQL Server

This assembly provides custom aggregate functions to easily calculate linear regressions in MS SQL.
In most SQL aggregate functions, such as AVG(), only _one_ column is specified.  In these aggregate functions, typically _two_ columns are specified.  In each record of the data source table, the two columns specified define a point used in the calculation of the linear regression.

> [!IMPORTANT]
> Records where any value is _NULL_ are ignored when computing linear regression values.
> The schema name _must_ be specified when invoking user-defined aggregate functions, e.g.
> ```
> SELECT dbo.LinRegSlp(Col_X, Col_Y)
> FROM TestData;
> ```

### Summary

**LinRegSlp**(_col_x_, _col_y_)
Computes the slope of the linear regression line in columns _col_x_ and _col_y_.

**LinRegInt**(_col_x_, _col_y_)
Computes the intercept of the linear regression line in columns _col_x_ and _col_y_.

**LinRegStdErr**(_col_x_, _col_y_, _slope_, _inter_)
Computes the population standard error of the linear regression line in columns _col_x_ and _col_y_, with slope in column _slope_ and intercept in column _inter_.

**LinRegR2**(_col_x_, _col_y_)
Computes R<sup>2</sup> for the linear regression line in columns _col_x_ and _col_y_.

**Correl**(_col_x_, _col_y_)
Computes the correlation coefficient between the values in _col_x_ and _col_y_.

**Covar**(_col_x_, _col_y_)
Computes the covariance between the values in _col_x_ and _col_y_.

**LinRegVer**()
Returns a string identifying the version of the assembly, the author, and the build date.  This is a scalar function that takes no arguments.

### Example

Below is an example showing the computation of the slope, intercept, and standard error for a linear regression.
```sql
DECLARE @versn VARCHAR(128);
DECLARE @slope FLOAT(53);
DECLARE @inter FLOAT(53);
DECLARE @sterr FLOAT(53);

CREATE TABLE TestData
(
    Id INT IDENTITY(0, 1) CONSTRAINT PK_TestData_Id PRIMARY KEY,
    Col_X DECIMAL(15, 12),
    Col_Y DECIMAL(15, 12)
);

-- INSERT statements with test data go here...
-- INSERT TestData (Col_X, Col_Y)
-- VALUES (3.141592653590, 2.718281828459);
-- <more data here>

SELECT @versn = dbo.LinRegVer();

SELECT @slope = dbo.LinRegSlp(Col_X, Col_Y)
FROM TestData;

SELECT @inter = dbo.LinRegInt(Col_X, Col_Y)
FROM TestData;

SELECT @sterr = dbo.LinRegStdErr(Col_X, Col_Y, @slope, @inter)
FROM TestData;

PRINT @versn;
PRINT 'Slope = ' + FORMAT(@slope, 'F6');
PRINT 'Intercept = ' + FORMAT(@inter, 'F6');
PRINT 'Standard Error = ' + FORMAT(@sterr, 'F6');
```

This is the output:

```
Linear Regression CLR Assembly 1.0.0.0 by John Wilber built 17 Dec 2026
Slope = 2.306783
Intercept = 0.904218
Standard Error = 0.390238
```

### Building

In the build process for this, a PowerShell script called _UpdateAssemblyVersion.ps1_ is called during the pre-build process.  This script takes the version number from the _LinRegClr.sqlproj_ file in the project directory, and applies that version number to the following:
+ **AssemblyInfo.cs** - The properties for the DLL file that is built are stored here.
+ **LinRegVer.cs** - This produces the version information when calling the LinRegVer() function in SQL.
+ **Install_LinRegClr.cmd.sql** - The version number that is stored with the description of the DLL in the sys.trusted_assemblies table comes from this file.  When the installation of the assembly is complete, the message informing the user also references the version number.

This is done to ensure that all references to the version number for the assembly are consistent.

To update the version number for this assembly, open the properties for this project, then choose "Project Properties".  In the section labeled "Output types", under "Data-tier Application (.dacpac file):", click the button labled "Properties...".  In the dialog box that appears, update the text box containing the version number as needed.

After the build, the PowerShell script _CreateAssemblyImage.ps1_ is called to create the file _Add_Assembly.cmd.sql_ in the Install directory.  _Add_Assembly.cmd.sql_ contains the SQL commands to integrate the LinReg assembly with SQL Server using binary images and hashes taken from LinReg.dll.  Binary images are used because the assembly is typically installed on a SQL server that is different from the machine where the assembly is built, and the server probably does not have access to the file system on the build machine, and cannot refer to the assembly using a filename.  _Add_Assembly.cmd.sql_ is called from _Install_LinRegClr.cmd.sql_ during the installation process.

### Installation

This assembly is installed by running the SQLCMD file _Install_LinRegClr.cmd.sql_.  The name of the database where the assembly is to be installed must be updated manually in this file.  The BuildDir variable references the directory where the DLL is located.  This is automatically updated during the build process, but may need to be manually changed if installation is done from another directory.

>[!IMPORTANT]
>Check the values for the DatabaseName and BuildDir variables in the installation script file _Install_LinRegClr.cmd.sql_ before running it.

The installation script will remove all existing versions of the LinReg CLR assembly in the database during installation.

If the error below appears when trying to call one of the functions in the LinRegClr assembly, run the script _Enable_Clr.sql_ in the Install directory.

```
Execution of user code in the .NET Framework is disabled. Enable "clr enabled" configuration option.
```

### Uninstallation

To uninstall the LinRegClr assembly from a database, run the file _Uninstall_LinRegClr.cmd.sql_.  Ensure that the DatabaseName variable in the file is set to the database where the uninstallation is to occur.

### Testing

This assembly was tested by comparing the computed values for a linear regression with 10,000 data points against those generated by Excel.  Edge cases with small numbers of data points and _NULL_ values were also tested against Excel.

The 10,000 point data set used to check the values computed is height, weight, and gender, and was downloaded from [Kaggle](https://www.kaggle.com/code/sonalisingh1411/linear-regression-using-weight-height/input).  The data and the test scripts are stored in the TestData folder.

In the height-weight dataset, the largest variance seen for any of the linear regression values computed by this assembly vs. Excel was -2.43 x 10<sup>-10</sup>%.  Run the script _CreateTestTable.sql_ to create the table of test data, and then run _TestLinRegClr.sql_ to run the actual tests.
