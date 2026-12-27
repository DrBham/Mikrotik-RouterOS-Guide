<div align="center">

# Bridge VLAN Filtering

*Chapter J — VLAN & Network Segmentation | Topic J.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 3 VLAN](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — VLANs in bridge interfaces, port-based VLAN · [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — VLAN and switch chip configuration

</div>

## 📝 Overview

This topic makes a MikroTik behave as a VLAN switch: one trunk port, two access ports in different VLANs, and a management VLAN to reach the device itself. It follows MikroTik's basic VLAN switching guide.

## 🎯 Why This Matters

Bridge VLAN filtering is the recommended way to do layer-2 VLANs on RouterOS. [[1]] It is also the easiest place to lock yourself out of a router, so the order of the steps is part of the lesson.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [J.01 — VLAN Concepts](../01-vlan-concepts/README.md) | PVID, tagged, untagged. |
| [A.04 — RouterOS CLI Basics](../../A-mikrotik-fundamentals/04-routeros-cli-basics/README.md) | Safe mode. |

## 📚 Theory

### The manual's configuration

Trunk on ether1 (VLANs 20, 30, 99), access ports ether2 (VLAN 20) and ether3 (VLAN 30), management on VLAN 99 [[2a]]:

```routeros
/interface/bridge add name=bridge1 frame-types=admit-only-vlan-tagged
/interface/bridge/port add bridge=bridge1 interface=ether1 frame-types=admit-only-vlan-tagged
/interface/bridge/port add bridge=bridge1 interface=ether2 pvid=20 frame-types=admit-only-untagged-and-priority-tagged
/interface/bridge/port add bridge=bridge1 interface=ether3 pvid=30 frame-types=admit-only-untagged-and-priority-tagged
/interface/bridge/vlan add bridge=bridge1 tagged=ether1 vlan-ids=20
/interface/bridge/vlan add bridge=bridge1 tagged=ether1 vlan-ids=30
/interface/bridge/vlan add bridge=bridge1 tagged=ether1,bridge1 vlan-ids=99
/interface/vlan add interface=bridge1 vlan-id=99 name=MGMT
/ip/address add address=192.168.99.1/24 interface=MGMT
/interface/bridge set bridge1 vlan-filtering=yes
```

| Parameter | What it does here |
| --- | --- |
| `name=bridge1` | Name of the new bridge interface. |
| `frame-types=admit-only-vlan-tagged` | The bridge interface itself (the router's own port) accepts only tagged frames. |
| `frame-types=admit-only-vlan-tagged` | The port accepts only tagged frames, as a trunk port should. |
| `frame-types=admit-only-untagged-and-priority-tagged` | The port accepts only untagged frames, as an access port should. |
| `name=MGMT` | Name of the VLAN interface. |
| `address=192.168.99.1/24` | The router's address and prefix length on that interface. |

Full argument list: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/vlan/#interface-bridge-vlan) · [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

| Line | Meaning |
| --- | --- |
| `pvid=20` with untagged frame type | Access port for VLAN 20; it is added as an untagged member automatically. [[3a]] |
| `/interface/bridge/vlan … tagged=ether1` | VLAN carried tagged on the trunk. [[3b]] |
| `tagged=ether1,bridge1 vlan-ids=99` | VLAN 99 also reaches the router's CPU (the bridge itself). [[2a]][[3a]] |
| `/interface/vlan … MGMT` + address | How you manage the device on VLAN 99. [[2a]] |
| `vlan-filtering=yes` last | Filtering starts only after management works. [[3a]] |

### Order matters

The manual warns not to enable VLAN filtering before management access is configured, because you can be locked out. [[3a]] It also warns against putting several VLAN IDs on one access-port entry, which leaks VLANs to access ports. [[3a]] Changing `vlan-filtering` also restarts all bridge ports. [[4a]]

### Hardware

On devices whose switch chip supports it, VLAN switching runs in hardware; on multi-chip devices it only does so between ports on the same chip. [[2b]]

The hAP lite has an Atheros 8227 switch chip on `ether1` to `ether4`. [[5]] This chip cannot combine bridge VLAN filtering with hardware offloading, so the CPU forwards all frames as soon as you turn filtering on. [[4b]] Everything works, but it costs CPU time. The next section shows the method the manual recommends for this chip.

### The switch chip method

On devices such as the hAP lite, the manual sets up the same trunk and access ports in the switch chip. The bridge keeps `vlan-filtering=no`. [[2b]]

```routeros
/interface/bridge/add name=bridge1
/interface/bridge/port/add bridge=bridge1 interface=ether1
/interface/bridge/port/add bridge=bridge1 interface=ether2
/interface/bridge/port/add bridge=bridge1 interface=ether3
/interface/ethernet/switch/vlan/add ports=ether1,ether2 switch=switch1 vlan-id=20
/interface/ethernet/switch/vlan/add ports=ether1,ether3 switch=switch1 vlan-id=30
/interface/ethernet/switch/vlan/add ports=ether1,switch1-cpu switch=switch1 vlan-id=99
/interface/vlan/add interface=bridge1 vlan-id=99 name=MGMT
/ip/address/add address=192.168.99.1/24 interface=MGMT
/interface/ethernet/switch/port/set ether1 vlan-mode=secure vlan-header=add-if-missing
/interface/ethernet/switch/port/set ether2 vlan-mode=secure vlan-header=always-strip default-vlan-id=20
/interface/ethernet/switch/port/set ether3 vlan-mode=secure vlan-header=always-strip default-vlan-id=30
/interface/ethernet/switch/port/set switch1-cpu vlan-mode=secure vlan-header=leave-as-is
```

| Parameter | What it does here |
| --- | --- |
| `switch=switch1` | The switch chip that holds the entry. |
| `vlan-mode=secure` | The switch follows its VLAN table strictly and drops everything the table does not allow. |
| `vlan-header=add-if-missing` | Frames leave with a tag, as a trunk port needs. |
| `vlan-header=always-strip` | Frames leave without a tag, as an access port needs. |
| `vlan-header=leave-as-is` | The tag is not changed on the way to the CPU. |

Full argument list: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/ethernet/switch/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/vlan/#interface-ethernet-switch-musicswitch-vlan) · [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/ethernet/switch/port`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/port/#interface-ethernet-switch-musicswitch-port)

| Question | Bridge VLAN filtering | Switch chip |
| --- | --- | --- |
| Who forwards the frames on a hAP lite? | The CPU | The switch chip |
| Where is the PVID? | `pvid` of the bridge port | `default-vlan-id` of the switch port |
| How does the router reach a VLAN? | `bridge1` is a tagged member | `switch1-cpu` is a member |
| Is it the same on every device? | Yes | No, it depends on the chip [[5]] |

The lab below uses bridge VLAN filtering, because it also runs on CHR. Use the switch chip method when a hAP lite has to move a lot of traffic between its ports.

### How it connects

```text
Builds on   J.01 VLAN Concepts · A.04 RouterOS CLI Basics
This topic  J.03 Bridge VLAN Filtering
Leads to    J.04 Inter-VLAN Routing and Isolation
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | hAP lite or CHR (R2 in J.02) |
| Starting state | Empty configuration (A.05) |
| Management | MAC WinBox until the MGMT VLAN works |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | It is R2 of J.02. There is no switch chip, so only the bridge method works. |
| hAP lite | ✅ Yes | Both methods work. For the test in Step 4, R1 is a CHR with a cable to `ether1`. |

**Topology**

```mermaid
flowchart LR
    SW["hAP lite or CHR<br/>bridge1, VLAN filtering"]
    SW ---|"ether1 trunk<br/>VLAN 20, 30, 99"| UPL["Router or trunk uplink"]
    SW ---|"ether2 access VLAN 20"| P20["PC-20"]
    SW ---|"ether3 access VLAN 30"| P30["PC-30"]
    SW ---|"MGMT VLAN 99"| SW
```

> [!WARNING]
> Use safe mode (Ctrl+X). Work from `ether4` of the hAP lite or from the GNS3 console. `ether4` is not in the bridge, so filtering cannot lock it out. [[3a]]

## 💻 Method A — CLI

### Step 1 — Bridge and ports

Enter the first four commands. [[2a]]

### Step 2 — VLAN table

Enter the three `/interface/bridge/vlan` commands, then:

```routeros
/interface/bridge/vlan/print
```

CLI reference: [`/interface/bridge/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/vlan/#interface-bridge-vlan) · Source: [[3a]]

The access ports appear as dynamic untagged members.

### Step 3 — Management VLAN

Enter the MGMT VLAN interface and address commands. [[2a]]

### Step 4 — Enable filtering

```routeros
/interface/bridge set bridge1 vlan-filtering=yes
```

Source: [[2a]]

Test the management address from R1 of J.02. It needs an interface in VLAN 99:

```routeros
/interface/vlan/add name=VLAN99 vlan-id=99 interface=ether1
/ip/address/add address=192.168.99.2/24 interface=VLAN99
/ping 192.168.99.1 count=3
```

| Parameter | What it does here |
| --- | --- |
| `name=VLAN99` | Name of the VLAN interface. |
| `address=192.168.99.2/24` | The router's address and prefix length on that interface. |

Full argument list: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Port on ether2 | Only VLAN 20 traffic |
| ether2 ↔ ether3 | No direct layer-2 traffic |
| `192.168.99.1` | Reachable only via VLAN 99 |

## 🔄 Reset Before Method B

Reset to an empty configuration (A.05) and reconnect by MAC.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Bridge and ports

**Bridge → +** `bridge1` (VLAN tab: Frame Types `admit only VLAN tagged`, VLAN Filtering **off**). **Ports**: ether1 (admit only VLAN tagged), ether2 PVID 20 and ether3 PVID 30 (admit only untagged and priority tagged).

### Step 2 — VLANs

**Bridge → VLANs → +**: 20 tagged ether1; 30 tagged ether1; 99 tagged ether1, bridge1.

### Step 3 — Management, then filtering

**Interfaces → + VLAN** `MGMT` 99 on bridge1, address `192.168.99.1/24`. Last: tick **VLAN Filtering** on bridge1.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Locked out after enabling filtering | Management VLAN missing on the bridge | Safe mode, or reset. [[3a]] |
| Access ports see each other's traffic | Several VLAN IDs in one access entry | One entry per access VLAN. [[3a]] |
| PVID seems ignored | Filtering not enabled yet | PVID only works with filtering on. [[3a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Mistakes while enabling VLAN filtering can cut management access; keep MAC WinBox or safe mode ready.

## 🔬 Evidence from My Other Labs

Both methods were compared on a hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| H flag with bridge VLAN filtering | Gone from all ports | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |
| H flag with the switch chip method | Present on all ports | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |
| Extra CPU use at about 37 Mbps, bridge VLAN filtering | 5.0 percentage points | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |
| Extra CPU use at about 37 Mbps, switch chip | 0 | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `pvid=` + untagged frame types | Access port [[2a]] |
| `/interface/bridge/vlan tagged=` | Trunk membership [[2a]] |
| `tagged=…,bridge1` | Lets the router itself use the VLAN [[2a]] |
| `vlan-filtering=yes` last | Avoid lockout [[3a]] |

## 💡 Key Takeaways

- Build management access before turning on filtering.
- One VLAN per access port; trunks carry many.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Which command must come last, and why?</b></summary>

`vlan-filtering=yes`. Before the management VLAN works, it can cut your access to the device. [[3a]]

</details>

<details>
<summary><b>2. Why is `bridge1` listed as a tagged member of VLAN 99 but not of VLAN 20?</b></summary>

The bridge interface is the port to the router's own CPU. Only the management VLAN needs it. [[3b]]

</details>

<details>
<summary><b>3. You add one entry with `untagged=ether2,ether3 vlan-ids=20,30`. What goes wrong?</b></summary>

Both VLANs leave through both access ports, so traffic leaks between them. [[3a]]

</details>

<details>
<summary><b>4. The H flag disappears from all ports of the hAP lite after you turn filtering on. Is it broken?</b></summary>

No. This switch chip cannot filter VLANs for the bridge, so the CPU forwards the frames. [[4b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — VLAN](https://manual.mikrotik.com/docs/bridging-and-switching/vlan/): [[1]] Layer 2 VLAN switching
2. [RouterOS Manual — Basic VLAN switching](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/basic-vlan-switching/): [[2a]] Other devices without a built-in switch chip · [[2b]] Other devices with a built-in switch chip
3. [RouterOS Manual — Bridge VLAN Table](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/): [[3a]] Trunk/Access port setup · [[3b]] Background
4. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[4a]] Bridge interface setup · [[4b]] Bridge VLAN filtering
5. [RouterOS Manual — Switch Chip Features](https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/)

[1]: https://manual.mikrotik.com/docs/bridging-and-switching/vlan/#layer-2-vlan-switching "VLAN › Layer 2 VLAN switching"
[2a]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/basic-vlan-switching/#other-devices-without-a-built-in-switch-chip "Basic VLAN switching › Other devices without a built-in switch chip"
[2b]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/basic-vlan-switching/#other-devices-with-a-built-in-switch-chip "Basic VLAN switching › Other devices with a built-in switch chip"
[3a]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/#trunkaccess-port-setup "Bridge VLAN Table › Trunk/Access port setup"
[3b]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/bridge-vlan-table/#background "Bridge VLAN Table › Background"
[4a]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-interface-setup "Bridging and Switching › Bridge interface setup"
[4b]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-vlan-filtering "Bridging and Switching › Bridge VLAN filtering"
[5]: https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/ "Switch Chip Features › top of the page"

---

**Previous:** [J.02 — VLAN Interfaces on a Router](../02-vlan-interfaces-on-a-router/README.md) · **Next:** [J.04 — Inter-VLAN Routing and Isolation](../04-inter-vlan-routing-and-isolation/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
