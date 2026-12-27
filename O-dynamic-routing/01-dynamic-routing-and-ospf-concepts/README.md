<div align="center">

# Dynamic Routing and OSPF Concepts

*Chapter O — Dynamic Routing | Topic O.01*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCRE › Module 4 OSPF](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — how OSPF works, LSA types, areas, router types, DR and BDR

</div>

## 📝 Overview

With static routes (G.01), every router must be told about every network by hand, and nothing adapts when a link fails. Dynamic routing protocols let routers tell each other which networks they know and recalculate paths automatically. This topic compares RIP, OSPF, and BGP and explains the OSPF ideas used in O.02 and O.03.

## 🎯 Why This Matters

Beyond three or four routers, static routes become a maintenance problem and a source of mistakes. OSPF is the usual choice inside an organisation; BGP is how organisations and ISPs exchange routes.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [G.01 — Static Routes](../../G-routing-fundamentals/01-static-routes/README.md) | What dynamic routing replaces. |
| [B.07 — Gateway and Default Route](../../B-network-fundamentals/07-gateway-and-default-route/README.md) | Distance and longest match. |

## 📚 Theory

### Three protocols

| Protocol | Type | Notes |
| --- | --- | --- |
| RIP | Distance vector, counts hops | RouterOS implements RIPv2. [[1]] The maximum metric is 15; anything above is unreachable, so RIP cannot serve networks wider than 15 hops. [[2]] |
| OSPF | Link state, inside one AS | No hop limit; updates are sent only when the topology changes. [[3a]] |
| BGP | Path vector, between ASes | Uses TCP port 179; `AS_PATH` prevents loops. [[4a]] |

### OSPF terms

| Term | Meaning |
| --- | --- |
| Router ID | A number, written like an IPv4 address, that identifies the router. It must be unique. If you do not set it, RouterOS uses one of the router's own addresses. [[3b]] |
| Area | A group of routers with its own link-state database. A 32-bit Area ID identifies it. [[6a]] |
| Backbone | Area `0.0.0.0`. Every other area connects to it. [[6a]] |
| Cost | A number for each interface. The path with the lowest sum wins. In RouterOS it is 1 on every interface, whatever the speed, until you set it. [[8a]] |
| DR / BDR | Designated router and its backup. On a broadcast network, all others exchange their databases only with these two. [[5a]] |
| ABR / ASBR | A router in several areas / a router that brings routes from outside into OSPF. [[3b]] |

### Neighbours

OSPF routers send Hello packets every 10 seconds by default; a neighbour that is silent for the dead interval (40 seconds by default) is considered down. [[5b]] Two routers become neighbours only if they share the area, subnet, mask, and Hello and Dead intervals. [[5b]] OSPF uses IP protocol 89 and the multicast groups `224.0.0.5` and `224.0.0.6`. [[5c]]

### Who becomes DR?

On a broadcast network, the routers elect a DR and a BDR [[5d]]:

1. The highest priority wins. The default is 128. Priority 0 means never.
2. With equal priorities, the highest Router ID wins.
3. A router that starts alone becomes DR, and the next one BDR.
4. The election does not run again for a better router. A working DR keeps its role until it fails.

### Network types

| Type | How neighbours are found | DR |
| --- | --- | --- |
| `broadcast` | By multicast. This is the default on Ethernet [[9]] | Yes |
| `ptp` | By multicast. For a link with exactly two routers | No [[3b]] |
| `nbma` | You enter them in `/routing/ospf/static-neighbor` [[5e]] | Yes |
| `ptmp` | You enter them. All packets are unicast [[5f]] | No |

Both ends of a link need the same type. Use `ptp` between two routers, because it skips the election. [[8b]] Use `nbma` where multicast gets lost, for example on some wireless links. [[10a]]

### Neighbour states

| State | Meaning | If it stays there |
| --- | --- | --- |
| `Init` | This router hears the other one, but not the other way round | Check the firewall and the link in the other direction [[10b]] |
| `TwoWay` | Both hear each other | Normal between two routers that are neither DR nor BDR [[10b]] |
| `ExStart` | The exchange of the databases should start | The MTU differs, or both have the same Router ID [[10b]] |
| `Full` | Both databases are the same | This is the goal [[10b]] |

### Areas

Large networks are split into areas so that each router only holds detailed information for its own area. [[6a]] The manual advises not to split areas with fewer than 50 routers. [[6a]] The area type decides which routes an area gets from outside. [O.03](../03-ospf-areas-and-default-route/README.md) compares the four types.

### How it connects

```text
O.01 concepts ──► O.02 single-area OSPF ──► O.03 areas and default route ──► O.04 BGP between ASes
```

## 🔍 How It Appears in RouterOS

| Protocol | Menus |
| --- | --- |
| OSPF | `/routing/ospf/instance`, `/routing/ospf/area`, `/routing/ospf/interface-template` [[8c]] |
| RIP | `/routing/rip/instance`, `/routing/rip/interface-template` [[2]][[7]] |
| BGP | `/routing/bgp/instance`, `/routing/bgp/connection`, `/routing/bgp/session` [[4b]] |

> [!WARNING]
> BGP is not supported on SMIPS devices such as the hAP lite. [[4c]] Use CHR in GNS3 for this chapter.

```routeros
/routing/ospf/instance/print
/ip/route/print
```

CLI reference: [`/routing/ospf/instance`](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/instance/#routing-ospf-instance) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

## 🔬 Evidence from My Other Labs

The rules of the election and the timers were measured with four CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Equal priorities | The highest Router ID became DR, the next one BDR | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |
| Priority raised while OSPF runs | The DR did not change; it did after a restart of OSPF | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |
| States on the shared network | `TwoWay` between the two others, `Full` with DR and BDR | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |
| Time between two Hellos | 9.99 to 10.02 s | [MTCRE LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-12%20OSPF%20Single%20Area/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| RIP | Hops, max 15 [[1]][[2]] |
| OSPF | Link state, areas, cost [[3b]] |
| BGP | Path vector, TCP 179, between ASes [[4a]] |
| Area 0.0.0.0 | OSPF backbone [[6a]] |
| Hello 10 s / dead 40 s | OSPF neighbour timers [[5b]] |

## 💡 Key Takeaways

- Use OSPF inside your network, BGP between networks.
- OSPF neighbours must agree on area, subnet, and timers.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A 1 Gbps path and a 10 Mbps path lead to the same network, both with one hop. Which one does OSPF use in RouterOS?</b></summary>

Both, because every interface has cost 1. Set a higher cost on the slow link. [[8a]]

</details>

<details>
<summary><b>2. You give a router the priority 200, but it does not become DR. Why?</b></summary>

The election does not replace a working DR. [[5d]]

</details>

<details>
<summary><b>3. Two neighbours stay in `TwoWay`. Is this a fault?</b></summary>

Not if both are neither DR nor BDR. They exchange routes through the DR. [[10b]]

</details>

<details>
<summary><b>4. Which of the three protocols does not run on the hAP lite?</b></summary>

BGP. It is not available on SMIPS devices. [[4c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — RIP](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/rip/)
2. [RouterOS CLI Reference — routing/rip/instance](https://manual.mikrotik.com/docs/cli-reference/routing/rip/instance/): [[2]] routing/rip/instance
3. [RouterOS Manual — Understanding OSPF](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/): [[3a]] top of the page · [[3b]] Terminology
4. [RouterOS Manual — Understanding BGP](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/): [[4a]] Protocol basics · [[4b]] BGP menus in RouterOS · [[4c]] top of the page
5. [RouterOS Manual — OSPF Neighbor Relationship](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/): [[5a]] Synchronization on broadcast subnets · [[5b]] Neighbor discovery · [[5c]] Communication between OSPF routers · [[5d]] DR election · [[5e]] Discovery on NBMA subnets · [[5f]] Discovery on PTMP subnets
6. [RouterOS Manual — OSPF Areas and Virtual Links](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/): [[6a]] top of the page
7. [RouterOS CLI Reference — routing/rip/interface-template](https://manual.mikrotik.com/docs/cli-reference/routing/rip/interface-template/): [[7]] routing/rip/interface-template
8. [RouterOS Manual — OSPF](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/): [[8a]] Change the cost of a link · [[8b]] Configure OSPF on three routers · [[8c]] top of the page
9. [RouterOS CLI Reference — routing/ospf/interface](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface/): [[9]] routing/ospf/interface
10. [RouterOS Manual — OSPF Troubleshooting](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/): [[10a]] Links that lose multicast · [[10b]] Check the neighbor state

[1]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/rip/ "RIP › top of the page"
[2]: https://manual.mikrotik.com/docs/cli-reference/routing/rip/instance/#routing-rip-instance "routing/rip/instance › routing/rip/instance"
[3a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/ "Understanding OSPF › top of the page"
[3b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/#terminology "Understanding OSPF › Terminology"
[4a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#protocol-basics "Understanding BGP › Protocol basics"
[4b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/#bgp-menus-in-routeros "Understanding BGP › BGP menus in RouterOS"
[4c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/ "Understanding BGP › top of the page"
[5a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#synchronization-on-broadcast-subnets "OSPF Neighbor Relationship › Synchronization on broadcast subnets"
[5b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#neighbor-discovery "OSPF Neighbor Relationship › Neighbor discovery"
[5c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#communication-between-ospf-routers "OSPF Neighbor Relationship › Communication between OSPF routers"
[5d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#dr-election "OSPF Neighbor Relationship › DR election"
[5e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#discovery-on-nbma-subnets "OSPF Neighbor Relationship › Discovery on NBMA subnets"
[5f]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/#discovery-on-ptmp-subnets "OSPF Neighbor Relationship › Discovery on PTMP subnets"
[6a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/areas-and-virtual-links/ "OSPF Areas and Virtual Links › top of the page"
[7]: https://manual.mikrotik.com/docs/cli-reference/routing/rip/interface-template/#routing-rip-interface-template "routing/rip/interface-template › routing/rip/interface-template"
[8a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#change-the-cost-of-a-link "OSPF › Change the cost of a link"
[8b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/#configure-ospf-on-three-routers "OSPF › Configure OSPF on three routers"
[8c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/ "OSPF › top of the page"
[9]: https://manual.mikrotik.com/docs/cli-reference/routing/ospf/interface/#routing-ospf-interface "routing/ospf/interface › routing/ospf/interface"
[10a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#links-that-lose-multicast "OSPF Troubleshooting › Links that lose multicast"
[10b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/faq/#check-the-neighbor-state "OSPF Troubleshooting › Check the neighbor state"

---

**Previous:** [N.04 — Netwatch](../../N-load-balancing-and-high-availability/04-netwatch/README.md) · **Next:** [O.02 — Single-Area OSPF](../02-single-area-ospf/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
