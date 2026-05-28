<div align="center">

# VLAN Interfaces on a Router

*Chapter J — VLAN & Network Segmentation | Topic J.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

</div>

## 📝 Overview

The simplest VLAN setup puts VLAN interfaces on one router port, which connects as a trunk to a managed switch. Each VLAN interface gets its own address, so the router routes between VLANs. This topic builds two VLANs on one port.

## 🎯 Why This Matters

This "router on a stick" design is how a small office with one MikroTik and one managed switch separates its networks. It also shows that a VLAN interface on RouterOS behaves like any other interface: it can have addresses, DHCP, and firewall rules.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [J.01 — VLAN Concepts](../01-vlan-concepts/README.md) | Tags, trunks, access ports. |
| [C.05 — LAN Bridge, IP, and DHCP Server](../../C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) | DHCP per network. |

## 📚 Theory

### VLAN interfaces

`/interface/vlan` creates a virtual interface with a `vlan-id` on a parent `interface`. Frames sent through it leave the parent tagged; tagged frames with that ID arriving on the parent appear on the VLAN interface. [[1a]] The manual's example:

```routeros
/interface/vlan add name=VLAN2 vlan-id=2 interface=ether1 disabled=no
/ip/address add address=10.10.20.1/24 interface=VLAN2
```

Source: [[1b]]

### Inter-VLAN routing

With one VLAN interface and one address per VLAN on the trunk port, the router routes between the VLANs like between any two networks. The manual's example uses VLANs 2, 3, and 4 on ether1 with `10.10.20.1`, `10.10.30.1`, and `10.10.40.1`. [[1b]]

### On a router with the default configuration

This lab starts with an empty CHR. A home router needs two more decisions:

- **The parent interface.** Never put a VLAN interface on a port that belongs to a bridge. The bridge receives the frames, so DHCP on the VLAN fails. Use the bridge as the parent. [[3]]
- **The `LAN` list.** The default firewall drops connections to the router from interfaces outside this list. [[4a]] Clients of a new VLAN then get an address, because DHCP works without a firewall rule, but no DNS answers from the router. [[4b]]

Put a VLAN you trust into the list:

```routeros
/interface/list/member/add list=LAN interface=VLAN20
```

A guest VLAN stays outside. J.04 shows the rules for it.

### Lab without a managed switch

A second MikroTik device or a CHR can act as the "switch" side and carry the VLANs; a Windows laptop can also tag frames only if its network driver supports VLAN IDs. This lab uses two CHRs in GNS3 so no special hardware is needed.

### How it connects

```text
J.02 VLAN on a router port ──► J.03 the switch side with bridge VLAN filtering ──► J.04 firewall between VLANs
```

## 🧪 Lab Environment

```text
[PC-20] ── R2 (switch role) ether2 access VLAN 20
[PC-30] ── R2 (switch role) ether3 access VLAN 30
R2 ether1 trunk (20, 30) ─────── ether1 R1 (router role)
```

| Item | Value |
| --- | --- |
| R1, R2 | MikroTik CHR in GNS3 |
| R2 switch config | From J.03 (or any VLAN-aware switch) |

## 💻 Method A — CLI

On R1.

### Step 1 — VLAN interfaces

```routeros
/interface/vlan add name=VLAN20 vlan-id=20 interface=ether1 disabled=no
/interface/vlan add name=VLAN30 vlan-id=30 interface=ether1 disabled=no
```

Source: [[1b]]

### Step 2 — Addresses

```routeros
/ip/address add address=10.10.20.1/24 interface=VLAN20
/ip/address add address=10.10.30.1/24 interface=VLAN30
```

Source: [[1b]]

### Step 3 — DHCP per VLAN

```routeros
/ip/dhcp-server/setup
```

Run it once for `VLAN20` and once for `VLAN30`. [[2]]

### Step 4 — Test

PC-20 gets `10.10.20.x`, PC-30 gets `10.10.30.x`, and each can ping the other through R1.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `/interface/vlan/print` | Two VLANs on ether1, running |
| PC addresses | One per subnet |
| PC-20 → PC-30 | Routed via R1 |

## 🔄 Reset Before Method B

```routeros
/ip/dhcp-server/remove [find]
/ip/dhcp-server/network/remove [find]
/ip/pool/remove [find]
/ip/address/remove [find interface~"VLAN"]
/interface/vlan/remove [find]
```

## 🪟 Method B — WinBox (GUI)

### Step 1 — VLAN interfaces

**Interfaces → + → VLAN**: Name `VLAN20`, VLAN ID `20`, Interface `ether1`. Repeat for 30.

### Step 2 — Addresses and DHCP

**IP → Addresses** for each VLAN, then **IP → DHCP Server → DHCP Setup** for each.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| VLAN interface not running | Parent port down | Check ether1. |
| VLAN is up, but its clients get no address | The parent is a bridge port | Use the bridge as the parent. [[3]] |
| Clients get an address, but names do not resolve | The VLAN interface is not in the `LAN` list | Add it, or allow DNS as in J.04. [[4b]] |
| PCs get no address | Switch side not tagging the VLAN on the trunk | Check J.03 on R2. |
| PCs reach each other but you wanted isolation | Inter-VLAN routing is on by default | J.04 firewall. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/vlan add vlan-id= interface=` | Tagged sub-interface [[1b]] |
| Address per VLAN | Router is the gateway of each VLAN [[1b]] |
| Inter-VLAN routing | Automatic between VLAN interfaces [[1b]] |

## 💡 Key Takeaways

- A VLAN interface is a normal interface for IP, DHCP, and firewall purposes.
- Routing between VLANs is on unless the firewall says otherwise.

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — VLAN](https://manual.mikrotik.com/docs/bridging-and-switching/vlan/): [[1a]] top of the page · [[1b]] Route between VLANs
2. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[2]] Setup
3. [RouterOS Manual — Layer2 misconfiguration](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/layer2-misconfiguration/): [[3]] VLAN interface on a slave interface
4. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[4a]] Protect the router · [[4b]] Keep a guest network away from the local network

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/ "VLAN › top of the page"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#route-between-vlans "VLAN › Route between VLANs"
[2]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#setup "DHCP Server › Setup"
[3]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/layer2-misconfiguration/#vlan-interface-on-a-slave-interface "Layer2 misconfiguration › VLAN interface on a slave interface"
[4a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-router "Filter › Protect the router"
[4b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#keep-a-guest-network-away-from-the-local-network "Filter › Keep a guest network away from the local network"

---

**Previous:** [J.01 — VLAN Concepts](../01-vlan-concepts/README.md) · **Next:** [J.03 — Bridge VLAN Filtering](../03-bridge-vlan-filtering/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
