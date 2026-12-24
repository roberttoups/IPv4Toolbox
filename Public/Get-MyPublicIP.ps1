<#
.SYNOPSIS

  Returns the Public IPv4 Address of the client returned by a web API.

.DESCRIPTION

  Returns the Public IPv4 Address of the client returned by a web API.

.PARAMETER Uri

  This is the URI used to query the Public IPv4 Address. Valid URIs are http://icanhazip.com, http://ident.me, http://ifconfig.me/ip, & http://ipinfo.io/ip.

.EXAMPLE

  Get-MyPublicIP

  8.8.8.8

.EXAMPLE

  Get-MyPublicIP -Uri 'http://icanhazip.com'

  8.8.8.8


.NOTES

  This function depends on the traffic reaching the web based API not flowing through a proxy for most accurate results.

.LINK

  http://www.github.com/roberttoups/IPv4Toolbox

#>
function Get-MyPublicIP {
  [CmdletBinding()]
  [OutputType([String])]
  param (
    # The URI of the API Service.
    [Parameter(
      Position = 0,
      Mandatory = $false,
      HelpMessage = 'The URI of the API Service.'
    )]
    [ValidateSet(
      'https://ipv4.icanhazip.com',
      'https://v4.ident.me',
      'https://ifconfig.me/ip',
      'https://ipinfo.io/ip'
    )]
    [String]
    $Uri = 'https://ipinfo.io/ip'
  )

  begin {}

  process {
    Write-Verbose -Message "Querying $Uri"
    $ArgumentCollection = @{
      Uri         = $Uri
      ErrorAction = 'Stop'
    }
    try {
      $Result = ((Invoke-WebRequest @ArgumentCollection).Content).Trim()
      if(-not (Test-IPv4Address -IPv4Address $Result)) {
        throw 'The service did not return a valid IPv4 address.'
      }
      $Result
    } catch {
      $SpecificReason = "Unable to obtain a valid IPv4 address from $Uri."
      $ErrorMessage = $PSItem.Exception.Message
      Write-Verbose -Message "($ErrorMessage): $SpecificReason Exiting."
      $null
    }

  }

  end {}

}
