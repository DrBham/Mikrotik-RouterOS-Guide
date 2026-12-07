<div align="center">

# NAT Concepts

*Chapter B — Network Fundamentals & IP Addressing | Topic B.10*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — source NAT and destination NAT · [MTCTCE › Module 2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — NAT chains and actions

</div>

## 📝 Overview

Network Address Translation (NAT) rewrites the addresses in a packet as it passes through a router. It is how a whole LAN of private addresses (B.06) reaches the internet through one address, and how a service inside the LAN can be published to the outside. This topic explains basic NAT, NAPT, source NAT, destination NAT, and masquerade.

## 🎯 Why This Matters

A.03 Step 7 was the moment the laptop could finally browse: wlan1 joined the NAT rule. Without NAT, the home router would receive packets from `192.168.88.x`, a network it knows nothing about, and the replies would never come back.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.06 — Public and Private IP Addresses](../06-public-and-private-ip-addresses/README.md) | Why private addresses cannot go to the internet. |
| [B.02 — OSI and TCP/IP Models](../02-osi-and-tcp-ip-models/README.md) | Transport ports. |

## 📚 Theory

### Why NAT exists

NAT is needed when a network's internal addresses cannot be used outside it, either because they are not valid there or because they must stay private. [[1a]] RFC 2663 describes it as mapping addresses from one address realm to another, transparently to the end hosts. [[1b]]

### Basic NAT and NAPT

| Type | How it works |
| --- | --- |
| Basic NAT | Private addresses are mapped to a set of global addresses. Only as many inside hosts as there are global addresses can be outside at the same time. [[2a]] |
| NAPT (network address and port translation) | Each (private address, port) pair is mapped to (registered address, assigned port). Many hosts share one registered address. [[2b]] |

RFC 3022 describes the home and small-office case directly: the router has one address from the provider, and NAPT lets every node on the private network use it at the same time. [[2b]] The same model allows inbound access by statically mapping a port of the registered address to an inside host. [[2b]]

A connection is identified by source address, source port, destination address, and destination port. [[1c]] The ports are what let NAPT tell the replies for different inside hosts apart.

```text
192.168.88.10:51000 ──►┐                    ┌── 203.0.113.5:40001 ──► server
                       ├─ NAPT on router ───┤
192.168.88.11:51000 ──►┘                    └── 203.0.113.5:40002 ──► server
```

### Source NAT and destination NAT

RouterOS names the two directions by chain [[3a]]:

| Chain | Rewrites | Typical use |
| --- | --- | --- |
| `srcnat` | The source address of packets leaving the local network | LAN to internet |
| `dstnat` | The destination address of packets arriving for the local network | Port forwarding to an inside server |

### Masquerade and src-nat

| Action | When to use |
| --- | --- |
| `masquerade` | The WAN address changes (DHCP, PPPoE). Connections are removed when the interface goes down. [[3b]] |
| `src-nat` with `to-addresses` | The WAN address is fixed. [[3c]] |

### NAT and connection tracking

A NAT rule only matches the first packet of a connection. Connection tracking remembers the translation and applies it to every later packet in both directions. [[3d]] Turning connection tracking off therefore breaks NAT. [[4a]]

### Limits

Inbound connections cannot reach an inside host unless a `dstnat` rule maps them. If the ISP itself uses carrier-grade NAT, your WAN address comes from `100.64.0.0/10` [[5]] and you share a public address with other customers. Port forwarding at home cannot work then. [[3e]]

### How it connects

```text
B.10 srcnat masquerade ──► A.03 Step 7, C.06 NAT lab
B.10 dstnat            ──► Chapter I port forwarding and hairpin NAT
B.10 conntrack         ──► Chapter H firewall uses the same connection states
```

## 🔍 How It Appears in RouterOS

```routeros
/ip/firewall/nat/print
/ip/firewall/connection/print count-only
```

[[3b]][[4b]] With the default configuration plus A.03 you should see one `srcnat` `masquerade` rule. The connection count shows how many connections are being tracked and translated.

The manual's general form of a masquerade rule is:

```routeros
/ip/firewall/nat add chain=srcnat action=masquerade out-interface-list=WAN
```

| Parameter | What it does here |
| --- | --- |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=masquerade` | Rewrites the source to the current address of the outgoing interface. |
| `out-interface-list=WAN` | Packets about to leave through an interface in the `WAN` list. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/ip/firewall/connection`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/connection/#ip-firewall-connection)

