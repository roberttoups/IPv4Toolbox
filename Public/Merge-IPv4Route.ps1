<#
.SYNOPSIS

  Summarizes IPv4 CIDR ranges into the smallest exact set of routes.

.DESCRIPTION

  Combines overlapping or adjacent ranges and returns aligned routes that preserve every input address and every gap.

.PARAMETER CIDR

  One or more IPv4 CIDR ranges.

.EXAMPLE

  Merge-IPv4Route -CIDR @('10.0.0.0/25','10.0.0.128/25')

  10.0.0.0/24

#>

function Merge-IPv4Route {
  [CmdletBinding()]
  [OutputType([String])]
  param([Parameter(Mandatory,ValueFromPipeline)][string[]]$CIDR)
  begin { $all = [Collections.Generic.List[string]]::new() }
  process { foreach($item in $CIDR) { $all.Add($item) } }
  end {
    $ranges = foreach($item in $all) { $info=Get-SubnetInformation -CIDR $item -NoPrivateAddressSpace; [pscustomobject]@{Start=(ConvertTo-Int64 $info.SubnetId); End=(ConvertTo-Int64 $info.BroadcastAddress)} }
    $ranges = @($ranges | Sort-Object Start,End)
    $merged = [Collections.Generic.List[object]]::new()
    foreach($range in $ranges) { if($merged.Count -and $range.Start -le ($merged[$merged.Count-1].End + 1)) { if($range.End -gt $merged[$merged.Count-1].End) { $merged[$merged.Count-1].End=$range.End } } else { $merged.Add([pscustomobject]@{Start=$range.Start;End=$range.End}) } }
    foreach($range in $merged) { $start=$range.Start; while($start -le $range.End) { for($prefix=0;$prefix -le 32;$prefix++) { $size=[Int64][Math]::Pow(2,32-$prefix); if(($start % $size) -eq 0 -and ($start+$size-1) -le $range.End) { break } }; "$(ConvertTo-IPv4 $start)/$prefix"; $start += [Int64][Math]::Pow(2,32-$prefix) } }
  }
}
