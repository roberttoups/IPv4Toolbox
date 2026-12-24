function Get-PrivateIPv4Range {
  [CmdletBinding()]
  param()

  # Keep the ranges in one place for individual address and subnet checks.
  DATA {
    @{ FirstIPv4Address = '10.0.0.0'; LastIPv4Address = '10.255.255.255' }
    @{ FirstIPv4Address = '172.16.0.0'; LastIPv4Address = '172.31.255.255' }
    @{ FirstIPv4Address = '192.168.0.0'; LastIPv4Address = '192.168.255.255' }
    @{ FirstIPv4Address = '100.64.0.0'; LastIPv4Address = '100.127.255.255' }
    @{ FirstIPv4Address = '169.254.0.0'; LastIPv4Address = '169.254.255.255' }
    @{ FirstIPv4Address = '192.0.0.0'; LastIPv4Address = '192.0.0.255' }
  }
}