[[3b]] (The manual's example also limits `src-address` to the LAN subnet.)

## 🔬 Evidence from My Other Labs

Source and destination NAT were measured on CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Masquerade counter while PC1 pings | Rose from 5 to 10 packets | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| Tracked connection of that ping | Flag `s` for SRCNAT | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| `dst-nat` of ICMP to PC1 | 15 of 18 replies, `ttl=63`; the first three were lost | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| NAT | Rewrite addresses between realms [[1b]] |
| NAPT | Many inside hosts share one address using ports [[2b]] |
| `srcnat` / `dstnat` | Outgoing source / incoming destination [[3a]] |
| `masquerade` | srcnat for a changing WAN address [[3b]] |
| First packet only | Conntrack applies the rest [[3d]][[4a]] |
| CGN | No public address at home, no port forwarding [[3e]] |

## 💡 Key Takeaways

- A home router does NAPT: many private hosts, one WAN address, told apart by port.
- Use `masquerade` on DHCP or PPPoE WAN links and `src-nat` on fixed ones.
- NAT depends on connection tracking.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Two laptops open the same website from the same source port. How does the router keep the replies apart?</b></summary>

NAPT gives each connection its own port on the shared address, so every reply maps back to one laptop. [[2b]]

</details>

<details>
<summary><b>2. Which chain do you use for port forwarding, and which one for internet access?</b></summary>

`dstnat` for port forwarding, `srcnat` for internet access. [[3a]]

</details>

<details>
<summary><b>3. When is `src-nat` the better choice than `masquerade`?</b></summary>

When the public address is fixed. Masquerade is made for an address that can change. [[3b]]

</details>

<details>
<summary><b>4. You turn connection tracking off. What happens to NAT?</b></summary>

It stops working: NAT is on the list of features that need connection tracking. [[4a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 2663 — IP Network Address Translator Terminology and Considerations, §1–§3](https://www.rfc-editor.org/rfc/rfc2663.html): [[1a]] §1 Introduction and Overview · [[1b]] §3 What is NAT? · [[1c]] §2.3 Session flow vs. Packet flow
2. [RFC 3022 — Traditional IP Network Address Translator, §2.1–§2.2](https://www.rfc-editor.org/rfc/rfc3022.html): [[2a]] §2.1 Overview of Basic NAT · [[2b]] §2.2 Overview of NAPT
3. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[3a]] Types of NAT and chains · [[3b]] Masquerade · [[3c]] Source NAT to a fixed address · [[3d]] top of the page · [[3e]] CGNAT (NAT444)
4. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[4a]] Features that need connection tracking · [[4b]] View the connections
5. [RFC 6598 — IANA-Reserved IPv4 Prefix for Shared Address Space](https://www.rfc-editor.org/rfc/rfc6598.html): [[5]] §7 IANA Considerations

[1a]: https://www.rfc-editor.org/rfc/rfc2663.html#section-1 "IP Network Address Translator Terminology and Considerations, §1–§3 › §1 Introduction and Overview"
[1b]: https://www.rfc-editor.org/rfc/rfc2663.html#section-3 "IP Network Address Translator Terminology and Considerations, §1–§3 › §3 What is NAT?"
[1c]: https://www.rfc-editor.org/rfc/rfc2663.html#section-2.3 "IP Network Address Translator Terminology and Considerations, §1–§3 › §2.3 Session flow vs. Packet flow"
[2a]: https://www.rfc-editor.org/rfc/rfc3022.html#section-2.1 "Traditional IP Network Address Translator, §2.1–§2.2 › §2.1 Overview of Basic NAT"
[2b]: https://www.rfc-editor.org/rfc/rfc3022.html#section-2.2 "Traditional IP Network Address Translator, §2.1–§2.2 › §2.2 Overview of NAPT"
[3a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#types-of-nat-and-chains "NAT › Types of NAT and chains"
[3b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#masquerade "NAT › Masquerade"
[3c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#source-nat-to-a-fixed-address "NAT › Source NAT to a fixed address"
[3d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/ "NAT › top of the page"
[3e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#cgnat-nat444 "NAT › CGNAT (NAT444)"
[4a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#features-that-need-connection-tracking "Connection tracking › Features that need connection tracking"
[4b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#view-the-connections "Connection tracking › View the connections"
[5]: https://www.rfc-editor.org/rfc/rfc6598.html#section-7 "IANA-Reserved IPv4 Prefix for Shared Address Space › §7 IANA Considerations"

---

**Previous:** [B.09 — DHCP Concepts](../09-dhcp-concepts/README.md) · **Next:** [B.11 — Static IP Configuration](../11-static-ip-configuration/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
