<div align="center">

# BGP Basics

*Chapter O — Dynamic Routing | Topic O.04*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

BGP is the routing protocol between autonomous systems: ISPs, data centres, and large organisations. This topic introduces its key ideas and builds an eBGP session between two CHRs in different private ASes.

## 🎯 Why This Matters

A network with two ISPs and its own address space, or a small ISP connecting to an upstream, needs BGP. Even without that, understanding BGP explains how the internet chooses paths.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [O.01 — Dynamic Routing and OSPF Concepts](../01-dynamic-routing-and-ospf-concepts/README.md) | Protocol comparison. |

## 📚 Theory

### Autonomous systems

An autonomous system (AS) is a set of routers under one technical administration; its number is the ASN. Public ASNs are assigned by regional registries. [1] BGP is a path-vector protocol between ASes and uses TCP port 179. [1]

### eBGP and iBGP

eBGP connects peers in different ASes; iBGP connects peers in the same AS. [1] eBGP is normally on a directly connected link and fails by default if the peer is several hops away; iBGP is multihop by default and runs over an IGP such as OSPF. [2]

### Loop prevention and route origin

Each route carries an `AS_PATH`; a router discards a route that already contains its own ASN. [1] Routes advertised with `output.network` get origin IGP; routes from `output.redistribute` get origin incomplete. [1]

### RouterOS 7 objects

| Menu | Purpose [1][2] |
| --- | --- |
| `/routing/bgp/instance` | The local AS |
| `/routing/bgp/connection` | A neighbour; `local.role` (`ebgp`, `ibgp`, `ibgp-rr`) is mandatory |
| `/routing/bgp/session` | Live sessions; `E` means established |
| `/routing/bgp/template` | Shared settings |

RouterOS learns the remote AS from the peer's OPEN message rather than from configuration. [2] The manual's example: [2]

```routeros
/routing/bgp/instance add name=myInstance as=65531
/routing/bgp/connection add name=toR2 remote.address=192.168.1.2 instance=myInstance local.role=ebgp
```

> [!WARNING]
> BGP is not supported on SMIPS devices such as the hAP lite. [1] This lab uses CHR.

### How it connects

```text
Builds on   O.01 Dynamic Routing and OSPF Concepts
This topic  O.04 BGP Basics
Leads to    P.01 IPv6 Addressing
```

## 📖 References

1. [RouterOS Manual — Understanding BGP](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/)
2. [RouterOS Manual — BGP Peering Sessions](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/)
3. [RouterOS CLI Reference — routing/bgp/connection](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/)
4. [RouterOS CLI Reference — ip/firewall/address-list](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/)
5. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/)
6. [RouterOS Help — IP Routing (Hardware Offloaded Route example)](https://help.mikrotik.com/docs/spaces/ROS/pages/328084/IP+Routing)

---

**Previous:** [O.03 — OSPF Areas and Default Route](../03-ospf-areas-and-default-route/README.md) · **Next:** [P.01 — IPv6 Addressing](../../P-ipv6-networking/01-ipv6-addressing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
