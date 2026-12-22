<div align="center">

# Subnetting and CIDR

*Chapter B — Network Fundamentals & IP Addressing | Topic B.05*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Prerequisites](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=1) — subnetting

</div>

## 📝 Overview

Subnetting splits one block of addresses into smaller networks; CIDR describes any block by its prefix length and lets many blocks be summarised as one. This topic shows how to size a subnet, split a `/24`, and combine blocks into a larger prefix.

## 🎯 Why This Matters

Later chapters give each part of a network its own subnet: a LAN, a guest Wi-Fi, a point-to-point link between two routers, a VLAN per department. Choosing the right prefix length avoids both running out of addresses and wasting them, and the same arithmetic explains how routers pick the most specific route.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.04 — IPv4 Addresses and Subnet Masks](../04-ipv4-addresses-and-subnet-masks/README.md) | Masks and prefix notation. |

## 📚 Theory

### From classes to prefixes

Early IPv4 had only three network sizes: Class A, B, and C. CIDR deprecated that system in favour of classless prefixes, so the network size is no longer implied by the first bits of the address. [[1a]] With explicit prefix lengths, a block can be any power-of-two size from 1 to 2^32 addresses. [[1b]] Because the mask can no longer be guessed from the address, routing protocols must carry it explicitly. [[1c]]

### Block sizes

RFC 4632 lists every prefix size. [[1b]] The small ones are the ones you will use most:

| Prefix | Addresses | Note [[1b]] |
| --- | --- | --- |
| /32 | 1 | "host route" |
| /31 | 2 | "p2p link" |
| /30 | 4 | |
| /29 | 8 | |
| /28 | 16 | |
| /27 | 32 | |
| /26 | 64 | |
| /25 | 128 | |
| /24 | 256 | legacy Class C size |

### Subnetting: borrowing host bits

RFC 950 defines subnetting as taking bits from the host part of an address to number subnets, identified by the mask. [[2]] Each borrowed bit doubles the number of subnets and halves their size.

Splitting `192.168.88.0/24` into four `/26` subnets (2 borrowed bits):

| Subnet | Network | First usable | Last usable | Broadcast |
| --- | --- | --- | --- | --- |
| 1 | 192.168.88.0/26 | .1 | .62 | .63 |
| 2 | 192.168.88.64/26 | .65 | .126 | .127 |
| 3 | 192.168.88.128/26 | .129 | .190 | .191 |
| 4 | 192.168.88.192/26 | .193 | .254 | .255 |

Each subnet loses its network address and its broadcast address, as in B.04. [[3]]

### How to size a subnet

Pick the smallest block whose usable addresses cover the devices plus the router:

| Need | Smallest block | Usable |
| --- | --- | --- |
| 2 routers on a link | /31 (or /30 for old devices) | 2 |
| 10 devices | /28 | 14 |
| 50 devices | /26 | 62 |
| 200 devices | /24 | 254 |

A point-to-point link is the exception to the two lost addresses: with a `/31`, both addresses belong to the two routers and there is no network or broadcast address. [[7]] The RouterOS manual lists two ways to save addresses on such a link: a `/31`, or a `/32` on each side with the other router's address as `network`. [[8]]

### Aggregation (supernetting)

CIDR's purpose is to conserve address space and to limit routing table growth. [[1d]] It does that by aggregation: one shorter prefix advertises many longer ones. [[1e]] For example, `192.168.88.0/24`, `192.168.89.0/24`, `192.168.90.0/24`, and `192.168.91.0/24` share their first 22 bits, so one route to `192.168.88.0/22` covers all four.

### Longest match

When several routes match a destination, routers must use the most specific one, the route with the longest matching prefix. [[4]] So a route to `192.168.89.0/24` wins over a route to `192.168.88.0/22` for traffic to `192.168.89.10`. B.07 builds on this.

### How it connects

```text
B.05 subnet sizes ──► C.05 LAN subnet ──► Chapter J one subnet per VLAN
B.05 longest match ──► B.07 default route ──► Chapter G static routing
```

## 🔍 How It Appears in RouterOS

RouterOS chooses the most specific route when several apply. [[5a]] Every address added on an interface also creates a connected route for its subnet. [[5b]]

Optional exercise on a spare port (ether3 has no cable, so nothing is affected):

```routeros
/ip/address/add address=10.10.10.1/30 interface=ether3 comment="B.05 exercise"
/ip/address/print
/ip/route/print where connect
/ip/address/remove [find comment="B.05 exercise"]
```

| Parameter | What it does here |
| --- | --- |
| `address=10.10.10.1/30` | The router's address and prefix length on that interface. |
| `interface=ether3` | The interface that gets the address. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[6]][[5b]]

The `network` column shows `10.10.10.0`, the start of the `/30`. The connected route appears once the interface is running.

## 🔬 Evidence from My Other Labs

