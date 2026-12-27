<div align="center">

# VLAN Interfaces on a Router

*Chapter J — VLAN & Network Segmentation | Topic J.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 3 VLAN](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — RouterOS VLAN interfaces, router on a stick · [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — VLAN and its usage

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

| Parameter | What it does here |
| --- | --- |
| `name=VLAN2` | Name of the VLAN interface. |

Full argument list: [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · Source: [[1b]]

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

| Parameter | What it does here |
| --- | --- |
| `list=LAN` | The list that the interface joins. |

Full argument list: [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member)

A guest VLAN stays outside. J.04 shows the rules for it.

### Lab without a managed switch

A workstation normally sends untagged frames, so something has to add the tags. [[5]] A second MikroTik device or a CHR can do it. This lab uses two CHRs in GNS3, so no special hardware is needed.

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

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as R2. R1 is then a CHR, and it needs a cable to the hAP lite. |

**Prepare R2.** Paste this into the GNS3 console of R2. It makes `ether1` the trunk and `ether2` and `ether3` the access ports. [[6]] J.03 explains every line.

```routeros
/interface/bridge/add name=bridge1
/interface/bridge/port/add bridge=bridge1 interface=ether1 frame-types=admit-only-vlan-tagged
/interface/bridge/port/add bridge=bridge1 interface=ether2 pvid=20 frame-types=admit-only-untagged-and-priority-tagged
/interface/bridge/port/add bridge=bridge1 interface=ether3 pvid=30 frame-types=admit-only-untagged-and-priority-tagged
/interface/bridge/vlan/add bridge=bridge1 tagged=ether1 vlan-ids=20
/interface/bridge/vlan/add bridge=bridge1 tagged=ether1 vlan-ids=30
/interface/bridge/set bridge1 vlan-filtering=yes
```

| Parameter | What it does here |
| --- | --- |
| `name=bridge1` | Name of the new bridge interface. |
| `bridge=bridge1` | The bridge the port joins. |
| `frame-types=admit-only-vlan-tagged` | The port accepts only tagged frames, as a trunk port should. |
| `pvid` | The VLAN that untagged frames arriving on this port are put into. |
| `frame-types=admit-only-untagged-and-priority-tagged` | The port accepts only untagged frames, as an access port should. |
| `bridge=bridge1` | The bridge the entry belongs to. |
| `tagged=ether1` | Ports that carry this VLAN with a tag. |
| `vlan-ids` | The VLAN the entry is about. |
| `vlan-filtering=yes` | Turns VLAN filtering on; from now on the bridge VLAN table decides which VLAN may use which port. |

Full argument list: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/vlan/#interface-bridge-vlan)

## 💻 Method A — CLI

On R1.

### Step 1 — VLAN interfaces

```routeros
/interface/vlan add name=VLAN20 vlan-id=20 interface=ether1 disabled=no
/interface/vlan add name=VLAN30 vlan-id=30 interface=ether1 disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the VLAN interface. |

Full argument list: [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan) · Source: [[1b]]

### Step 2 — Addresses

```routeros
/ip/address add address=10.10.20.1/24 interface=VLAN20
/ip/address add address=10.10.30.1/24 interface=VLAN30
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · Source: [[1b]]

### Step 3 — DHCP per VLAN

```routeros
/ip/dhcp-server/setup
```

CLI reference: [`/ip/dhcp-server/setup`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/setup/#ip-dhcp-server-setup)

Run it once for `VLAN20` and once for `VLAN30`. [[2]]

### Step 4 — Test

PC-20 gets `10.10.20.x`, PC-30 gets `10.10.30.x`, and each can ping the other through R1. Two signs prove that a router is in between: the TTL of the replies is one lower than inside a VLAN, and a traceroute shows `10.10.20.1` as the first hop.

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

CLI reference: [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan)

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

## 🔬 Evidence from My Other Labs

The same design was tested with two CHR routers in GNS3:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Ping inside one VLAN | 5/5 replies, `ttl=64` | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |
| Ping to the other VLAN without the router | `host not reachable` | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |
| Ping to the other VLAN through the router | 5/5 replies, `ttl=63`; the first hop is the router | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/vlan add vlan-id= interface=` | Tagged sub-interface [[1b]] |
| Address per VLAN | Router is the gateway of each VLAN [[1b]] |
| Inter-VLAN routing | Automatic between VLAN interfaces [[1b]] |

## 💡 Key Takeaways

- A VLAN interface is a normal interface for IP, DHCP, and firewall purposes.
- Routing between VLANs is on unless the firewall says otherwise.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Which address do the PCs in VLAN 30 use as their gateway?</b></summary>

The address of the router in their own VLAN, `10.10.30.1`. [[1b]]

</details>

<details>
<summary><b>2. Can `ether1` carry traffic without a tag at the same time?</b></summary>

Yes. Untagged traffic belongs to `ether1` itself, tagged traffic to the VLAN interfaces. The manual shows a router that uses the port without a VLAN next to two that use VLAN 2. [[1c]]

</details>

<details>
<summary><b>3. After the lab, PC-20 can reach PC-30. Is that a mistake?</b></summary>

No. Without firewall rules, the router routes between all its VLANs. [[1b]] J.04 limits it.

</details>

<details>
<summary><b>4. You need a VLAN on a port that is already in a bridge. Where do you create the VLAN interface?</b></summary>

On the bridge, not on the port. [[3]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — VLAN](https://manual.mikrotik.com/docs/bridging-and-switching/vlan/): [[1a]] top of the page · [[1b]] Route between VLANs · [[1c]] Connect routers in a VLAN
2. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[2]] Setup
3. [RouterOS Manual — Layer2 misconfiguration](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/layer2-misconfiguration/): [[3]] VLAN interface on a slave interface
4. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[4a]] Protect the router · [[4b]] Keep a guest network away from the local network
5. [RouterOS Manual — Bridge VLAN Table](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/): [[5]] Trunk/Access port setup
6. [RouterOS Manual — Basic VLAN Switching](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/basic-vlan-switching/): [[6]] Other devices without a built-in switch chip

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/ "VLAN › top of the page"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#route-between-vlans "VLAN › Route between VLANs"
[1c]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#connect-routers-in-a-vlan "VLAN › Connect routers in a VLAN"
[2]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#setup "DHCP Server › Setup"
[3]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/layer2-misconfiguration/#vlan-interface-on-a-slave-interface "Layer2 misconfiguration › VLAN interface on a slave interface"
[4a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-router "Filter › Protect the router"
[4b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#keep-a-guest-network-away-from-the-local-network "Filter › Keep a guest network away from the local network"
[5]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/#trunkaccess-port-setup "Bridge VLAN Table › Trunk/Access port setup"
[6]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/basic-vlan-switching/#other-devices-without-a-built-in-switch-chip "Basic VLAN Switching › Other devices without a built-in switch chip"

---

**Previous:** [J.01 — VLAN Concepts](../01-vlan-concepts/README.md) · **Next:** [J.03 — Bridge VLAN Filtering](../03-bridge-vlan-filtering/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
