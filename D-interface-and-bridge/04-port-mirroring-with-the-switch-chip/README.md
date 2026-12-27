<div align="center">

# Port Mirroring with the Switch Chip

*Chapter D — Interface & Bridge | Topic D.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 1 Introduction](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — switch chip overview · [MTCSWE › Module 10 Tools](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) — port mirroring

</div>

## 📝 Overview

Most RouterBOARD devices contain a switch chip that forwards traffic between ports in hardware. Besides speed, it offers features such as port mirroring: copying the traffic of one port to another, where a laptop with Wireshark can capture it. This topic reads the switch chip and mirrors a port.

## 🎯 Why This Matters

Some problems can only be solved by looking at the packets. Mirroring lets you capture traffic of a device that cannot run Wireshark itself, such as a printer, a camera, or a phone on another port.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [D.02 — Bridge Ports and Host Table](../02-bridge-ports-and-host-table/README.md) | Bridge and hardware offload. |

## 📚 Theory

### The switch chip

RouterOS documents the built-in switch chips of RouterBOARD devices and their features: port switching, port mirroring, TX/RX limits, host table, VLAN table, rule table, port isolation, and CPU flow control. Which features exist depends on the chip model. [[1a]] The switch is managed under `/interface/ethernet/switch`. [[1b]]

### Port mirroring

Mirroring copies frames from a `mirror-source` port to a `mirror-target` port. [[1c]] The manual's example:

```routeros
/interface/ethernet/switch set switch1 mirror-source=ether2 mirror-target=ether3
```

CLI reference: [`/interface/ethernet/switch`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/#interface-ethernet-switch-musicswitch) · Source: [[1c]]

The manual warns that a mirror setup involving two switch chips can create a loop and make the device unreachable. [[1c]]

### The hAP lite switch chip

The manual's device table lists the RB941-2nD (hAP lite) with an Atheros8227 switch chip on ether1 to ether4. [[1a]] The feature table marks Port Mirroring as supported on the Atheros8227. [[1a]] The product page names QCA9533-BL3A instead, the same name it gives for the CPU. [[3]] For the feature table, use the type that RouterOS reports: my hAP lite shows `Atheros 8227`. ([MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results)) Step 1 repeats this check on your device.

### Port isolation

The same chip can also stop two ports from talking to each other, for example two tenants who both need the internet. There are three places to do it:

| Where | Setting | Remember |
| --- | --- | --- |
| Switch chip | `forwarding-override` in `/interface/ethernet/switch/port-isolation`: the only ports this port may send to [[1d]] | All switch chips support it, but only between ports of the same chip. [[1d]] |
| Bridge | `horizon`: ports with the same number do not forward traffic to each other [[5]] | Not offloaded on the Atheros8227, so the CPU does the work. [[6a]] |
| Access point | Client isolation | For Wi-Fi clients; see F.04. |

### Capturing on the laptop

The laptop on the target port receives copies of the source port's traffic and can capture them with Wireshark. RouterOS can also capture and stream packets itself with its packet sniffer (Chapter Q). [[2]]

### How it connects

```text
D.04 mirroring ──► Chapter Q packet sniffer and Wireshark
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Switch chip | Read it in Step 1 |
| Source | A device on ether2 (or the uplink) |
| Target | Laptop with Wireshark on ether3 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | There is no switch chip. Capture on the link in GNS3, or use the packet sniffer (Q.05). |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    R["hAP lite<br/>switch chip"]
    SRC["Source device"] ---|"ether2 (mirror source)"| R
    R ---|"ether3 (mirror target)"| PC["Laptop<br/>Wireshark"]
```

## 💻 Method A — CLI

### Step 1 — Read the switch chip

```routeros
/interface/ethernet/switch/print
```

CLI reference: [`/interface/ethernet/switch`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/#interface-ethernet-switch-musicswitch) · Source: [[1a]]

### Step 2 — Mirror a port

```routeros
/interface/ethernet/switch set switch1 mirror-source=ether2 mirror-target=ether3
```

CLI reference: [`/interface/ethernet/switch`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/#interface-ethernet-switch-musicswitch) · Source: [[1c]]

Use the switch name from Step 1.

### Step 3 — Capture

Start Wireshark on the laptop's Ethernet adapter. Generate traffic from the ether2 device and confirm its packets appear.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Switch chip listed | Name and type |
| Wireshark | Frames from the source device |

## 🔄 Reset Before Method B

```routeros
/interface/ethernet/switch set switch1 mirror-source=none mirror-target=none
```

CLI reference: [`/interface/ethernet/switch`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/#interface-ethernet-switch-musicswitch)

`none` is a valid value and the default for both `mirror-source` and `mirror-target`, so this returns the switch to its starting state. [[4]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Open the switch

**Switch → Switch**, open `switch1`.

### Step 2 — Set mirror source and target

Mirror Source `ether2`, Mirror Target `ether3`. **OK**.

### Step 3 — Capture

Same as Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Disable mirroring afterwards.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No mirrored frames | Ports on different switch chips, or chip without mirroring [[1c]] | Check the chip table. |
| Device unreachable after mirroring | Loop through mirrored ports [[1c]] | Remove the mirror locally or reset. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Mirroring depends on the switch chip read in Step 1; the packet sniffer (Q.05) is the software alternative.

## 🔬 Evidence from My Other Labs

The switch chip of the hAP lite was used in a VLAN lab:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Type shown by `/interface/ethernet/switch/print` | `Atheros 8227` | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |
| CPU use while the chip forwards ≈ 37 Mbps | No increase | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/ethernet/switch/print` | Switch chips [[1a]] |
| `mirror-source`, `mirror-target` | Copy traffic to a capture port [[1c]] |
| Chip features vary | Check the chip table [[1a]] |

## 💡 Key Takeaways

- The switch chip, not RouterOS, decides which hardware features exist.
- Mirroring turns any port into a capture point.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why does the mirror target have to be on the same switch chip as the source?</b></summary>

The chip copies the frames itself, so both ports must belong to it. [[1c]]

</details>

<details>
<summary><b>2. You want the frames in the router's own packet sniffer instead of on a laptop. Which target do you set?</b></summary>

`mirror-target=cpu`: the chip then sends the copies to its CPU port. [[1c]]

</details>

<details>
<summary><b>3. Two tenants on ether2 and ether3 must reach only the uplink ether1. Which setting do you use?</b></summary>

`forwarding-override=ether1` on both ports, if all three belong to the same switch chip. [[1d]]

</details>

<details>
<summary><b>4. Why is a packet sniffer on the router sometimes blind to LAN traffic?</b></summary>

Hardware-forwarded frames never reach the CPU. [[6b]] Mirroring or a disabled offload makes them visible.

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Switch Chip Features](https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/): [[1a]] top of the page · [[1b]] Features · [[1c]] Port mirroring · [[1d]] Port isolation
2. [RouterOS Manual — Packet Sniffer](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/)
3. [MikroTik — hAP lite (RB941-2nD) product page](https://mikrotik.com/product/RB941-2nD)
4. [RouterOS CLI Reference — interface/ethernet/switch](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/): [[4]] interface/ethernet/switch
5. [RouterOS CLI Reference — interface/bridge/port](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/): [[5]] interface/bridge/port
6. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[6a]] Atheros8227, Atheros7240 · [[6b]] Bridge hardware offloading

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/ "Switch Chip Features › top of the page"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/#features "Switch Chip Features › Features"
[1c]: https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/#port-mirroring "Switch Chip Features › Port mirroring"
[1d]: https://manual.mikrotik.com/docs/bridging-and-switching/switch-chip-features/#port-isolation "Switch Chip Features › Port isolation"
[2]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/ "Packet Sniffer › top of the page"
[3]: https://mikrotik.com/product/RB941-2nD "hAP lite (RB941-2nD) product page › top of the page"
[4]: https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/switch/#interface-ethernet-switch-rbswitch "interface/ethernet/switch › interface/ethernet/switch"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port "interface/bridge/port › interface/bridge/port"
[6a]: https://manual.mikrotik.com/docs/bridging-and-switching/#atheros8227-atheros7240 "Bridging and Switching › Atheros8227, Atheros7240"
[6b]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-hardware-offloading "Bridging and Switching › Bridge hardware offloading"

---

**Previous:** [D.03 — Spanning Tree Protocol](../03-spanning-tree-protocol/README.md) · **Next:** [D.05 — Bonding](../05-bonding/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
