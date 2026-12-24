BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Reverse DNS input validation' {
  It 'converts <Name> to <Expected>' -TestCases @(
    @{ Name = '1.1.168.192.IN-ADDR.ARPA.'; Expected = '192.168.1.1' }
    @{ Name = '0.12.10.in-addr.arpa'; Expected = '10.12.0.0/24' }
    @{ Name = '12.10.In-Addr.Arpa.'; Expected = '10.12.0.0/16' }
    @{ Name = '10.in-addr.arpa'; Expected = '10.0.0.0/8' }
    @{ Name = '255.255.255.255.in-addr.arpa'; Expected = '255.255.255.255' }
  ) {
    param($Name, $Expected)
    ConvertFrom-InverseAddress $Name | Should -Be $Expected
  }

  It 'rejects malformed reverse name <Name>' -TestCases @(
    @{ Name = '999.foo.2.1.in-addr.arpa.evil' }
    @{ Name = '256.1.2.3.in-addr.arpa' }
    @{ Name = 'foo.1.in-addr.arpa' }
    @{ Name = '1..2.in-addr.arpa' }
    @{ Name = '1.2.3.4.5.in-addr.arpa' }
    @{ Name = '1.in-addr.arpa.evil' }
  ) {
    param($Name)
    { ConvertFrom-InverseAddress $Name } | Should -Throw
  }
}
