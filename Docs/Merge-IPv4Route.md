---
title: Merge-IPv4Route
---

# Merge-IPv4Route

## SYNOPSIS

Summarizes IPv4 CIDR ranges into the smallest exact set of routes.

## SYNTAX

```powershell
Merge-IPv4Route [-CIDR] <String[]> [<CommonParameters>]
```

## DESCRIPTION

Combines overlapping or adjacent ranges and returns aligned CIDR routes that cover exactly the supplied address space, preserving gaps.

## EXAMPLES

```powershell
Merge-IPv4Route -CIDR @('10.0.0.0/25','10.0.0.128/25')
```

## PARAMETERS

### -CIDR

One or more IPv4 CIDR ranges.
