<div align="center">

# DNS Static Entries and Forwarding

*Chapter E — DHCP & Network Services | Topic E.03*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

The router's DNS resolver (B.08) can do more than cache answers. This topic adds local names for LAN devices, forwards one domain to a different DNS server, blocks a name, and inspects and flushes the cache.

## 🎯 Why This Matters

Typing `nas.lan` is easier than remembering `192.168.88.20`, and a small office often needs its internal domain answered by its own server while everything else goes to the internet. These are all features of the same `/ip/dns` menu the LAN already uses.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.08 — DNS Concepts](../../B-network-fundamentals/08-dns-concepts/README.md) | Records, caching, TTL. |
| [E.01 — DHCP Static Leases and Options](../01-dhcp-static-leases-and-options/README.md) | A device with a fixed address to name. |

## 📚 Theory

### Static entries

Static entries answer queries from the router's clients without asking any upstream server. [1] An IPv4 address creates an A record and an IPv6 address an AAAA record, and the router also answers the matching reverse (PTR) query. [1] `match-subdomain=yes` makes an entry answer for all names below it as well. [1] Other types include CNAME, MX, TXT, and NXDOMAIN (answer "no such name"). [1]

### Forwarding (FWD)

A `type=FWD` entry sends queries for one domain to a chosen server instead of the normal upstream servers. [1] A named forwarder is a group of servers that the router queries in turn. [1]

### The cache

`/ip/dns/cache/print` shows what the router has cached and `/ip/dns/cache/flush` empties it, which is useful after changing an entry. [1] Static entries have a default TTL of one day. [1]

### Prerequisite: serving the LAN

Clients only use these entries if they use the router as their DNS server and `allow-remote-requests=yes` is set (C.05). [1]

### How it connects

```text
E.03 local names ──► Chapter I hairpin NAT is often avoided with a static DNS entry
                 ──► Chapter M VPN: forward the office domain to the office DNS server
```

## 📖 References

1. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/)

---

**Previous:** [E.02 — DHCP Relay](../02-dhcp-relay/README.md) · **Next:** [E.04 — NTP, Clock, and Identity](../04-ntp-clock-and-identity/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
