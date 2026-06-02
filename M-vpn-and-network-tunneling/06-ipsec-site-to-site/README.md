<div align="center">

# IPsec Site-to-Site

*Chapter M — VPN & Network Tunneling | Topic M.06*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

IPsec is the standard VPN that firewalls and routers from most vendors support. This topic connects two offices with IKEv2 and a pre-shared key, following the manual's example, and handles the two classic traps: NAT and FastTrack.

## 🎯 Why This Matters

When the other office uses a non-MikroTik firewall, IPsec is usually the common language. Its many parameters must match exactly on both sides, so a careful step-by-step build pays off.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) | Keys and matching parameters. |
| [H.01 — Firewall Concepts and Packet Flow](../../H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | NAT, FastTrack, packet flow. |
| [E.04 — NTP, Clock, and Identity](../../E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) | IPsec needs synchronised clocks. |

## 📚 Theory

### The building blocks

| Menu | Holds [1] |
| --- | --- |
| `profile` | Phase 1 algorithms and timers |
| `proposal` | Phase 2 algorithms and lifetime |
| `peer` | Remote address, exchange mode, profile |
| `identity` | Authentication (pre-shared key, certificate) |
| `policy` | Which traffic is protected |

Phase 1 and phase 2 settings must match on both sides. [1] The manual also says to keep clocks synchronised with NTP. [1]

### The manual's Office 1 configuration

```routeros
/ip/ipsec/profile/add name=office2 hash-algorithm=sha256 enc-algorithm=aes-256 dh-group=ecp256
/ip/ipsec/proposal/add name=office2 auth-algorithms=sha256 enc-algorithms=aes-256-cbc pfs-group=ecp256
/ip/ipsec/peer/add name=office2 address=203.0.113.2/32 exchange-mode=ike2 profile=office2
/ip/ipsec/identity/add peer=office2 secret=Example-psk-1
/ip/ipsec/policy/add peer=office2 tunnel=yes src-address=10.1.202.0/24 dst-address=10.1.101.0/24 proposal=office2
```

Source: [2]

Office 2 is the mirror image. [2]

### NAT and FastTrack

IPsec policies match the original addresses, so traffic between the offices must not be masqueraded. The manual adds a `srcnat` `accept` rule above all other srcnat rules. [2] The default masquerade rule already excludes IPsec with `ipsec-policy=out,none`. [2] FastTrack bypasses IPsec policies, so tunnel traffic must be kept out of FastTrack. [2]

### Firewall

Accept UDP 500 and 4500 (IKE) and ESP from the peer before the input drop rule. [2]

### How it connects

```text
Builds on   M.01 VPN and Tunnel Concepts · H.01 Firewall Concepts and Packet Flow · E.04 NTP, Clock, and Identity
This topic  M.06 IPsec Site-to-Site
Leads to    N.01 WAN Failover
```

## 📖 References

1. [RouterOS Manual — IPsec](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/)
2. [RouterOS Manual — IPsec site-to-site](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/)

---

**Previous:** [M.05 — EoIP and GRE Tunnels](../05-eoip-and-gre-tunnels/README.md) · **Next:** [N.01 — WAN Failover](../../N-load-balancing-and-high-availability/01-wan-failover/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
