using System.Data.SqlTypes;

using Microsoft.SqlServer.Server;

namespace LinRegClr
{
    // Returns version information for this assembly
    // This is automatically updated by the PowerShell script named UpdateAssemblyVersion.ps1 during the build process
    // when the version number changes.  The version number is taken from the LinRegClr.sqlproj file, and the date is
    // set to the current date.
    public class LinRegClr
    {
        [SqlFunction(DataAccess = DataAccessKind.None, IsDeterministic = true, IsPrecise = true, Name = "LinRegVer", SystemDataAccess = SystemDataAccessKind.None)]
        public static SqlString LinRegVer()
        {
            return "Linear Regression CLR Assembly 1.0.0.0 by John Wilber built 18 Dec 2026";
        }
    }
}
