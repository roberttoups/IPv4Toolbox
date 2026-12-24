BeforeAll {
  $source = Split-Path -Parent $PSScriptRoot
  $package = Join-Path $TestDrive 'IPv4Toolbox'
  & (Join-Path $source 'scripts/New-ReleasePackage.ps1') -Destination $package
}

Describe 'Release package' {
  It 'contains a valid manifest and can be imported in a fresh PowerShell process' {
    $manifest = Test-ModuleManifest -Path (Join-Path $package 'IPv4Toolbox.psd1') -ErrorAction Stop
    $manifest.Name | Should -Be 'IPv4Toolbox'
    $script = 'param($path) $ErrorActionPreference = ''Stop''; Import-Module $path -Force; if (@(Get-Command -Module IPv4Toolbox).Count -ne 13) { exit 1 }; if (-not (Get-Help Get-SubnetInformation -Parameter CIDR)) { exit 1 }'
    $scriptPath = Join-Path $TestDrive 'smoke.ps1'
    Set-Content -LiteralPath $scriptPath -Value $script
    & pwsh -NoProfile -File $scriptPath (Join-Path $package 'IPv4Toolbox.psd1')
    $LASTEXITCODE | Should -Be 0
  }

  It 'includes the README documentation and graphics links' {
    $readme = Get-Content (Join-Path $package 'README.md') -Raw
    $links = [regex]::Matches($readme, '\]\((Docs|Examples)/([^)]*)\)')
    $links.Count | Should -BeGreaterThan 0
    foreach ($link in $links) {
      Test-Path -LiteralPath (Join-Path $package $link.Groups[1].Value $link.Groups[2].Value) | Should -BeTrue -Because $link.Value
    }
  }

  It 'refuses to overwrite an existing destination' {
    { & (Join-Path $source 'scripts/New-ReleasePackage.ps1') -Destination $package } | Should -Throw '*already exists*'
  }

  It 'does not include untracked files from a developer checkout' {
    $checkout = Join-Path $TestDrive 'untracked-checkout'
    git clone --quiet --no-hardlinks $source $checkout
    $LASTEXITCODE | Should -Be 0
    $scripts = Join-Path $checkout 'scripts'
    New-Item -ItemType Directory -Path $scripts -Force | Out-Null
    Copy-Item (Join-Path $source 'scripts/New-ReleasePackage.ps1') $scripts -Force
    $untracked = Join-Path $checkout 'Examples/Graphics/not-for-release.gif'
    Set-Content -LiteralPath $untracked -Value 'untracked file'
    $staged = Join-Path $TestDrive 'untracked-package'
    & (Join-Path $scripts 'New-ReleasePackage.ps1') -Destination $staged
    Test-Path (Join-Path $staged 'Examples/Graphics/not-for-release.gif') | Should -BeFalse
  }
}
