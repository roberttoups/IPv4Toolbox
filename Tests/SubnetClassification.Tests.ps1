BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Subnet address-space classification' {
  It 'classifies <Subnet> by the entire subnet range' -TestCases @(
    @{ Subnet = '192.0.0.0/8'; Expected = $false }
    @{ Subnet = '192.0.0.0/16'; Expected = $false }
    @{ Subnet = '192.0.0.0/24'; Expected = $true }
    @{ Subnet = '10.0.0.0/8'; Expected = $true }
    @{ Subnet = '172.16.0.0/12'; Expected = $true }
    @{ Subnet = '172.0.0.0/8'; Expected = $false }
    @{ Subnet = '169.254.0.0/16'; Expected = $true }
    @{ Subnet = '8.8.8.0/24'; Expected = $false }
  ) {
    param($Subnet, $Expected)
    (Get-SubnetInformation -CIDR $Subnet).PrivateAddressSpace | Should -Be $Expected
  }

  It 'does not populate AWS fields for a subnet that only overlaps a classified range' {
    $result = Get-SubnetInformation -CIDR '192.0.0.0/16'
    $result.AWSFirstIPv4Address | Should -BeNullOrEmpty
    $result.AWSTotalHosts | Should -BeNullOrEmpty
  }
}
