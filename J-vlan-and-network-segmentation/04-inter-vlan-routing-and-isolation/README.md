<div align="center">

# Inter-VLAN Routing and Isolation

*Chapter J — VLAN & Network Segmentation | Topic J.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

J.02 and J.03 built VLANs, and the router routes between them freely. This topic adds the policy: both VLANs reach the internet, the staff VLAN may reach the guest VLAN's printer, and guests reach nothing internal.

## 🎯 Why This Matters

Separation is only real when the firewall enforces it. Without rules, VLANs are just tidier subnets that can still talk to each other through the router.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [J.02 — VLAN Interfaces on a Router](../02-vlan-interfaces-on-a-router/README.md) | The VLANs to separate. |
| [H.03 — Protecting the LAN](../../H-firewall-and-network-security/03-protecting-the-lan/README.md) | Forward chain and first-match order. |

## 📚 Theory

### Interface lists as roles

Interface lists group interfaces for the firewall. [1] Putting each VLAN interface in a role list (`STAFF`, `GUEST`) lets rules refer to roles instead of interface names. [2]

### Forward rules

Traffic between VLANs passes the `forward` chain, where rules are checked top to bottom and the first match decides. [1] The policy is written as: accept established/related first (H.03), then the specific allows, then a drop for everything else between internal networks.

### Example policy

| From → To | Action |
| --- | --- |
| Any VLAN → internet (WAN) | Accept |
| STAFF → GUEST printer `10.10.30.50` | Accept |
| GUEST → STAFF | Drop |
| Any → any else internal | Drop |

### How it connects

```text
J.04 VLAN policy ──► Chapter K per-VLAN queues ──► Chapter L HotSpot on the guest VLAN
```

## 📖 References

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/)
2. [RouterOS CLI Reference — interface/list](https://manual.mikrotik.com/docs/cli-reference/interface/list/)

---

**Previous:** [J.03 — Bridge VLAN Filtering](../03-bridge-vlan-filtering/README.md) · **Next:** [K.01 — Queue Concepts and HTB](../../K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
