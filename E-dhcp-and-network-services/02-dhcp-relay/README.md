<div align="center">

# DHCP Relay

*Chapter E — DHCP & Network Services | Topic E.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

A DHCP DISCOVER is a broadcast, and routers do not forward broadcasts (B.04). A DHCP relay solves this: it listens on a LAN, forwards client requests to a DHCP server on another network, and passes the answers back. This topic builds a central DHCP server with a relay in front of it.

## 🎯 Why This Matters

Larger networks keep one DHCP server for many subnets or branches instead of one server per router. The relay is what makes that possible, and it is the same idea behind DHCP in many enterprise and ISP networks.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | Broadcast DISCOVER. |
| [E.01 — DHCP Static Leases and Options](../01-dhcp-static-leases-and-options/README.md) | DHCP server parts. |

## 📚 Theory

### How the relay works

The relay forwards requests to every DHCP server in its list and writes its own `local-address` into the request (the `giaddr` field). [1] The server uses that address to know which network the client is on, and it must be configured with `relay=` set to that address. [1] New relays are created disabled, so add `disabled=no`. [1]

### The manual's example

Relay router, two LANs, one central server `192.168.0.1` [1]:

```routeros
/ip/dhcp-relay/add name=Local1-Relay interface=Local1 dhcp-server=192.168.0.1 local-address=192.168.1.1 disabled=no
/ip/dhcp-relay/add name=Local2-Relay interface=Local2 dhcp-server=192.168.0.1 local-address=192.168.2.1 disabled=no
```

Server side, one pool per relayed network [1]:

```routeros
/ip/pool/add name=Local1-Pool ranges=192.168.1.11-192.168.1.100
/ip/dhcp-server/add interface=To-DHCP-Relay relay=192.168.1.1 address-pool=Local1-Pool name=DHCP-1
```

The relay can also add option 82 (relay information) with `add-relay-info=yes`. [1]

### How it connects

```text
Client ── broadcast ──► Relay (hAP lite) ── unicast ──► Central DHCP server (CHR)
```

## 📖 References

1. [RouterOS Manual — DHCP Relay](https://manual.mikrotik.com/docs/network-management/dhcp/relay/)
2. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/)

---

**Previous:** [E.01 — DHCP Static Leases and Options](../01-dhcp-static-leases-and-options/README.md) · **Next:** [E.03 — DNS Static Entries and Forwarding](../03-dns-static-entries-and-forwarding/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
