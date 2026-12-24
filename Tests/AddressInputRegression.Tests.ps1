BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Address input handling' {
  It 'finds addresses separated by tabs, newlines, and carriage returns' {
    $text = "one`t192.0.2.1`ttwo`r`n198.51.100.2`tend"
    $result = @(Find-IPv4Address -Text $text)
    $result.Count | Should -Be 2
    $result[0] | Should -Be '192.0.2.1'
    $result[1] | Should -Be '198.51.100.2'
  }

  It 'does not return an invalid public IP response: <Response>' -TestCases @(
    @{ Response = '2001:db8::1' }
    @{ Response = '<html>error</html>' }
    @{ Response = '999.1.2.3' }
    @{ Response = '' }
  ) {
    param($Response)
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox { [PSCustomObject]@{ Content = $Response } }
    Get-MyPublicIP | Should -BeNullOrEmpty
  }
}
