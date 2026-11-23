<div align="center">

# IPv6 Addressing

*Chapter P — IPv6 Networking | Topic P.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCIPv6E › Module 1 Introduction to IPv6](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=2) — address notation, EUI-64, subnetting, address types · [MTCIPv6E › Module 2 IPv6 Protocol](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=2) — address configuration

</div>

## 📝 Overview

IPv6 replaces IPv4's 32-bit addresses with 128-bit ones and changes several habits learned in Chapter B: there is no broadcast, every interface has a link-local address, and ARP is replaced by Neighbor Discovery. This topic covers the address format and types.

## 🎯 Why This Matters

More ISPs deliver IPv6 every year, and devices prefer it when it is available. Reading IPv6 addresses and knowing which ones are local, global, or for documentation is the starting point for P.02–P.04.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.04 — IPv4 Addresses and Subnet Masks](../../B-network-fundamentals/04-ipv4-addresses-and-subnet-masks/README.md) | Prefixes and masks. |
| [B.06 — Public and Private IP Addresses](../../B-network-fundamentals/06-public-and-private-ip-addresses/README.md) | Special ranges. |

## 📚 Theory

### 128 bits

IPv6 increases the address size from 32 to 128 bits. [[1a]] Some IPv4 header fields were dropped or made optional. [[1a]] The Hop Limit field replaces TTL and is decreased by one at each forwarding node. [[1b]] Routers do not fragment IPv6 packets; only the source does. [[1c]]

### The header

| IPv6 field | IPv4 counterpart |
| --- | --- |
| Traffic Class, Flow Label | Type of Service; the Flow Label is new |
| Payload Length | Total Length, but without the header itself |
| Next Header | Protocol |
| Hop Limit | TTL |
| Source, Destination | The same, with 128 bits |

Source for the fields: [[1b]]

Everything optional moved into **extension headers** between the IPv6 header and the data. Each header names the next one in its Next Header field, like a chain: IPv6, then Fragment, then TCP. [[1d]]

Every link must carry packets of at least 1280 bytes. [[1e]] If a packet is too large for a link on the way, the router there drops it and sends the ICMPv6 message Packet Too Big, and the source sends smaller packets. [[9]] A firewall that drops all ICMPv6 breaks this.

### Writing addresses

An IPv6 address is written as eight groups of up to four hexadecimal digits, `x:x:x:x:x:x:x:x`. [[2a]] One run of zero groups can be replaced by `::`, once per address. [[2a]]

```text
2001:DB8:0:0:8:800:200C:417A  =  2001:DB8::8:800:200C:417A
```

Source: [[2a]]

Prefixes use the same `/length` notation as CIDR. [[2b]]

Example, one step at a time:

| Step | Address |
| --- | --- |
| All digits | `2001:0db8:0010:0002:0000:0000:0000:0001` |
| Leave out leading zeros of each group | `2001:db8:10:2:0:0:0:1` |
| Replace one run of zero groups with `::` | `2001:db8:10:2::1` |
| Its `/64` network | `2001:db8:10:2::/64` |

Only leading zeros can go. `0010` becomes `10`, never `1`. [[2b]]

### Address types

There are unicast, anycast, and multicast addresses; IPv6 has no broadcast. [[2c]]

| Prefix | Type |
| --- | --- |
| `::/128` | Unspecified: never assigned; a source while a host has no address yet [[2d]] |
| `::1/128` | Loopback [[2e]] |
| `fe80::/10` | Link-local: never forwarded off the link [[2f]] |
| `ff00::/8` | Multicast [[2g]] |
| `fc00::/7` | Unique local addresses (ULA), for use inside a site [[3]] |
| `2001:db8::/32` | Documentation [[4]] |
| Everything else | Global unicast [[2h]] |

Every interface must have a link-local address. [[2i]] Most unicast addresses end in a 64-bit interface identifier, so subnets are normally `/64`. [[2j]]

### Multicast instead of broadcast

A packet to a multicast address goes to all members of a group. The groups you meet first [[6a]]:

| Address | Members |
| --- | --- |
| `ff02::1` | All nodes on the link |
| `ff02::2` | All routers on the link |
| `ff02::5` | All OSPF routers on the link |
| `ff02::1:ffxx:xxxx` | The nodes whose address ends with these 24 bits. Neighbor Discovery asks this group for a MAC address (P.02) |

Routers use Multicast Listener Discovery (MLD) to learn which groups have members on a link. [[6a]]

### Global unicast structure

