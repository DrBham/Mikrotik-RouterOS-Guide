<div align="center">

# Static Routes

*Chapter G — Routing Fundamentals | Topic G.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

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

## 🧪 Lab Environment

```text
LAN-A 10.1.1.0/24          Transit 10.0.12.0/30           LAN-B 10.2.2.0/24
[PC-A] ── ether2 [R1] ether1 ──────────── ether1 [R2] ether2 ── [PC-B]
          10.1.1.1     10.0.12.1        10.0.12.2      10.2.2.1
```

| Item | Value |
| --- | --- |
| R1, R2 | MikroTik CHR in GNS3, `TODO` RouterOS version |
| PC-A, PC-B | GNS3 VPCS or Linux hosts |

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

`TODO` 📷 *Screenshot pending:* `images/cli/01-addresses.png`

### Step 2 — Show the problem

From PC-A, ping `10.2.2.10` (PC-B): it fails. R1's table has no route to `10.2.2.0/24`.

```routeros
/ip/route/print
```

`TODO` 📷 *Screenshot pending:* `images/cli/02-no-route.png`

### Step 3 — Add routes in both directions

R1:

```routeros
/ip/route/add dst-address=10.2.2.0/24 gateway=10.0.12.2
```

R2:

```routeros
/ip/route/add dst-address=10.1.1.0/24 gateway=10.0.12.1
```

[2] Ping again: it works.

`TODO` 📷 *Screenshot pending:* `images/cli/03-routes.png`

### Step 4 — Trace the path

From R1:

```routeros
/tool/traceroute 10.2.2.10 count=1
```

[4] Two hops: R2, then PC-B.

`TODO` 📷 *Screenshot pending:* `images/cli/04-traceroute.png`

### Step 5 — Add a backup route

Add a second link `10.0.21.0/30` between R1 ether3 (`.1`) and R2 ether3 (`.2`), then on R1:

```routeros
/ip/route/set [find dst-address=10.2.2.0/24] check-gateway=ping
/ip/route/add dst-address=10.2.2.0/24 gateway=10.0.21.2 distance=2
/ip/route/print where dst-address=10.2.2.0/24
```

[1][3] Disable R2 ether1 and watch the distance-2 route become active. Add the mirror routes on R2.

`TODO` 📷 *Screenshot pending:* `images/cli/05-backup-route.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| PC-A ↔ PC-B | Ping works after Step 3 | `TODO` |
| Traceroute | Via `10.0.12.2` | `TODO` |
| Primary link down | Distance-2 route active within ~20 s [3] | `TODO` |

## 🔄 Reset Before Method B

```routeros
/ip/route/remove [find dst-address=10.2.2.0/24]
```

and on R2:

```routeros
/ip/route/remove [find dst-address=10.1.1.0/24]
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Add the routes

**IP → Routes → +**: Dst. Address `10.2.2.0/24`, Gateway `10.0.12.2` on R1; the mirror on R2.

`TODO` 📷 *Screenshot pending:* `images/gui/01-routes.png`

### Step 2 — Backup route

Add the distance-2 route and set **Check Gateway** `ping` on the primary.

`TODO` 📷 *Screenshot pending:* `images/gui/02-backup.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Ping times out one way | Missing return route | Check both routers. |
| Route shown but inactive | Gateway not on a connected network | Fix the gateway address. [1] |
| Backup never takes over | No `check-gateway` and link stays up | Add `check-gateway=ping`. [3] |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/route/add dst-address= gateway=` | Static route [2] |
| `distance=` | Lower wins; higher waits as backup [1] |
| `check-gateway=ping` | Deactivate on dead gateway [3] |
| Return route | Needed on the other router |

## 💡 Key Takeaways

- Every static route needs a matching route back.
- Use distance and `check-gateway` for a simple backup path.

## 📖 References

1. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/)
2. [RouterOS Manual — Policy Routing](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/)
3. [RouterOS Manual — Failover (WAN Backup)](https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/)
4. [RouterOS Manual — Traceroute](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/)

---

**Previous:** [F.05 — CAPsMAN (Legacy Wireless)](../../F-wireless-networking/05-capsman-legacy/README.md) · **Next:** [G.02 — Policy Routing](../02-policy-routing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
