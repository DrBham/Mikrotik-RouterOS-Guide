<div align="center">

# Single-Area OSPF

*Chapter O — Dynamic Routing | Topic O.02*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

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

| Object | Purpose [1] |
| --- | --- |
| Instance | One OSPF process, with its version and router ID |
| Area | An area in that instance; the backbone is `0.0.0.0` |
| Interface template | Which networks or interfaces run OSPF, and in which area |

The manual's basic example: [1]

```routeros
/routing/ospf/instance add name=v2inst version=2 router-id=1.2.3.4
/routing/ospf/area add name=backbone_v2 area-id=0.0.0.0 instance=v2inst
/routing/ospf/interface-template add networks=192.168.0.0/24 area=backbone_v2
```

`networks=` enables OSPF on interfaces whose addresses fall in that range. [1]

### How it connects

```text
Builds on   O.01 Dynamic Routing and OSPF Concepts · G.01 Static Routes
This topic  O.02 Single-Area OSPF
Leads to    O.03 OSPF Areas and Default Route
```

## 📖 References

1. [RouterOS Manual — OSPF Neighbor Relationship](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/)
2. [RouterOS Manual — OSPF Neighbor Relationship (timers)](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/neighbour-relationship/)
3. [RouterOS Manual — Understanding OSPF](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/ospf/understanding-ospf/)
4. [RouterOS CLI Reference — routing/ospf/neighbor](https://manual.mikrotik.com/docs/cli-reference/routing/ospf/neighbor/)
5. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/)
6. [RouterOS Help — IP Routing (Hardware Offloaded Route example)](https://help.mikrotik.com/docs/spaces/ROS/pages/328084/IP+Routing)

---

**Previous:** [O.01 — Dynamic Routing and OSPF Concepts](../01-dynamic-routing-and-ospf-concepts/README.md) · **Next:** [O.03 — OSPF Areas and Default Route](../03-ospf-areas-and-default-route/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
