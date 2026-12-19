<div align="center">

# Static Routes

*Chapter G — Routing Fundamentals | Topic G.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 4 Routing](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — static routes, administrative distance, route flags, ECMP, single routing process · [MTCRE › Module 1 Static Routing](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — more specific routes, gateway via interface, reachability check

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

RouterOS creates a connected route for every IP network on an enabled interface. [[1a]] A static route tells the router where to send traffic for a network it is not attached to: a destination (`dst-address`) and a next hop (`gateway`). [[1b]][[2]] A static route without `dst-address` is a default route. [[3a]]

### Choosing between routes

RouterOS decides in two steps:

1. **The most specific route wins.** If several routes match an address, the one with the longest prefix is used. [[1c]]
2. **Distance decides between equal prefixes.** Among routes to the same destination, the one with the lowest distance becomes active. [[1d]]

So `10.2.2.0/24` with distance 10 is used before `10.2.0.0/16` with distance 1.

 A static route has distance 1 by default; a second route with a higher distance waits as a backup and becomes active when the first one is inactive. [[1d]][[3a]]

### When the gateway fails

A static route stays active as long as its gateway is reachable on a connected network. `check-gateway=ping` makes the router test the gateway and deactivate the route when it stops answering. [[3a]] The router pings every 10 seconds and needs three failed checks in a row, so with the default timing this takes about 20 seconds. [[3a]] The check does not see a failure behind the gateway, inside the network of the provider. [[3b]] Lesson N.02 solves that with recursive routes.

### What can be a gateway

| Gateway | When it works | Example |
| --- | --- | --- |
| An IP address | The address is in a connected network | `gateway=10.0.12.2` |
| An interface | The interface is point-to-point, such as a PPPoE or WireGuard interface | `gateway=pppoe-out1` |
| None (`blackhole`) | Always; the router discards the packets | `blackhole` |

Do not use an Ethernet interface as the gateway. The router would send an ARP request for the final destination, and no host on that cable has this address. [[1e]] The gateway check does not work there either, because no address is known to ping. [[1b]]

A link between two routers does not need its own subnet. Give each side a `/32` address and set the address of the other side as `network`. [[5]] The connected route then covers exactly one host, the other router, and that address works as a gateway.

### Two equal routes (ECMP)

Two routes with the same destination and the same distance are both active. They become one ECMP route, marked with `+`. [[1f]] By default the router hashes the source and destination address to choose a path. [[1f]] Two hosts that talk to each other therefore always use the same link, and one download is not faster than that link.

If you forget `distance=2` on the backup route in Step 5, you get this load sharing instead of a backup.

### Routes go both ways

Router A needs a route to router B's LAN, and router B needs a route back to router A's LAN. A missing return route is the most common static-routing mistake: the request arrives, the reply has nowhere to go.

### One routing process on small routers

RouterOS can split the routing work over several processes. That is faster on a router with many cores, but every process needs memory. The setting `single-process` puts all of them into one. It is on by default only on devices with 64 MB of RAM or less, so it is on for the hAP lite with its 32 MB, and a change needs a reboot. [[6]][[7]]

```routeros
/routing/settings/print
/routing/stats/process/print
```

CLI reference: [`/routing/settings`](https://manual.mikrotik.com/docs/cli-reference/routing/settings/#routing-settings) · [`/routing/stats/process`](https://manual.mikrotik.com/docs/cli-reference/routing/stats/process/#routing-stats-process)

The first command shows the setting. The second one lists the processes with their tasks and memory. [[8]] For static routes the difference does not matter. It does when a small router also has to run OSPF.

### How it connects

```text
G.01 static routes ──► G.02 policy routing ──► Chapter N failover ──► Chapter O OSPF replaces manual routes
```

## 🧪 Lab Environment

```text
LAN-A 10.1.1.0/24          Transit 10.0.12.0/30           LAN-B 10.2.2.0/24
[PC-A] ── ether2 [R1] ether1 ──────────── ether1 [R2] ether2 ── [PC-B]
          10.1.1.1     10.0.12.1        10.0.12.2      10.2.2.1
```

| Item | Value |
| --- | --- |
| R1, R2 | MikroTik CHR in GNS3 |
| PC-A, PC-B | GNS3 VPCS or Linux hosts |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs and two VPCS in GNS3. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ❌ No | The lab needs two routers. |

## 💻 Method A — CLI

### Step 1 — Addresses

R1:

```routeros
/ip/address/add address=10.0.12.1/30 interface=ether1
/ip/address/add address=10.1.1.1/24 interface=ether2
```

R2:

```routeros
/ip/address/add address=10.0.12.2/30 interface=ether1
/ip/address/add address=10.2.2.1/24 interface=ether2
```

| Parameter | What it does here |
| --- | --- |
| `interface` | The interface that gets the address. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

### Step 2 — Show the problem

From PC-A, ping `10.2.2.10` (PC-B): it fails. R1's table has no route to `10.2.2.0/24`.

```routeros
/ip/route/print
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

### Step 3 — Add routes in both directions

R1:

```routeros
/ip/route/add dst-address=10.2.2.0/24 gateway=10.0.12.2
```

R2:

```routeros
/ip/route/add dst-address=10.1.1.0/24 gateway=10.0.12.1
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[2]]

Ping again: it works.

### Step 4 — Trace the path

From R1:

```routeros
/tool/traceroute 10.2.2.10 count=1
```

CLI reference: [`/tool/traceroute`](https://manual.mikrotik.com/docs/cli-reference/tool/traceroute/#tool-traceroute) · Source: [[4]]

Two hops: R2, then PC-B.

### Step 5 — Add a backup route

Add a second link `10.0.21.0/30` between R1 ether3 (`.1`) and R2 ether3 (`.2`), then on R1:

```routeros
/ip/route/set [find dst-address=10.2.2.0/24] check-gateway=ping
/ip/route/add dst-address=10.2.2.0/24 gateway=10.0.21.2 distance=2
/ip/route/print where dst-address=10.2.2.0/24
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1d]][[3a]]

Disable R2 ether1 and watch the distance-2 route become active. Add the mirror routes on R2.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| PC-A ↔ PC-B | Ping works after Step 3 |
| Traceroute | Via `10.0.12.2` |
| Primary link down | Distance-2 route active within ~20 s [[3a]] |

## 🔄 Reset Before Method B

```routeros
/ip/route/remove [find dst-address=10.2.2.0/24]
```

and on R2:

```routeros
/ip/route/remove [find dst-address=10.1.1.0/24]
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Add the routes

**IP → Routes → +**: Dst. Address `10.2.2.0/24`, Gateway `10.0.12.2` on R1; the mirror on R2.

### Step 2 — Backup route

Add the distance-2 route and set **Check Gateway** `ping` on the primary.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Ping times out one way | Missing return route | Check both routers. |
| Route shown but inactive | Gateway not on a connected network | Fix the gateway address. [[1d]] |
| Backup never takes over | No `check-gateway` and link stays up | Add `check-gateway=ping`. [[3a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## 🔬 Evidence from My Other Labs

The same behaviour was measured on three CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Trace to PC3 with a `/24` and a `/16` route | Uses the `/24`; the `/16` takes over when the `/24` is disabled | [MTCRE LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-01%20Static%20Routing%20and%20More%20Specific%20Routes/README.md#-results) |
| Backup route with distance 10 | Flag `S` while the main route works, `AS` after it is disabled | [MTCRE LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-01%20Static%20Routing%20and%20More%20Specific%20Routes/README.md#-results) |
| Two equal routes, five destination addresses | Two went through R2, three went direct; repeated pings kept their path | [MTCRE LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-02%20ECMP%20and%20Gateway%20via%20Interface/README.md#-results) |
| Far port down, no gateway check | 28 pings lost, no failover until the link was repaired | [MTCRE LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-03%20Gateway%20Check%20and%20Failover/README.md#-results) |
| Same failure with `check-gateway=ping` | 11 pings lost, failover after about 20 seconds | [MTCRE LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-03%20Gateway%20Check%20and%20Failover/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/route/add dst-address= gateway=` | Static route [[2]] |
| `distance=` | Lower wins; higher waits as backup [[1d]] |
| `check-gateway=ping` | Deactivate on dead gateway [[3a]] |
| Return route | Needed on the other router |

## 💡 Key Takeaways

- Every static route needs a matching route back.
- Use distance and `check-gateway` for a simple backup path.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The router knows `10.2.0.0/16` with distance 1 and `10.2.2.0/24` with distance 10. Which route does a packet to `10.2.2.10` use?</b></summary>

The `/24`. The most specific route wins, and distance only decides between routes to the same destination. [[1c]]

</details>

<details>
<summary><b>2. PC-A's ping reaches PC-B, but no reply comes back. R1 is correct. What is missing?</b></summary>

The route to `10.1.1.0/24` on R2. PC-B's reply reaches R2 and has no way back.

</details>

<details>
<summary><b>3. The port of R1 stays up, but R2 has crashed. When does the backup route take over?</b></summary>

With `check-gateway=ping`, after about 20 seconds. [[3a]] Without it, never: the gateway address is still in a connected network, so the route stays active. [[1d]]

</details>

<details>
<summary><b>4. Why does `gateway=ether1` fail for a route to the internet?</b></summary>

On Ethernet the router asks for the MAC address of the final destination itself, and no host in that network answers. [[1e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[1a]] Connected networks · [[1b]] Nexthop lookup · [[1c]] Forwarding Information Base · [[1d]] Route selection · [[1e]] Routing table lookup · [[1f]] Multipath (ECMP) routes
2. [RouterOS Manual — Policy Routing](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/): [[2]] Routing tables
3. [RouterOS Manual — Failover (WAN Backup)](https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/): [[3a]] Check the gateways · [[3b]] top of the page
4. [RouterOS Manual — Traceroute](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/): [[4]] Trace the path to a host
5. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[5]] Point-to-point addressing
6. [RouterOS CLI Reference — routing/settings](https://manual.mikrotik.com/docs/cli-reference/routing/settings/): [[6]] routing/settings
7. [MikroTik Hardware Manual — hAP lite](https://manual.mikrotik.com/hardware/hap-lite): [[7]] Specifications
8. [RouterOS Manual — Routing Protocol Multi-core Support](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-protocol-multi-core-support/): [[8]] Monitor the processes

[1a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#connected-networks "Routing decision › Connected networks"
[1b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#nexthop-lookup "Routing decision › Nexthop lookup"
[1c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#forwarding-information-base "Routing decision › Forwarding Information Base"
[1d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#route-selection "Routing decision › Route selection"
[1e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#routing-table-lookup "Routing decision › Routing table lookup"
[1f]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#multipath-ecmp-routes "Routing decision › Multipath (ECMP) routes"
[2]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/#routing-tables "Policy Routing › Routing tables"
[3a]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#check-the-gateways "Failover (WAN Backup) › Check the gateways"
[3b]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/ "Failover (WAN Backup) › top of the page"
[4]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/#trace-the-path-to-a-host "Traceroute › Trace the path to a host"
[5]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#point-to-point-addressing "Networking Fundamentals › Point-to-point addressing"
[6]: https://manual.mikrotik.com/docs/cli-reference/routing/settings/#routing-settings "routing/settings › routing/settings"
[7]: https://manual.mikrotik.com/hardware/hap-lite#specifications "hAP lite › Specifications"
[8]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-protocol-multi-core-support/#monitor-the-processes "Routing Protocol Multi-core Support › Monitor the processes"

---

**Previous:** [F.05 — CAPsMAN (Legacy Wireless)](../../F-wireless-networking/05-capsman-legacy/README.md) · **Next:** [G.02 — Policy Routing](../02-policy-routing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
