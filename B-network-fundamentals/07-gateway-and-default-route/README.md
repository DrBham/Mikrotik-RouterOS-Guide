<div align="center">

# Gateway and Default Route

*Chapter B — Network Fundamentals & IP Addressing | Topic B.07*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 4 Routing](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — routing overview, default route, longest prefix match

</div>

## 📝 Overview

B.04 ended with a question: what does a host do when the destination is not on its own network? It sends the packet to a gateway. This topic explains gateways, routing tables, the default route `0.0.0.0/0`, and how a router picks one route out of several.

## 🎯 Why This Matters

"Connected to Wi-Fi but no internet" is very often a missing or wrong default route or gateway. Every WAN setup in Chapter C ends with a default route, whether it comes from DHCP, a static entry, or PPPoE.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.04 — IPv4 Addresses and Subnet Masks](../04-ipv4-addresses-and-subnet-masks/README.md) | The local/remote decision. |
| [B.05 — Subnetting and CIDR](../05-subnetting-and-cidr/README.md) | Prefix length and longest match. |

## 📚 Theory

### Direct delivery or a gateway

If the destination is on a connected network, the datagram is sent directly to it; otherwise it has to be sent to a gateway on a connected network. [[1a]] The gateway must itself be on the host's own network, because the host reaches it with ARP (B.03).

### The host's default gateway

When a host has no specific information about a destination, it chooses a "default" gateway and sends the datagram there. [[1b]] A host generally needs at least one default gateway to get started. [[1b]] On your laptop, this is the "Default Gateway" line in `ipconfig`, and on the A.03 LAN it is `192.168.88.1`.

### Routing tables

A router keeps a table of routes, each naming a destination prefix and where to send matching packets. RouterOS creates a connected route automatically for every IP network on an enabled interface. [[2a]] Other routes are added by hand (static), learned from DHCP or PPP, or learned from routing protocols (Chapter O). [[2b]]

### The default route

The default route is the route to all networks for which there is no explicit route; by definition its prefix length is zero. [[3]] In IPv4 it is written `0.0.0.0/0`. [[4]][[2c]] Because every destination matches a `/0`, it is used only when nothing more specific matches.

### Choosing a route

Two rules decide which route forwards a packet:

| Rule | Meaning |
| --- | --- |
| Longest prefix | If several routes match, the most specific one (largest netmask) is used. [[2d]][[3]] |
| Distance | If several routes for the same destination are candidates, the one with the lowest distance becomes active. [[2e]] |

Example from the manual: a static route with distance 1 wins over an OSPF route with distance 110 to the same prefix. [[2e]]

### When there is no route

If a router has no route at all to a destination, not even a default route, it must drop the packet and send an ICMP Destination Unreachable (Network Unreachable) message back. [[5]] That is the `network unreachable` you see in ping and traceroute.

### TTL: protection against loops

Every router that forwards a datagram decreases its Time to Live by at least one, and a datagram whose TTL reaches zero is destroyed. [[6]] A routing loop therefore cannot keep a packet alive forever. Traceroute uses this on purpose: it sends probes with TTL 1, 2, 3, and so on, and each router that drops one reports back with an ICMP time exceeded message. [[7a]]

### Checking the gateway

RouterOS can check whether a route's gateway still answers, with ARP probes, ICMP, or BFD, and stop using the route when it does not. [[2f]] Chapter N uses this for failover between two internet connections.

### How it connects

```text
B.07 default route ──► C.02 from DHCP ──► C.03 static ──► C.04 from PPPoE
                    └► Chapter G static routing, Chapter N failover with check-gateway
```

## 🔍 How It Appears in RouterOS

```routeros
/ip/route/print
/ip/route/print where dst-address=0.0.0.0/0
```

Source: [[2c]]

With A.03 running you should see the connected LAN route, the connected wlan1 route, and a default route with the `d` (DHCP) flag and distance 1, added by the DHCP client. [[8]]

