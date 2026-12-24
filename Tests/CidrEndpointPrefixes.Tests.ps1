BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Point-to-point and host subnet prefixes' {
  It 'treats both addresses of a /31 as usable for <InputForm>' -TestCases @(
    @{ InputForm = 'prefix'; Parameters = @{ IPv4Address = '192.0.2.1'; Prefix = 31 } }
    @{ InputForm = 'mask'; Parameters = @{ IPv4Address = '192.0.2.1'; SubnetMask = '255.255.255.254' } }
    @{ InputForm = 'CIDR'; Parameters = @{ CIDR = '192.0.2.1/31' } }
  ) {
    param($InputForm, $Parameters)
    $subnet = Get-SubnetInformation @Parameters
    $subnet.Subnet | Should -Be '192.0.2.0/31'
    $subnet.FirstIPv4Address | Should -Be '192.0.2.0'
    $subnet.LastIPv4Address | Should -Be '192.0.2.1'
    $subnet.TotalAddresses | Should -Be 2
    $subnet.TotalHosts | Should -Be 2
  }

  It 'treats a /32 as a single usable host for <InputForm>' -TestCases @(
    @{ InputForm = 'prefix'; Parameters = @{ IPv4Address = '255.255.255.255'; Prefix = 32 } }
    @{ InputForm = 'mask'; Parameters = @{ IPv4Address = '255.255.255.255'; SubnetMask = '255.255.255.255' } }
    @{ InputForm = 'CIDR'; Parameters = @{ CIDR = '255.255.255.255/32' } }
  ) {
    param($InputForm, $Parameters)
    $subnet = Get-SubnetInformation @Parameters
    $subnet.FirstIPv4Address | Should -Be '255.255.255.255'
    $subnet.LastIPv4Address | Should -Be '255.255.255.255'
    $subnet.TotalAddresses | Should -Be 1
    $subnet.TotalHosts | Should -Be 1
  }

  It 'enumerates, sorts, and tests /31 and /32 addresses' {
    @(Out-SubnetRange -CIDR '192.0.2.0/31') | Should -Be @('192.0.2.0', '192.0.2.1')
    @(Out-SubnetRange -CIDR '192.0.2.1/32') | Should -Be @('192.0.2.1')
    @(Invoke-IPv4ListSort -IPv4AddressList '192.0.2.0/31') | Should -Be @('192.0.2.0', '192.0.2.1')
    Test-IPv4AddressWithinSubnet -TestIPv4Address '192.0.2.1' -CIDR '192.0.2.0/31' | Should -BeTrue
    Test-IPv4AddressWithinSubnet -TestIPv4Address '192.0.2.0' -CIDR '192.0.2.1/32' | Should -BeFalse
  }

  It 'splits a /30 into two /31s and four /32s' {
    $pairs = @(Split-Subnet -Subnet '192.0.2.0' -Prefix 30 -TargetPrefix 31)
    $hosts = @(Split-Subnet -Subnet '192.0.2.0' -Prefix 30 -TargetPrefix 32)
    $pairs.Count | Should -Be 2
    $hosts.Count | Should -Be 4
    $pairs[1].Subnet | Should -Be '192.0.2.2/31'
    $hosts[3].Subnet | Should -Be '192.0.2.3/32'
  }

  It 'counts both /31 addresses against the sort limit' {
    { Invoke-IPv4ListSort -IPv4AddressList '192.0.2.0/31' -MaxAddresses 1 } | Should -Throw '*exceeds the limit*'
    @(Invoke-IPv4ListSort -IPv4AddressList '192.0.2.0/31' -MaxAddresses 2).Count | Should -Be 2
  }
}
