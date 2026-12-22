BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Invoke-IPv4GeoLookup' {
  It 'parses a successful response and adds a map reference' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox {
      [PSCustomObject]@{ Content = '{"status":"success","lat":-27.4766,"lon":153.0166,"query":"1.1.1.1"}' }
    }
    $result = Invoke-IPv4GeoLookup -IPv4Address '1.1.1.1'
    $result.status | Should -Be 'success'
    $result.query | Should -Be '1.1.1.1'
    $result.mapReference | Should -Be 'https://www.google.com/maps?q=-27.4766,153.0166'
    Should -Invoke Invoke-WebRequest -ModuleName IPv4Toolbox -Times 1 -Exactly -Scope It
  }

  It 'returns a service failure without a map reference' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox {
      [PSCustomObject]@{ Content = '{"status":"fail","message":"reserved range","query":"10.0.0.1"}' }
    }
    $result = Invoke-IPv4GeoLookup -IPv4Address '10.0.0.1'
    $result.status | Should -Be 'fail'
    $result.message | Should -Be 'reserved range'
    $result.PSObject.Properties.Name | Should -Not -Contain 'mapReference'
  }
}