```routeros
/tool/traceroute 8.8.8.8 count=1
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/tool/traceroute`](https://manual.mikrotik.com/docs/cli-reference/tool/traceroute/#tool-traceroute) · Source: [[7b]]

The first hop is the home router (your A.03 uplink gateway). The hAP lite does not show itself because the probe starts there.

On the laptop:

```powershell
ipconfig
route print -4
```

The laptop's default route points to `192.168.88.1`.

## 🔬 Evidence from My Other Labs

Gateways and default routes measured in other labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Router with a DHCP client on the WAN | `bound`, gateway `192.168.100.1`, 6 of 6 replies | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |
| PC1 to an address without a route | `Destination network unreachable` | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| Static routes between two sites | 10 of 10 replies in both directions | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |
| More specific route against a default route | The more specific route carried the traffic | [MTCRE LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-01%20Static%20Routing%20and%20More%20Specific%20Routes/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Gateway | Router on your own network that forwards to other networks [[1b]] |
| `0.0.0.0/0` | Default route; used when nothing more specific matches [[3]][[4]] |
| Connected route | Automatic, one per IP network on an interface [[2a]] |
| Longest prefix, then distance | How a route is chosen [[2e]] |
| No route at all | Drop and ICMP network unreachable [[5]] |
| TTL | Decreased per hop; traceroute relies on it [[6]][[7a]] |

## 💡 Key Takeaways

- A host only needs to know its own network and one gateway.
- The default route is the "everything else" route, chosen last.
- Network unreachable means a router had no route, not even a default one.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The routing table has `0.0.0.0/0` and `192.168.88.0/24`. Which one is used for `192.168.88.10`?</b></summary>

The `/24`. The default route is used only when nothing more specific matches. [[2c]]

</details>

<details>
<summary><b>2. Two routes to the same prefix exist, with distance 1 and 110. Which one is active?</b></summary>

The one with distance 1: the lowest distance wins among candidates for the same destination. [[2e]]

</details>

<details>
<summary><b>3. A router has no route to a destination and no default route. What does the sender see?</b></summary>

`network unreachable`: the router drops the packet and sends an ICMP Destination Unreachable message with code 0. [[5]]

</details>

<details>
<summary><b>4. Why does traceroute start with TTL 1?</b></summary>

The first router lowers it to zero, drops the probe, and reports itself with an ICMP message. [[7a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 1122 — Requirements for Internet Hosts, §3.3.1](https://www.rfc-editor.org/rfc/rfc1122.html): [[1a]] §3.3.1 Routing Outbound Datagrams · [[1b]] §3.3.1.2 Gateway Selection
2. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[2a]] Connected networks · [[2b]] Routing Information Base · [[2c]] Default route · [[2d]] Forwarding Information Base · [[2e]] Route selection · [[2f]] Nexthop lookup
3. [RFC 1812 — Requirements for IP Version 4 Routers, §2.2.5.2 and §5.2.4.3](https://www.rfc-editor.org/rfc/rfc1812.html): [[3]] §5.2.4.3 Next Hop Address
4. [RFC 4632 — Classless Inter-domain Routing (CIDR), §5.1](https://www.rfc-editor.org/rfc/rfc4632.html): [[4]] §3.1 Basic Concept and Prefix Notation
5. [RFC 1812 — Requirements for IP Version 4 Routers, Destination Unreachable](https://www.rfc-editor.org/rfc/rfc1812.html): [[5]] §4.3.3.1 Destination Unreachable
6. [RFC 791 — Internet Protocol, §3.1 Time to Live](https://www.rfc-editor.org/rfc/rfc791.html): [[6]] §3.1 Internet Header Format
7. [RouterOS Manual — Traceroute](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/): [[7a]] top of the page · [[7b]] Trace the path to a host
8. [RouterOS Manual — DHCP Client](https://manual.mikrotik.com/docs/network-management/dhcp/client/): [[8]] Simple DHCP client

[1a]: https://www.rfc-editor.org/rfc/rfc1122.html#page-47 "Requirements for Internet Hosts, §3.3.1 › §3.3.1 Routing Outbound Datagrams"
[1b]: https://www.rfc-editor.org/rfc/rfc1122.html#page-48 "Requirements for Internet Hosts, §3.3.1 › §3.3.1.2 Gateway Selection"
[2a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#connected-networks "Routing decision › Connected networks"
[2b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#routing-information-base "Routing decision › Routing Information Base"
[2c]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#default-route "Routing decision › Default route"
[2d]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#forwarding-information-base "Routing decision › Forwarding Information Base"
[2e]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#route-selection "Routing decision › Route selection"
[2f]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#nexthop-lookup "Routing decision › Nexthop lookup"
[3]: https://www.rfc-editor.org/rfc/rfc1812.html#section-5.2.4.3 "Requirements for IP Version 4 Routers, §2.2.5.2 and §5.2.4.3 › §5.2.4.3 Next Hop Address"
[4]: https://www.rfc-editor.org/rfc/rfc4632.html#section-3.1 "Classless Inter-domain Routing (CIDR), §5.1 › §3.1 Basic Concept and Prefix Notation"
[5]: https://www.rfc-editor.org/rfc/rfc1812.html#section-4.3.3.1 "Requirements for IP Version 4 Routers, Destination Unreachable › §4.3.3.1 Destination Unreachable"
[6]: https://www.rfc-editor.org/rfc/rfc791.html#section-3.1 "Internet Protocol, §3.1 Time to Live › §3.1 Internet Header Format"
[7a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/ "Traceroute › top of the page"
[7b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/#trace-the-path-to-a-host "Traceroute › Trace the path to a host"
[8]: https://manual.mikrotik.com/docs/network-management/dhcp/client/#simple-dhcp-client "DHCP Client › Simple DHCP client"

---

**Previous:** [B.06 — Public and Private IP Addresses](../06-public-and-private-ip-addresses/README.md) · **Next:** [B.08 — DNS Concepts](../08-dns-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
