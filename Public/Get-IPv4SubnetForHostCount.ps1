<#
.SYNOPSIS

  Finds the smallest IPv4 prefix that can hold a requested number of hosts.

.DESCRIPTION

  Returns the prefix, total addresses, and usable capacity. One address uses /32 and two use /31; larger subnets reserve network and broadcast addresses.

.PARAMETER RequiredHosts

  Number of usable host addresses required.

.EXAMPLE

  Get-IPv4SubnetForHostCount -RequiredHosts 100

  Returns a /25 sizing result.

.NOTES

  The CIDR property uses 0.0.0.0 as a placeholder network address.

#>

function Get-IPv4SubnetForHostCount {
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param([Parameter(Mandatory)][ValidateRange(1, 4294967294)][Int64]$RequiredHosts)
  if($RequiredHosts -eq 1) { $prefix = 32; $total = 1; $usable = 1 }
  else {
  $prefix = 32
  while($prefix -gt 0) {
    $prefix--
    $total = [Int64][Math]::Pow(2, 32 - $prefix)
    $usable = if($prefix -ge 31) { $total } else { $total - 2 }
    if($usable -ge $RequiredHosts) { break }
  }
  }
  [pscustomobject]@{ RequiredHosts = $RequiredHosts; Prefix = $prefix; CIDR = "0.0.0.0/$prefix"; SubnetMask = ConvertTo-IPv4 -Integer ([Int64][Math]::Pow(2,32) - [Int64][Math]::Pow(2,32-$prefix)); TotalAddresses = $total; UsableHosts = $usable }
}