The arithmetic of this lesson was used in these builds:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| `/31` link between two CHR routers | Both sides reachable; results are in the lab table | [MTCRE LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-06%20Point-to-Point%20Addressing/README.md#-results) |
| One address block split for several departments with VLSM | Used as the address plan of a multi-site office | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |
| Overlapping prefixes | The longest prefix carried the traffic | [MTCRE LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-01%20Static%20Routing%20and%20More%20Specific%20Routes/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| CIDR | Classless prefixes of any power-of-two size [[1b]] |
| Subnetting | Borrow host bits to make smaller networks [[2]] |
| /26, /28, /30 | 64, 16, 4 addresses [[1b]] |
| Usable | Block size minus network and broadcast [[3]] |
| Aggregation | One short prefix covers many long ones [[1e]] |
| Longest match | The most specific route wins [[4]][[5a]] |

## 💡 Key Takeaways

- Every extra prefix bit halves the block; count usable addresses as size minus two.
- Plan subnets on power-of-two boundaries so they can be aggregated.
- The most specific route always wins, which is what makes summarised routes safe.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You need 6 subnets from `192.168.88.0/24`. Which prefix do you use?</b></summary>

`/27`. Three borrowed bits give 8 subnets with 32 addresses each. [[1b]] Two bits would only give 4.

</details>

<details>
<summary><b>2. What is the broadcast address of `10.10.10.4/30`?</b></summary>

`10.10.10.7`. The block is `.4` to `.7`, and the address with all host bits set to one is the broadcast. [[3]]

</details>

<details>
<summary><b>3. Routes to `192.168.88.0/22` and `192.168.90.0/24` exist. Which one carries traffic to `192.168.90.7`?</b></summary>

The `/24`, because the most specific route wins. [[5a]]

</details>

<details>
<summary><b>4. Can two routers use `10.0.0.0/31`?</b></summary>

Yes. On a point-to-point link both addresses of a `/31` are host addresses. [[7]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 4632 — Classless Inter-domain Routing (CIDR), §1–§5](https://www.rfc-editor.org/rfc/rfc4632.html): [[1a]] §3 Classless Addressing as a Solution · [[1b]] §3.1 Basic Concept and Prefix Notation · [[1c]] §5 Routing Implementation Considerations · [[1d]] §1 Introduction · [[1e]] §4.1 Aggregation Efficiency and Limitations
2. [RFC 950 — Internet Standard Subnetting Procedure, §2.1](https://www.rfc-editor.org/rfc/rfc950.html): [[2]] §2.1 Interpretation of Internet Addresses
3. [RFC 1122 — Requirements for Internet Hosts, §3.2.1.3](https://www.rfc-editor.org/rfc/rfc1122.html): [[3]] §3.2.1.3 Addressing
4. [RFC 1812 — Requirements for IP Version 4 Routers, §2.2.5.2](https://www.rfc-editor.org/rfc/rfc1812.html): [[4]] §5.2.4.3 Next Hop Address
5. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[5a]] Forwarding Information Base · [[5b]] Connected networks
6. [RouterOS CLI Reference — ip/address](https://manual.mikrotik.com/docs/cli-reference/ip/address/): [[6]] ip/address
7. [RFC 3021 — Using 31-Bit Prefixes on IPv4 Point-to-Point Links](https://www.rfc-editor.org/rfc/rfc3021.html): [[7]] §2.1 Addressing
8. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[8]] Point-to-point addressing

[1a]: https://www.rfc-editor.org/rfc/rfc4632.html#section-3 "Classless Inter-domain Routing (CIDR), §1–§5 › §3 Classless Addressing as a Solution"
[1b]: https://www.rfc-editor.org/rfc/rfc4632.html#section-3.1 "Classless Inter-domain Routing (CIDR), §1–§5 › §3.1 Basic Concept and Prefix Notation"
[1c]: https://www.rfc-editor.org/rfc/rfc4632.html#section-5 "Classless Inter-domain Routing (CIDR), §1–§5 › §5 Routing Implementation Considerations"
[1d]: https://www.rfc-editor.org/rfc/rfc4632.html#section-1 "Classless Inter-domain Routing (CIDR), §1–§5 › §1 Introduction"
[1e]: https://www.rfc-editor.org/rfc/rfc4632.html#section-4.1 "Classless Inter-domain Routing (CIDR), §1–§5 › §4.1 Aggregation Efficiency and Limitations"
[2]: https://www.rfc-editor.org/rfc/rfc950.html#page-4 "Internet Standard Subnetting Procedure, §2.1 › §2.1 Interpretation of Internet Addresses"
[3]: https://www.rfc-editor.org/rfc/rfc1122.html#page-29 "Requirements for Internet Hosts, §3.2.1.3 › §3.2.1.3 Addressing"
[4]: https://www.rfc-editor.org/rfc/rfc1812.html#section-5.2.4.3 "Requirements for IP Version 4 Routers, §2.2.5.2 › §5.2.4.3 Next Hop Address"
[5a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#forwarding-information-base "Routing decision › Forwarding Information Base"
[5b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#connected-networks "Routing decision › Connected networks"
[6]: https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address "ip/address › ip/address"
[7]: https://www.rfc-editor.org/rfc/rfc3021.html#section-2.1 "Using 31-Bit Prefixes on IPv4 Point-to-Point Links › §2.1 Addressing"
[8]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#point-to-point-addressing "Networking Fundamentals › Point-to-point addressing"

---

**Previous:** [B.04 — IPv4 Addresses and Subnet Masks](../04-ipv4-addresses-and-subnet-masks/README.md) · **Next:** [B.06 — Public and Private IP Addresses](../06-public-and-private-ip-addresses/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
