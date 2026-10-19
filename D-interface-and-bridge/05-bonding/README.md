<div align="center">

# Bonding

*Chapter D — Interface & Bridge | Topic D.05*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 5 Link Aggregation](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — bonding modes, static link aggregation

</div>

## 📝 Overview

Bonding joins two or more Ethernet links into one virtual interface, for redundancy and, in some modes, more capacity. This topic connects two routers with two cables, bonds them, and pulls one cable out while traffic keeps flowing.

## 🎯 Why This Matters

A single cable between a router and a core switch is a single point of failure. A bond keeps the link up when one cable, port, or transceiver fails.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [D.01 — Ethernet Interfaces and MTU](../01-ethernet-interfaces-and-mtu/README.md) | Link state of the member ports. |
| [D.03 — Spanning Tree Protocol](../03-spanning-tree-protocol/README.md) | Why two plain cables would form a loop. |

## 📚 Theory

### What a bond is

Bonding joins Ethernet-like interfaces into one virtual interface. [[1a]] The member interfaces (slaves) must not have IP addresses of their own; the address goes on the bond. [[1b]] The manual warns that in most modes a bond is not faster than one link for a single connection. [[1a]]

### Modes

| Mode | Behaviour [[1c]] |
| --- | --- |
| `balance-rr` | Default. The only mode that spreads one connection's packets over several links. |
| `active-backup` | One link active, the others wait; `primary=` chooses the active one. |
| `802.3ad` | LACP, negotiated with the switch. |
| `balance-xor` | Needs a static LAG on the switch. |
| `balance-tlb`, `balance-alb` | Balance outgoing traffic; `alb` also balances incoming IPv4 using ARP. |
| `broadcast` | Sends everything on all links. |

### Which mode for which job

| Situation | Mode | Reason |
| --- | --- | --- |
| Managed switch with LACP at the other end | `802.3ad` | Both ends agree on the links automatically. [[1d]] |
| Two switches, one cable to each | `active-backup` | The MAC address of the bond is on one port only, so the switches are not confused. [[1e]] |
| Two routers, connected directly, one large transfer | `balance-rr` | The only mode that spreads one connection over several links; packets can arrive out of order. [[1f]] |

If you leave `mode` out, RouterOS uses `balance-rr`. [[1b]]

### Link monitoring

`link-monitoring` decides how a failed member is detected: `mii` (default, every 100 ms) watches the link state; `arp` sends ARP requests to `arp-ip-targets`; `none` turns both off. [[1g]] The manual notes that ARP monitoring does not work correctly in `active-backup` between two directly connected routers, and should not be used with `802.3ad`. [[1e]] With ARP monitoring, give several targets, because one failed target looks like all links failing. [[1h]]

### How it connects

```text
D.05 bonding ──► N.03 VRRP (redundant router) ──► N.01 redundant uplink
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3 (or the hAP lite and a CHR) |
| Links | ether1↔ether1 and ether2↔ether2, both removed from any bridge |
| Addresses | `172.16.0.1/24` and `172.16.0.2/24` on the bond (from the manual) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs with two links. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as one of the two routers. The other one is always a CHR, and it needs a cable to the hAP lite. |

**Topology**

```mermaid
flowchart LR
    R1["Router 1<br/>bond 172.16.0.1/24"]
    R1 ---|"ether1 to ether1"| R2["Router 2<br/>bond 172.16.0.2/24"]
    R1 ---|"ether2 to ether2"| R2
```

## 💻 Method A — CLI

### Step 1 — Create the bond on both routers

```routeros
/interface/bonding/add name=bond1 slaves=ether1,ether2 mode=active-backup primary=ether1
```

Source: [[1e]]

Router 1 address:

```routeros
/ip/address/add address=172.16.0.1/24 interface=bond1
```

| Parameter | What it does here |
| --- | --- |
| `name=bond1` | Name of the bonding interface; the address goes on this interface, not on its ports. |
| `address=172.16.0.1/24` | The router's address and prefix length on that interface. |

Full argument list: [`/interface/bonding`](https://manual.mikrotik.com/docs/cli-reference/interface/bonding/#interface-bonding) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Router 2: the same bond, address `172.16.0.2/24`. [[1b]]

### Step 2 — Check the bond

```routeros
/interface/bonding/monitor bond1
/ping 172.16.0.2
```

CLI reference: [`/interface/bonding/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/bonding/monitor/#interface-bonding-monitor) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · Source: [[1b]]

`active-ports` shows ether1.

### Step 3 — Pull a cable

Run a continuous ping, then disconnect the ether1 cable. The monitor shows ether2 active and the ping continues after a short pause.

On CHRs in GNS3, first check that the bond notices the failure. MII monitoring looks only at the link state of the local interface; if the driver does not report it, the link always looks up. [[1i]] When ether1 stays in `active-ports` after you suspend the link, disable ether1 on **both** routers instead:

```routeros
/interface/ethernet/disable ether1
/interface/ethernet/enable ether1
```

CLI reference: [`/interface/ethernet`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/#interface-ethernet)

The second command ends the test.

### Step 4 — Try balance-rr

```routeros
/interface/bonding/set bond1 mode=balance-rr
```

CLI reference: [`/interface/bonding`](https://manual.mikrotik.com/docs/cli-reference/interface/bonding/#interface-bonding) · Source: [[1f]]

Repeat on both routers and compare with a bandwidth test (Q.06).

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Ping over the bond | Works |
| ether1 unplugged | ether2 active, ping continues |

## 🔄 Reset Before Method B

```routeros
/ip/address/remove [find interface=bond1]
/interface/bonding/remove bond1
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/bonding`](https://manual.mikrotik.com/docs/cli-reference/interface/bonding/#interface-bonding)

on both routers.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Bonding interface

**Interfaces → + → Bonding**: Slaves `ether1`, `ether2`; Mode `active backup`; Primary `ether1`.

### Step 2 — Address and status

**IP → Addresses** on `bond1`; open the bond's **Status** tab while unplugging a cable.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Bond up, no traffic | Address left on a member port | Addresses belong on the bond. [[1b]] |
| Failover not detected | ARP monitoring with direct links in active-backup | Use MII. [[1e]] |
| LACP never forms | Switch not configured for LACP | `802.3ad` needs LACP on both ends. [[1d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- ARP monitoring does not work correctly in `active-backup` between two directly connected routers.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/bonding/add slaves= mode=` | Create a bond [[1b]] |
| `active-backup` + `primary=` | Redundancy [[1e]] |
| `802.3ad` | LACP to a switch [[1d]] |
| `link-monitoring=mii` | Default detection [[1i]] |
| `/interface/bonding/monitor` | Active and inactive ports [[1j]] |

## 💡 Key Takeaways

- Bonding is mainly about redundancy; one connection rarely gets faster.
- Put the address on the bond, never on its members.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You bond two 1 Gbps links with LACP. How fast is one download?</b></summary>

At most 1 Gbps. A hash of the packet headers assigns each connection to one link. [[1d]]

</details>

<details>
<summary><b>2. Where does the IP address go?</b></summary>

On the bond. The member interfaces must not have addresses of their own. [[1b]]

</details>

<details>
<summary><b>3. The path behind a media converter breaks, but the port stays up. Which monitoring type notices it?</b></summary>

ARP monitoring. MII monitoring only looks at the local link state. [[1i]]

</details>

<details>
<summary><b>4. `monitor` shows no `lacp-partner-system-id`. What does that tell you?</b></summary>

The other end does not run LACP on these links. [[1d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bonding](https://manual.mikrotik.com/docs/high-availability-solutions/bonding/): [[1a]] top of the page · [[1b]] Join two links between two routers · [[1c]] Bonding modes · [[1d]] 802.3ad · [[1e]] active-backup · [[1f]] balance-rr · [[1g]] Monitor the links · [[1h]] ARP monitoring · [[1i]] MII monitoring · [[1j]] Check the state of a bond

[1a]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/ "Bonding › top of the page"
[1b]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#join-two-links-between-two-routers "Bonding › Join two links between two routers"
[1c]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#bonding-modes "Bonding › Bonding modes"
[1d]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#8023ad "Bonding › 802.3ad"
[1e]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#active-backup "Bonding › active-backup"
[1f]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#balance-rr "Bonding › balance-rr"
[1g]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#monitor-the-links "Bonding › Monitor the links"
[1h]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#arp-monitoring "Bonding › ARP monitoring"
[1i]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#mii-monitoring "Bonding › MII monitoring"
[1j]: https://manual.mikrotik.com/docs/high-availability-solutions/bonding/#check-the-state-of-a-bond "Bonding › Check the state of a bond"

---

**Previous:** [D.04 — Port Mirroring with the Switch Chip](../04-port-mirroring-with-the-switch-chip/README.md) · **Next:** [Chapter E — DHCP & Network Services](../../E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
