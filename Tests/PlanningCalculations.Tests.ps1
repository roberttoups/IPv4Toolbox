Describe 'IPv4 planning calculations' {
  BeforeAll { Import-Module (Join-Path $PSScriptRoot '../IPv4Toolbox.psd1') -Force }

  It 'sizes a subnet for the smallest suitable host count' {
    (Get-IPv4SubnetForHostCount -RequiredHosts 254).Prefix | Should -Be 24
    (Get-IPv4SubnetForHostCount -RequiredHosts 2).Prefix | Should -Be 31
    (Get-IPv4SubnetForHostCount -RequiredHosts 1).Prefix | Should -Be 32
  }

  It 'identifies overlap and containment relationships' {
    (Compare-IPv4Subnet -CIDR1 '10.0.0.0/24' -CIDR2 '10.0.0.0/25').Relationship | Should -Be 'Contains'
    (Compare-IPv4Subnet -CIDR1 '10.0.0.0/24' -CIDR2 '10.0.1.0/24').Relationship | Should -Be 'Disjoint'
    (Compare-IPv4Subnet -CIDR1 '10.0.0.0/25' -CIDR2 '10.0.0.0/24').Relationship | Should -Be 'ContainedBy'
  }

  It 'summarizes adjacent routes and retains gaps' {
    @(Merge-IPv4Route -CIDR @('10.0.0.0/25','10.0.0.128/25')) | Should -Be @('10.0.0.0/24')
    @(Merge-IPv4Route -CIDR @('10.0.0.0/24','10.0.2.0/24')) | Should -Be @('10.0.0.0/24','10.0.2.0/24')
  }

  It 'allocates variable-size subnets largest first within the parent' {
    $plan = @(New-IPv4VLSMPlan -ParentCIDR '10.0.0.0/24' -Requirements @(@{Name='app';Hosts=50},@{Name='db';Hosts=20}))
    $plan[0].Name | Should -Be 'app'
    $plan[0].CIDR | Should -Be '10.0.0.0/26'
    $plan[1].CIDR | Should -Be '10.0.0.64/27'
  }

  It 'uses every address in AWS BYOIP subnets' {
    $result = Get-SubnetInformation -CIDR '198.51.100.0/24' -CloudProvider AWS -AWSRangeType BYOIP
    $result.CloudAllocation.FirstIPv4Address | Should -Be '198.51.100.0'
    $result.CloudAllocation.LastIPv4Address | Should -Be '198.51.100.255'
    $result.CloudAllocation.AssignableAddresses | Should -Be 256
  }
}
