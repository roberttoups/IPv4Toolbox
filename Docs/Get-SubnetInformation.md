---
external help file: IPv4Toolbox-help.xml
Module Name: IPv4Toolbox
online version: https://github.com/roberttoups/IPv4Toolbox
schema: 2.0.0
---

# Get-SubnetInformation

## SYNOPSIS
Returns detailed IPv4 subnet values and optional cloud-provider allocation estimates.

## SYNTAX

### Prefix (Default)
```
Get-SubnetInformation [-IPv4Address] <String> [[-Prefix] <Int32>] [-NoPrivateAddressSpace]
 [-CloudProvider <String>] [-GoogleCloudRangeType <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

### SubnetMask
```
Get-SubnetInformation [-IPv4Address] <String> -SubnetMask <String> [-NoPrivateAddressSpace]
 [-CloudProvider <String>] [-GoogleCloudRangeType <String>] [-ProgressAction <ActionPreference>]
 [<CommonParameters>]
```

### CIDR
```
Get-SubnetInformation -CIDR <String> [-NoPrivateAddressSpace] [-CloudProvider <String>]
 [-GoogleCloudRangeType <String>] [-AWSRangeType <String>] [-ProgressAction <ActionPreference>] [<CommonParameters>]
```

## DESCRIPTION
Returns IPv4 subnet values, including binary forms for the address, netmask, wildcard mask, network, host range, and broadcast address.
The result also includes the legacy properties and optional cloud-provider allocation information.
Prefixes /0 through /32 are supported.
Both addresses of a /31 are treated as usable for point-to-point links; a /32 has one usable address.
PrivateAddressSpace is true when the entire subnet is contained in one of the address ranges recognized by Test-PrivateIPv4Address.

## EXAMPLES

### EXAMPLE 1
```
Get-SubnetInformation -IPv4Address 192.168.0.1 -Prefix 24
```

Address             : 192.168.0.1
AddressBinary       : 11000000.10101000.00000000.00000001
Netmask             : 255.255.255.0
NetmaskBinary       : 11111111.11111111.11111111.00000000
Wildcard            : 0.0.0.255
WildcardBinary      : 00000000.00000000.00000000.11111111
Network             : 192.168.0.0/24
HostMin             : 192.168.0.1
HostMax             : 192.168.0.254
Broadcast           : 192.168.0.255
HostsPerNetwork     : 254
AddressClass        : Class C
AddressScope        : Private Internet

### EXAMPLE 2
```
Get-SubnetInformation -CIDR 10.12.0.0/21 -CloudProvider AWS
```

CloudAllocation : @{Provider=AWS; RangeType=; FirstIPv4Address=10.12.0.4; LastIPv4Address=10.12.7.254; AssignableAddresses=2043}
AWSFirstIPv4Address : 10.12.0.4
AWSTotalHosts       : 2043

### EXAMPLE 3
```
Get-SubnetInformation -IPv4Address 192.168.1.120 -SubnetMask 255.255.254.0
```

SubnetId            : 192.168.0.0
BroadcastAddress    : 192.168.1.255
SubnetMask          : 255.255.254.0
Prefix              : 23
Subnet              : 192.168.0.0/23
FirstIPv4Address    : 192.168.0.1
LastIPv4Address     : 192.168.1.254
TotalAddresses      : 512
TotalHosts          : 510
AWSFirstIPv4Address : 192.168.0.4
AWSTotalHosts       : 507
PrivateAddressSpace : True

### EXAMPLE 4
```
Get-SubnetInformation -IPv4Address 8.8.0.0 -Prefix 21
```

SubnetId            : 8.8.0.0
BroadcastAddress    : 8.8.7.255
SubnetMask          : 255.255.248.0
Prefix              : 21
Subnet              : 8.8.0.0/21
FirstIPv4Address    : 8.8.0.1
LastIPv4Address     : 8.8.7.254
TotalAddresses      : 2048
TotalHosts          : 2046
AWSFirstIPv4Address :
AWSTotalHosts       :
PrivateAddressSpace : False

### EXAMPLE 5
```
Get-SubnetInformation -IPv4Address 10.0.0.0 -Prefix 12
```

SubnetId            : 10.0.0.0
BroadcastAddress    : 10.15.255.255
SubnetMask          : 255.240.0.0
Prefix              : 12
Subnet              : 10.0.0.0/12
FirstIPv4Address    : 10.0.0.1
LastIPv4Address     : 10.15.255.254
TotalAddresses      : 1048576
TotalHosts          : 1048574
AWSFirstIPv4Address :
AWSTotalHosts       :
PrivateAddressSpace : True

### EXAMPLE 6
```
Get-SubnetInformation -IPv4Address 10.0.0.0 -Prefix 28 -NoPrivateAddressSpace
```

SubnetId            : 10.0.0.0
BroadcastAddress    : 10.0.0.15
SubnetMask          : 255.255.255.240
Prefix              : 28
Subnet              : 10.0.0.0/28
FirstIPv4Address    : 10.0.0.1
LastIPv4Address     : 10.0.0.14
TotalAddresses      : 16
TotalHosts          : 14
AWSFirstIPv4Address :
AWSTotalHosts       :
PrivateAddressSpace :

### EXAMPLE 7
```
Get-SubnetInformation -CIDR 192.168.12.0/23
```

SubnetId            : 192.168.12.0
BroadcastAddress    : 192.168.13.255
SubnetMask          : 255.255.254.0
Prefix              : 23
Subnet              : 192.168.12.0/23
FirstIPv4Address    : 192.168.12.1
LastIPv4Address     : 192.168.13.254
TotalAddresses      : 512
TotalHosts          : 510
AWSFirstIPv4Address : 192.168.12.4
AWSTotalHosts       : 507
PrivateAddressSpace : True

## PARAMETERS

### -CIDR
The CIDR address

```yaml
Type: System.String
Parameter Sets: CIDR
Aliases:

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -CloudProvider
Calculates an assignable IPv4 range for AWS, Azure, Google Cloud (GCP), or Oracle Cloud Infrastructure (OCI).
AWS accepts private or publicly routable VPC ranges.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -GoogleCloudRangeType
Selects whether the Google Cloud allocation uses a primary subnet range or a secondary range.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: Primary
Accept pipeline input: False
Accept wildcard characters: False
```

### -AWSRangeType
Selects standard AWS address reservations or BYOIP, which reports all addresses in supported AWS subnets.

```yaml
Type: System.String
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: Standard
Accept pipeline input: False
Accept wildcard characters: False
```

### -IPv4Address
The IPv4 Address

```yaml
Type: System.String
Parameter Sets: Prefix
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