A global address is a global routing prefix, then a subnet ID, then the interface ID. [[2k]] An ISP gives a customer a whole prefix, for example a `/56` [[7]], and the router makes `/64` subnets from it (P.03).

The number of `/64` networks is 2 to the power of (64 − prefix length):

| Prefix | `/64` networks | From … to |
| --- | --- | --- |
| `/64` | 1 | `2001:db8::/64` only |
| `/62` | 4 | `2001:db8:0:0::/64` to `2001:db8:0:3::/64` |
| `/60` | 16 | `2001:db8:0:0::/64` to `2001:db8:0:f::/64` |
| `/56` | 256 | `2001:db8:0:0::/64` to `2001:db8:0:ff::/64` |
| `/48` | 65,536 | `2001:db8:0:0::/64` to `2001:db8:0:ffff::/64` |

RFC 6177 asks providers to give every site enough space for several networks, without one fixed size for all. [[7]]

### Where the last 64 bits come from

An interface identifier is calculated with EUI-64, generated at random, or set by hand. [[6b]] EUI-64 makes it from the MAC address [[6c]]:

| Step | Value |
| --- | --- |
| MAC address | `00:00:5E:00:53:01` |
| Insert `FFFE` in the middle | `00:00:5E:FF:FE:00:53:01` |
| Invert the seventh bit of the first byte: `00` becomes `02` | `02:00:5E:FF:FE:00:53:01` |
| Link-local address | `fe80::200:5eff:fe00:5301` |

Anyone who sees such an address can read the MAC address in it, and the device can be followed from network to network. Hosts can therefore use temporary addresses with random identifiers that change regularly. [[8]]

### Living with IPv4

| Method | Idea |
| --- | --- |
| Dual stack | Every device has an IPv4 and an IPv6 address and uses either one [[10a]] |
| Configured tunnel | IPv6 packets travel inside IPv4 packets between two routers [[10b]] |
| 6to4 | Makes the IPv6 prefix `2002::/16` from the IPv4 address. Its public relays are deprecated [[11]] |
| 6rd | Like 6to4, but with the provider's own prefix and only in the provider's network [[12]] |
| Teredo | IPv6 inside UDP, for a host behind NAT [[13]] |
| DS-Lite | The other way round: IPv4 travels through an IPv6-only provider network to a shared NAT [[14]] |

In RouterOS, `/interface/6to4` with a `remote-address` makes a configured tunnel, for example to a tunnel broker. The automatic mode without `remote-address` passes no traffic at present. [[15]]

### How it connects

```text
P.01 addresses ──► P.02 Neighbor Discovery and SLAAC ──► P.03 DHCPv6 prefix delegation ──► P.04 IPv6 firewall
```

## 🔍 How It Appears in RouterOS

```routeros
/ipv6/address/print
```

CLI reference: [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address)

Flags include `L` for link-local, `G` for global, and `D` for dynamic. [[5]] Every active interface has an `fe80::` address that the router made by itself. A bridge port is the exception: its own address is removed, and only the bridge keeps one. [[6d]] Unique local addresses get the `G` flag too. The flag does not tell you whether an address works on the internet. [[6e]]

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| 128 bits, hex groups, `::` once | Format [[1a]][[2a]] |
| No broadcast | Multicast instead [[2c]] |
| `fe80::/10` | Link-local, on every interface [[2i]] |
| `fc00::/7` / `2001:db8::/32` | ULA / documentation [[3]][[4]] |
| `/64` | Usual subnet size [[2j]] |

## 💡 Key Takeaways

- Every IPv6 interface has at least two addresses: link-local and usually global.
- Use `2001:db8::/32` in examples, never real prefixes.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Write `2001:0db8:0000:0000:0500:0000:0000:0001` as short as possible.</b></summary>

`2001:db8::500:0:0:1`. The `::` may appear only once. [[2a]] Both runs of zeros are equally long, and then the first one is shortened. [[16]]

</details>

<details>
<summary><b>2. Your provider delegates a `/60`. How many LANs can you number?</b></summary>

16, because 2 to the power of (64 − 60) is 16 and every LAN gets a `/64`. [[2j]]

</details>

<details>
<summary><b>3. A computer has the address `fe80::200:5eff:fe00:5301`. What is its MAC address, and can you reach it from the internet?</b></summary>

`00:00:5E:00:53:01`: take out `FFFE` and invert the seventh bit again. [[6c]] No, routers never forward link-local addresses. [[2f]]

</details>

