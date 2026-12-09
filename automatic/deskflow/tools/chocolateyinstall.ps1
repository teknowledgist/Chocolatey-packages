$ErrorActionPreference = 'Stop'

# Stop installation if incompatibilies are found
$Incompatible = @()
Foreach ($Entry in (Get-UninstallRegistryKey -SoftwareName 'barrier*' -WarningAction SilentlyContinue)) {
   $Incompatible += $Entry.DisplayName
}
Foreach ($Entry in (Get-UninstallRegistryKey -SoftwareName 'input-leap*' -WarningAction SilentlyContinue)) {
   $Incompatible += $Entry.DisplayName
}
Foreach ($Entry in (Get-UninstallRegistryKey -SoftwareName 'synergy*' -WarningAction SilentlyContinue)) {
   $Incompatible += $Entry.DisplayName
}
If ($Incompatible) {
   Throw "$($Incompatible -join ' and ') must be uninstalled before Deskflow will install!"
}

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$Installers = Get-ChildItem $toolsDir -filter '*.msi' | Sort-Object LastWriteTime | Select-Object -Last 2

$packageArgs = @{
   packageName   = $env:chocolateyPackageName
   fileType      = 'msi'
   silentArgs    = "/qn /norestart /l*v `"$($env:TEMP)\$($env:chocolateyPackageName).$($env:chocolateyPackageVersion).MsiInstall.log`""
   validExitCodes= @(0, 3010, 1641)
}

# Check for ARM64 processor
$Features = Get-ProcessorFeatures
if ($Features.'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Installing ARM64 build.'
   # Chocolatey uses the x86 installer for ARM64 installs. See: https://github.com/chocolatey/choco/issues/1800
   $PackageArgs.File = $Installers | Where-Object {$_.fullname -match 'ARM64\.msi'} | Select-Object -ExpandProperty fullname
} 
elseif ((Get-ProcessorBits) -ne '64') {
   Throw "Barrier requires a 64-bit processor!"
} 
else {
   $PackageArgs.File64 = $Installers | Where-Object {$_.fullname -match 'x64\.msi'} | Select-Object -ExpandProperty fullname
}

Install-ChocolateyInstallPackage @packageArgs 

$Installers | ForEach-Object {remove-item $_.fullname -Force}
