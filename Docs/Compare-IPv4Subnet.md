---
title: Compare-IPv4Subnet
---

# Compare-IPv4Subnet

## SYNOPSIS

Compares two IPv4 CIDR ranges for overlap and containment.

## SYNTAX

```powershell
Compare-IPv4Subnet [-CIDR1] <String> [-CIDR2] <String> [<CommonParameters>]
```

## DESCRIPTION

Returns canonical CIDRs, their relationship (`Identical`, `Contains`, `ContainedBy`, `Overlaps`, or `Disjoint`), and Boolean overlap and containment fields.

## EXAMPLES

```powershell
Compare-IPv4Subnet -CIDR1 10.0.0.0/24 -CIDR2 10.0.0.0/25
```

## PARAMETERS

### -CIDR1

First IPv4 CIDR range.

### -CIDR2

Second IPv4 CIDR range.
