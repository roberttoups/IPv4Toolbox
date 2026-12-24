---
title: Get-IPv4SubnetForHostCount
---

# Get-IPv4SubnetForHostCount

## SYNOPSIS

Finds the smallest IPv4 prefix that can hold a requested number of hosts.

## SYNTAX

```powershell
Get-IPv4SubnetForHostCount [-RequiredHosts] <Int64> [<CommonParameters>]
```

## DESCRIPTION

Returns the required host count, prefix, address count, and usable capacity. One requested address uses /32 and two use /31; larger subnets reserve network and broadcast addresses. The returned CIDR uses 0.0.0.0 as a sizing placeholder.

## EXAMPLES

```powershell
Get-IPv4SubnetForHostCount -RequiredHosts 100
```

## PARAMETERS

### -RequiredHosts

Number of usable host addresses required.
