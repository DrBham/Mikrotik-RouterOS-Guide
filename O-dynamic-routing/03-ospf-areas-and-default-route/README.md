<div align="center">

# OSPF Areas and Default Route

*Chapter O — Dynamic Routing | Topic O.03*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 4 OSPF](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — areas, area ranges, external routes type 1 and 2, virtual links

</div>

## 📝 Overview

This topic extends O.02: one router becomes the internet edge and advertises a default route into OSPF, and a branch router moves into its own area with a summarised range.

## 🎯 Why This Matters

In real networks only the edge router knows the way to the internet, and branches should not carry every detail of every other site. A default route from OSPF and area summaries solve both.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [O.02 — Single-Area OSPF](../02-single-area-ospf/README.md) | The three-router lab. |

## 📚 Theory

### Default route into OSPF

`originate-default=if-installed` makes the router advertise a default route into OSPF only while it has one itself. [[1a]]

```routeros
/routing/ospf/instance set v2inst originate-default=if-installed
```

CLI reference: [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance) · Source: [[1a]]

### Redistribution

`redistribute=` injects routes from other sources, such as static or RIP routes, into OSPF. [[1a]]

RouterOS advertises them as external type 1 with metric 1, unless a filter changes that. [[1a]]

| External type | Cost at a distant router |
| --- | --- |
| Type 1 | External cost plus the way to the router that brought the route in [[1a]] |
| Type 2 | Only the external cost, the same everywhere [[1a]] |

Type 1 always wins over type 2. [[1a]]

### What is in the database?

| LSA | Made by | Tells |
| --- | --- | --- |
| Type 1 | Every router | Its own links; stays in the area |
| Type 2 | The DR | Which routers share the network |
| Type 3 | The ABR | Networks of another area |
| Type 4 | The ABR | Where the ASBR is |
| Type 5 | The ASBR | Routes from outside OSPF |
| Type 7 | An ASBR in an NSSA | The same, inside the NSSA |

Source: [[1b]]

### Areas and ABRs

Every area attaches to the backbone `0.0.0.0`; a router with interfaces in two areas is an ABR. [[1c]][[2]] A non-backbone area is created with its own ID:

```routeros
/routing/ospf/area add name=area1 area-id=1.1.1.1 type=default instance=v2inst
```

| Parameter | What it does here |
| --- | --- |
| `name=area1` | Name of the area. |
| `instance=v2inst` | The OSPF instance the area belongs to. |

Full argument list: [`/routing/ospf/area`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/#routing-ospf-area) · Source: [[1d]]

### Summarisation

An area range on the ABR replaces many routes from an area with one summary when advertising it to the backbone. [[1e]]

```routeros
/routing/ospf/area/range add prefix=10.0.0.0/16 area=area1 advertise=yes cost=10
```

| Parameter | What it does here |
| --- | --- |
| `prefix=10.0.0.0/16` | The summary network that replaces the more specific routes. |
| `advertise=yes` | Announces one summary for the range to the other areas. |

Full argument list: [`/routing/ospf/area/range`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/range/#routing-ospf-area-range) · Source: [[1e]]

While a range is active, the ABR also adds a `blackhole` route for it. [[1e]] It drops packets for addresses in the range that do not exist, so they do not run in a circle over the default route.

### An area without contact to the backbone

Every area must connect to area `0.0.0.0`. If that is not possible, a **virtual link** connects it through another area. You add it on two ABRs in `/routing/ospf/interface` with `type=virtual-link`, the area in between, and the Router ID of the other end. [[1f]] The area in between must not be a stub area or an NSSA. [[1g]] [[1h]]

### Area types

| Type | Routes from other areas | External routes (type 5) | Setting |
| --- | --- | --- | --- |
| Standard | Yes | Yes [[1d]] | `type=default` |
| Stub | Yes | No [[1g]] | `type=stub` |
| Totally stubby | No, only a default route | No [[1i]] | `type=stub` with `no-summaries` |
| NSSA | Yes | None from outside, but routers in the area can bring in their own [[1h]] | `type=nssa` |

All routers of an area need the same type. [[3]] Set `default-cost` on the ABR of a stub area. Without it, the area gets no default route, and external destinations are unreachable. [[1g]]

### How it connects

```text
Builds on   O.02 Single-Area OSPF
This topic  O.03 OSPF Areas and Default Route
Leads to    O.04 BGP Basics
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Routers | O.02 lab; R1 also gets an internet uplink (`ether4`, DHCP) |
| Area 1 | R3's LAN moves to area 1 (`10.3.0.0/16`, with `10.3.3.0/24` and `10.3.4.0/24`) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | The three CHRs from O.02. |
| hAP lite | ❌ No | The lab needs three routers. |

**Topology**

```mermaid
flowchart LR
    NET["Internet"] ---|"ether4, DHCP"| R1["R1<br/>default route into OSPF"]
    R1 --- R2["R2"]
    R1 --- R3["R3, ABR"]
    R2 --- R3
    R3 ---|"area 1, range 10.3.0.0/16"| A1["10.3.3.0/24<br/>10.3.4.0/24"]
```

## 💻 Method A — CLI

### Step 1 — Internet on R1 and default origination

R1:

```routeros
/ip/dhcp-client/add interface=ether4
/ip/firewall/nat/add chain=srcnat action=masquerade out-interface=ether4
/routing/ospf/instance set v2inst originate-default=if-installed
```

| Parameter | What it does here |
| --- | --- |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=masquerade` | Rewrites the source to the current address of the outgoing interface. |
| `out-interface=ether4` | Packets about to leave through `ether4`. |

Full argument list: [`/ip/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance) · Source: [[1a]]

R2 and R3 now learn `0.0.0.0/0` from OSPF. The masquerade rule is needed because their LANs have private addresses (C.06). Test it on R2 with `/ping 8.8.8.8 src-address=10.2.2.1`.

### Step 2 — Area 1 on R3

R3:

```routeros
/routing/ospf/area add name=area1 area-id=1.1.1.1 type=default instance=v2inst
/routing/ospf/interface-template remove [find networks=10.3.3.0/24]
/routing/ospf/interface-template add networks=10.3.0.0/16 area=area1
```

Source: [[1d]]

The summary needs two networks to replace. A bridge without ports can stand in for a second LAN:

```routeros
/interface/bridge/add name=lan4
/ip/address/add address=10.3.4.1/24 interface=lan4
```

| Parameter | What it does here |
| --- | --- |
| `networks=10.3.0.0/16` | OSPF runs on interfaces whose network falls in this range. |
| `name=lan4` | Name of the new bridge interface. |

Full argument list: [`/routing/ospf/area`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/#routing-ospf-area) · [`/routing/ospf/interface-template`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

### Step 3 — Summarise on the ABR

R3:

```routeros
/routing/ospf/area/range add prefix=10.3.0.0/16 area=area1 advertise=yes
```

| Parameter | What it does here |
| --- | --- |
| `prefix=10.3.0.0/16` | The summary network that replaces the more specific routes. |

Full argument list: [`/routing/ospf/area/range`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/range/#routing-ospf-area-range) · Source: [[1e]]

R1 and R2 now see one `10.3.0.0/16` route instead of two `/24`s.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| R2 default route | Learned from OSPF |
| R1/R2 routes to area 1 | One `10.3.0.0/16` |
| R1 uplink down | Default route withdrawn (`if-installed`) [[1a]] |

## 🔄 Reset Before Method B

R3:

```routeros
/routing/ospf/area/range/remove [find area=area1]
/routing/ospf/interface-template/remove [find area=area1]
/routing/ospf/area/remove area1
/routing/ospf/interface-template/add networks=10.3.3.0/24 area=backbone_v2 passive
```

R1:

```routeros
/routing/ospf/instance/set v2inst originate-default=never
```

| Parameter | What it does here |
| --- | --- |
| `networks=10.3.3.0/24` | OSPF runs on interfaces whose network falls in this range. |

Full argument list: [`/routing/ospf/area/range`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/range/#routing-ospf-area-range) · [`/routing/ospf/interface-template`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface-template/#routing-ospf-interface-template) · [`/routing/ospf/area`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/area/#routing-ospf-area) · [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Default origination

**Routing → OSPF → Instances → v2inst**: Originate Default `if-installed`.

### Step 2 — Area and range

**Routing → OSPF → Areas → +** `area1`; **Area Ranges → +** `10.3.0.0/16`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No default in OSPF | R1 has no default route itself (`if-installed`) | Check R1's DHCP client. [[1a]] |
| Area 1 routes missing | R3 not connected to the backbone | An ABR needs a backbone interface. [[1j]] |
| Summary not shown | Range on the wrong router | Configure it on the ABR. [[1e]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## 🔬 Evidence from My Other Labs

Areas, redistribution, and the default route were measured with five CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| LSDB in area 1 before and after redistribution | First only types 1 and 3, then also 4 and 5 | [MTCRE LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-13%20OSPF%20Multi-Area%20and%20Redistribution/README.md#-results) |
| Type 1 route on a near and a distant router | Metric 21 and 24 | [MTCRE LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-13%20OSPF%20Multi-Area%20and%20Redistribution/README.md#-results) |
| Type 2 route on the same routers | Metric 20 and 20 | [MTCRE LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-13%20OSPF%20Multi-Area%20and%20Redistribution/README.md#-results) |
| Default route of the ASBR disabled | Withdrawn everywhere, back after enabling | [MTCRE LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-13%20OSPF%20Multi-Area%20and%20Redistribution/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `originate-default=if-installed` | Share the default route [[1a]] |
| `area-id=1.1.1.1` | Non-backbone area [[1d]] |
| `/routing/ospf/area/range` | Summarise on the ABR [[1e]] |
| `type=stub`, `no-summaries` | Fewer routes in an area [[1i]] |

## 💡 Key Takeaways

- Only the edge router needs a static default; OSPF spreads it.
- Summarise at area borders to keep tables small.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. R1 loses its internet link. What happens to the default route on R3?</b></summary>

It disappears, because `if-installed` advertises it only while R1 has an active default route. [[1a]]

</details>

<details>
<summary><b>2. A router in a stub area cannot reach the internet, although the ABR can. What did you forget?</b></summary>

`default-cost` on the ABR. [[1g]]

</details>

<details>
<summary><b>3. After the summary, R3 has a route of type `blackhole` for `10.3.0.0/16`. Is this an error?</b></summary>

No. The router adds it for every active range. [[1e]]

</details>

<details>
<summary><b>4. Two exits advertise the same external route, one as type 1 with metric 100, one as type 2 with metric 1. Which one wins?</b></summary>

Type 1. It is always preferred. [[1a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — OSPF Areas and Virtual Links](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/): [[1a]] External routing information and default route · [[1b]] LSA types · [[1c]] top of the page · [[1d]] Standard area · [[1e]] Route summarization · [[1f]] No physical connection to a backbone · [[1g]] Stub area · [[1h]] NSSA · [[1i]] Totally stubby area · [[1j]] Virtual link
2. [RouterOS Manual — Understanding OSPF](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/): [[2]] Terminology
3. [RouterOS Manual — OSPF Troubleshooting](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/): [[3]] Read the OSPF log

[1a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#external-routing-information-and-default-route "OSPF Areas and Virtual Links › External routing information and default route"
[1b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#lsa-types "OSPF Areas and Virtual Links › LSA types"
[1c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/ "OSPF Areas and Virtual Links › top of the page"
[1d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#standard-area "OSPF Areas and Virtual Links › Standard area"
[1e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#route-summarization "OSPF Areas and Virtual Links › Route summarization"
[1f]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#no-physical-connection-to-a-backbone "OSPF Areas and Virtual Links › No physical connection to a backbone"
[1g]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#stub-area "OSPF Areas and Virtual Links › Stub area"
[1h]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#nssa "OSPF Areas and Virtual Links › NSSA"
[1i]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#totally-stubby-area "OSPF Areas and Virtual Links › Totally stubby area"
[1j]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/#virtual-link "OSPF Areas and Virtual Links › Virtual link"
[2]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/#terminology "Understanding OSPF › Terminology"
[3]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#read-the-ospf-log "OSPF Troubleshooting › Read the OSPF log"

---

**Previous:** [O.02 — Single-Area OSPF](../02-single-area-ospf/README.md) · **Next:** [O.04 — BGP Basics](../04-bgp-basics/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
