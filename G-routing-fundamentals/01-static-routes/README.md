<div align="center">

# Static Routes

*Chapter G — Routing Fundamentals | Topic G.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

Until now every router had one way out: the default route. This topic connects two routers, each with its own LAN, and teaches them about each other's networks with static routes. It also adds a backup route with a higher distance.

## 🎯 Why This Matters

Branch offices, a separate server network, or a second router in the house all need routes to networks that are not directly connected. Static routes are the simplest way to provide them, and understanding them is the base for dynamic routing (Chapter O) and failover (Chapter N).

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.07 — Gateway and Default Route](../../B-network-fundamentals/07-gateway-and-default-route/README.md) | Routing tables, longest match, distance. |
| [B.11 — Static IP Configuration](../../B-network-fundamentals/11-static-ip-configuration/README.md) | Addressing an interface. |

## 📚 Theory

### Connected, static, and default

RouterOS creates a connected route for every IP network on an enabled interface. [1] A static route tells the router where to send traffic for a network it is not attached to: a destination (`dst-address`) and a next hop (`gateway`). [1][2] A static route without `dst-address` is a default route. [1]

### Choosing between routes

The most specific matching route is used; among routes to the same destination, the one with the lowest distance becomes active. [1] A static route has distance 1 by default; a second route with a higher distance waits as a backup and becomes active when the first one is inactive. [1][3]

### When the gateway fails

A static route stays active as long as its gateway is reachable on a connected network. `check-gateway=ping` makes the router test the gateway and deactivate the route when it stops answering. [3] With default timing this takes about 20 seconds. [3]

### Routes go both ways

Router A needs a route to router B's LAN, and router B needs a route back to router A's LAN. A missing return route is the most common static-routing mistake: the request arrives, the reply has nowhere to go.

### How it connects

```text
G.01 static routes ──► G.02 policy routing ──► Chapter N failover ──► Chapter O OSPF replaces manual routes
```

## 📖 References

1. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/)
2. [RouterOS Manual — Policy Routing](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/)
3. [RouterOS Manual — Failover (WAN Backup)](https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/)
4. [RouterOS Manual — Traceroute](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/)

---

**Previous:** [F.05 — CAPsMAN (Legacy Wireless)](../../F-wireless-networking/05-capsman-legacy/README.md) · **Next:** [G.02 — Policy Routing](../02-policy-routing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
