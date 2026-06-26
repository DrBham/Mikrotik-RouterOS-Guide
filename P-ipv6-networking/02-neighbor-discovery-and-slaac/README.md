<div align="center">

# Neighbor Discovery and SLAAC

*Chapter P — IPv6 Networking | Topic P.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

IPv6 hosts can configure their own addresses from router advertisements, without DHCP. This topic explains Neighbor Discovery (ND) and stateless address autoconfiguration (SLAAC), then gives the LAN an IPv6 subnet so the laptop configures itself.

## 🎯 Why This Matters

ND replaces ARP and the gateway part of DHCP. Understanding it explains why IPv6 clients get addresses even without a DHCP server, and what the router must advertise for them to work.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [P.01 — IPv6 Addressing](../01-ipv6-addressing/README.md) | Prefixes, link-local, `/64`. |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | What ND replaces. |

## 📚 Theory

### Neighbor Discovery

ND defines Router Solicitation and Advertisement, Neighbor Solicitation and Advertisement, and Redirect messages. [1] It combines the functions of IPv4's ARP, ICMP Router Discovery, and ICMP Redirect. [1] Address resolution works by multicasting a Neighbor Solicitation instead of broadcasting. [1] RFC 8415 likewise describes ND as replacing and enhancing ARP. [2]

### SLAAC

Routers advertise prefixes; hosts generate an interface identifier and combine the two to form an address. [3] Hosts send Router Solicitations to ask for advertisements. [3] A link-local address is the `fe80::` prefix plus the interface identifier. [3] Duplicate Address Detection must be performed on every unicast address before it is used. [3]

### RouterOS settings

| Setting | Where | Meaning |
| --- | --- | --- |
| `advertise=yes` | `/ipv6/address` | Advertise this prefix for SLAAC; on by default for a `/64`. [4] |
| `ra-interval`, `ra-lifetime` | `/ipv6/nd` | How often to advertise; lifetime 0 means "not a default router". [5] |
| `advertise-dns` | `/ipv6/nd` | Advertise the router's DNS servers to hosts. [5] |
| `managed-address-configuration`, `other-configuration` | `/ipv6/nd` | Tell hosts to use DHCPv6 for addresses or other settings. [5] |

### How it connects

```text
Builds on   P.01 IPv6 Addressing · B.03 Ethernet, MAC Addresses, and ARP
This topic  P.02 Neighbor Discovery and SLAAC
Leads to    P.03 DHCPv6 Prefix Delegation
```

## 📖 References

1. [RFC 4861 — Neighbor Discovery for IP version 6](https://www.rfc-editor.org/rfc/rfc4861)
2. [RFC 8415 — Dynamic Host Configuration Protocol for IPv6, §3](https://www.rfc-editor.org/rfc/rfc8415)
3. [RFC 4862 — IPv6 Stateless Address Autoconfiguration](https://www.rfc-editor.org/rfc/rfc4862)
4. [RouterOS CLI Reference — ipv6/address](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/)
5. [RouterOS CLI Reference — ipv6/nd](https://manual.mikrotik.com/docs/cli-reference/ipv6/nd/)
6. [RouterOS CLI Reference — ipv6/neighbor](https://manual.mikrotik.com/docs/cli-reference/ipv6/neighbor/)

---

**Previous:** [P.01 — IPv6 Addressing](../01-ipv6-addressing/README.md) · **Next:** [P.03 — DHCPv6 Prefix Delegation](../03-dhcpv6-prefix-delegation/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
