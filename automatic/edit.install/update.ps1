import-module chocolatey-au

function global:au_GetLatest {
   $Repo = 'https://github.com/microsoft/edit'
   $Release = Get-LatestReleaseOnGitHub -URL $Repo

   $version = $Release.Tag.trim('v.')
   
   $Asset = $Release.Assets | Where-Object { $_.FileName -match "x86.*\.exe$" } | Select-Object -First 1 
   $ARM64Asset = $Release.Assets | Where-Object { $_.FileName -match 'aarch64.*\.exe$' } | Select-Object -First 1 

   return @{ 
      Version       = $version
      URL32         = $Asset.DownloadURL
      Checksum32    = $Asset.SHA256
      ARM64URL      = $ARM64Asset.DownloadURL
      ARM64Checksum = $ARM64Asset.SHA256
      URL64         = $ARM64Asset.DownloadURL # This is to trick AU's Get-Remote Files into downloading the ARM64 file
   }
}


function global:au_SearchReplace {
   @{
      "legal\VERIFICATION.md" = @{
            "(^- Version\s*:).*"       = "`${1} $($Latest.Version)"
            "(^- URL\s*:).*"           = "`${1} $($Latest.URL32)"
            "(^- Checksum\s*:).*"      = "`${1} $($Latest.Checksum32)"
            "(^- ARM64 URL\s*:).*"      = "`${1} $($Latest.ARM64URL)"
            "(^- ARM64 Checksum\s*:).*" = "`${1} $($Latest.ARM64Checksum)"
      }
   }
}

function global:au_BeforeUpdate() { 
   Write-host "Downloading Edit $($Latest.Version) installer files"
   Get-RemoteFiles -Purge -nosuffix
}

update -ChecksumFor none
