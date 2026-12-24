<#
.SYNOPSIS

  Converts an Inverse Address to either an IPv4 Address or Subnet in CIDR address format.

.DESCRIPTION

  Converts an Inverse Address to either an IPv4 Address or Subnet in CIDR address format.
  The DNS suffix is case-insensitive, and a trailing dot is accepted.

.PARAMETER InverseAddress

  The Inverse Address to convert to IPv4 Address or CIDR format.

.EXAMPLE

  ConvertFrom-InverseAddress -InverseAddress '12.0.12.10.in-addr.arpa'

  10.12.0.12

.EXAMPLE

  ConvertFrom-InverseAddress -InverseAddress '0.12.10.in-addr.arpa'

  10.12.0.0/24

.NOTES

.LINK

  http://www.github.com/roberttoups/IPv4Toolbox
#>
function ConvertFrom-InverseAddress {
  [CmdletBinding()]
  param (
    # The Inverse Address to convert to IPv4 Address or CIDR format.
    [Parameter(
      Position = 0,
      Mandatory = $true,
      ValueFromPipeline = $true,
      HelpMessage = 'The Inverse Address to convert to IPv4 Address or CIDR format.',
      ParameterSetName = 'InverseAddress'
    )]
    [ValidatePattern('^(?:(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.){1,4}in-addr\.arpa\.?\z')]
    [String]
    $InverseAddress
  )

  begin {}

  process {
    Write-Verbose -Message "Converting Inverse Address: $InverseAddress"
    $IPv4Address = $InverseAddress -replace '(?i)\.in-addr\.arpa\.?$', ''
    [System.Collections.ArrayList]$IPv4ElementList = $IPv4Address.Split('.')
    $IPv4ElementList.Reverse()
    $OctetCount = $IPv4ElementList.Count
    while($IPv4ElementList.Count -lt 4) {
      [void]$IPv4ElementList.Add('0')
    }
    $Output = $IPv4ElementList -join '.'
    if($OctetCount -lt 4) {
      $Output += "/$($OctetCount * 8)"
    }
    $Output
  }

  end {}

}
