$ErrorActionPreference = 'Stop'

$toolsDir = "$(Split-Path -parent $MyInvocation.MyCommand.Definition)"
$FolderOfPackage = Split-Path -Parent $toolsDir

# Remove previous versions
$Previous = Get-ChildItem $FolderOfPackage -filter "$env:ChocolateyPackageName*" | 
               Where-Object { $_.PSIsContainer }
if ($Previous) {
   $Previous | ForEach-Object { Remove-Item $_.FullName -Recurse -Force }
}

$EmbeddedFiles = Get-ChildItem $toolsDir -filter '*.zip' | Sort-Object LastWriteTime | Select-Object -Last 2

# Check for ARM64 processor
$Features = Get-ProcessorFeatures
if ($Features.'ARM_V8_INSTRUCTIONS') {
   Write-Verbose 'ARM processor found.  Unzipping ARM64 build.'
   $ZipFile = $EmbeddedFiles | Where-Object { $_.fullname -match 'aarch64' } | Select-Object -ExpandProperty fullname
} 
else {
   $ZipFile = $EmbeddedFiles | Where-Object { $_.fullname -match 'x86' } | Select-Object -ExpandProperty fullname
}

$UnZipArgs = @{
   packageName    = $env:ChocolateyPackageName
   FileFullPath   = $ZipFile
   Destination    = $FolderOfPackage
}
Get-ChocolateyUnzip @UnZipArgs

Remove-Item $EmbeddedFiles -Force 

$ShortcutArgs = @{
   ShortcutFilePath = Join-Path $env:ProgramData '\Microsoft\Windows\Start Menu\Programs\Edit.lnk'
   TargetPath       = (Get-ChildItem $FolderOfPackage -filter edit.exe -Recurse).fullname
   IconLocation     = (Get-ChildItem $FolderOfPackage -filter edit.ico -Recurse).fullname
}
Install-ChocolateyShortcut @ShortcutArgs 
