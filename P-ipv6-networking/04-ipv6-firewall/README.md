<div align="center">

# IPv6 Firewall

*Chapter P — IPv6 Networking | Topic P.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

IPv6 devices usually have global addresses, with no NAT in front of them. The firewall is therefore the only thing deciding what the internet can reach. This topic builds the IPv6 input and forward chains from MikroTik's firewall guide.

## 🎯 Why This Matters

An IPv4 LAN behind NAT is unreachable from outside by accident (B.10). An IPv6 LAN is reachable unless the firewall says otherwise, so forgetting the IPv6 firewall exposes every device.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.02 — Protecting the Router](../../H-firewall-and-network-security/02-protecting-the-router/README.md) | The same structure in IPv4. |
| [P.03 — DHCPv6 Prefix Delegation](../03-dhcpv6-prefix-delegation/README.md) | Global addresses to protect. |

## 📚 Theory

### What is different from IPv4

ICMPv6 carries Neighbor Discovery (P.02), so it cannot be dropped the way some IPv4 ICMP can; the manual's rules accept ICMPv6. [1] DHCPv6 prefix delegation arrives on UDP 546 from link-local addresses, which must be accepted on the WAN. [1]

### Protect the router (input)

The manual's IPv6 input chain uses an address list of allowed sources (link-local, your prefix, your ULA), accepts established/related traffic, drops invalid, accepts ICMPv6, traceroute probes (UDP 33434–33534), and DHCPv6 from `fe80::/10`, drops link-local sources arriving from the WAN, accepts the allowed list from the LAN, and drops everything else. [1] Method A Steps 1 and 2 give the full block.

### Protect the LAN (forward)

Accept established, related, and untracked; drop invalid; accept ICMPv6 from the LAN; accept new connections from the LAN, from the addresses of the `allowed` list; drop everything else. [1] This makes the LAN reachable only by connections it started. A LAN device whose address is not in the list can send only ICMPv6 to the internet. [1]

### Lockout

The final drop rule can lock you out; keep your management address in `allowed` and its interface in `LAN`, or use safe mode. [1]

### How it connects

```text
Builds on   H.02 Protecting the Router · P.03 DHCPv6 Prefix Delegation
This topic  P.04 IPv6 Firewall
Leads to    Q.01 Logs and Remote Syslog
```

## 📖 References

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/)

---

**Previous:** [P.03 — DHCPv6 Prefix Delegation](../03-dhcpv6-prefix-delegation/README.md) · **Next:** [Q.01 — Logs and Remote Syslog](../../Q-network-monitoring-and-troubleshooting/01-logs-and-remote-syslog/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
