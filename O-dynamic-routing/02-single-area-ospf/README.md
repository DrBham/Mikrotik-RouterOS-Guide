<div align="center">

# Single-Area OSPF

*Chapter O — Dynamic Routing | Topic O.02*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 4 OSPF](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — Hello protocol, neighbor states, interface cost and types

</div>

## 📝 Overview

This topic replaces the static routes of G.01 with OSPF. Three routers in a triangle share their LANs through the backbone area, and when one link fails, traffic takes the other way automatically.

## 🎯 Why This Matters

The triangle is the smallest network where dynamic routing clearly wins: with static routes, a link failure needs manual changes; with OSPF it does not.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [O.01 — Dynamic Routing and OSPF Concepts](../01-dynamic-routing-and-ospf-concepts/README.md) | Areas, router ID, neighbours. |
| [G.01 — Static Routes](../../G-routing-fundamentals/01-static-routes/README.md) | The lab being replaced. |

## 📚 Theory

### RouterOS 7 OSPF in three objects

| Object | Purpose [[7a]] |
| --- | --- |
| Instance | One OSPF process, with its version and router ID |
| Area | An area in that instance; the backbone is `0.0.0.0` |
| Interface template | Which networks or interfaces run OSPF, and in which area |

The smallest configuration, with the names that the manual uses in its area examples [[8]]:

```routeros
/routing/ospf/instance add name=v2inst version=2 router-id=1.2.3.4
/routing/ospf/area add name=backbone_v2 area-id=0.0.0.0 instance=v2inst
/routing/ospf/interface-template add networks=192.168.0.0/24 area=backbone_v2
```

| Parameter | What it does here |
| --- | --- |
| `name=v2inst` | Name that areas use to refer to this instance. |
| `version=2` | OSPF version 2, the version for IPv4. |
| `name=backbone_v2` | Name of the area. |

Full argument list: [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance) · [`/routing/ospf/area`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/#routing-ospf-area) · [`/routing/ospf/interface-template`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template)

`networks=` enables OSPF on interfaces whose addresses fall in that range. [[1a]]

### Prefer a path

OSPF takes the path with the lowest total cost, and every interface has cost 1. [[7b]] To use a slow link only as a backup, raise its cost at both ends, because the cost counts only for packets that leave the interface [[7b]]:

```routeros
/routing/ospf/interface-template/add networks=10.0.12.0/30 area=backbone_v2 cost=10
```

| Parameter | What it does here |
| --- | --- |
| `cost=10` | The cost of the interfaces that this template matches; without it, the cost is 1. |

Full argument list: [`/routing/ospf/interface-template`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template)

In this lab, one template covers all three links. Use one template per link if you want different costs.

### Keep strangers out

Every router that sends correct Hello packets can become a neighbour. A shared key prevents this. Set the same three values on both ends of a link [[7c]]:

| Property | Example |
| --- | --- |
| `auth` | `sha256` |
| `auth-key` | A long secret; `print` does not show it |
| `auth-id` | `1` |

### How it connects

```text
Builds on   O.01 Dynamic Routing and OSPF Concepts · G.01 Static Routes
This topic  O.02 Single-Area OSPF
Leads to    O.03 OSPF Areas and Default Route
```

## 🧪 Lab Environment

```text
           R1 (1.1.1.1)  LAN 10.1.1.0/24
          /            \
 10.0.12.0/30        10.0.13.0/30
        /                \
 R2 (2.2.2.2) ──10.0.23.0/30── R3 (3.3.3.3)
 LAN 10.2.2.0/24               LAN 10.3.3.0/24
```

| Item | Value |
| --- | --- |
| Routers | Three CHRs in GNS3 |
| Addresses | `.1` on the lower-numbered router of each link |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Three CHRs. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ❌ No | The lab needs three routers. |

## 💻 Method A — CLI

### Step 1 — Addresses

| Router | `ether1` | `ether2` | `ether3` |
| --- | --- | --- | --- |
| R1 | To R2 | To R3 | LAN |
| R2 | To R1 | To R3 | LAN |
| R3 | To R1 | To R2 | LAN |

R1:

```routeros
/ip/address/add address=10.0.12.1/30 interface=ether1
/ip/address/add address=10.0.13.1/30 interface=ether2
/ip/address/add address=10.1.1.1/24 interface=ether3
```

R2:

```routeros
/ip/address/add address=10.0.12.2/30 interface=ether1
/ip/address/add address=10.0.23.1/30 interface=ether2
/ip/address/add address=10.2.2.1/24 interface=ether3
```

R3:

```routeros
/ip/address/add address=10.0.13.2/30 interface=ether1
/ip/address/add address=10.0.23.2/30 interface=ether2
/ip/address/add address=10.3.3.1/24 interface=ether3
```

| Parameter | What it does here |
| --- | --- |
| `address` | The router's address and prefix length on that interface. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Connect a PC to `ether3` of each router, so that the LAN ports are running. Add no static routes. If a CHR has a DHCP client on `ether1`, remove it: `/ip/dhcp-client/remove [find interface=ether1]`.

### Step 2 — OSPF on each router

R1 (change the router ID on R2 and R3):

```routeros
/routing/ospf/instance add name=v2inst version=2 router-id=1.1.1.1
/routing/ospf/area add name=backbone_v2 area-id=0.0.0.0 instance=v2inst
/routing/ospf/interface-template add networks=10.0.0.0/16 area=backbone_v2
/routing/ospf/interface-template add networks=10.1.1.0/24 area=backbone_v2 passive
```

CLI reference: [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance) · [`/routing/ospf/area`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/#routing-ospf-area) · [`/routing/ospf/interface-template`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template) · Source: [[1a]]

The `10.0.0.0/16` template covers all three transit links; the second template adds the LAN (use `10.2.2.0/24` and `10.3.3.0/24` on R2 and R3). With `passive`, OSPF advertises the LAN but sends no Hello packets into it. Do this for every LAN without another router. [[7d]]

### Step 3 — Neighbours and routes

```routeros
/routing/ospf/neighbor/print
/ip/route/print where ospf
```

CLI reference: [`/routing/ospf/neighbor`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/neighbor/#routing-ospf-neighbor) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

The `/routing/ospf/neighbor` menu lists the active OSPF neighbours. A neighbour in the `Full` state is fully adjacent. [[4]] In `/ip/route`, routes added by OSPF carry the `o` (`ospf`) flag. [[5]] The manual checks its own example with the same command. [[7e]]

Each router should have two neighbours and routes to the two remote LANs.

### Step 4 — Break a link

On R1, disable the port to R2 with `/interface/disable ether1`. R1 sees its own port go down and tells the others over R3, so the new path is there almost at once. In [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) it took less than a second. R2 does not see the port of R1, so its neighbour entry for R1 stays until the dead interval ends, 40 seconds by default. [[1b]]

```routeros
/tool/traceroute 10.2.2.1 count=1
```

CLI reference: [`/tool/traceroute`](https://manual.mikrotik.com/docs/cli-reference/tool/traceroute/#tool-traceroute)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Neighbours | Two per router |
| LAN routes | Learned by OSPF |
| R1–R2 down | Path via R3 |

## 🔄 Reset Before Method B

On each router:

```routeros
/routing/ospf/interface-template/remove [find]
/routing/ospf/area/remove [find]
/routing/ospf/instance/remove [find]
```

CLI reference: [`/routing/ospf/interface-template`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template) · [`/routing/ospf/area`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/#routing-ospf-area) · [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Instance, area, templates

**Routing → OSPF**: Instances, Areas, Interface Templates tabs, same values as Method A.

### Step 2 — Neighbours and routes

**Routing → OSPF → Neighbors**; **IP → Routes**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No neighbour | Different area, subnet, mask, or timers | They must match. [[9a]] |
| No neighbour on a router with the default configuration | The firewall drops OSPF on ports outside the `LAN` list | Accept `protocol=ospf` on that port, above the drop rule. [[9b]] |
| You do not know which value differs | The log names it, for example `hello interval mismatch` | `/log/print where topics~"ospf"`. A wrong area ID gives no message, so compare it by hand. [[9c]] |
| Neighbour up, LAN missing | LAN not in an interface template | Add it. [[9a]] |
| Duplicate router IDs | Same `router-id` on two routers | Set unique IDs. [[9d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## 🔬 Evidence from My Other Labs

The same kind of network was measured with four CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC to PC through two routers | 5 of 5 replies, `ttl=62` | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |
| Two paths with equal cost | Both in the routing table (`+`) | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |
| Cost 10 at one end, then at both ends | One router changes its path, then both do | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |
| Cable cut | New information after 0.77 s; old neighbour removed after 40.0 s | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/routing/ospf/instance add router-id=` | OSPF process [[7a]] |
| `/routing/ospf/area add area-id=0.0.0.0` | Backbone [[7a]] |
| `/routing/ospf/interface-template add networks= area=` | Where OSPF runs [[1a]] |
| `passive` | Advertise the network, but have no neighbours there [[10]] |

## 💡 Key Takeaways

- Three objects: instance, area, interface template.
- OSPF reroutes around a failed link without manual changes.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. R1 has a neighbour, but R2 does not know the LAN of R1. What do you check?</b></summary>

Whether an interface template on R1 matches the LAN. [[9a]]

</details>

<details>
<summary><b>2. You copy the configuration of R1 to R2 and change only the addresses. What breaks?</b></summary>

Both have the same Router ID. The neighbours stay in `ExStart`. [[9d]]

</details>

<details>
<summary><b>3. You raise the cost only on R1. Which direction changes its path?</b></summary>

Only the traffic that leaves R1. Set the cost at both ends. [[7b]]

</details>

<details>
<summary><b>4. The path of a cut cable is still used for 40 seconds. When does this happen?</b></summary>

When the ports stay up, for example with a switch in between. The router then waits for the dead interval. BFD finds such a failure in about a second. [[7f]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — OSPF Neighbor Relationship](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/): [[1a]] Interfaces in OSPF · [[1b]] Neighbor discovery
2. [RouterOS Manual — OSPF Neighbor Relationship (timers)](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/)
3. [RouterOS Manual — Understanding OSPF](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/)
4. [RouterOS CLI Reference — routing/ospf/neighbor](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/neighbor/): [[4]] routing/ospf/neighbor
5. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/): [[5]] ip/route
6. [RouterOS Help — IP Routing (Hardware Offloaded Route example)](https://help.mikrotik.com/docs/spaces/ROS/pages/328084/IP+Routing)
7. [RouterOS Manual — OSPF](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/): [[7a]] top of the page · [[7b]] Change the cost of a link · [[7c]] Authenticate OSPF packets · [[7d]] Configure OSPF on three routers · [[7e]] Check OSPF · [[7f]] Detect link failures with BFD
8. [RouterOS Manual — OSPF Areas and Virtual Links](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/): [[8]] Standard area
9. [RouterOS Manual — OSPF Troubleshooting](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/): [[9a]] Check the neighbor state · [[9b]] Allow OSPF in the firewall · [[9c]] Read the OSPF log · [[9d]] Use a unique Router ID
10. [RouterOS CLI Reference — routing/ospf/interface-template](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/): [[10]] routing/ospf/interface-template

[1a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#interfaces-in-ospf "OSPF Neighbor Relationship › Interfaces in OSPF"
[1b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#neighbor-discovery "OSPF Neighbor Relationship › Neighbor discovery"
[4]: https://manual.mikrotik.com/docs/cli-reference/routing/ospf/neighbor/#routing-ospf-neighbor "routing/ospf/neighbor › routing/ospf/neighbor"
[5]: https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route "ip/route › ip/route"
[7a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/ "OSPF › top of the page"
[7b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#change-the-cost-of-a-link "OSPF › Change the cost of a link"
[7c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#authenticate-ospf-packets "OSPF › Authenticate OSPF packets"
[7d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#configure-ospf-on-three-routers "OSPF › Configure OSPF on three routers"
[7e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#check-ospf "OSPF › Check OSPF"
[7f]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#detect-link-failures-with-bfd "OSPF › Detect link failures with BFD"
[8]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#standard-area "OSPF Areas and Virtual Links › Standard area"
[9a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#check-the-neighbor-state "OSPF Troubleshooting › Check the neighbor state"
[9b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#allow-ospf-in-the-firewall "OSPF Troubleshooting › Allow OSPF in the firewall"
[9c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#read-the-ospf-log "OSPF Troubleshooting › Read the OSPF log"
[9d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#use-a-unique-router-id "OSPF Troubleshooting › Use a unique Router ID"
[10]: https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template "routing/ospf/interface-template › routing/ospf/interface-template"

---

**Previous:** [O.01 — Dynamic Routing and OSPF Concepts](../01-dynamic-routing-and-ospf-concepts/README.md) · **Next:** [O.03 — OSPF Areas and Default Route](../03-ospf-areas-and-default-route/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
