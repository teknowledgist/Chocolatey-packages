import-module chocolatey-au

function global:au_GetLatest {
   $DLBase = 'https://download.sassafras.com'
   $KSPdata = Invoke-RestMethod "$($DLBase)/software/release/img-manifest.json"

   return @{ 
      Version       = $KSPdata.version
      URL           = $DLBase + $KSPdata.'ksp-client-i386.exe'.url
      Checksum32    = $KSPdata.'ksp-client-i386.exe'.digest
      URL64         = $DLBase + $KSPdata.'ksp-client-x64.exe'.url
      Checksum64    = $KSPdata.'ksp-client-x64.exe'.digest
      ARM64URL      = $DLBase + $KSPdata.'ksp-client-arm64.exe'.url
      ChecksumARM64 = $KSPdata.'ksp-client-arm64.exe'.digest

   }
}

function global:au_SearchReplace {
    @{
       "tools\chocolateyInstall.ps1" = @{
          "(^\s*Checksum\s*=\s*)('.*')"         = "`$1'$($Latest.Checksum32)'"
          "(^\s*Checksum64\s*=\s*)('.*')"       = "`$1'$($Latest.Checksum64)'"
          "(^\s*[$]ARM64Checksum\s*=\s*)('.*')" = "`$1'$($Latest.ChecksumARM64)'"
       }
    }
}

Update-Package -ChecksumFor none
