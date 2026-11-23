<div align="center">

# BGP Basics

*Chapter O — Dynamic Routing | Topic O.04*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCINE › Module 1 BGP](https://i.mt.lv/cdn/training_pdf/mtcine_outline_2020154114220.pdf#page=2) — autonomous systems, iBGP and eBGP, best path selection, route filters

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

An autonomous system (AS) is a set of routers under one technical administration; its number is the ASN. Public ASNs are assigned by regional registries. [[1a]] BGP is a path-vector protocol between ASes and uses TCP port 179. [[1b]]

### eBGP and iBGP

eBGP connects peers in different ASes; iBGP connects peers in the same AS. [[1a]]

| | eBGP | iBGP |
| --- | --- | --- |
| Peers | Usually on the same link. For others, set `multihop=yes` [[2a]] | Any distance, usually between loopback addresses that OSPF makes reachable [[2b]] |
| Distance of the routes | 20 [[2c]] | 200 [[2b]] |
| Loop protection | The AS path [[2a]] | A route from one iBGP peer is not passed to another. That is why all need a session with each other, or a route reflector [[2b]] |

### Loop prevention and route origin

Each route carries an `AS_PATH`; a router discards a route that already contains its own ASN. [[1c]] Routes advertised with `output.network` get origin IGP; routes from `output.redistribute` get origin incomplete. [[1d]]

### Which path wins?

BGP compares the paths step by step. The first difference decides. The steps that you meet most often [[1c]]:

| Order | Value | Better |
| --- | --- | --- |
| 1 | WEIGHT, only on this router | Higher |
| 2 | LOCAL_PREF, inside your own AS | Higher |
| 3 | Length of the AS path | Shorter |
| 4 | Origin | IGP before incomplete |
| 5 | MED, a wish of the neighbouring AS | Lower |
| 6 | Kind of session | eBGP before iBGP |

The path with the most bandwidth has no advantage. BGP does not know the speed of a link.

### Timers

Without any message for the hold time, 3 minutes by default, the session closes. A KEEPALIVE goes out every third of that time, so every minute. [[1b]]

### RouterOS 7 objects

| Menu | Purpose [[1e]][[2a]] |
| --- | --- |
| `/routing/bgp/instance` | The local AS |
| `/routing/bgp/connection` | A neighbour; `local.role` (`ebgp`, `ibgp`, `ibgp-rr`) is mandatory |
| `/routing/bgp/session` | Live sessions; `E` means established |
| `/routing/bgp/template` | Shared settings |

RouterOS learns the AS number of the other side from its OPEN message, so you do not have to enter it. With `remote.as`, the router accepts only that number. [[2d]] A connection needs no more than this:

```routeros
/routing/bgp/instance add name=myInstance as=65531
/routing/bgp/connection add name=toR2 remote.address=192.168.1.2 instance=myInstance local.role=ebgp
```

| Parameter | What it does here |
| --- | --- |
| `name=myInstance` | Name that connections refer to. |
| `name=toR2` | Name of the connection. |
| `remote.address=192.168.1.2` | Address of the other BGP router. |

Full argument list: [`/routing/bgp/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/instance/#routing-bgp-instance) · [`/routing/bgp/connection`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/#routing-bgp-connection)

> [!WARNING]
> BGP is not supported on SMIPS devices such as the hAP lite. [[1f]] This lab uses CHR.

### Before you use it on the internet

> [!CAUTION]
> Do not add a second provider with this configuration. Without filters, the router passes the routes of one provider to the other and can carry traffic between them. [[2d]] The manual has a complete example with filters. [[6]]

The default firewall drops BGP on ports outside the `LAN` list. Accept `protocol=tcp dst-port=179` from the address of the neighbour. [[7]] Without `input.filter`, the router accepts every route that the neighbour sends. [[3]]

### How it connects

```text
Builds on   O.01 Dynamic Routing and OSPF Concepts
This topic  O.04 BGP Basics
Leads to    P.01 IPv6 Addressing
```

## 🧪 Lab Environment

```text
AS 65531  R1 192.168.1.1 ──── 192.168.1.2 R2  AS 65532
          LAN 10.1.1.0/24                 LAN 10.2.2.0/24
```

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3 |
| ASNs | Private 65531 and 65532 (from the manual) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ❌ No | There is no BGP on SMIPS. [[8]] |

## 💻 Method A — CLI

### Before you start — addresses

R1:

```routeros
/ip/address/add address=192.168.1.1/24 interface=ether1
/ip/address/add address=10.1.1.1/24 interface=ether2
```

R2:

```routeros
/ip/address/add address=192.168.1.2/24 interface=ether1
/ip/address/add address=10.2.2.1/24 interface=ether2
```

| Parameter | What it does here |
| --- | --- |
| `interface` | The interface that gets the address. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Connect a PC to `ether2` on each side. BGP advertises a network only while its route is active [[2d]], and the route of a port without a link is not.

### Step 1 — Instances and connections

R1:

```routeros
/routing/bgp/instance add name=myInstance as=65531
/routing/bgp/connection add name=toR2 remote.address=192.168.1.2 instance=myInstance local.role=ebgp
```

R2:

```routeros
/routing/bgp/instance add name=myInstance as=65532
/routing/bgp/connection add name=toR1 remote.address=192.168.1.1 instance=myInstance local.role=ebgp
```

| Parameter | What it does here |
| --- | --- |
| `name=toR1` | Name of the connection. |
| `remote.address=192.168.1.1` | Address of the other BGP router. |

Full argument list: [`/routing/bgp/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/instance/#routing-bgp-instance) · [`/routing/bgp/connection`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/#routing-bgp-connection) · Source: [[2d]]

### Step 2 — Session

```routeros
/routing/bgp/session print
```

CLI reference: [`/routing/bgp/session`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/session/#routing-bgp-session) · Source: [[2c]]

The session shows the `E` (established) flag.

### Step 3 — Advertise the LAN

Advertise each LAN with the connection's `output.network` setting. [[2d]] Its value is the name of an address list. BGP sends a network from the list only if a matching route exists in the routing table. [[3]] The connected LAN route is that matching route. Address list entries take a `list` name and an `address` prefix. [[4]]

R1:

```routeros
/ip/firewall/address-list add list=bgp-networks address=10.1.1.0/24
/routing/bgp/connection set toR2 output.network=bgp-networks
```

R2:

```routeros
/ip/firewall/address-list add list=bgp-networks address=10.2.2.0/24
/routing/bgp/connection set toR1 output.network=bgp-networks
```

CLI reference: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · [`/routing/bgp/connection`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/#routing-bgp-connection)

### Step 4 — Check routes

```routeros
/ip/route/print where bgp
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

Routes added by BGP carry the `b` (`bgp`) flag in `/ip/route`. [[5]] The manual checks its own example with the same command. [[2c]] R1 should have `10.2.2.0/24` from BGP, with the distance 20.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Session | Established |
| Routes | Remote LAN via BGP |
| `/ping 10.2.2.1 src-address=10.1.1.1` on R1 | Replies |

## 🔄 Reset Before Method B

```routeros
/routing/bgp/connection/remove [find]
/routing/bgp/instance/remove [find]
```

CLI reference: [`/routing/bgp/connection`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/#routing-bgp-connection) · [`/routing/bgp/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/instance/#routing-bgp-instance)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Instance and connection

**Routing → BGP → Instances → +**, **Connections → +**: Remote Address, Instance, Local Role `ebgp`.

### Step 2 — Sessions

**Routing → BGP → Sessions**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Session not established | TCP 179 blocked, wrong address, or peer not directly connected | Firewall; eBGP needs `multihop` for non-adjacent peers. [[2a]] |
| Established but no routes | Nothing advertised | `output.network` (Step 3). [[2d]] |
| Route rejected | Own ASN in the path | Loop prevention. [[1c]] |
| The neighbour does not appear in the session list | The peer never answered. The list shows only peers that did | `/log/print where topics~"bgp"`. [[2e]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- BGP is not supported on SMIPS devices such as the hAP lite, so this lesson needs CHR or a larger router.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| AS / ASN | Administrative domain and its number [[1a]] |
| eBGP / iBGP | Different / same AS [[1a]] |
| TCP 179 | BGP transport [[1b]] |
| `local.role=ebgp` | Mandatory role [[2d]] |
| `/routing/bgp/session print` | Status [[2c]] |

## 💡 Key Takeaways

- BGP connects networks run by different organisations.
- An established session does not advertise anything until you tell it to.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The session is established, but R2 gets no route. `output.network` points to a list with `10.1.0.0/16`. What is wrong?</b></summary>

R1 has only the route `10.1.1.0/24`. The prefix in the list must match an active route exactly. [[2d]]

</details>

<details>
<summary><b>2. Two paths have the same LOCAL_PREF. One crosses two ASes with 1 Gbps, the other three ASes with 10 Gbps. Which one wins?</b></summary>

The shorter AS path. BGP does not look at bandwidth. [[1c]]

</details>

<details>
<summary><b>3. Why does BGP refuse a route that contains your own AS number?</b></summary>

It has already been in your network, so using it would make a loop. [[2a]]

</details>

<details>
<summary><b>4. Does your router become a transit network when you connect a second provider?</b></summary>

Yes, without filters. By default it advertises its active BGP routes to all peers. [[1c]] [[2d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Understanding BGP](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/): [[1a]] Terminology · [[1b]] Protocol basics · [[1c]] Best-path selection · [[1d]] Route origin · [[1e]] BGP menus in RouterOS · [[1f]] top of the page
2. [RouterOS Manual — BGP Peering Sessions](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/): [[2a]] top of the page · [[2b]] iBGP and route reflection · [[2c]] Check the session · [[2d]] Configure an eBGP session · [[2e]] Check and troubleshoot sessions
3. [RouterOS CLI Reference — routing/bgp/connection](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/): [[3]] routing/bgp/connection
4. [RouterOS CLI Reference — ip/firewall/address-list](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/): [[4]] ip/firewall/address-list
5. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/): [[5]] ip/route
6. [RouterOS Manual — Connect to two providers with BGP](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/two-providers/)
7. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[7]] Allow routing protocols
8. [RouterOS Manual — Feature Support Based on Architecture](https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/): [[8]] Feature Support by Architecture

[1a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#terminology "Understanding BGP › Terminology"
[1b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#protocol-basics "Understanding BGP › Protocol basics"
[1c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#best-path-selection "Understanding BGP › Best-path selection"
[1d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#route-origin "Understanding BGP › Route origin"
[1e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#bgp-menus-in-routeros "Understanding BGP › BGP menus in RouterOS"
[1f]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/ "Understanding BGP › top of the page"
[2a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/ "BGP Peering Sessions › top of the page"
[2b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/#ibgp-and-route-reflection "BGP Peering Sessions › iBGP and route reflection"
[2c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/#check-the-session "BGP Peering Sessions › Check the session"
[2d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/#configure-an-ebgp-session "BGP Peering Sessions › Configure an eBGP session"
[2e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/#check-and-troubleshoot-sessions "BGP Peering Sessions › Check and troubleshoot sessions"
[3]: https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/#routing-bgp-connection "routing/bgp/connection › routing/bgp/connection"
[4]: https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list "ip/firewall/address-list › ip/firewall/address-list"
[5]: https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route "ip/route › ip/route"
[6]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/two-providers/ "Connect to two providers with BGP › top of the page"
[7]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#allow-routing-protocols "Filter › Allow routing protocols"
[8]: https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/#feature-support-by-architecture "Feature Support Based on Architecture › Feature Support by Architecture"

---

**Previous:** [O.03 — OSPF Areas and Default Route](../03-ospf-areas-and-default-route/README.md) · **Next:** [P.01 — IPv6 Addressing](../../P-ipv6-networking/01-ipv6-addressing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
