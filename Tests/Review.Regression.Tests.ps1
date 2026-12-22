BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Regression coverage for address handling' {
  It 'recognizes the boundaries of the link-local range' {
    Test-PrivateIPv4Address '169.254.0.0' | Should -BeTrue
    Test-PrivateIPv4Address '169.254.255.255' | Should -BeTrue
    Test-PrivateIPv4Address '169.253.255.255' | Should -BeFalse
    Test-PrivateIPv4Address '169.255.0.0' | Should -BeFalse
  }

  It 'converts every address in an array independently' {
    $result = @(ConvertTo-InverseAddress -IPv4Address @('192.168.1.1', '10.2.3.4'))
    $result.Count | Should -Be 2
    $result[0] | Should -Be '1.1.168.192.in-addr.arpa'
    $result[1] | Should -Be '4.3.2.10.in-addr.arpa'
  }
}
