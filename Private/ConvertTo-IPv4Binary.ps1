function ConvertTo-IPv4Binary {
  [CmdletBinding()]
  [OutputType([String])]
  param (
    [Parameter(Mandatory = $true)]
    [ValidatePattern(
      '^(?:(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.){3}(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])$'
    )]
    [String]
    $IPv4Address
  )

  $OctetBits = foreach($Octet in ([System.Net.IPAddress]::Parse($IPv4Address).GetAddressBytes())) {
    [Convert]::ToString([Int32]$Octet, 2).PadLeft(8, '0')
  }
  $OctetBits -join '.'
}
