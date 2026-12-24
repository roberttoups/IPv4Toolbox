BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Get-SubnetInformation privacy suppression' {
  It 'suppresses privacy and AWS properties for <InputForm>' -TestCases @(
    @{ InputForm = 'prefix'; Parameters = @{ IPv4Address = '10.0.0.1'; Prefix = 24 } }
    @{ InputForm = 'CIDR'; Parameters = @{ CIDR = '10.0.0.1/24' } }
    @{ InputForm = 'mask'; Parameters = @{ IPv4Address = '10.0.0.1'; SubnetMask = '255.255.255.0' } }
  ) {
    param($InputForm, $Parameters)
    $result = Get-SubnetInformation @Parameters -NoPrivateAddressSpace
    $result.Subnet | Should -Be '10.0.0.0/24'
    $result.PrivateAddressSpace | Should -BeNullOrEmpty
    $result.AWSFirstIPv4Address | Should -BeNullOrEmpty
    $result.AWSTotalHosts | Should -BeNullOrEmpty
  }
}
