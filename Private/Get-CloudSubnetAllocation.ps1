function Get-CloudSubnetAllocation {
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param (
    [Parameter(Mandatory = $true)]
    [ValidateSet('AWS', 'Azure', 'GCP', 'OCI')]
    [String]
    $CloudProvider,

    [Parameter(Mandatory = $true)]
    [ValidateRange(0, 32)]
    [Int32]
    $Prefix,

    [Parameter(Mandatory = $true)]
    [Int64]
    $StartingAddress,

    [Parameter(Mandatory = $true)]
    [Int64]
    $EndingAddress,

    [ValidateSet('Primary', 'Secondary')]
    [String]
    $GoogleCloudRangeType = 'Primary'
  )

  $ProviderRules = @{
    AWS   = @{ MinimumPrefix = 16; MaximumPrefix = 28; FirstOffset = 4; LastOffset = 1 }
    Azure = @{ MinimumPrefix = 2; MaximumPrefix = 29; FirstOffset = 4; LastOffset = 1 }
    GCP   = @{ MinimumPrefix = 4; MaximumPrefix = 29; FirstOffset = 2; LastOffset = 2 }
    OCI   = @{ MinimumPrefix = 16; MaximumPrefix = 30; FirstOffset = 2; LastOffset = 1 }
  }
  $Rules = $ProviderRules[$CloudProvider]

  if($Prefix -lt $Rules.MinimumPrefix -or $Prefix -gt $Rules.MaximumPrefix) {
    return $null
  }
  if($CloudProvider -eq 'GCP' -and $GoogleCloudRangeType -eq 'Secondary') {
    # Google Cloud secondary ranges do not reserve subnet boundary addresses.
    $Rules = @{ FirstOffset = 0; LastOffset = 0 }
  }

  $AssignableAddresses = ($EndingAddress - $StartingAddress + 1) - $Rules.FirstOffset - $Rules.LastOffset
  if($AssignableAddresses -le 0) {
    return $null
  }

  [PSCustomObject]@{
    Provider              = $CloudProvider
    RangeType             = if($CloudProvider -eq 'GCP') { $GoogleCloudRangeType } else { $null }
    FirstIPv4Address      = ConvertTo-IPv4 -Integer ($StartingAddress + $Rules.FirstOffset)
    LastIPv4Address       = ConvertTo-IPv4 -Integer ($EndingAddress - $Rules.LastOffset)
    AssignableAddresses   = $AssignableAddresses
  }
}
