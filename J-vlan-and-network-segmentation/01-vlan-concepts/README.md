<div align="center">

# VLAN Concepts

*Chapter J — VLAN & Network Segmentation | Topic J.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCSWE › Module 3 VLAN](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — 802.1Q and 802.1ad, tagging concepts · [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — VLAN usage, QinQ

</div>

## 📝 Overview

A VLAN splits one physical network into several separate layer-2 networks. This topic explains the 802.1Q tag, VLAN IDs, tagged and untagged ports, access and trunk ports, and the PVID, before J.02–J.04 configure them.

## 🎯 Why This Matters

Offices separate staff, guests, cameras, and phones without buying a switch for each. VLANs are how that separation is done on shared cables, and how one router port can serve several networks.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [D.02 — Bridge Ports and Host Table](../../D-interface-and-bridge/02-bridge-ports-and-host-table/README.md) | Bridges and ports. |
| [F.04 — Virtual AP Guest Network](../../F-wireless-networking/04-virtual-ap-guest-network/README.md) | Separate subnets for separate groups. |

## 📚 Theory

### The 802.1Q tag

802.1Q inserts a 4-byte VLAN tag into the Ethernet header. [[1a]] Each VLAN is its own network and normally its own subnet; traffic between VLANs needs a router. [[1a]]

The tag sits between the source MAC address and the type field. This is the start of a tagged broadcast frame:

```text
FFFFFFFFFFFF 00005E005301 8100 6063 0800 ...
```

| Bytes | Meaning |
| --- | --- |
| `FFFFFFFFFFFF` | Destination MAC address, here a broadcast |
| `00005E005301` | Source MAC address (example address) |
| `8100` | An 802.1Q tag follows |
| `6063` | Priority 3 and VLAN ID 99 (hexadecimal `063`) |
| `0800` | The type of the original frame, IPv4 |

The manual decodes a frame in the same way. [[2a]] The priority is a 3-bit field with values from 0 to 7. [[3]]

### VLAN IDs

The VLAN ID ranges from 1 to 4094. [[1a]] IDs 0, 1, and 4095 should not be used in generic setups. [[1a]]

### Tagged, untagged, access, trunk

| Term | Meaning |
| --- | --- |
| Tagged | The frame carries a VLAN tag on the wire. [[2b]] |
| Untagged | The tag is removed before the frame leaves the port. [[2b]] |
| Access port | Connects an end device; frames are untagged and belong to one VLAN. [[2c]] |
| Trunk | A link between switches, or a switch and a router, carrying tagged frames for several VLANs. [[1a]][[2c]] |
| PVID | The VLAN that untagged frames arriving on a port are placed into. [[2b]] |

### One ping between two VLANs

PC-20 is in VLAN 20 and pings PC-30 in VLAN 30. Both are connected to the same switch:

| Step | Where | Tag |
| --- | --- | --- |
| 1 | PC-20 sends the frame to its access port | None |
| 2 | The switch puts it in VLAN 20, the PVID of the port, and sends it over the trunk | 20 |
| 3 | The router receives it on its VLAN 20 interface, routes the packet, and sends it back over the same trunk | 30 |
| 4 | The switch removes the tag and sends the frame to PC-30 | None |

The router is needed even though both PCs share a switch. [[1a]]

### Filtering

With bridge VLAN filtering, the bridge checks which VLANs each port may send and receive. `ingress-filtering` drops frames for VLANs a port is not a member of, and `frame-types` limits whether a port accepts tagged, untagged, or both. [[2c]] The manual recommends ingress filtering wherever possible. [[2c]]

### Q-in-Q: a tag inside a tag

A provider can carry the VLANs of a customer through its own network without changing them. It adds a second tag outside the first one [[1b]]:

| Tag | Standard | Type value | Set by |
| --- | --- | --- | --- |
| Outer, service tag | IEEE 802.1ad | `0x88a8` | The provider |
| Inner, customer tag | IEEE 802.1Q | `0x8100` | The customer |

On a router port, put a VLAN interface on top of another one [[1b]]:

```routeros
/interface/vlan
add name=svlan11 vlan-id=11 interface=ether1 use-service-tag=yes
add name=svlan11-12 vlan-id=12 interface=svlan11
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the VLAN interface. |
| `vlan-id` | The VLAN number carried in the tag, 1 to 4094; it must match on every device in that VLAN. |
| `use-service-tag=yes` | Uses the 802.1ad service tag (`0x88a8`) instead of the normal 802.1Q tag. |

Full argument list: [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan)

A bridge checks only the outer tag. With `ether-type=0x88a8` it treats a normal 802.1Q frame as untagged and adds the service tag around it. [[2a]]

### MTU

The tag makes the frame 4 bytes longer. The IP packet inside can still be 1500 bytes, so leave the MTU of a VLAN interface at 1500. RouterOS checks the size with `l2mtu`: a VLAN interface has the `l2mtu` of its parent minus 4 bytes. [[1c]]

Some network cards cannot handle the longer frame. The manual names MTU 1496 as a workaround for them, but it causes fragmentation. [[1c]]

### How it connects

```text
J.01 concepts ──► J.02 VLAN interfaces on a router port ──► J.03 bridge VLAN filtering ──► J.04 inter-VLAN routing and isolation
```

## 🔍 How It Appears in RouterOS

| Concept | RouterOS menu |
| --- | --- |
| A VLAN on a router port (layer 3) | `/interface/vlan` [[1d]] |
| VLAN membership of bridge ports (layer 2) | `/interface/bridge/vlan` [[2c]] |
| PVID, frame types, ingress filtering | `/interface/bridge/port` [[2c]] |
| Turn filtering on | `/interface/bridge set … vlan-filtering=yes` [[2c]] |

```routeros
/interface/vlan/print
/interface/bridge/vlan/print
```

CLI reference: [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan) · [`/interface/bridge/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/vlan/#interface-bridge-vlan)

## 🔬 Evidence from My Other Labs

VLAN tags were captured with Wireshark in a GNS3 lab:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Ping between two VLANs, captured on the trunk | Request with tag 10, then tag 20; reply with tag 20, then tag 10 | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |
| Q-in-Q between two provider routers | Outer tag `802.1ad` 100, inner tag `802.1Q` 10 or 20, 78 bytes | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |
| The same ping on the customer side | One tag, 74 bytes | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| 802.1Q | 4-byte tag in the Ethernet header [[1a]] |
| VLAN ID | 1–4094; avoid 0, 1, 4095 [[1a]] |
| Access / trunk | Untagged one VLAN / tagged many [[1a]][[2b]] |
| PVID | VLAN for untagged ingress frames [[2b]] |
| Ingress filtering | Drop frames for non-member VLANs [[2b]] |

## 💡 Key Takeaways

- One VLAN = one broadcast domain = usually one subnet.
- Between VLANs, traffic must be routed, which is where the firewall applies.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. PC-20 and PC-30 have addresses of the same subnet but are in different VLANs of one switch. Can they ping each other?</b></summary>

No. Each VLAN is its own broadcast domain, and traffic between VLANs needs a router. [[1a]]

</details>

<details>
<summary><b>2. Why should you not use VLAN 1 for your own networks?</b></summary>

It is the default PVID of every bridge port and of the bridge itself, so untagged frames end up in it without any configuration. [[1a]]

</details>

<details>
<summary><b>3. An access port has `pvid=20`. A frame arrives with tag 40. Does the port change the tag to 20?</b></summary>

No. The PVID applies only to untagged frames. The bridge VLAN table decides about the tagged frame. [[2c]]

</details>

<details>
<summary><b>4. Which tag does a provider switch look at in a Q-in-Q frame?</b></summary>

The outer one. The bridge ignores all other tags. [[2a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — VLAN](https://manual.mikrotik.com/docs/bridging-and-switching/vlan/): [[1a]] 802.1Q · [[1b]] Q-in-Q · [[1c]] MTU · [[1d]] Route between VLANs
2. [RouterOS Manual — Bridge VLAN Table](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/): [[2a]] VLAN Tunnelling setup · [[2b]] Background · [[2c]] Trunk/Access port setup
3. [RouterOS Manual — WMM and VLAN priority](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/wmm-and-vlan-priority/): [[3]] How VLAN priority works

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#8021q "VLAN › 802.1Q"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#q-in-q "VLAN › Q-in-Q"
[1c]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#mtu "VLAN › MTU"
[1d]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#route-between-vlans "VLAN › Route between VLANs"
[2a]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/#vlan-tunnelling-setup "Bridge VLAN Table › VLAN Tunnelling setup"
[2b]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/#background "Bridge VLAN Table › Background"
[2c]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/#trunkaccess-port-setup "Bridge VLAN Table › Trunk/Access port setup"
[3]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/wmm-and-vlan-priority/#how-vlan-priority-works "WMM and VLAN priority › How VLAN priority works"

---

**Previous:** [I.03 — Redirect, Netmap, and NAT Helpers](../../I-network-address-translation/03-redirect-netmap-and-nat-helpers/README.md) · **Next:** [J.02 — VLAN Interfaces on a Router](../02-vlan-interfaces-on-a-router/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
