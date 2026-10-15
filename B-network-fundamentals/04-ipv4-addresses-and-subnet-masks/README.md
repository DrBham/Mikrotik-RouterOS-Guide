<div align="center">

# IPv4 Addresses and Subnet Masks

*Chapter B — Network Fundamentals & IP Addressing | Topic B.04*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Prerequisites](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=1) — TCP/IP and subnetting

</div>

## 📝 Overview

An IPv4 address tells two things at once: which network a device is on, and which device it is on that network. The subnet mask is what separates the two. This topic explains the address, the mask, the prefix notation (`/24`), and the addresses that may not be given to a host.

## 🎯 Why This Matters

`192.168.88.1/24` appears in almost every topic so far. Reading it correctly answers practical questions: which addresses can I give my devices, can this laptop reach that one directly, and why does a wrong mask break a network that "looks" correct.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.03 — Ethernet, MAC Addresses, and ARP](../03-ethernet-mac-and-arp/README.md) | Direct delivery inside one network. |

## 📚 Theory

### A 32-bit address

An IPv4 address is a fixed-length field of four octets, 32 bits. [[1]] It is written as four decimal numbers, one per octet, separated by dots. `192.168.88.1` in binary is:

```text
192      .168      .88       .1
11000000 .10101000 .01011000 .00000001
```

### The address mask

RFC 1122 describes the address mask as a 32-bit mask that selects the network part of an address (including any subnet part). [[2a]] The remaining bits identify the host. RFC 950 recommends that the network bits be contiguous and start from the most significant end. [[3]] A mask of `255.255.255.0` is 24 one-bits followed by 8 zero-bits:

```text
Address  11000000.10101000.01011000.00000001   192.168.88.1
Mask     11111111.11111111.11111111.00000000   255.255.255.0
         └──────── network (24 bits) ────────┘ └ host ┘
```

### Prefix notation

CIDR writes the mask as a prefix length: the address, a slash, and the number of network bits from 0 to 32. [[4]] `192.168.88.1/24` means the same as address `192.168.88.1` with mask `255.255.255.0`. A `/24` contains 256 addresses. [[4]]

| Prefix | Mask | Addresses |
| --- | --- | --- |
| /24 | 255.255.255.0 | 256 |
| /25 | 255.255.255.128 | 128 |
| /30 | 255.255.255.252 | 4 |
| /32 | 255.255.255.255 | 1 |

Each extra prefix bit halves the size of the block, which is just binary arithmetic.

### Same network or not

A host decides whether a destination is local by applying its mask to both addresses. If the network bits match, the destination is on the connected network and the packet is sent directly. If not, the destination can only be reached through a gateway. [[2a]]

| Laptop | Destination | Same network? |
| --- | --- | --- |
| 192.168.88.254/24 | 192.168.88.1 | Yes: send directly (ARP for its MAC) |
| 192.168.88.254/24 | 8.8.8.8 | No: send to the gateway (B.07) |

### What a wrong mask breaks

The manual has a good example. Host A should have the address `172.16.1.2/24`, but someone typed `/16`. With that mask Host A believes that `172.16.2.3` is on its own network, so it does not send the packet to its gateway. It broadcasts an ARP request instead, and nobody answers, because a router does not forward layer 2 broadcasts. [[6]] Everything else works, which is why this mistake is hard to see: check the mask on **both** ends.

### Addresses a host may not use

A host-number field may not be all zeros or all ones, except in the special cases RFC 1122 lists. [[2b]] Two of those cases matter every day:

| Form | Meaning [[2b]] | In 192.168.88.0/24 |
| --- | --- | --- |
| Host part all ones | Directed broadcast to that network; never a source address | `192.168.88.255` |
| All bits ones | Limited broadcast: reaches every host on the physical network, never forwarded | `255.255.255.255` |
| `127.x.x.x` | Loopback inside a host; must never appear outside it | — |

With the network address (host part all zeros) and the broadcast address taken, a `/24` leaves 254 addresses for devices: `.1` to `.254`.

### How it connects

```text
B.04 address + mask ──► B.05 split networks into subnets ──► B.06 which ranges are private ──► B.07 send to a gateway when "not the same network"
```

## 🔍 How It Appears in RouterOS

An address in RouterOS is entered as an address with a prefix length; RouterOS calculates the `network` from it. [[5]]