```yaml
Type: System.String
Parameter Sets: SubnetMask
Aliases:

Required: True
Position: 1
Default value: None
Accept pipeline input: True (ByValue)
Accept wildcard characters: False
```

### -NoPrivateAddressSpace
This switch omits the reporting of Private Address Space for the subnet and the legacy AWS allocation fields.
CloudProvider calculations remain available.

```yaml
Type: System.Management.Automation.SwitchParameter
Parameter Sets: (All)
Aliases:

Required: False
Position: Named
Default value: False
Accept pipeline input: False
Accept wildcard characters: False
```

### -Prefix
The network prefix

```yaml
Type: System.Int32
Parameter Sets: Prefix
Aliases:

Required: False
Position: 2
Default value: 24
Accept pipeline input: False
Accept wildcard characters: False
```

### -ProgressAction
{{ Fill ProgressAction Description }}

```yaml
Type: System.Management.Automation.ActionPreference
Parameter Sets: (All)
Aliases: proga

Required: False
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### -SubnetMask
The subnet mask of the network

```yaml
Type: System.String
Parameter Sets: SubnetMask
Aliases: Mask

Required: True
Position: Named
Default value: None
Accept pipeline input: False
Accept wildcard characters: False
```

### CommonParameters
This cmdlet supports the common parameters: -Debug, -ErrorAction, -ErrorVariable, -InformationAction, -InformationVariable, -OutVariable, -OutBuffer, -PipelineVariable, -Verbose, -WarningAction, and -WarningVariable. For more information, see [about_CommonParameters](http://go.microsoft.com/fwlink/?LinkID=113216).

## INPUTS

## OUTPUTS

### System.Management.Automation.PSObject
## NOTES
Cloud allocation estimates apply provider-specific reservations and supported prefix limits.
AWS and Azure reserve five addresses, Google Cloud primary ranges reserve four, Google Cloud secondary ranges reserve none, and OCI reserves three.
Provider service features can impose additional limits.

## RELATED LINKS

[http://www.github.com/roberttoups/IPv4Toolbox](http://www.github.com/roberttoups/IPv4Toolbox)

