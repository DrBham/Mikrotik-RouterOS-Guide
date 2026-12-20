<div align="center">

# PCC Load Balancing

*Chapter N — Load Balancing & High Availability | Topic N.02*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 1 Static Routing](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — routing mark and route policy, ECMP · [MTCTCE › Module 2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — mangle actions and conditions

</div>

## 📝 Overview

N.01 used the second line only when the first failed. Per Connection Classifier (PCC) uses both at once by spreading connections between them, while keeping each connection on one line. This topic builds the manual's two-link PCC setup.

## 🎯 Why This Matters

Two modest connections used together give more total bandwidth to a busy office. Keeping each connection on one line matters, because websites and banks break when packets of one session arrive from two addresses.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [G.02 — Policy Routing](../../G-routing-fundamentals/02-policy-routing/README.md) | Routing tables and marks. |
| [K.04 — Queue Tree with Mangle](../../K-bandwidth-management-and-qos/04-queue-tree-with-mangle/README.md) | Mangle connection marks. |
| [N.01 — WAN Failover](../01-wan-failover/README.md) | Two WAN links. |

## 📚 Theory

### What PCC does

PCC is a firewall matcher that divides connections into groups so that all packets of one connection stay in the same group. [[1a]] Its syntax is `ValuesToHash:Denominator/Remainder`, for example `both-addresses:2/0` and `both-addresses:2/1`. [[1a]] Options to hash include `both-addresses`, `src-address`, `both-addresses-and-ports`, and others. [[1a]]

The values that you hash decide what stays together:

| Classifier | Always on the same link |
| --- | --- |
| `src-address` | Everything from one device [[1b]] |
| `both-addresses` | One device and one server [[1b]] |
| `both-addresses-and-ports` | One connection. This spreads the traffic best [[1b]] |

With `both-addresses`, a server always sees the same public address of a device, so it does not end a session in the middle. That is why this lesson uses it.

**Lines with different speeds.** With `both-addresses:3/0`, `3/1`, and `3/2` there are three equal groups. Give two of them to a 100 Mbps line and one to a 50 Mbps line. This is our own conclusion from how PCC counts, not an example of the manual.

### From match to route

PCC only matches. The steps are: mark new connections with PCC, turn connection marks into routing marks, and have one routing table per provider. [[1a]] Marking happens in `prerouting` so the routing mark is set before the routing decision. [[1c]] Connected networks are excluded first so local traffic is not sent to an ISP. [[1d]]

### The manual's rules (core)

```routeros
/routing/table add name=ISP1_table fib
/routing/table add name=ISP2_table fib
/ip/firewall/mangle add chain=prerouting action=mark-connection connection-mark=no-mark connection-state=new dst-address-type=!local in-interface=ether_LAN per-connection-classifier=both-addresses:2/0 new-connection-mark=ISP1
/ip/firewall/mangle add chain=prerouting action=mark-connection connection-mark=no-mark connection-state=new dst-address-type=!local in-interface=ether_LAN per-connection-classifier=both-addresses:2/1 new-connection-mark=ISP2
/ip/firewall/mangle add chain=prerouting action=mark-routing connection-mark=ISP1 in-interface=ether_LAN new-routing-mark=ISP1_table
/ip/firewall/mangle add chain=prerouting action=mark-routing connection-mark=ISP2 in-interface=ether_LAN new-routing-mark=ISP2_table
/ip/route add gateway=10.10.4.1 routing-table=ISP1_table check-gateway=ping
/ip/route add gateway=10.10.5.1 routing-table=ISP2_table check-gateway=ping
/ip/route add gateway=10.10.4.1 distance=1 check-gateway=ping
/ip/route add gateway=10.10.5.1 distance=2 check-gateway=ping
```

| Parameter | What it does here |
| --- | --- |
| `name=ISP1_table` | The table that holds the default route through ISP1. |
| `name=ISP2_table` | The table that holds the default route through ISP2. |
| `chain=prerouting` | Checks packets as they arrive, before the routing decision. |
| `action=mark-connection` | Puts the mark from `new-connection-mark` on the whole connection. |
| `connection-mark=no-mark` | Only connections that have no mark yet. |
| `connection-state=new` | Packets that start a new connection. |
| `dst-address-type=!local` | Packets whose destination is not one of the router's own addresses. |
| `in-interface=ether_LAN` | Packets that arrive on `ether_LAN`. |
| `new-connection-mark=ISP1` | The connection mark to set, here `ISP1`. |
| `new-connection-mark=ISP2` | The connection mark to set, here `ISP2`. |
| `action=mark-routing` | Selects the routing table named in `new-routing-mark` for this packet. |
| `connection-mark=ISP1` | Only connections marked `ISP1`. |
| `new-routing-mark=ISP1_table` | The routing table to use, here `ISP1_table`; it must already exist in `/routing/table`. |
| `connection-mark=ISP2` | Only connections marked `ISP2`. |
| `new-routing-mark=ISP2_table` | The routing table to use, here `ISP2_table`; it must already exist in `/routing/table`. |
| `gateway` | The next hop, or the tunnel interface, that the packets go to. |
| `routing-table` | The routing table the route belongs to. |
| `check-gateway=ping` | Pings the gateway and stops using the route when it does not answer. |
| `distance` | Priority between routes to the same network; the lowest value wins. |

Full argument list: [`/routing/table`](https://manual.mikrotik.com/docs/cli-reference/routing/table/#routing-table) · [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1c]]

Traffic to networks that are connected to the router must stay out of these rules. Step 2 takes care of that. [[1d]]

### Connections of the router itself

The rules above handle only the LAN. If the router offers a service on the internet, for example a VPN server, its answers must leave through the provider that the request came from [[1e]]:

```routeros
/ip/firewall/mangle/add chain=input action=mark-connection connection-state=new in-interface=ether_ISP1 new-connection-mark=ISP1
/ip/firewall/mangle/add chain=input action=mark-connection connection-state=new in-interface=ether_ISP2 new-connection-mark=ISP2
/ip/firewall/mangle/add chain=output action=mark-routing connection-mark=ISP1 new-routing-mark=ISP1_table
/ip/firewall/mangle/add chain=output action=mark-routing connection-mark=ISP2 new-routing-mark=ISP2_table
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `in-interface=ether_ISP1` | Packets that arrive on `ether_ISP1`. |
| `in-interface=ether_ISP2` | Packets that arrive on `ether_ISP2`. |
| `chain=output` | Checks packets the router itself creates. |

Full argument list: [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle)

The input rules do not use PCC. They only remember the port. [[1e]]

### Limits

PCC does not work with HotSpot. [[1a]] FastTrack looks up the route before the routing mark takes effect, so a marked connection must skip it. With the default configuration, change the FastTrack rule [[1f]]:

```routeros
/ip/firewall/filter/set [find comment="defconf: fasttrack"] connection-mark=no-mark
```

| Parameter | What it does here |
| --- | --- |
| `connection-mark=no-mark` | Only connections that have no mark yet. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

The rule then takes only connections without a mark. An empty CHR has no FastTrack rule, so there is nothing to change.

### How it connects

```text
Builds on   G.02 Policy Routing · K.04 Queue Tree with Mangle · N.01 WAN Failover
This topic  N.02 PCC Load Balancing
Leads to    N.03 VRRP Gateway Redundancy
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | CHR in GNS3 |
| ISP1 | `ether_ISP1` `10.10.4.100/24`, gateway `10.10.4.1` |
| ISP2 | `ether_ISP2` `10.10.5.100/24`, gateway `10.10.5.1` |
| LAN | `ether_LAN` `192.168.100.1/24` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Three CHRs: two providers and your router. |
| hAP lite | ⚠️ Partly | Two uplinks on one router: `ether1` by cable, and `wlan1` on a phone hotspot (A.03). Both gateways then come from DHCP. |

**Topology**

```mermaid
flowchart LR
    I1["ISP1<br/>10.10.4.1"] ---|"ether_ISP1 10.10.4.100/24"| R["CHR<br/>PCC"]
    I2["ISP2<br/>10.10.5.1"] ---|"ether_ISP2 10.10.5.100/24"| R
    R ---|"ether_LAN 192.168.100.1/24"| LAN["LAN"]
```

The provider routers are the two CHRs of [N.01](../01-wan-failover/README.md), with `10.10.4.1/24` and `10.10.5.1/24` on their `ether2`.

## 💻 Method A — CLI

### Before you start — port names

The manual uses names that say what a port does. Give your ports the same names:

```routeros
/interface/set ether1 name=ether_ISP1
/interface/set ether2 name=ether_ISP2
/interface/set ether3 name=ether_LAN
```

| Parameter | What it does here |
| --- | --- |
| `name=ether_ISP1` | The new name of the port to ISP1. |
| `name=ether_ISP2` | The new name of the port to ISP2. |
| `name=ether_LAN` | The new name of the port to the LAN. |

Full argument list: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface)

### Step 1 — Addresses and tables

```routeros
/ip/address add address=10.10.4.100/24 interface=ether_ISP1
/ip/address add address=10.10.5.100/24 interface=ether_ISP2
/ip/address add address=192.168.100.1/24 interface=ether_LAN
/routing/table add name=ISP1_table fib
/routing/table add name=ISP2_table fib
```

| Parameter | What it does here |
| --- | --- |
| `interface` | The interface that gets the address. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/routing/table`](https://manual.mikrotik.com/docs/cli-reference/routing/table/#routing-table) · Source: [[1g]]

### Step 2 — Exclude connected networks

```routeros
/ip/firewall/address-list add address=10.10.4.0/24 list=ConnectedNetworks
/ip/firewall/address-list add address=10.10.5.0/24 list=ConnectedNetworks
/ip/firewall/address-list add address=192.168.100.0/24 list=ConnectedNetworks
/ip/firewall/mangle add chain=prerouting action=accept dst-address-list=ConnectedNetworks
/ip/firewall/mangle add chain=output action=accept dst-address-list=ConnectedNetworks
```

| Parameter | What it does here |
| --- | --- |
| `list=ConnectedNetworks` | Name of the address list; a new name creates the list. |
| `action=accept` | Stops checking the remaining mangle rules for this packet. |
| `dst-address-list=ConnectedNetworks` | Packets whose destination is in the `ConnectedNetworks` address list. |

Full argument list: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · Source: [[1d]]

### Step 3 — Classify and route

Enter the four mangle rules and the four routes from the theory section. [[1c]] [[1h]] Add the rules for the router itself only if it offers a service on the internet.

### Step 4 — NAT

```routeros
/ip/firewall/nat add chain=srcnat action=masquerade out-interface=ether_ISP1
/ip/firewall/nat add chain=srcnat action=masquerade out-interface=ether_ISP2
```

| Parameter | What it does here |
| --- | --- |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=masquerade` | Rewrites the source to the current address of the outgoing interface. |
| `out-interface=ether_ISP1` | Packets about to leave through `ether_ISP1`. |
| `out-interface=ether_ISP2` | Packets about to leave through `ether_ISP2`. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1f]]