```routeros
/ip/address/print
/ip/address/print detail
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

| Field | Meaning [[5]] |
| --- | --- |
| `address` | Address and prefix, e.g. `192.168.88.1/24` |
| `network` | Calculated network address, `192.168.88.0` |
| `interface` | Where the address lives (here the LAN bridge) |

On the laptop:

```powershell
ipconfig
```

Compare the laptop's IPv4 address and subnet mask with the router's address: both should be in `192.168.88.0/24`.

## 🔬 Evidence from My Other Labs

Address and mask were checked at both ends in these labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 `192.168.10.10/24` and router `192.168.10.1/24` | Replies in both directions | [MTCNA LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-01%20RouterOS%20Foundation/README.md#-results) |
| Address and mask handed out by DHCP | PC1 received `192.168.10.100/24` with gateway and DNS `192.168.10.1` | [MTCNA LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-05%20DHCP%20Server%20%26%20LAN%20Client%20Management/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| IPv4 address | 32 bits, four octets [[1]] |
| Mask | Selects the network bits [[2a]]; contiguous from the left [[3]] |
| `/24` | 24 network bits, mask 255.255.255.0, 256 addresses [[4]] |
| Local or remote | Compare network bits; remote goes to a gateway [[2a]] |
| Host all ones | Directed broadcast, not a host address [[2b]] |
| 255.255.255.255 | Limited broadcast, never forwarded [[2b]] |

## 💡 Key Takeaways

- The mask decides where the network ends and the host begins.
- Two devices talk directly only if their network bits match.
- In a `/24`, `.0` and `.255` are not for devices.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. How many addresses does a `/26` contain, and what is its mask?</b></summary>

64 addresses, mask `255.255.255.192`. A `/24` has 256 addresses [[4]], and every extra bit halves the block.

</details>

<details>
<summary><b>2. Is `192.168.88.200/25` in the same network as `192.168.88.1/25`?</b></summary>

No. A `/25` splits the range at `.128`, so the network bits differ and the packet must go to a gateway. [[2a]]

</details>

<details>
<summary><b>3. Which address of `192.168.88.0/24` reaches every host in it?</b></summary>

`192.168.88.255`, the directed broadcast: all host bits are one. [[2b]]

</details>

<details>
<summary><b>4. You add `192.168.88.1/24` in RouterOS. Where does `network=192.168.88.0` come from?</b></summary>

RouterOS calculates it from the address and the netmask. [[5]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 791 — Internet Protocol, §2.3](https://www.rfc-editor.org/rfc/rfc791.html): [[1]] §2.3 Function Description
2. [RFC 1122 — Requirements for Internet Hosts, §3.2.1.3 and §3.3.1.1](https://www.rfc-editor.org/rfc/rfc1122.html): [[2a]] §3.3.1.1 Local/Remote Decision · [[2b]] §3.2.1.3 Addressing
3. [RFC 950 — Internet Standard Subnetting Procedure, §2.1](https://www.rfc-editor.org/rfc/rfc950.html): [[3]] §2.1 Interpretation of Internet Addresses
4. [RFC 4632 — Classless Inter-domain Routing (CIDR), §3.1](https://www.rfc-editor.org/rfc/rfc4632.html): [[4]] §3.1 Basic Concept and Prefix Notation
5. [RouterOS CLI Reference — ip/address](https://manual.mikrotik.com/docs/cli-reference/ip/address/): [[5]] ip/address
6. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[6]] Proxy ARP Example

[1]: https://www.rfc-editor.org/rfc/rfc791.html#section-2.3 "Internet Protocol, §2.3 › §2.3 Function Description"
[2a]: https://www.rfc-editor.org/rfc/rfc1122.html#page-47 "Requirements for Internet Hosts, §3.2.1.3 and §3.3.1.1 › §3.3.1.1 Local/Remote Decision"
[2b]: https://www.rfc-editor.org/rfc/rfc1122.html#page-29 "Requirements for Internet Hosts, §3.2.1.3 and §3.3.1.1 › §3.2.1.3 Addressing"
[3]: https://www.rfc-editor.org/rfc/rfc950.html#page-4 "Internet Standard Subnetting Procedure, §2.1 › §2.1 Interpretation of Internet Addresses"
[4]: https://www.rfc-editor.org/rfc/rfc4632.html#section-3.1 "Classless Inter-domain Routing (CIDR), §3.1 › §3.1 Basic Concept and Prefix Notation"
[5]: https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address "ip/address › ip/address"
[6]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#proxy-arp-example "Networking Fundamentals › Proxy ARP Example"

---

**Previous:** [B.03 — Ethernet, MAC Addresses, and ARP](../03-ethernet-mac-and-arp/README.md) · **Next:** [B.05 — Subnetting and CIDR](../05-subnetting-and-cidr/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
