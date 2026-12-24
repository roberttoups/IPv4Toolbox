[CmdletBinding()]
param(
  [Parameter(Mandatory = $true)]
  [string]$Destination
)

$ErrorActionPreference = 'Stop'
$source = Split-Path -Parent $PSScriptRoot
if (Test-Path -LiteralPath $Destination) {
  throw "Package destination already exists: $Destination"
}
# Only copy tracked release files: ignored or untracked local files may be private.
$files = @(git -C $source -c core.quotepath=false ls-files -- 'IPv4Toolbox.psd1' 'IPv4Toolbox.psm1' 'LICENSE' 'README.md' 'Public/*.ps1' 'Private/*.ps1' 'en-US/*.xml' 'Docs/*.md' 'Examples/Graphics/*.gif')
if ($LASTEXITCODE -ne 0 -or $files.Count -eq 0) {
  throw 'Unable to list tracked release files with git.'
}
New-Item -ItemType Directory -Path $Destination -ErrorAction Stop | Out-Null
foreach ($item in $files) {
  if ($item.StartsWith('"')) { throw "Unsupported quoted git path: $item" }
  $target = Join-Path $Destination $item
  $parent = Split-Path -Parent $target
  if (-not (Test-Path -LiteralPath $parent)) {
    New-Item -ItemType Directory -Path $parent -Force -ErrorAction Stop | Out-Null
  }
  Copy-Item -LiteralPath (Join-Path $source $item) -Destination $target -ErrorAction Stop
}
Test-ModuleManifest -Path (Join-Path $Destination 'IPv4Toolbox.psd1') -ErrorAction Stop | Out-Null
