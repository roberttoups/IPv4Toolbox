function Get-IPv4AddressClassification {
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param (
    [Parameter(Mandatory = $true)]
    [String]
    $IPv4Address
  )

  $Octets = @($IPv4Address.Split('.') | ForEach-Object { [Int32]$_ })
  $AddressClass = if($Octets[0] -le 127) {
    'Class A'
  } elseif($Octets[0] -le 191) {
    'Class B'
  } elseif($Octets[0] -le 223) {
    'Class C'
  } elseif($Octets[0] -le 239) {
    'Class D'
  } else {
    'Class E'
  }

  $AddressScope = if(
    $Octets[0] -eq 10 -or
    ($Octets[0] -eq 172 -and $Octets[1] -ge 16 -and $Octets[1] -le 31) -or
    ($Octets[0] -eq 192 -and $Octets[1] -eq 168)
  ) {
    'Private Internet'
  } elseif($Octets[0] -eq 100 -and $Octets[1] -ge 64 -and $Octets[1] -le 127) {
    'Shared Address Space'
  } elseif($Octets[0] -eq 127) {
    'Loopback'
  } elseif($Octets[0] -eq 169 -and $Octets[1] -eq 254) {
    'Link-Local'
  } elseif($Octets[0] -eq 0) {
    'This Network'
  } elseif($Octets[0] -eq 255 -and $Octets[1] -eq 255 -and $Octets[2] -eq 255 -and $Octets[3] -eq 255) {
    'Limited Broadcast'
  } elseif($Octets[0] -ge 224 -and $Octets[0] -le 239) {
    'Multicast'
  } elseif($Octets[0] -ge 240) {
    'Reserved'
  } else {
    'Public Internet'
  }

  [PSCustomObject]@{
    AddressClass = $AddressClass
    AddressScope = $AddressScope
  }
}
