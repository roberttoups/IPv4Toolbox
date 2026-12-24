<#
.SYNOPSIS

  Allocates named variable-length subnets from a parent IPv4 network.

.DESCRIPTION

  Allocates requirements largest first and returns named CIDRs, capacities, and host boundaries. Requirements that do not fit cause a terminating error.

.PARAMETER ParentCIDR

  Parent network to allocate.

.PARAMETER Requirements

  Objects or hashtables with Name and Hosts properties.

.EXAMPLE

  New-IPv4VLSMPlan -ParentCIDR 10.0.0.0/24 -Requirements @(@{Name='app';Hosts=50})

  Allocates a /26 subnet for the app requirement.

.NOTES

  /31 and /32 follow point-to-point and single-address semantics.

#>
function New-IPv4VLSMPlan {
  [Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSUseShouldProcessForStateChangingFunctions', '', Justification = 'Calculates an in-memory subnet plan and makes no system changes.')]
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param([Parameter(Mandatory)][string]$ParentCIDR,[Parameter(Mandatory)][object[]]$Requirements)
  $parent=Get-SubnetInformation -CIDR $ParentCIDR -NoPrivateAddressSpace
  $start=ConvertTo-Int64 $parent.SubnetId; $end=ConvertTo-Int64 $parent.BroadcastAddress
  $items=foreach($r in $Requirements) { if($null -eq $r.Name -or $null -eq $r.Hosts) { throw 'Each requirement needs Name and Hosts.' }; $sizing=Get-IPv4SubnetForHostCount -RequiredHosts $r.Hosts; [pscustomobject]@{Name=[string]$r.Name;Hosts=[int64]$r.Hosts;Prefix=$sizing.Prefix;Size=$sizing.TotalAddresses} }
  foreach($item in ($items | Sort-Object Size -Descending)) { $aligned=[int64]([Math]::Ceiling($start / [double]$item.Size) * $item.Size); if(($aligned+$item.Size-1) -gt $end) { throw "Requirements do not fit in parent network $($parent.Subnet)." }; $subnet=Get-SubnetInformation -CIDR "$(ConvertTo-IPv4 $aligned)/$($item.Prefix)" -NoPrivateAddressSpace; [pscustomobject]@{Name=$item.Name;RequiredHosts=$item.Hosts;CIDR=$subnet.Subnet;Prefix=$item.Prefix;TotalAddresses=$item.Size;UsableHosts=$subnet.TotalHosts;FirstIPv4Address=$subnet.FirstIPv4Address;LastIPv4Address=$subnet.LastIPv4Address}; $start=$aligned+$item.Size }
}
