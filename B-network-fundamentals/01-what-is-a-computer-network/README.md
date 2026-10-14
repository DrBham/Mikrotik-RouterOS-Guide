<div align="center">

# What Is a Computer Network

*Chapter B — Network Fundamentals & IP Addressing | Topic B.01*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Prerequisites](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=1) — TCP/IP basics expected before the course

</div>

## 📝 Overview

Chapter A taught how to operate a MikroTik router. Chapter B explains what the router is actually doing. This first topic defines the pieces every later topic talks about: hosts, routers, networks, and the packets that travel between them.

## 🎯 Why This Matters

When you configured A.03, the hAP lite joined two networks: your home Wi-Fi and your laptop's cable. Understanding why that needs a router, an address on each side, and NAT starts with knowing what a host, a network, and a router are.

## 📋 Prerequisites

None. This is the first theory topic.

## 📚 Theory

### Hosts

A host is the ultimate consumer of communication services: the computer that runs applications for its users, such as a laptop or a phone. [[1a]] A host with more than one network interface is called multihomed. [[1a]]

### Packet networks and routers

The internet is built from interconnected packet networks. The computers that join those networks together are called gateways or IP routers. [[1a]] In OSI terms they are called intermediate systems. [[1a]] This guide uses the word router, which is what RFC 1812 calls them. [[2]]

A router examines the IP header of each packet, removes the link-layer header, updates the IP header, and sends the packet out with a new link-layer header for the next network. [[2]]

### The internet is a network of networks

RFC 1122 states the idea directly: the internet is a network of networks. A host is attached to one particular network; its connection to the wider internet exists only through routers. [[1b]]

### Datagrams

IP sends data in independent units called datagrams. IP delivers each datagram from a source to a destination across interconnected networks, but it does not guarantee delivery, order, or flow control. [[3]] Routers do not keep connection state; each datagram is forwarded on its own. [[1b]] End-to-end state, such as which data has arrived, lives in the hosts. [[1b]]

### Where the work happens

RFC 1122's design assumptions put routing complexity in the routers and keep hosts simpler, and they expect the network to tolerate wide variation in bandwidth, delay, loss, and packet size. [[1b]]

### How it connects

```text
B.01 hosts, routers, networks
  └─► B.02 layers describe how a packet is built
       └─► B.03–B.07 how hosts on one network and across networks find each other
            └─► B.08–B.10 the services that make the internet usable (DNS, DHCP, NAT)
```

## 🔍 How It Appears in RouterOS

The A.03 lab is a small internet in itself:

```text
[ Laptop ] ──── ether2 ─[ hAP lite ]─ wlan1 )))) [ Home Wi-Fi ] ──── Internet
   host                    router                    router
 network 1: 192.168.88.0/24                 network 2: home Wi-Fi subnet
```

RouterOS automatically creates a connected route for each IP network on an enabled interface. [[4]] So the route table shows the networks the router joins:

```routeros
/interface/print
/ip/route/print where connect
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[4]]

Expect one connected route for the LAN bridge and one for wlan1.

## 🔬 Evidence from My Other Labs

The smallest possible network, one host and one router, was my first lab:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 pings its router `192.168.10.1` | Every captured ping answered, `ttl=64` | [MTCNA LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-01%20RouterOS%20Foundation/README.md#-results) |
| Route created by the address on `ether2` | `192.168.10.0/24`, flags `DAc` | [MTCNA LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-01%20RouterOS%20Foundation/README.md#-results) |

## ⚡ Quick Recap

| Term | Meaning |
| --- | --- |
| Host | Runs applications; the end of communication [[1a]] |
| Router (gateway) | Connects networks and forwards packets between them [[1a]][[2]] |
| Network of networks | The internet: hosts attach to one network, routers join them [[1b]] |
| Datagram | Independent unit of data; IP does not guarantee delivery [[3]] |
| Connected route | Created by RouterOS for each IP network on an interface [[4]] |

## 💡 Key Takeaways

- A router is what lets a host on one network reach hosts on another.
- Routers forward each packet on its own; reliability is the hosts' job.
- Every IP network a MikroTik is attached to appears as a connected route.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A laptop is connected to Wi-Fi and to a cable at the same time. What does RFC 1122 call such a host?</b></summary>

Multihomed: a host with more than one network interface. [[1a]]

</details>

<details>
<summary><b>2. Which part of a packet does a router replace on every hop, and which part travels to the destination?</b></summary>

It replaces the link-layer header. The IP header is modified but stays with the packet until the destination. [[2]]

</details>

<details>
<summary><b>3. Does IP guarantee that a datagram arrives?</b></summary>

No. IP has no mechanism for reliability, flow control, or ordering. [[3]] Hosts add that on top when they need it.

</details>

<details>
<summary><b>4. The hAP lite has two interfaces with an IP address. How many connected routes do you expect?</b></summary>

Two: RouterOS creates one for each IP network on an enabled interface. [[4]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 1122 — Requirements for Internet Hosts, §1.1.1–1.1.2](https://www.rfc-editor.org/rfc/rfc1122.html): [[1a]] §1.1.1 Internet Hosts · [[1b]] §1.1.2 Architectural Assumptions
2. [RFC 1812 — Requirements for IP Version 4 Routers, §1](https://www.rfc-editor.org/rfc/rfc1812.html): [[2]] §1 INTRODUCTION
3. [RFC 791 — Internet Protocol, §1.2](https://www.rfc-editor.org/rfc/rfc791.html): [[3]] §1.2 Scope
4. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[4]] Connected networks

[1a]: https://www.rfc-editor.org/rfc/rfc1122.html#page-6 "Requirements for Internet Hosts, §1.1.1–1.1.2 › §1.1.1 Internet Hosts"
[1b]: https://www.rfc-editor.org/rfc/rfc1122.html#page-7 "Requirements for Internet Hosts, §1.1.1–1.1.2 › §1.1.2 Architectural Assumptions"
[2]: https://www.rfc-editor.org/rfc/rfc1812.html#section-1 "Requirements for IP Version 4 Routers, §1 › §1 INTRODUCTION"
[3]: https://www.rfc-editor.org/rfc/rfc791.html#section-1.2 "Internet Protocol, §1.2 › §1.2 Scope"
[4]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#connected-networks "Routing decision › Connected networks"

---

**Previous:** [A.08 — Upgrading RouterOS and Packages](../../A-mikrotik-fundamentals/08-upgrading-routeros-and-packages/README.md) · **Next:** [B.02 — OSI and TCP/IP Models](../02-osi-and-tcp-ip-models/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
