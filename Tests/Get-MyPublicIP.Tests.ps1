BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Get-MyPublicIP' {
  Context 'when the service responds' {
    BeforeEach {
      Mock Invoke-WebRequest -ModuleName IPv4Toolbox { [PSCustomObject]@{ Content = " 203.0.113.5`n" } }
    }

    It 'returns the trimmed response from the requested service' -TestCases @(
      @{ Uri = 'https://ipv4.icanhazip.com' }
      @{ Uri = 'https://v4.ident.me' }
      @{ Uri = 'https://ifconfig.me/ip' }
      @{ Uri = 'https://ipinfo.io/ip' }
    ) {
      param($Uri)
      $expectedUri = $Uri
      Get-MyPublicIP -Uri $Uri | Should -Be '203.0.113.5'
      Should -Invoke Invoke-WebRequest -ModuleName IPv4Toolbox -Times 1 -Exactly -ParameterFilter { $Uri -eq $expectedUri } -Scope It
    }
  }

  It 'returns no result when the service fails' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox { throw 'network failure' }
    Get-MyPublicIP | Should -BeNullOrEmpty
  }
}