<details>
<summary><b>4. `ether2` shows no `fe80::` address. Is IPv6 broken?</b></summary>

Not if `ether2` is a bridge port. Then only the bridge has a link-local address. [[6d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 8200 — Internet Protocol, Version 6 (IPv6) Specification](https://www.rfc-editor.org/rfc/rfc8200.html): [[1a]] §1 Introduction · [[1b]] §3 IPv6 Header Format · [[1c]] §4.5 Fragment Header · [[1d]] §4 IPv6 Extension Headers · [[1e]] §5 Packet Size Issues
2. [RFC 4291 — IP Version 6 Addressing Architecture](https://www.rfc-editor.org/rfc/rfc4291.html): [[2a]] §2.2 Text Representation of Addresses · [[2b]] §2.3 Text Representation of Address Prefixes · [[2c]] §2 IPv6 Addressing · [[2d]] §2.5.2 The Unspecified Address · [[2e]] §2.5.3 The Loopback Address · [[2f]] §2.5.6 Link-Local IPv6 Unicast Addresses · [[2g]] §2.7 Multicast Addresses · [[2h]] §2.4 Address Type Identification · [[2i]] §2.1 Addressing Model · [[2j]] §2.5.1 Interface Identifiers · [[2k]] §2.5.4 Global Unicast Addresses
3. [RFC 4193 — Unique Local IPv6 Unicast Addresses](https://www.rfc-editor.org/rfc/rfc4193.html): [[3]] §3.1 Format
4. [RFC 3849 — IPv6 Address Prefix Reserved for Documentation](https://www.rfc-editor.org/rfc/rfc3849.html): [[4]] §4 IANA Considerations
5. [RouterOS CLI Reference — ipv6/address](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/): [[5]] ipv6/address
6. [RouterOS Manual — IPv6 Addresses](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/): [[6a]] Multicast Address · [[6b]] Interface Identifier · [[6c]] EUI-64 · [[6d]] Link-local Address · [[6e]] top of the page
7. [RFC 6177 — IPv6 Address Assignment to End Sites](https://www.rfc-editor.org/rfc/rfc6177.html): [[7]] §1 Introduction
8. [RFC 8981 — Temporary Address Extensions for SLAAC](https://www.rfc-editor.org/rfc/rfc8981.html): [[8]] §1.2 Problem Statement
9. [RFC 8201 — Path MTU Discovery for IP version 6](https://www.rfc-editor.org/rfc/rfc8201.html): [[9]] §3 Protocol Overview
10. [RFC 4213 — Basic Transition Mechanisms for IPv6 Hosts and Routers](https://www.rfc-editor.org/rfc/rfc4213.html): [[10a]] §2 Dual IP Layer Operation · [[10b]] §3 Configured Tunneling Mechanisms
11. [RFC 7526 — Deprecating the Anycast Prefix for 6to4 Relay Routers](https://www.rfc-editor.org/rfc/rfc7526.html): [[11]] §4 Deprecation
12. [RFC 5969 — IPv6 Rapid Deployment on IPv4 Infrastructures (6rd)](https://www.rfc-editor.org/rfc/rfc5969.html): [[12]] §1 Introduction
13. [RFC 4380 — Teredo: Tunneling IPv6 over UDP through NATs](https://www.rfc-editor.org/rfc/rfc4380.html): [[13]] §1 Introduction
14. [RFC 6333 — Dual-Stack Lite Broadband Deployments](https://www.rfc-editor.org/rfc/rfc6333.html): [[14]] §1 Introduction
15. [RouterOS Manual — 6to4](https://manual.mikrotik.com/docs/virtual-private-networks/6to4/): [[15]] Automatic 6to4 addresses
16. [RFC 5952 — A Recommendation for IPv6 Address Text Representation](https://www.rfc-editor.org/rfc/rfc5952.html): [[16]] §4.2.3 Choice in Placement of "::"

[1a]: https://www.rfc-editor.org/rfc/rfc8200.html#section-1 "Internet Protocol, Version 6 (IPv6) Specification › §1 Introduction"
[1b]: https://www.rfc-editor.org/rfc/rfc8200.html#section-3 "Internet Protocol, Version 6 (IPv6) Specification › §3 IPv6 Header Format"
[1c]: https://www.rfc-editor.org/rfc/rfc8200.html#section-4.5 "Internet Protocol, Version 6 (IPv6) Specification › §4.5 Fragment Header"
[1d]: https://www.rfc-editor.org/rfc/rfc8200.html#section-4 "Internet Protocol, Version 6 (IPv6) Specification › §4 IPv6 Extension Headers"
[1e]: https://www.rfc-editor.org/rfc/rfc8200.html#section-5 "Internet Protocol, Version 6 (IPv6) Specification › §5 Packet Size Issues"
[2a]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.2 "IP Version 6 Addressing Architecture › §2.2 Text Representation of Addresses"
[2b]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.3 "IP Version 6 Addressing Architecture › §2.3 Text Representation of Address Prefixes"
[2c]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2 "IP Version 6 Addressing Architecture › §2 IPv6 Addressing"
[2d]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.5.2 "IP Version 6 Addressing Architecture › §2.5.2 The Unspecified Address"
[2e]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.5.3 "IP Version 6 Addressing Architecture › §2.5.3 The Loopback Address"
[2f]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.5.6 "IP Version 6 Addressing Architecture › §2.5.6 Link-Local IPv6 Unicast Addresses"
[2g]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.7 "IP Version 6 Addressing Architecture › §2.7 Multicast Addresses"
[2h]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.4 "IP Version 6 Addressing Architecture › §2.4 Address Type Identification"
[2i]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.1 "IP Version 6 Addressing Architecture › §2.1 Addressing Model"
[2j]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.5.1 "IP Version 6 Addressing Architecture › §2.5.1 Interface Identifiers"
[2k]: https://www.rfc-editor.org/rfc/rfc4291.html#section-2.5.4 "IP Version 6 Addressing Architecture › §2.5.4 Global Unicast Addresses"
[3]: https://www.rfc-editor.org/rfc/rfc4193.html#section-3.1 "Unique Local IPv6 Unicast Addresses › §3.1 Format"
[4]: https://www.rfc-editor.org/rfc/rfc3849.html#section-4 "IPv6 Address Prefix Reserved for Documentation › §4 IANA Considerations"
[5]: https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address "ipv6/address › ipv6/address"
[6a]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#multicast-address "IPv6 Addresses › Multicast Address"
[6b]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#interface-identifier "IPv6 Addresses › Interface Identifier"
[6c]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#eui-64 "IPv6 Addresses › EUI-64"
[6d]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#link-local-address "IPv6 Addresses › Link-local Address"
[6e]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/ "IPv6 Addresses › top of the page"
[7]: https://www.rfc-editor.org/rfc/rfc6177.html#section-1 "IPv6 Address Assignment to End Sites › §1 Introduction"
[8]: https://www.rfc-editor.org/rfc/rfc8981.html#section-1.2 "Temporary Address Extensions for SLAAC › §1.2 Problem Statement"
[9]: https://www.rfc-editor.org/rfc/rfc8201.html#section-3 "Path MTU Discovery for IP version 6 › §3 Protocol Overview"
[10a]: https://www.rfc-editor.org/rfc/rfc4213.html#section-2 "Basic Transition Mechanisms for IPv6 Hosts and Routers › §2 Dual IP Layer Operation"
[10b]: https://www.rfc-editor.org/rfc/rfc4213.html#section-3 "Basic Transition Mechanisms for IPv6 Hosts and Routers › §3 Configured Tunneling Mechanisms"
[11]: https://www.rfc-editor.org/rfc/rfc7526.html#section-4 "Deprecating the Anycast Prefix for 6to4 Relay Routers › §4 Deprecation"
[12]: https://www.rfc-editor.org/rfc/rfc5969.html#section-1 "IPv6 Rapid Deployment on IPv4 Infrastructures (6rd) › §1 Introduction"
[13]: https://www.rfc-editor.org/rfc/rfc4380.html#section-1 "Teredo: Tunneling IPv6 over UDP through NATs › §1 Introduction"
[14]: https://www.rfc-editor.org/rfc/rfc6333.html#section-1 "Dual-Stack Lite Broadband Deployments › §1 Introduction"
[15]: https://manual.mikrotik.com/docs/virtual-private-networks/6to4/#automatic-6to4-addresses "6to4 › Automatic 6to4 addresses"
[16]: https://www.rfc-editor.org/rfc/rfc5952.html#section-4.2.3 "A Recommendation for IPv6 Address Text Representation › §4.2.3 Choice in Placement of '::'"

---

**Previous:** [O.04 — BGP Basics](../../O-dynamic-routing/04-bgp-basics/README.md) · **Next:** [P.02 — Neighbor Discovery and SLAAC](../02-neighbor-discovery-and-slaac/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