### Step 5 — Watch the split

Open many different websites from two or more LAN devices. Do not test with a speed test to one server: with `both-addresses`, one device and one server always use the same link. Do not test with ping either. [[1i]] Then:

```routeros
/ip/firewall/mangle/print stats
/ip/firewall/connection/print
```

CLI reference: [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · [`/ip/firewall/connection`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/connection/#ip-firewall-connection) · Source: [[1i]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Mark counters | Roughly even between ISP1 and ISP2 |
| One ISP down | All new connections use the other (check-gateway) |

## 🔄 Reset Before Method B

The lab router is an empty CHR, so it is safe to remove all its mangle and masquerade rules.

```routeros
/ip/firewall/mangle/remove [find]
/ip/firewall/address-list/remove [find list=ConnectedNetworks]
/ip/route/remove [find dst-address=0.0.0.0/0]
/routing/table/remove [find name~"^ISP"]
/ip/firewall/nat/remove [find action=masquerade]
```

CLI reference: [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/routing/table`](https://manual.mikrotik.com/docs/cli-reference/routing/table/#routing-table) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Tables and routes

**Routing → Tables**, **IP → Routes** as in Method A.

### Step 2 — Mangle

**IP → Firewall → Mangle → +**: Advanced tab → Per Connection Classifier `both addresses`, `2/0` and `2/1`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| LAN cannot reach the router or local subnets | Connected networks not excluded | Step 2. [[1d]] |
| All traffic on one ISP | FastTrack, or rules not in prerouting | Exclude marked traffic from FastTrack; check chains. [[1f]] |
| HotSpot users broken | PCC is incompatible with HotSpot [[1a]] | Do not combine them. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- PCC does not work together with HotSpot.

## 🔬 Evidence from My Other Labs

PCC itself is not tested yet. Two parts of it were measured on CHR:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Two equal routes (ECMP), five destinations | Two went over one path, three over the other; repeated pings to one address kept their path | [MTCRE LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-02%20ECMP%20and%20Gateway%20via%20Interface/README.md#-results) |
| Routing mark set by a mangle rule | The marked PC left through the second provider; the rule counted 18 packets | [MTCRE LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-04%20Policy%20Routing/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `per-connection-classifier=both-addresses:2/0` | Group connections [[1c]] |
| mark-connection → mark-routing | Turn groups into tables [[1j]] |
| One table + default route per ISP | Where each group goes [[1h]] |
| ConnectedNetworks accept | Keep local traffic local [[1d]] |

## 💡 Key Takeaways

- PCC balances connections, not packets, so sessions stay on one line.
- Always exclude local networks before marking.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A speed test shows only the speed of one line. Is PCC broken?</b></summary>

No. One device and one server always use the same link with `both-addresses`. Test with several servers. [[1i]]

</details>

<details>
<summary><b>2. Why do the marking rules match only `connection-state=new` and `connection-mark=no-mark`?</b></summary>

The choice is made once, at the start of the connection. All later packets keep the mark. [[1c]]

</details>

<details>
<summary><b>3. After you add PCC, the LAN cannot reach a second subnet on the router. What is missing?</b></summary>

The accept rule for connected networks above the marking rules. [[1d]]

</details>

<details>
<summary><b>4. ISP1 fails. What happens to the connections of group ISP1?</b></summary>

The route in its table becomes inactive, and the traffic falls back to the main table, where the route through ISP2 is active. Open connections can break. [[1h]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Per Connection Classifier](https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/): [[1a]] top of the page · [[1b]] How PCC works · [[1c]] Classify the connections of the LAN · [[1d]] Keep connected networks in the main table · [[1e]] Connections of the router · [[1f]] NAT · [[1g]] Balance two internet links · [[1h]] Routes · [[1i]] Check · [[1j]] Change the connection marks into routing marks

[1a]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/ "Per Connection Classifier › top of the page"
[1b]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#how-pcc-works "Per Connection Classifier › How PCC works"
[1c]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#classify-the-connections-of-the-lan "Per Connection Classifier › Classify the connections of the LAN"
[1d]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#keep-connected-networks-in-the-main-table "Per Connection Classifier › Keep connected networks in the main table"
[1e]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#connections-of-the-router "Per Connection Classifier › Connections of the router"
[1f]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#nat "Per Connection Classifier › NAT"
[1g]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#balance-two-internet-links "Per Connection Classifier › Balance two internet links"
[1h]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#routes "Per Connection Classifier › Routes"
[1i]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#check "Per Connection Classifier › Check"
[1j]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/per-connection-classifier/#change-the-connection-marks-into-routing-marks "Per Connection Classifier › Change the connection marks into routing marks"

---

**Previous:** [N.01 — WAN Failover](../01-wan-failover/README.md) · **Next:** [N.03 — VRRP Gateway Redundancy](../03-vrrp-gateway-redundancy/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
