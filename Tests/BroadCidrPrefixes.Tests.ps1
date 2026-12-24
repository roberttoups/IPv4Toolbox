BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Broad IPv4 subnet prefixes' {
  It 'calculates the entire IPv4 address space for <InputForm>' -TestCases @(
    @{ InputForm = 'prefix'; Parameters = @{ IPv4Address = '8.8.8.8'; Prefix = 0 } }
    @{ InputForm = 'mask'; Parameters = @{ IPv4Address = '8.8.8.8'; SubnetMask = '0.0.0.0' } }
    @{ InputForm = 'CIDR'; Parameters = @{ CIDR = '8.8.8.8/0' } }
  ) {
    param($InputForm, $Parameters)
    $result = Get-SubnetInformation @Parameters
    $result.Subnet | Should -Be '0.0.0.0/0'
    $result.TotalAddresses | Should -Be 4294967296
    $result.TotalHosts | Should -Be 4294967294
    $result.FirstIPv4Address | Should -Be '0.0.0.1'
    $result.LastIPv4Address | Should -Be '255.255.255.254'
  }

  It 'calculates a /7 using its subnet mask' {
    $result = Get-SubnetInformation -IPv4Address '3.1.2.3' -SubnetMask '254.0.0.0'
    $result.Subnet | Should -Be '2.0.0.0/7'
    $result.TotalAddresses | Should -Be 33554432
  }

  It 'maps each broad prefix to its equivalent subnet mask' -TestCases @(
    @{ Prefix = 0; Mask = '0.0.0.0' }
    @{ Prefix = 1; Mask = '128.0.0.0' }
    @{ Prefix = 2; Mask = '192.0.0.0' }
    @{ Prefix = 3; Mask = '224.0.0.0' }
    @{ Prefix = 4; Mask = '240.0.0.0' }
    @{ Prefix = 5; Mask = '248.0.0.0' }
    @{ Prefix = 6; Mask = '252.0.0.0' }
    @{ Prefix = 7; Mask = '254.0.0.0' }
  ) {
    param($Prefix, $Mask)
    $byPrefix = Get-SubnetInformation -IPv4Address '203.0.113.1' -Prefix $Prefix
    $byMask = Get-SubnetInformation -IPv4Address '203.0.113.1' -SubnetMask $Mask
    $byPrefix.SubnetMask | Should -Be $Mask
    $byMask.Subnet | Should -Be $byPrefix.Subnet
    $byMask.TotalAddresses | Should -Be $byPrefix.TotalAddresses
  }

  It 'recognizes both boundaries of /0 as subnet members' {
    Test-IPv4AddressWithinSubnet -TestIPv4Address '0.0.0.0' -CIDR '1.2.3.4/0' | Should -BeTrue
    Test-IPv4AddressWithinSubnet -TestIPv4Address '255.255.255.255' -IPv4Address '1.2.3.4' -Prefix 0 | Should -BeTrue
  }

  It 'rejects broad enumeration and sorting before expansion' {
    { Out-SubnetRange -CIDR '0.0.0.0/0' } | Should -Throw '*exceeds the limit*'
    { Invoke-IPv4ListSort -IPv4AddressList '0.0.0.0/0' } | Should -Throw '*exceeds the limit*'
  }

  It 'checks the enumeration budget and accepts an explicit override' {
    { Out-SubnetRange -CIDR '192.0.2.0/29' -MaxAddresses 5 } | Should -Throw '*exceeds the limit*'
    @(Out-SubnetRange -CIDR '192.0.2.0/29' -MaxAddresses 6).Count | Should -Be 6
    @(Invoke-IPv4ListSort -IPv4AddressList '192.0.2.0/29' -MaxAddresses 6).Count | Should -Be 6
  }

  It 'splits /0 into two /1 subnets but rejects excessive output' {
    $result = @(Split-Subnet -Subnet '0.0.0.0' -Prefix 0 -TargetPrefix 1 -MaxSubnets 2)
    $result.Count | Should -Be 2
    $result[0].Subnet | Should -Be '0.0.0.0/1'
    $result[1].Subnet | Should -Be '128.0.0.0/1'
    { Split-Subnet -Subnet '0.0.0.0' -Prefix 0 -TargetPrefix 32 } | Should -Throw '*exceeds the limit*'
  }
}
