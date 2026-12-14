$ErrorActionPreference = 'Stop'

$packageName = 'qcad'
#$url32 = 'https://www.qcad.org/archives/qcad/qcad-27.0.0-trial-win32-installer.msi'
$url64 = 'https://www.qcad.org/archives/qcad/qcad-27.1.0-trial-win64-qt6-installer.msi'
#$checkSum32 = ''
$checkSum64 = 'b66b947336877c6aa617c828d509b95a33dbb626f1ce11d2035771774e01172b'

$InstallArgs = @{
   packageName = $env:ChocolateyPackageName
   installerType = 'msi'
#   url = $url32
   url64bit = $url64
#   Checksum = $checkSum32
   Checksum64 = $checkSum64
   ChecksumType = 'sha256'
   silentArgs = "/qn /norestart /l*v `"$($env:TEMP)\$($env:ChocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`" ALLUSERS=1"
   validExitCodes = @(0)
}

Install-ChocolateyPackage @InstallArgs

$UserArguments = Get-PackageParameters

if ($UserArguments['CommunityEdition']) {
   # QCAD is GPLv3, but the binary download comes burdened with with a couple commercial trial plugins.
   # Removing a few files eliminates the proprietary pieces.
   $TrialFiles = 'qcaddwg.dll','qcadopengl3d','qcadpolygon.dll','qcadproscripts.dll','qcadtriangulation.dll'

   foreach ($file in $TrialFiles) {
      if (test-path (Join-Path $env:ProgramFiles "QCAD\plugins\$file")) {
         Remove-Item (Join-Path $env:ProgramFiles "QCAD\plugins\$file") -Force
      }
   }
}

