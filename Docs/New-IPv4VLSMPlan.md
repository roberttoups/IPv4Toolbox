---
title: New-IPv4VLSMPlan
---

# New-IPv4VLSMPlan

## SYNOPSIS

Allocates named variable-length subnets from a parent IPv4 network.

## SYNTAX

```powershell
New-IPv4VLSMPlan [-ParentCIDR] <String> [-Requirements] <Object[]> [<CommonParameters>]
```

## DESCRIPTION

Allocates largest requirements first and returns named CIDRs, required hosts, total addresses, usable hosts, and host boundaries. Each requirement must expose `Name` and `Hosts` properties. An error is returned when allocations cannot fit in the parent.

## EXAMPLES

```powershell
New-IPv4VLSMPlan -ParentCIDR 10.0.0.0/24 -Requirements @(@{Name='app';Hosts=50},@{Name='db';Hosts=20})
```

## PARAMETERS

### -ParentCIDR

Parent network to allocate.

### -Requirements

Objects or hashtables with Name and Hosts properties.
