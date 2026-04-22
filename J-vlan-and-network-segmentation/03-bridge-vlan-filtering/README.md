<div align="center">

# Bridge VLAN Filtering

*Chapter J — VLAN & Network Segmentation | Topic J.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

This topic makes a MikroTik behave as a VLAN switch: one trunk port, two access ports in different VLANs, and a management VLAN to reach the device itself. It follows MikroTik's basic VLAN switching guide.

## 🎯 Why This Matters

Bridge VLAN filtering is the recommended way to do layer-2 VLANs on RouterOS. [1] It is also the easiest place to lock yourself out of a router, so the order of the steps is part of the lesson.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [J.01 — VLAN Concepts](../01-vlan-concepts/README.md) | PVID, tagged, untagged. |
| [A.04 — RouterOS CLI Basics](../../A-mikrotik-fundamentals/04-routeros-cli-basics/README.md) | Safe mode. |

## 📚 Theory

### The manual's configuration

Trunk on ether1 (VLANs 20, 30, 99), access ports ether2 (VLAN 20) and ether3 (VLAN 30), management on VLAN 99 [2]:

```routeros
/interface/bridge add name=bridge1 frame-types=admit-only-vlan-tagged
/interface/bridge/port add bridge=bridge1 interface=ether1 frame-types=admit-only-vlan-tagged
/interface/bridge/port add bridge=bridge1 interface=ether2 pvid=20 frame-types=admit-only-untagged-and-priority-tagged
/interface/bridge/port add bridge=bridge1 interface=ether3 pvid=30 frame-types=admit-only-untagged-and-priority-tagged
/interface/bridge/vlan add bridge=bridge1 tagged=ether1 vlan-ids=20
/interface/bridge/vlan add bridge=bridge1 tagged=ether1 vlan-ids=30
/interface/bridge/vlan add bridge=bridge1 tagged=ether1,bridge1 vlan-ids=99
/interface/vlan add interface=bridge1 vlan-id=99 name=MGMT
/ip/address add address=192.168.99.1/24 interface=MGMT
/interface/bridge set bridge1 vlan-filtering=yes
```

| Line | Meaning |
| --- | --- |
| `pvid=20` with untagged frame type | Access port for VLAN 20; it is added as an untagged member automatically. [2] |
| `/interface/bridge/vlan … tagged=ether1` | VLAN carried tagged on the trunk. [2] |
| `tagged=ether1,bridge1 vlan-ids=99` | VLAN 99 also reaches the router's CPU (the bridge itself). [2][3] |
| `/interface/vlan … MGMT` + address | How you manage the device on VLAN 99. [2] |
| `vlan-filtering=yes` last | Filtering starts only after management works. [3] |

### Order matters

The manual warns not to enable VLAN filtering before management access is configured, because you can be locked out. [3] It also warns against putting several VLAN IDs on one access-port entry, which leaks VLANs to access ports. [3] Changing `vlan-filtering` also restarts all bridge ports. [4]

### Hardware

On devices whose switch chip supports it, VLAN switching runs in hardware; on multi-chip devices it only does so between ports on the same chip. [2]

### How it connects

```text
Builds on   J.01 VLAN Concepts · A.04 RouterOS CLI Basics
This topic  J.03 Bridge VLAN Filtering
Leads to    J.04 Inter-VLAN Routing and Isolation
```

## 📖 References

1. [RouterOS Manual — VLAN](https://manual.mikrotik.com/docs/bridging-and-switching/vlan/)
2. [RouterOS Manual — Basic VLAN switching](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/basic-vlan-switching/)
3. [RouterOS Manual — Bridge VLAN Table](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/)
4. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/)

---

**Previous:** [J.02 — VLAN Interfaces on a Router](../02-vlan-interfaces-on-a-router/README.md) · **Next:** [J.04 — Inter-VLAN Routing and Isolation](../04-inter-vlan-routing-and-isolation/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
