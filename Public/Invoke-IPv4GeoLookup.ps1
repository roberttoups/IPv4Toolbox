<#
.SYNOPSIS

  Returns GeoIP information from ipwho.is over HTTPS.

.DESCRIPTION

  Returns GeoIP information from ipwho.is over HTTPS. Available fields depend on the provider.

.PARAMETER IPv4Address

  The non-RFC 1918 IPv4 Address to obtain the GeoIP information.

.EXAMPLE

  Invoke-IPv4GeoLookup -IPv4Address 1.1.1.1

  status       : success
  country      : Australia
  countryCode  : AU
  region       : QLD
  regionName   : Queensland
  city         : South Brisbane
  zip          : 4101
  lat          : -27.4766
  lon          : 153.0166
  timezone     : Australia/Brisbane
  isp          : Cloudflare, Inc
  org          : APNIC and Cloudflare DNS Resolver project
  as           : AS13335 Cloudflare, Inc.
  query        : 1.1.1.1
  mapReference : https://www.google.com/maps?q=-27.4766,153.0166

.NOTES

  The free provider endpoint is limited to 1,000 requests per day per client IP.

.LINK

  http://www.github.com/roberttoups/IPv4Toolbox

#>
function Invoke-IPv4GeoLookup {
  [CmdletBinding()]
  param (
    # The non-RFC 1918 IPv4 Address to obtain the GeoIP information.
    [Parameter(
      HelpMessage = 'The non-RFC 1918 IPv4 Address to obtain the GeoIP information.',
      ValueFromPipeline = $true,
      Mandatory = $true
    )]
    [ValidatePattern(
      '^(?:(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.){3}(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])$'
    )]
    [String]
    $IPv4Address
  )

  begin {}

  process {
    $Uri = "https://ipwho.is/$IPv4Address"
    Write-Verbose -Message "Invoking $Uri"
    $Response = Invoke-WebRequest -Uri $Uri -ErrorAction Stop |
      Select-Object -ExpandProperty 'Content' |
      ConvertFrom-Json
    if(-not $Response.success) {
      return [PSCustomObject]@{
        status = 'fail'
        message = $Response.message
        query = $IPv4Address
      }
    }
    $As = if($null -ne $Response.connection.asn) {
      "AS$($Response.connection.asn) $($Response.connection.org)".Trim()
    } else { $null }
    $Output = [PSCustomObject]@{
      status = 'success'
      country = $Response.country
      countryCode = $Response.country_code
      region = $Response.region_code
      regionName = $Response.region
      city = $Response.city
      zip = $Response.postal
      lat = $Response.latitude
      lon = $Response.longitude
      timezone = $Response.timezone.id
      isp = $Response.connection.isp
      org = $Response.connection.org
      as = $As
      query = $IPv4Address
    }
    if($null -ne $Output.lat -and $null -ne $Output.lon) {
      $Latitude = [Convert]::ToString($Output.lat, [Globalization.CultureInfo]::InvariantCulture)
      $Longitude = [Convert]::ToString($Output.lon, [Globalization.CultureInfo]::InvariantCulture)
      Add-Member -InputObject $Output -MemberType 'NoteProperty' -Name 'mapReference' -Value "https://www.google.com/maps?q=$Latitude,$Longitude"
    }
    $Output
  }

  end {}

}
