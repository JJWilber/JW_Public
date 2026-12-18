# Update assembly version from sqlproj file
# The version number in the LinRegClr.sqlproj file is assumed to be the main version number.
# The sqlproj file is an XML file with configuration info.  The version number is at
# /Project/PropertyGroup/DacVersion
# Other version number references in the code are updated to match the one in the sqlproj file.

param (
    [Parameter(Mandatory=$true)]
    [string]$SolutionDir
)

# $SolutionDir = "C:\Source\Public\DotNet\LinRegClr\"
# $BuildDir = "C:\Source\Public\DotNet\LinRegClr\LinRegClr\bin\Debug\"

Write "Updating assembly version - making it consistent..."
Write "Reading version number..."

$SqlFile = $SolutionDir + "LinRegClr\LinRegClr.sqlproj"
$AsmInfoFile = $SolutionDir + "LinRegClr\Properties\AssemblyInfo.cs"
$LinRegVerFile = $SolutionDir + "LinRegClr\LinRegVer.cs"
$InstallFile = $SolutionDir + "Install\Install_LinRegClr.cmd.sql"

# Get the version from Project\PropertyGroup\DacVersion in the sqlproj file
$LinRegNode = Select-Xml -Path $SqlFile -XPath "//*[local-name()='DacVersion']" # "Project/PropertyGroup/DacVersion"
$LinRegVer = $LinRegNode.Node.InnerText

# If we can't get a version, it's 1.0.0.0 - Version isn't stored until it's changed from 1.0.0.0.
if ([string]::IsNullOrEmpty($LinRegVer)) {
    $LinRegVer = "1.0.0.0"
}

Write ("Updating version to " + $LinRegVer + "...")
Write "Updating AssemblyInfo.cs..."

# Apply the version to the AssemblyInfo file
(Get-Content $AsmInfoFile) -replace '\[assembly:\s*AssemblyVersion\(\"(\d+\.\d+\.\d+\.\d+)\"\)]', ('[assembly: AssemblyVersion("' + $LinRegVer + '")]') | Set-Content $AsmInfoFile
(Get-Content $AsmInfoFile) -replace '\[assembly:\s*AssemblyFileVersion\(\"(\d+\.\d+\.\d+\.\d+)\"\)]', ('[assembly: AssemblyFileVersion("' + $LinRegVer + '")]') | Set-Content $AsmInfoFile

Write "Updating LinRegVer.cs..."
# Apply the version to LinRegVer.cs file - If the version number changes, update the date, too
# This is the version number displayed when the user runs the LinRegVer() function in SQL.
$match = Select-String -Path $LinRegVerFile -Pattern 'Assembly (\d+\.\d+\.\d+\.\d+)'
$OldVer = $match.Matches.Groups[1].Value

# If $OldVer != $LinRegVer, update the version number AND the date
if ($OldVer -ne $LinRegVer) {
    #Update version number with $LinRegVer
    (Get-Content $LinRegVerFile).Replace($OldVer, $LinRegVer) | Set-Content $LinRegVerFile

    #Get the old date
    $match = Select-String -Path $LinRegVerFile -Pattern 'built\s*(\d{1,2}\s*\w{3}\s*\d{4})'
    $OldDate = $match.Matches.Groups[1].Value

    #Update the date with today's date in format 12 Dec 2026
    $Today = Get-Date -Format "d MMM yyyy"
    (Get-Content $LinRegVerFile).Replace($OldDate, $Today) | Set-Content $LinRegVerFile
}

# Apply the version to the install script - Find the version setting
Write "Updating Install_LinRegClr.cmd.sql..."
$match = Select-String -Path $InstallFile -Pattern ':setvar\s+Version\s+\"(\d+\.\d+\.\d+\.\d+)\"'
$OldVer = $match.Matches.Groups[1].Value

# Replace version if it has changed
if ($OldVer -ne $LinRegVer) {
    Write "Updating version number..."
    (Get-Content $InstallFile).Replace($OldVer, $LinRegVer) | Set-Content $InstallFile
}

# Update config in install script
$match = Select-String -Path $InstallFile -Pattern ':setvar\s+Config\s+\"\w+\"'

if ($match.Matches.Count -gt 0) {
    Write "Updating config..."
    (Get-Content $InstallFile).Replace($match.Matches[0].Value, (':setvar Config "' + $Config + '"')) | Set-Content $InstallFile
}

# Update solution directory in install script
$match = Select-String -Path $InstallFile -Pattern ':setvar\s+SolutionDir\s+\".+\"'

if ($match.Matches.Count -gt 0) {
    Write "Updating solution directory"
    (Get-Content $InstallFile).Replace($match.Matches[0].Value, (':setvar SolutionDir "' + $SolutionDir + '"')) | Set-Content $InstallFile
}

Write "Done!"
