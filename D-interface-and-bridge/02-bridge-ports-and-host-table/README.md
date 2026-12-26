<div align="center">

# Bridge Ports and Host Table

*Chapter D — Interface & Bridge | Topic D.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 2 Bridging](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — bridge concepts, adding ports · [MTCSWE › Module 1 Introduction](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — MAC learning, RouterOS bridge overview

</div>

## 📝 Overview

C.05 created a bridge to build the LAN. This topic looks inside it: the bridge's own settings, its ports, the host table it learns, and the fast paths that make it quick. It also shows where bridged traffic meets the firewall.

## 🎯 Why This Matters

Most LAN problems on a MikroTik involve the bridge: a port that is not a member, a port in two places, or a firewall rule that never sees bridged traffic. Reading the host table answers "which port is that device on?" without walking to the switch.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | MAC learning. |
| [C.05 — LAN Bridge, IP, and DHCP Server](../../C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) | The bridge you built. |

## 📚 Theory

### What a bridge does

MAC bridges join Ethernet-like networks so that hosts on separate segments act as one LAN. Bridges are transparent: they do not appear in traceroute. [[1a]] To combine ports, RouterOS creates a bridge interface and adds the ports to it. [[1b]]

### Bridge defaults

| Setting | Default [[1c]][[2a]] |
| --- | --- |
| `protocol-mode` | `rstp` |
| `priority` | `0x8000` (32768) |
| `auto-mac` | `yes`: the bridge takes its MAC from a port |
| `ageing-time` | 5 minutes: how long a learned host is kept |
| `fast-forward` | `yes` for new bridges |

### The host table

The bridge keeps a table of learned MAC addresses and the port each was seen on, under `/interface/bridge/host`. [[1d]] Entries that are not seen again are removed after `ageing-time`. [[3]]

### Fast paths

Fast Forward is a faster path for a bridge with exactly two running ports, with hardware offloading, VLAN filtering, and DHCP snooping off. It also disables MAC learning. [[1e]] Fast Forward is disabled when hardware offloading is enabled, because the switch chip then forwards the traffic itself. [[1e]]

> [!WARNING]
> Changing `fast-forward`, `vlan-filtering`, `protocol-mode`, or `igmp-snooping` temporarily disables all bridge ports. [[1b]]

### Hardware offloading

A bridge is a software function that uses the CPU. When the router has a switch chip, the chip can forward the frames between the ports instead, at wire speed. RouterOS then no longer sees these frames, only their statistics. [[1f]] `/interface/bridge/port/print` shows the flag `H` on ports that are offloaded. [[1g]]

Each chip supports only some bridge features. On the Atheros8227 of the hAP lite [[1h]]:

| Bridge feature | Stays in hardware |
| --- | --- |
| STP, RSTP | Yes |
| MSTP | No |
| VLAN filtering | No |
| IGMP snooping, DHCP snooping | No |
| Bonding, horizon | No |

Turn on a feature from the "No" rows and the CPU forwards all frames of the bridge. That is fine for a test, but it costs speed on a small router.

### Bridged traffic and the IP firewall

Traffic between two ports of the same bridge only passes the bridge firewall. To filter it with `/ip/firewall/filter` as well, set `use-ip-firewall=yes` in `/interface/bridge/settings`. [[1i]]

### How it connects

```text
D.02 bridge ──► D.03 STP between bridges ──► Chapter J VLAN filtering on the bridge
            └─► Chapter H firewall: bridged vs routed traffic
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | C.05 or default configuration |
| Devices | Laptop on ether2, a second device (phone over Wi-Fi or a PC on ether3) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Use two virtual machines or two VPCS as clients. There is no switch chip, so no port shows the flag `H`. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
    R ---|"wlan1 or ether3"| D2["Second device<br/>phone or PC"]
```

## 💻 Method A — CLI

### Step 1 — Inspect the bridge

```routeros
/interface/bridge/print detail
/interface/bridge/monitor bridge-lan
```

CLI reference: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/monitor/#interface-bridge-monitor) · Source: [[1j]][[2b]]

Use your bridge's name (`bridge` in the default configuration).

### Step 2 — Inspect the ports

```routeros
/interface/bridge/port/print
/interface/bridge/port/monitor [find]
```

CLI reference: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge/port/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/monitor/#interface-bridge-port-monitor) · Source: [[1k]]

### Step 3 — Read the host table

```routeros
/interface/bridge/host/print
```

CLI reference: [`/interface/bridge/host`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/host/#interface-bridge-host) · Source: [[1l]]

Find the laptop's MAC on ether2. Move the laptop cable to ether3, wait, and print again.

### Step 4 — Check the fast-path counters

```routeros
/interface/bridge/settings/print
```

CLI reference: [`/interface/bridge/settings`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/settings/#interface-bridge-settings) · Source: [[1e]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Laptop MAC | Learned on ether2, then on ether3 after moving [[1d]] |
| Port roles | All ports listed with their status |

## 🔄 Reset Before Method B

Method A only read information. Move the laptop back to ether2.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Bridge settings

**Bridge → Bridge** tab, open the bridge: General and STP tabs.

### Step 2 — Ports

**Bridge → Ports**.

### Step 3 — Hosts

**Bridge → Hosts**. Move the laptop cable and watch the entry change port.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Device on a port gets no DHCP address | Port not a bridge member | `/interface/bridge/port/print`. [[1m]] |
| Firewall rule does not match LAN-to-LAN traffic | Bridged traffic skips the IP firewall | `use-ip-firewall=yes`, or use the bridge filter. [[1i]] |
| All LAN ports dropped briefly | A bridge setting that restarts ports was changed [[1b]] | Expected; avoid changing it remotely. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Hardware offloading and fast paths depend on the switch chip; other models report different flags.

## 🔬 Evidence from My Other Labs

Host table and `H` flag were checked on a CHR and on a hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| MAC learning on `bridge-lan` (CHR) | PC1 on `ether2`, PC3 on `ether4` | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| Plain bridge on the hAP lite | Flag `H` on `ether2`, `ether3`, `ether4` | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |
| Same bridge with VLAN filtering | Flag `H` gone from all ports | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/bridge/host/print` | Which MAC is on which port [[1l]] |
| `ageing-time` 5 min | How long hosts are remembered [[3]] |
| Fast Forward | Two-port fast path; off with hardware offload [[1e]] |
| `use-ip-firewall=yes` | Send bridged traffic through the IP firewall [[1i]] |

## 💡 Key Takeaways

- The host table tells you where a device is plugged in.
- Bridged traffic does not pass the IP firewall unless you ask for it.
- Some bridge settings restart every port; change them locally.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Where do you look to find the port that a device is connected to?</b></summary>

In the bridge host table: `/interface/bridge/host/print` lists each MAC address with its `on-interface`. [[1d]]

</details>

<details>
<summary><b>2. A drop rule in `/ip/firewall/filter` does not stop two PCs on the same bridge. Why?</b></summary>

Bridged traffic does not pass the IP firewall unless `use-ip-firewall=yes` is set. [[1i]]

</details>

<details>
<summary><b>3. The ports lost their `H` flag after a change. What does that mean?</b></summary>

The switch chip no longer forwards the frames; the CPU does. On the hAP lite, VLAN filtering is a common reason. [[1h]]

</details>

<details>
<summary><b>4. Why does Fast Forward not need MAC learning?</b></summary>

It only works with two running ports, so a frame can leave through only one interface. [[1e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[1a]] top of the page · [[1b]] Bridge interface setup · [[1c]] Create a bridge · [[1d]] Hosts table · [[1e]] Fast Forward · [[1f]] Bridge hardware offloading · [[1g]] Switch ports with hardware offloading · [[1h]] Atheros8227, Atheros7240 · [[1i]] Bridge firewall · [[1j]] Monitor the bridge · [[1k]] Bridge port monitoring · [[1l]] Print the hosts table · [[1m]] Add ports to a bridge
2. [RouterOS Manual — Spanning Tree Protocol](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/): [[2a]] Default values · [[2b]] Check the STP status
3. [RouterOS CLI Reference — interface/bridge](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/): [[3]] interface/bridge

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/ "Bridging and Switching › top of the page"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-interface-setup "Bridging and Switching › Bridge interface setup"
[1c]: https://manual.mikrotik.com/docs/bridging-and-switching/#create-a-bridge "Bridging and Switching › Create a bridge"
[1d]: https://manual.mikrotik.com/docs/bridging-and-switching/#hosts-table "Bridging and Switching › Hosts table"
[1e]: https://manual.mikrotik.com/docs/bridging-and-switching/#fast-forward "Bridging and Switching › Fast Forward"
[1f]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-hardware-offloading "Bridging and Switching › Bridge hardware offloading"
[1g]: https://manual.mikrotik.com/docs/bridging-and-switching/#switch-ports-with-hardware-offloading "Bridging and Switching › Switch ports with hardware offloading"
[1h]: https://manual.mikrotik.com/docs/bridging-and-switching/#atheros8227-atheros7240 "Bridging and Switching › Atheros8227, Atheros7240"
[1i]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-firewall "Bridging and Switching › Bridge firewall"
[1j]: https://manual.mikrotik.com/docs/bridging-and-switching/#monitor-the-bridge "Bridging and Switching › Monitor the bridge"
[1k]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-port-monitoring "Bridging and Switching › Bridge port monitoring"
[1l]: https://manual.mikrotik.com/docs/bridging-and-switching/#print-the-hosts-table "Bridging and Switching › Print the hosts table"
[1m]: https://manual.mikrotik.com/docs/bridging-and-switching/#add-ports-to-a-bridge "Bridging and Switching › Add ports to a bridge"
[2a]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#default-values "Spanning Tree Protocol › Default values"
[2b]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#check-the-stp-status "Spanning Tree Protocol › Check the STP status"
[3]: https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge "interface/bridge › interface/bridge"

---

**Previous:** [D.01 — Ethernet Interfaces and MTU](../01-ethernet-interfaces-and-mtu/README.md) · **Next:** [D.03 — Spanning Tree Protocol](../03-spanning-tree-protocol/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
