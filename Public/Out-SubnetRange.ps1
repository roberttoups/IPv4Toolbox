<#
.SYNOPSIS

  Outputs a list of IPv4 Addresses from a CIDR address range.

.DESCRIPTION

  Outputs a list of IPv4 Addresses from a CIDR address range.

.PARAMETER Subnet

  The subnet id of the IPv4 Address range

.PARAMETER SubnetMask

  The Subnet Mask of the IPv4 Address range

.PARAMETER Prefix

  The Prefix of the IPv4 Address range

.PARAMETER MaxAddresses

  Maximum number of usable addresses to enumerate. Defaults to 65536.

.EXAMPLE

  Out-SubnetRange -Subnet 192.168.1.0 -Prefix 28

  192.168.1.1
  192.168.1.2
  192.168.1.3
  192.168.1.4
  192.168.1.5
  192.168.1.6
  192.168.1.7
  192.168.1.8
  192.168.1.9
  192.168.1.10
  192.168.1.11
  192.168.1.12
  192.168.1.13
  192.168.1.14

.EXAMPLE

  Out-SubnetRange -Subnet 192.168.1.0 -SubnetMask 255.255.255.248

  192.168.1.1
  192.168.1.2
  192.168.1.3
  192.168.1.4
  192.168.1.5
  192.168.1.6

 .EXAMPLE

  Out-SubnetRange -CIDR 192.168.1.0/29

  192.168.1.1
  192.168.1.2
  192.168.1.3
  192.168.1.4
  192.168.1.5
  192.168.1.6

.NOTES

 This function will output usable IP space.
 Both addresses of a /31 and the single address of a /32 are included.

.LINK

 http://www.github.com/roberttoups/IPv4Toolbox

#>
function Out-SubnetRange {
  [CmdletBinding(
    DefaultParameterSetName = 'Prefix'
  )]
  param (
    # The Subnet to generate the individual IPv4 addresses.
    [Parameter(
      ParameterSetName = 'Prefix',
      Position = 0,
      Mandatory = $true,
      ValueFromPipeline = $true,
      HelpMessage = 'The Subnet to generate the individual IPv4 addresses.'
    )]
    [Alias('IPv4Address')]
    [ValidatePattern(
      '^(?:(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.){3}(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])$'
    )]
    [Parameter(
      ParameterSetName = 'SubnetMask',
      Mandatory = $true,
      HelpMessage = 'The Subnet to generate the individual IPv4 addresses.'
    )]
    [ValidatePattern(
      '^(?:(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.){3}(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])$'
    )]
    [String]
    $Subnet,

    # The Prefix of the Subnet.
    [Parameter(
      Mandatory = $false,
      HelpMessage = 'The Prefix of the Subnet.',
      ParameterSetName = 'Prefix'
    )]
    [ValidateRange(0 , 32)]
    [Int32]
    $Prefix = 24,

    # The Subnet Mask of the Subnet.
    [Parameter(
      Mandatory = $true,
      HelpMessage = 'The Subnet Mask of the Subnet.',
      ParameterSetName = 'SubnetMask'
    )]
    [Alias('Mask')]
    [ValidateSet(
      '0.0.0.0',
      '128.0.0.0',
      '192.0.0.0',
      '224.0.0.0',
      '240.0.0.0',
      '248.0.0.0',
      '252.0.0.0',
      '254.0.0.0',
      '255.0.0.0',
      '255.128.0.0',
      '255.192.0.0',
      '255.224.0.0',
      '255.240.0.0',
      '255.248.0.0',
      '255.252.0.0',
      '255.254.0.0',
      '255.255.0.0',
      '255.255.128.0',
      '255.255.192.0',
      '255.255.224.0',
      '255.255.240.0',
      '255.255.248.0',
      '255.255.252.0',
      '255.255.254.0',
      '255.255.255.0',
      '255.255.255.128',
      '255.255.255.192',
      '255.255.255.224',
      '255.255.255.240',
      '255.255.255.248',
      '255.255.255.252',
      '255.255.255.254',
      '255.255.255.255'
      # '255.0.0.0', '255.128.0.0', '255.192.0.0', '255.224.0.0', '255.240.0.0', '255.248.0.0', '255.252.0.0', '255.254.0.0', '255.255.0.0', '255.255.128.0', '255.255.192.0', '255.255.224.0', '255.255.240.0', '255.255.248.0', '255.255.252.0', '255.255.254.0', '255.255.255.0', '255.255.255.128', '255.255.255.192', '255.255.255.224', '255.255.255.240', '255.255.255.248', '255.255.255.252', '255.255.255.254', '255.255.255.255'
    )]
    [String]
    $SubnetMask,

    # The CIDR address
    [Parameter(
      Mandatory = $true,
      ParameterSetName = 'CIDR',
      HelpMessage = 'The CIDR address'
    )]
    [ValidatePattern(
      '^(?:(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])\.){3}(?:25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9][0-9]|[0-9])/([0-9]|[1-2][0-9]|3[0-2])$'
    )]
    [String]
    $CIDR,

    [ValidateScript({ $_ -ge 1 -and $_ -le 4294967296 })]
    [Int64]
    $MaxAddresses = 65536
  )

  begin {}

  process {
    Write-Verbose -Message "IPv4Address: $Subnet"
    Write-Verbose -Message "Parameter Set: $($PSCmdlet.ParameterSetName)"
    if($PSCmdlet.ParameterSetName -eq 'CIDR') {
      $Subnet = $CIDR.Split('/')[0]
      $Prefix = $CIDR.Split('/')[1]
    }
    if($PSCmdlet.ParameterSetName -eq 'Prefix') {
      $SubnetInformation = Get-SubnetInformation -IPv4Address $Subnet -Prefix $Prefix
    } elseif($PSCmdlet.ParameterSetName -eq 'CIDR') {
      $SubnetInformation = Get-SubnetInformation -IPv4Address $Subnet -Prefix $Prefix
    } elseif($PSCmdlet.ParameterSetName -eq 'SubnetMask') {
      $SubnetInformation = Get-SubnetInformation -IPv4Address $Subnet -SubnetMask $SubnetMask
    }
    if($SubnetInformation.TotalHosts -gt $MaxAddresses) {
      throw "Address count exceeds the limit of $MaxAddresses. Increase -MaxAddresses to enumerate more."
    }
    [Int64]$FirstIPv4Int64 = ConvertTo-Int64 -IPv4Address $SubnetInformation.FirstIPv4Address
    [Int64]$LastIPv4Int64 = ConvertTo-Int64 -IPv4Address $SubnetInformation.LastIPv4Address
    for ($i = $FirstIPv4Int64; $i -le $LastIPv4Int64; $i++) {
      ConvertTo-IPv4 -Integer $i
    }
  }

  end {}

}
