BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Test-IPv4AddressWithinSubnet' {
  It 'tests subnet boundaries for <Address> using CIDR' -TestCases @(
    @{ Address = '192.0.1.255'; Expected = $false }
    @{ Address = '192.0.2.0'; Expected = $true }
    @{ Address = '192.0.2.1'; Expected = $true }
    @{ Address = '192.0.2.254'; Expected = $true }
    @{ Address = '192.0.2.255'; Expected = $true }
    @{ Address = '192.0.3.0'; Expected = $false }
  ) {
    param($Address, $Expected)
    Test-IPv4AddressWithinSubnet -TestIPv4Address $Address -CIDR '192.0.2.42/24' | Should -Be $Expected
  }

  It 'includes network and broadcast addresses with the prefix parameter set' {
    Test-IPv4AddressWithinSubnet -TestIPv4Address '10.0.0.0' -IPv4Address '10.0.0.5' -Prefix 30 | Should -BeFalse
    Test-IPv4AddressWithinSubnet -TestIPv4Address '10.0.0.4' -IPv4Address '10.0.0.5' -Prefix 30 | Should -BeTrue
    Test-IPv4AddressWithinSubnet -TestIPv4Address '10.0.0.7' -IPv4Address '10.0.0.5' -Prefix 30 | Should -BeTrue
    Test-IPv4AddressWithinSubnet -TestIPv4Address '10.0.0.8' -IPv4Address '10.0.0.5' -Prefix 30 | Should -BeFalse
  }
}
