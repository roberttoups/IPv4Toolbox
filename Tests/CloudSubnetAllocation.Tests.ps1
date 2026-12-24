BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Cloud subnet allocation estimates' {
  It 'keeps the existing AWS properties and reports the AWS allocation profile' {
    $result = Get-SubnetInformation -CIDR '10.12.0.0/21' -CloudProvider AWS

    $result.AWSFirstIPv4Address | Should -Be '10.12.0.4'
    $result.AWSTotalHosts | Should -Be 2043
    $result.CloudAllocation.Provider | Should -Be 'AWS'
    $result.CloudAllocation.FirstIPv4Address | Should -Be '10.12.0.4'
    $result.CloudAllocation.LastIPv4Address | Should -Be '10.12.7.254'
    $result.CloudAllocation.AssignableAddresses | Should -Be 2043
  }

  It 'uses the five-address Azure reservation' {
    $result = Get-SubnetInformation -CIDR '10.12.0.0/21' -CloudProvider Azure

    $result.CloudAllocation.FirstIPv4Address | Should -Be '10.12.0.4'
    $result.CloudAllocation.LastIPv4Address | Should -Be '10.12.7.254'
    $result.CloudAllocation.AssignableAddresses | Should -Be 2043
  }

  It 'uses the four-address Google Cloud primary reservation' {
    $result = Get-SubnetInformation -CIDR '10.12.0.0/24' -CloudProvider GCP

    $result.CloudAllocation.RangeType | Should -Be 'Primary'
    $result.CloudAllocation.FirstIPv4Address | Should -Be '10.12.0.2'
    $result.CloudAllocation.LastIPv4Address | Should -Be '10.12.0.253'
    $result.CloudAllocation.AssignableAddresses | Should -Be 252
  }

  It 'uses all addresses in a Google Cloud secondary range' {
    $result = Get-SubnetInformation -CIDR '10.12.0.0/24' -CloudProvider GCP -GoogleCloudRangeType Secondary

    $result.CloudAllocation.RangeType | Should -Be 'Secondary'
    $result.CloudAllocation.FirstIPv4Address | Should -Be '10.12.0.0'
    $result.CloudAllocation.LastIPv4Address | Should -Be '10.12.0.255'
    $result.CloudAllocation.AssignableAddresses | Should -Be 256
  }

  It 'uses the three-address OCI reservation at the smallest supported subnet' {
    $result = Get-SubnetInformation -CIDR '192.0.2.0/30' -CloudProvider OCI

    $result.CloudAllocation.FirstIPv4Address | Should -Be '192.0.2.2'
    $result.CloudAllocation.LastIPv4Address | Should -Be '192.0.2.2'
    $result.CloudAllocation.AssignableAddresses | Should -Be 1
  }

  It 'returns no cloud estimate when the prefix is outside the provider limits' -TestCases @(
    @{ CloudProvider = 'AWS'; CIDR = '10.0.0.0/15' }
    @{ CloudProvider = 'Azure'; CIDR = '10.0.0.0/30' }
    @{ CloudProvider = 'GCP'; CIDR = '10.0.0.0/30' }
    @{ CloudProvider = 'OCI'; CIDR = '10.0.0.0/31' }
  ) {
    param($CloudProvider, $CIDR)

    $result = Get-SubnetInformation -CIDR $CIDR -CloudProvider $CloudProvider
    $result.CloudAllocation | Should -BeNullOrEmpty
  }

  It 'calculates AWS allocation for publicly routable VPC address space' {
    $result = Get-SubnetInformation -CIDR '203.0.113.0/24' -CloudProvider AWS
    $result.CloudAllocation.FirstIPv4Address | Should -Be '203.0.113.4'
    $result.CloudAllocation.AssignableAddresses | Should -Be 251
  }

  It 'leaves the cloud allocation empty when no provider is selected' {
    $result = Get-SubnetInformation -CIDR '10.12.0.0/24'
    $result.CloudAllocation | Should -BeNullOrEmpty
  }
}

Describe 'ipcalc-style subnet details' {
  It 'returns address, masks, network boundaries, binary forms, class, and scope' {
    $result = Get-SubnetInformation -CIDR '192.168.0.1/24'

    $result.Address | Should -Be '192.168.0.1'
    $result.AddressBinary | Should -Be '11000000.10101000.00000000.00000001'
    $result.Netmask | Should -Be '255.255.255.0'
    $result.NetmaskBinary | Should -Be '11111111.11111111.11111111.00000000'
    $result.Wildcard | Should -Be '0.0.0.255'
    $result.WildcardBinary | Should -Be '00000000.00000000.00000000.11111111'
    $result.Network | Should -Be '192.168.0.0/24'
    $result.NetworkBinary | Should -Be '11000000.10101000.00000000.00000000'
    $result.HostMin | Should -Be '192.168.0.1'
    $result.HostMinBinary | Should -Be '11000000.10101000.00000000.00000001'
    $result.HostMax | Should -Be '192.168.0.254'
    $result.HostMaxBinary | Should -Be '11000000.10101000.00000000.11111110'
    $result.Broadcast | Should -Be '192.168.0.255'
    $result.BroadcastBinary | Should -Be '11000000.10101000.00000000.11111111'
    $result.HostsPerNetwork | Should -Be 254
    $result.AddressClass | Should -Be 'Class C'
    $result.AddressScope | Should -Be 'Private Internet'
  }

  It 'uses both addresses as hosts in an RFC 3021 point-to-point subnet' {
    $result = Get-SubnetInformation -CIDR '192.0.2.0/31'

    $result.HostMin | Should -Be '192.0.2.0'
    $result.HostMax | Should -Be '192.0.2.1'
    $result.HostsPerNetwork | Should -Be 2
  }
}
