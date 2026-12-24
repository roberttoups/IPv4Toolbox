BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Invoke-IPv4ListSort input safety' {
  It 'rejects an oversized subnet before expanding it' {
    { Invoke-IPv4ListSort -IPv4AddressList '10.0.0.0/8' } | Should -Throw '*exceeds the limit*'
  }

  It 'counts cumulative addresses before deduplication' {
    { Invoke-IPv4ListSort -IPv4AddressList @('192.0.2.0/30', '192.0.2.0/30') -MaxAddresses 3 } | Should -Throw '*exceeds the limit*'
  }

  It 'allows an explicit higher limit' {
    $result = @(Invoke-IPv4ListSort -IPv4AddressList '192.0.2.0/29' -MaxAddresses 6)
    $result.Count | Should -Be 6
    $result[0] | Should -Be '192.0.2.1'
    $result[5] | Should -Be '192.0.2.6'
  }

  It 'rejects invalid input instead of silently dropping it' {
    { Invoke-IPv4ListSort -IPv4AddressList @('192.0.2.1', 'bad-input') } | Should -Throw '*not a valid IPv4*'
  }
}
