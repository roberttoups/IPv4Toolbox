<#
.SYNOPSIS

  Compares two IPv4 CIDR ranges for overlap and containment.

.DESCRIPTION

  Returns the relationship and Boolean overlap and containment fields for two IPv4 CIDR ranges.

.PARAMETER CIDR1

  First IPv4 CIDR range.

.PARAMETER CIDR2

  Second IPv4 CIDR range.

.EXAMPLE

  Compare-IPv4Subnet -CIDR1 10.0.0.0/24 -CIDR2 10.0.0.0/25

  Relationship: Contains

.NOTES

  Intersecting CIDR ranges are identical or one contains the other.

#>

function Compare-IPv4Subnet {
  [CmdletBinding()]
  [OutputType([PSCustomObject])]
  param([Parameter(Mandatory)][string]$CIDR1,[Parameter(Mandatory)][string]$CIDR2)
  foreach($cidr in @($CIDR1,$CIDR2)) { if($cidr -notmatch '^(\d{1,3}(?:\.\d{1,3}){3})/(\d|[12]\d|3[0-2])$' -or -not (Test-IPv4Address -IPv4Address $Matches[1])) { throw "Invalid IPv4 CIDR: $cidr" } }
  $a = Get-SubnetInformation -CIDR $CIDR1 -NoPrivateAddressSpace
  $b = Get-SubnetInformation -CIDR $CIDR2 -NoPrivateAddressSpace
  $as = ConvertTo-Int64 $a.SubnetId; $ae = ConvertTo-Int64 $a.BroadcastAddress
  $bs = ConvertTo-Int64 $b.SubnetId; $be = ConvertTo-Int64 $b.BroadcastAddress
  $relation = if($as -eq $bs -and $ae -eq $be) {'Identical'} elseif($as -le $bs -and $ae -ge $be) {'Contains'} elseif($bs -le $as -and $be -ge $ae) {'ContainedBy'} elseif($as -le $be -and $bs -le $ae) {'Overlaps'} else {'Disjoint'}
  [pscustomobject]@{ CIDR1 = $a.Subnet; CIDR2 = $b.Subnet; Relationship = $relation; Overlaps = ($relation -ne 'Disjoint'); Contains = ($relation -in @('Contains','Identical')); IsContainedBy = ($relation -in @('ContainedBy','Identical')) }
}
