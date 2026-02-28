<div align="center">

# Bonding

*Chapter D — Interface & Bridge | Topic D.05*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

Bonding joins two or more Ethernet links into one virtual interface, for redundancy and, in some modes, more capacity. This topic connects two routers with two cables, bonds them, and pulls one cable out while traffic keeps flowing.

## 🎯 Why This Matters

A single cable between a router and a core switch is a single point of failure. A bond keeps the link up when one cable, port, or transceiver fails.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [D.01 — Ethernet Interfaces and MTU](../01-ethernet-interfaces-and-mtu/README.md) | Link state of the member ports. |
| [D.03 — Spanning Tree Protocol](../03-spanning-tree-protocol/README.md) | Why two plain cables would form a loop. |

## 📚 Theory

### What a bond is

Bonding joins Ethernet-like interfaces into one virtual interface. [1] The member interfaces (slaves) must not have IP addresses of their own; the address goes on the bond. [1] The manual warns that in most modes a bond is not faster than one link for a single connection. [1]

### Modes

| Mode | Behaviour [1] |
| --- | --- |
| `balance-rr` | Default. The only mode that spreads one connection's packets over several links. |
| `active-backup` | One link active, the others wait; `primary=` chooses the active one. |
| `802.3ad` | LACP, negotiated with the switch. |
| `balance-xor` | Needs a static LAG on the switch. |
| `balance-tlb`, `balance-alb` | Balance outgoing traffic; `alb` also balances incoming IPv4 using ARP. |
| `broadcast` | Sends everything on all links. |

### Link monitoring

`link-monitoring` decides how a failed member is detected: `mii` (default, every 100 ms) watches the link state; `arp` sends ARP requests to `arp-ip-targets`; `none` turns both off. [1] The manual notes that ARP monitoring does not work correctly in `active-backup` between two directly connected routers, and should not be used with `802.3ad`. [1] With ARP monitoring, give several targets, because one failed target looks like all links failing. [1]

### How it connects

```text
D.05 bonding ──► N.03 VRRP (redundant router) ──► N.01 redundant uplink
```

## 📖 References

1. [RouterOS Manual — Bonding](https://manual.mikrotik.com/docs/high-availability-solutions/bonding/)

---

**Previous:** [D.04 — Port Mirroring with the Switch Chip](../04-port-mirroring-with-the-switch-chip/README.md) · **Next:** [Chapter E — DHCP & Network Services](../../E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
