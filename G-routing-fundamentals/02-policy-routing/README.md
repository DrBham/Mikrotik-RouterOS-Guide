<div align="center">

# Policy Routing

*Chapter G — Routing Fundamentals | Topic G.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 1 Static Routing](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — routing mark and route policy

</div>

## 📝 Overview

Normal routing looks only at the destination. Policy routing also looks at who is sending, which interface the packet came in on, or a mark set by the firewall, and can send that traffic through a different routing table. This topic sends one LAN device out of a second uplink while everyone else uses the first.

## 🎯 Why This Matters

With two internet connections, you may want a server or a VoIP phone on the stable line and everything else on the fast one. Policy routing is how RouterOS makes that choice, and the same tools are used for load balancing in Chapter N.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [G.01 — Static Routes](../01-static-routes/README.md) | Routes and distance. |
| [C.06 — NAT Masquerade](../../C-basic-internet-connectivity/06-nat-masquerade/README.md) | NAT per uplink. |

## 📚 Theory

### Routing tables

RouterOS starts with one table, `main`. Additional tables are created under `/routing/table` with the `fib` flag so they can be used for forwarding. [[1a]] Routes are placed in a table with `routing-table=`. [[1a]]

### Two ways to choose a table

| Tool | Matches on | Example [[1b]][[2]] |
| --- | --- | --- |
| Routing rule | Source, destination, incoming interface | `/routing/rule/add src-address=192.168.88.50/32 action=lookup table=to-wan2` |
| Mangle `mark-routing` | Anything the firewall can match | Mark the connection, then set `new-routing-mark` |

`action=lookup` falls back to `main` if the table has no matching route; `lookup-only-in-table` does not. [[1b]] By default, mangle routing marks take priority over routing rules. [[1a]]

### The order of the decision

With the default `policy-rules`, the router goes through these steps [[4]]:

1. The table that a mangle rule marked.
2. The table of the VRF, if the interface belongs to one.
3. Local delivery, if the destination is an address of the router itself.
4. The routing rules, from top to bottom.
5. The `main` table.

A routing rule for one device catches all its traffic, also to other networks on the router, such as a guest LAN. If the device has to reach such a network, add a rule for it before the first one [[1c]]:

```routeros
/routing/rule/print
/routing/rule/add dst-address=192.168.99.0/24 action=lookup-only-in-table table=main place-before=0
```

| Parameter | What it does here |
| --- | --- |
| `dst-address=192.168.99.0/24` | The rule matches packets to this network. |

Full argument list: [`/routing/rule`](https://manual.mikrotik.com/docs/cli-reference/routing/rule/#routing-rule)

Keep the `print` line: a number in `place-before` works only after a `print` in the same session. [[5]]

### FastTrack

FastTrack looks up routes only in the `main` table. Packets of a FastTracked connection can therefore leave through the wrong uplink, even with a correct routing rule. [[3a]] The default firewall FastTracks every established connection, so Step 3 excludes the special device.

### NAT per uplink

Traffic that leaves through the second uplink needs masquerade too. Then it carries the address of that uplink, and the replies come back through the same link. The default configuration masquerades everything that leaves through the `WAN` list, and its firewall drops new connections that arrive from that list. Adding the second interface to the list covers both. [[2]] A separate masquerade rule alone would leave the LAN open to the network behind WAN2.

### How it connects

```text
G.02 tables + rules ──► Chapter N PCC load balancing ──► Chapter M routing traffic into tunnels
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | MikroTik hAP lite or CHR |
| WAN1 | ether1, DHCP (C.02) |
| WAN2 | ether2 removed from the bridge, gateway `10.20.0.1` (second CHR or phone tethering) |
| Special device | `192.168.88.50` (static lease, E.01) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. The second one plays the second provider. |
| hAP lite | ⚠️ Partly | It needs a second uplink on `ether2`. |

**Topology**

```mermaid
flowchart LR
    W1["Uplink 1"] ---|"ether1, DHCP"| R["hAP lite or CHR"]
    W2["Uplink 2<br/>gateway 10.20.0.1"] ---|"ether2"| R
    R ---|"LAN 192.168.88.0/24"| PC["Device 192.168.88.50<br/>uses uplink 2"]
```

**Prepare ether2.** Take it out of the LAN bridge and give it an address in the network of its gateway:

```routeros
/interface/bridge/port/remove [find interface=ether2]
/ip/address/add address=10.20.0.2/24 interface=ether2 comment="WAN2 lab"
```

| Parameter | What it does here |
| --- | --- |
| `interface=ether2` | The interface that gets the address. |

Full argument list: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Connect your computer to another LAN port first. After the lab, remove the address and add ether2 back to the bridge.

## 💻 Method A — CLI

The commands follow the manual's multi-WAN example. [[1c]]

### Step 1 — A second routing table

```routeros
/routing/table/add name=to-wan2 fib
```

CLI reference: [`/routing/table`](https://manual.mikrotik.com/docs/cli-reference/routing/table/#routing-table) · Source: [[1c]]

### Step 2 — Default route in that table

```routeros
/ip/route/add dst-address=0.0.0.0/0 gateway=10.20.0.1 routing-table=to-wan2 check-gateway=ping
```

| Parameter | What it does here |
| --- | --- |
| `dst-address=0.0.0.0/0` | The network this route leads to; `0.0.0.0/0` is the default route. |
| `gateway=10.20.0.1` | The next hop, or the tunnel interface, that the packets go to. |
| `check-gateway=ping` | Pings the gateway and stops using the route when it does not answer. |

Full argument list: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1c]]

### Step 3 — Rule for one device

```routeros
/routing/rule/add src-address=192.168.88.50/32 action=lookup table=to-wan2
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related src-address=192.168.88.50 comment="Not FastTracked" place-before=[find comment="defconf: fasttrack"]
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related dst-address=192.168.88.50 comment="Not FastTracked" place-before=[find comment="defconf: fasttrack"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `connection-state=established,related` | Packets that belong or relate to a connection the router already knows. |
| `dst-address=192.168.88.50` | Packets sent to `192.168.88.50`. |

Full argument list: [`/routing/rule`](https://manual.mikrotik.com/docs/cli-reference/routing/rule/#routing-rule) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

The two filter rules accept the device's packets before the FastTrack rule can select them. They follow the manual's example for one host. [[3b]]

Source: [[1c]]

### Step 4 — NAT and firewall for the second uplink

```routeros
/interface/list/member/add list=WAN interface=ether2
```

| Parameter | What it does here |
| --- | --- |
| `list=WAN` | The list that the interface joins. |
| `interface=ether2` | The interface that joins the list. |

Full argument list: [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member)

The default masquerade rule and the default firewall rules now include ether2. [[2]]

### Step 5 — Test

From `192.168.88.50` and from another LAN device, open a "what is my IP" page or run a traceroute. The first hop differs.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `.50` first hop | WAN2 gateway |
| Other devices | WAN1 gateway |
| WAN2 down | `.50` falls back to `main` (because of `action=lookup`) [[1c]] |

## 🔄 Reset Before Method B

```routeros
/routing/rule/remove [find table=to-wan2]
/ip/firewall/filter/remove [find comment="Not FastTracked"]
/ip/route/remove [find routing-table=to-wan2]
/interface/list/member/remove [find list=WAN interface=ether2]
/routing/table/remove [find name=to-wan2]
```

CLI reference: [`/routing/rule`](https://manual.mikrotik.com/docs/cli-reference/routing/rule/#routing-rule) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/routing/table`](https://manual.mikrotik.com/docs/cli-reference/routing/table/#routing-table)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Table

**Routing → Tables → +**: Name `to-wan2`, FIB ticked.

### Step 2 — Route

**IP → Routes → +**: Dst `0.0.0.0/0`, Gateway `10.20.0.1`, Routing Table `to-wan2`.

### Step 3 — Rule and NAT

**Routing → Rules → +**: Src. Address `192.168.88.50/32`, Action `lookup`, Table `to-wan2`. Then **Interfaces → Interface List → +**: List `WAN`, Interface `ether2`, and the two "Not FastTracked" filter rules from Method A.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Special device has no internet | ether2 is not in the `WAN` list, so nothing masquerades it | Step 4. [[2]] |
| Rule ignored | Mangle routing mark overrides it [[1a]] | Check mangle rules. |
| Pages start to load and then hang | FastTrack (main table only) [[3a]] | Check that the two "Not FastTracked" rules are above the FastTrack rule. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- FastTrack works only with the `main` table, so policy-routed traffic must not be FastTracked.

## 🔬 Evidence from My Other Labs

Policy routing with two providers was measured on CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Trace with no policy | Both PCs use `172.16.1.1` | [MTCRE LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-04%20Policy%20Routing/README.md#-results) |
| Trace with a routing rule for PC2 | PC2 uses `172.16.2.1`; PC1 still uses `172.16.1.1` | [MTCRE LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-04%20Policy%20Routing/README.md#-results) |
| Trace with a mangle mark instead | PC2 uses `172.16.2.1`, 18 packets matched | [MTCRE LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-04%20Policy%20Routing/README.md#-results) |
| Rules disabled | PC2 is back on `172.16.1.1` | [MTCRE LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-04%20Policy%20Routing/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/routing/table/add name= fib` | New table [[1a]] |
| `routing-table=` on a route | Put a route in a table [[1a]] |
| `/routing/rule/add … action=lookup table=` | Choose a table by source etc. [[1b]] |
| `mark-routing` in mangle | Choose a table by any match [[2]] |

## 💡 Key Takeaways

- Policy routing = extra tables + a rule or mark that picks them.
- Every uplink belongs in the `WAN` list: that gives it NAT and the firewall.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. WAN2 is down. What happens with `action=lookup`, and what with `lookup-only-in-table`?</b></summary>

With `lookup`, the device falls back to WAN1. With `lookup-only-in-table`, it has no internet until WAN2 is back. [[1c]]

</details>

<details>
<summary><b>2. A mangle rule marks a device for one table and a routing rule sends it to another. Which one wins?</b></summary>

Mangle, with the default order. The packet never reaches the routing rules if the marked table can resolve it. [[1a]]

</details>

<details>
<summary><b>3. The first packets of a download use WAN2, then the download stops. What do you suspect?</b></summary>

FastTrack. It works only with the `main` table, so later packets can go through WAN1. [[3a]]

</details>

<details>
<summary><b>4. The special device can no longer open the printer in the guest network. Why?</b></summary>

The rule sends all its traffic to `to-wan2`, which has only a default route. Add a rule for the guest network before it. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Policy Routing](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/): [[1a]] Routing tables · [[1b]] Routing rules · [[1c]] Example: Send one device through a second WAN
2. [RouterOS Manual — Mangle](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/): [[2]] Route some traffic through another provider
3. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[3a]] FastTrack · [[3b]] Exclude a host from FastTrack
4. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[4]] Routing table lookup
5. [RouterOS Manual — Port knocking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/): [[5]] Add a blacklist

[1a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/#routing-tables "Policy Routing › Routing tables"
[1b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/#routing-rules "Policy Routing › Routing rules"
[1c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/policy-routing/#example-send-one-device-through-a-second-wan "Policy Routing › Example: Send one device through a second WAN"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/#route-some-traffic-through-another-provider "Mangle › Route some traffic through another provider"
[3a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#fasttrack "Packet Flow in RouterOS › FastTrack"
[3b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#exclude-a-host-from-fasttrack "Packet Flow in RouterOS › Exclude a host from FastTrack"
[4]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#routing-table-lookup "Routing decision › Routing table lookup"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/#add-a-blacklist "Port knocking › Add a blacklist"

---

**Previous:** [G.01 — Static Routes](../01-static-routes/README.md) · **Next:** [H.01 — Firewall Concepts and Packet Flow](../../H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
