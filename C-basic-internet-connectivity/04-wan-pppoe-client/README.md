<div align="center">

# WAN via PPPoE Client

*Chapter C — Basic Internet Connectivity | Topic C.04*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

Many fibre and DSL providers authenticate customers with PPPoE: the router logs in with a user name and password and receives its address that way. This topic configures a RouterOS PPPoE client. Because most learners have no PPPoE line to practise on, the lab also builds a small PPPoE "ISP" on a Cloud Hosted Router (CHR).

## 🎯 Why This Matters

When a provider's modem is set to bridge mode, the MikroTik must dial PPPoE itself. PPPoE also changes two things you learned earlier: the WAN interface is a new virtual interface, not ether1, and its MTU is smaller than 1500.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.02 — WAN via DHCP Client](../02-wan-dhcp-client/README.md) | WAN list and testing. |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | Ethernet MTU 1500. |

## 📚 Theory

### PPP over Ethernet

PPPoE carries PPP sessions over Ethernet (RFC 2516), and RouterOS has both a client and a server. [1] A session starts with a discovery phase (PADI, PADO, PADR, PADS) and then runs PPP: LCP, authentication with PAP, CHAP, or MS-CHAP, and IPCP to get an address. [1]

### The client

| Property | Effect |
| --- | --- |
| `interface` | The Ethernet port facing the provider. [2] |
| `user`, `password` | The account from the provider. [2] |
| `add-default-route=yes` | Install a default route over the session. [1][2] |
| `use-peer-dns=yes` | Use the provider's DNS servers. [1][2] |
| `service-name` | Blank connects to any server. [2] |

The PPPoE session is its own interface (for example `pppoe-out1`), and that interface, not ether1, goes into the `WAN` list so NAT and the firewall use it. [1]

### MTU 1492

PPPoE uses 6 bytes of each Ethernet frame and PPP another 2, so a PPPoE link has an MTU of 1492 bytes. [1] The client's `max-mtu` and `max-mru` set to `auto` give 1492 on a 1500-byte Ethernet link. [2] Slow web pages while ping still works is a typical MTU symptom; MSS clamping in the PPP profiles is the fix the manual describes. [1]

### How it connects

```text
Builds on   C.02 WAN via DHCP Client · B.03 Ethernet, MAC Addresses, and ARP
This topic  C.04 WAN via PPPoE Client
Leads to    L.01 PPPoE Server, Profiles, and Secrets
```

## 📖 References

1. [RouterOS Manual — PPPoE](https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/)
2. [RouterOS CLI Reference — interface/pppoe-client](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/)

---

**Previous:** [C.03 — WAN via Static IP, Route, and DNS](../03-wan-static-ip-route-and-dns/README.md) · **Next:** [C.05 — LAN Bridge, IP, and DHCP Server](../05-lan-bridge-ip-and-dhcp-server/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
