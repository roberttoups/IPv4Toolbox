BeforeAll {
  Import-Module (Join-Path (Split-Path $PSScriptRoot -Parent) 'IPv4Toolbox.psd1') -Force
}

Describe 'Invoke-IPv4GeoLookup' {
  It 'parses a successful response and adds a map reference' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox {
      [PSCustomObject]@{ Content = '{"success":true,"latitude":-27.4766,"longitude":153.0166,"ip":"1.1.1.1","country":"Australia","country_code":"AU","region":"Queensland","region_code":"QLD","city":"Brisbane","postal":"4101","connection":{"asn":13335,"isp":"Cloudflare","org":"Cloudflare"},"timezone":{"id":"Australia/Brisbane"}}' }
    }
    $result = Invoke-IPv4GeoLookup -IPv4Address '1.1.1.1'
    $result.status | Should -Be 'success'
    $result.query | Should -Be '1.1.1.1'
    $result.countryCode | Should -Be 'AU'
    $result.region | Should -Be 'QLD'
    $result.timezone | Should -Be 'Australia/Brisbane'
    $result.as | Should -Be 'AS13335 Cloudflare'
    $result.mapReference | Should -Be 'https://www.google.com/maps?q=-27.4766,153.0166'
    Should -Invoke Invoke-WebRequest -ModuleName IPv4Toolbox -Times 1 -Exactly -ParameterFilter { $Uri -eq 'https://ipwho.is/1.1.1.1' } -Scope It
  }

  It 'returns a service failure without a map reference' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox {
      [PSCustomObject]@{ Content = '{"success":false,"message":"reserved range","ip":"10.0.0.1"}' }
    }
    $result = Invoke-IPv4GeoLookup -IPv4Address '10.0.0.1'
    $result.status | Should -Be 'fail'
    $result.message | Should -Be 'reserved range'
    $result.PSObject.Properties.Name | Should -Not -Contain 'mapReference'
  }

  It 'creates a map reference for zero latitude or longitude' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox {
      [PSCustomObject]@{ Content = '{"success":true,"latitude":0,"longitude":12}' }
    }
    (Invoke-IPv4GeoLookup -IPv4Address '1.1.1.1').mapReference | Should -Be 'https://www.google.com/maps?q=0,12'
  }

  It 'propagates network failures' {
    Mock Invoke-WebRequest -ModuleName IPv4Toolbox { throw 'network failure' }
    { Invoke-IPv4GeoLookup -IPv4Address '1.1.1.1' } | Should -Throw '*network failure*'
  }
}
