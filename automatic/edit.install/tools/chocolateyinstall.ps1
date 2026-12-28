$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"

$EmbeddedFiles = Get-ChildItem $toolsDir -filter '*.exe' | Sort-Object LastWriteTime | Select-Object -Last 2

# Check for ARM64 processor
$Features = Get-ProcessorFeatures
if ($Features.'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Installing ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $Installer = $EmbeddedFiles | Where-Object { $_.fullname -match 'aarch64' } | Select-Object -ExpandProperty fullname
} else {
   $Installer = $EmbeddedFiles | Where-Object { $_.fullname -match 'x86' } | Select-Object -ExpandProperty fullname
}

$InstallArgs = @{
   packageName  = $env:ChocolateyPackageName
   File         = $Installer
   fileType     = 'EXE' 
   softwareName = "$env:ChocolateyPackageName*"
   silentArgs   = "/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /LOG=`"$($env:TEMP)\$($env:ChocolateyPackageName).$($env:chocolateyPackageVersion).Install.log`""
}
Install-ChocolateyInstallPackage @InstallArgs

$EmbeddedFiles | ForEach-Object { Remove-Item $_.fullname -Force }
