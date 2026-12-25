<div align="center">

# Ethernet Interfaces and MTU

*Chapter D — Interface & Bridge | Topic D.01*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 2 MTU](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — MTU, L2MTU, jumbo frames · [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — interface traffic monitor

</div>

## 📝 Overview

Every RouterOS configuration starts at the physical port. This topic reads an Ethernet port's link state, speed, negotiation, error counters, and MTU, and tests the cable, so that layer 1 and 2 problems can be ruled in or out before anything else.

## 🎯 Why This Matters

A port at the wrong speed, a damaged cable, or a mismatched MTU produce symptoms that look like routing or firewall problems: slow transfers, some websites failing, random drops. C.07 started troubleshooting at layer 3; this topic covers the layers below it.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | Ethernet frames and the 1500-byte limit. |
| [C.07 — Verify and Troubleshoot Connectivity](../../C-basic-internet-connectivity/07-verify-and-troubleshoot-connectivity/README.md) | The layer-by-layer test order. |

## 📚 Theory

### Auto-negotiation and speed

`auto-negotiation` is on by default. The manual warns against disabling it on only one end of a link, and gigabit and faster copper links cannot work with it disabled. [[1a]] `advertise` limits which link modes are offered during negotiation; `speed` sets a fixed link mode and only applies when negotiation is off. [[1b]] Each link mode includes the duplex mode, for example `100M-baseT-full`, so there is no separate duplex setting. [[1b]]

When only one end is forced to 100 Mbps full duplex, the link still comes up, but the other end runs in half duplex. [[1a]] The port looks healthy and the link is slow, so check `full-duplex` in the monitor output as well as `rate`.

### Monitoring a port

`/interface/ethernet/monitor` shows the link `status` (`link-ok`, `no-link`, `unknown`), the negotiation result, the `rate`, duplex, and what both ends advertised. [[1c]] The statistics include error counters such as `rx-fcs-error` and `rx-too-long`. [[1d]] `rx-fcs-error` counts received frames with an incorrect checksum. [[5]] A counter that keeps growing means that frames are damaged on the way, so test the cable and the connectors first.

### Traffic on a port

The monitor shows the state of the link. `/interface/monitor-traffic` shows what passes through it, as packets and bits per second: [[6a]]

```routeros
/interface/monitor-traffic ether1,ether2 duration=5
```

CLI reference: [`/interface/monitor-traffic`](https://manual.mikrotik.com/docs/cli-reference/interface/monitor-traffic/#interface-monitor-traffic)

Several interfaces appear side by side, and `aggregate` shows the whole router. Use it to see whether a new VLAN or bridge port passes traffic at all. To see which device or connection causes the traffic, use Torch (C.07). [[6a]]

`rx-drops-per-second` and `tx-drops-per-second` in the same output should stay at 0. The counter `tx-queue-drops-per-second` belongs to the queues (Chapter K), not to the cable. [[6b]]

### Cable test

`cable-test` checks the copper pairs of a port. It names the damaged pair, the distance to the fault, and whether the pair is open or shorted. The manual's device list includes the RB941-2nD (hAP lite). [[1e]]

Example: `cable-pairs: open:4,open:4,open:4,open:4` on a port without link means that all pairs end after 4 metres. The far end is unplugged, or the whole cable is cut there. [[1e]]

### MTU and L2MTU

| Setting | Layer | Meaning |
| --- | --- | --- |
| `mtu` | 3 | Largest IP packet the interface sends; default 1500. [[5]][[2a]] |
| `l2mtu` | 2 | Largest frame without the MAC header; room for VLAN tags and other layer-2 headers. [[2b]] |

The maximum supported values appear as read-only `max-l2mtu`. [[2b]] Changing the L2MTU reloads all interfaces, which drops every link for a moment. [[2b]] A mismatch shows up as large packets failing while small ones work; ping with `do-not-fragment` and increasing `size` finds the limit. [[3]]

### Jumbo frames

A frame larger than the Ethernet standard is a jumbo (or giant) frame; one that is only slightly larger is a baby jumbo frame. [[2c]] Larger packets mean less protocol overhead and less work for the CPU. [[2c]] The condition is strict: every device on the path, switches included, must forward the larger frames. [[2c]] So leave `mtu` at 1500 on a normal LAN, and raise it only on links where you control both ends and the switch between them. On such a link, raise `l2mtu` first: an MTU above the L2MTU is not used. [[2b]]

### How it connects

```text
D.01 physical port ──► D.02 ports joined in a bridge ──► D.03 loops between bridges (STP)
MTU ──► C.04 PPPoE 1492 ──► Chapter J VLAN tags ──► Chapter M tunnels
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | Default configuration + A.03 |
| Laptop | ether2 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | Steps 1 and 5 work. A virtual port has no real cable, so its speed and the cable test say nothing. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
```

## 💻 Method A — CLI

### Step 1 — List interfaces and MTU

```routeros
/interface/print
/interface/ethernet/print
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface) · [`/interface/ethernet`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/#interface-ethernet)

Note `mtu`, `l2mtu`, and `max-l2mtu` on ether2. [[2b]]

### Step 2 — Monitor the laptop port

```routeros
/interface/ethernet/monitor ether2
```

CLI reference: [`/interface/ethernet/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/monitor/#interface-ethernet-monitor) · Source: [[1c]]

Record `status`, `auto-negotiation`, and `rate`. Press Ctrl+C to stop.

### Step 3 — Read error counters

```routeros
/interface/ethernet/print stats
```

CLI reference: [`/interface/ethernet`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/#interface-ethernet) · Source: [[1d]]

### Step 4 — Test the cable

```routeros
/interface/ethernet/cable-test ether2
```

CLI reference: [`/interface/ethernet/cable-test`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/cable-test/#interface-ethernet-cable-test) · Source: [[1e]]

Repeat on an empty port to see the difference.

### Step 5 — Find the path MTU

```routeros
/ping 8.8.8.8 size=1500 do-not-fragment count=2
/ping 8.8.8.8 size=1400 do-not-fragment count=2
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · Source: [[3]]

Increase or decrease `size` until you find the largest size that passes.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| ether2 status | `link-ok`, negotiation `done` [[1c]] |
| ether2 rate | `100Mbps` (hAP lite ports are 10/100 [[4]]) |
| FCS errors | 0 or not increasing |

The hAP lite has four 10/100 Ethernet ports, so 100 Mbps is the highest rate a port can show. [[4]]

## 🔄 Reset Before Method B

Method A only read information. No reset is needed.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Interface list

**Interfaces**: add the MTU, L2 MTU, and Max L2 MTU columns.

### Step 2 — Port status

Open **ether2 → Status**. Compare with Method A Step 2.

### Step 3 — Counters

Open **ether2 → Overall Stats / Rx Stats**.

### Step 4 — Cable test

Open **ether2 → Cable Test**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| `no-link` | Cable, port, or far end off | Cable test. [[1e]] |
| Link at 10 Mbps instead of 100 | Bad cable pair or forced speed | Cable test; keep auto-negotiation on both ends. [[1a]] |
| FCS errors increasing | Damaged cable or interference | Replace the cable. [[1d]] |
| Small pings work, large fail | MTU too small somewhere | Path MTU test. [[3]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The hAP lite ports are 10/100 Mbps, so gigabit behaviour cannot be tested on this device.

## 🔬 Evidence from My Other Labs

The path MTU test of this lesson was used on tunnels and PPPoE:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| IPIP tunnel between two routers | MTU 1480, and 1438 with IPsec | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| EoIP tunnel | MTU 1458 | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| PPPoE: 1492 bytes, then 1493 bytes | 5 of 5 replies, then `packet too large and cannot be fragmented` | [MTCRE LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-09%20SSTP%20and%20PPPoE%20Links/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/ethernet/monitor ether2` | Link, negotiation, rate [[1c]] |
| `print stats` | Error counters [[1d]] |
| `cable-test` | Copper pair test [[1e]] |
| `mtu` / `l2mtu` | L3 packet / L2 frame size [[2b]] |
| `do-not-fragment size=` | Find the path MTU [[3]] |

## 💡 Key Takeaways

- Keep auto-negotiation on at both ends.
- Rising FCS errors mean a physical problem, not a configuration one.
- "Small works, large fails" is an MTU problem.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A port shows `rate: 100Mbps` and `full-duplex: no`. What is the likely cause?</b></summary>

One end is forced to a fixed link mode while the other end still negotiates. [[1a]]

</details>

<details>
<summary><b>2. Which value has to grow when you add a VLAN tag, `mtu` or `l2mtu`?</b></summary>

`l2mtu`. The IP packet stays the same size; the tag needs extra room in the frame. [[2b]]

</details>

<details>
<summary><b>3. `/ping 8.8.8.8 size=1501 do-not-fragment` fails at once. Who rejects the packet?</b></summary>

Your own router: the packet is larger than the MTU of its outgoing interface. [[2a]]

</details>

<details>
<summary><b>4. Can you test gigabit speed with auto-negotiation off?</b></summary>

No. Gigabit twisted-pair links need auto-negotiation. [[1a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Ethernet](https://manual.mikrotik.com/docs/wired-connections/ethernet/): [[1a]] Forced mode · [[1b]] Advertise · [[1c]] Monitor · [[1d]] Stats · [[1e]] Detect cable problems
2. [RouterOS Manual — MTU in RouterOS](https://manual.mikrotik.com/docs/hardware/mtu-in-routeros/): [[2a]] IP/Layer-3/L3 MTU · [[2b]] MAC/Layer-2/L2 MTU · [[2c]] Introduction
3. [RouterOS Manual — Ping](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/): [[3]] Find the path MTU
4. [MikroTik — hAP lite (RB941-2nD) product page](https://mikrotik.com/product/RB941-2nD)
5. [RouterOS CLI Reference — interface/ethernet](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/): [[5]] interface/ethernet
6. [RouterOS Manual — Interface stats and monitor-traffic](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/interface-stats-and-monitor-traffic/): [[6a]] Watch the live rate · [[6b]] Technical details

[1a]: https://manual.mikrotik.com/docs/wired-connections/ethernet/#forced-mode "Ethernet › Forced mode"
[1b]: https://manual.mikrotik.com/docs/wired-connections/ethernet/#advertise "Ethernet › Advertise"
[1c]: https://manual.mikrotik.com/docs/wired-connections/ethernet/#monitor "Ethernet › Monitor"
[1d]: https://manual.mikrotik.com/docs/wired-connections/ethernet/#stats "Ethernet › Stats"
[1e]: https://manual.mikrotik.com/docs/wired-connections/ethernet/#detect-cable-problems "Ethernet › Detect cable problems"
[2a]: https://manual.mikrotik.com/docs/hardware/mtu-in-routeros/#iplayer-3l3-mtu "MTU in RouterOS › IP/Layer-3/L3 MTU"
[2b]: https://manual.mikrotik.com/docs/hardware/mtu-in-routeros/#maclayer-2l2-mtu "MTU in RouterOS › MAC/Layer-2/L2 MTU"
[2c]: https://manual.mikrotik.com/docs/hardware/mtu-in-routeros/#introduction "MTU in RouterOS › Introduction"
[3]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#find-the-path-mtu "Ping › Find the path MTU"
[4]: https://mikrotik.com/product/RB941-2nD "hAP lite (RB941-2nD) product page › top of the page"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/#interface-ethernet "interface/ethernet › interface/ethernet"
[6a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/interface-stats-and-monitor-traffic/#watch-the-live-rate "Interface stats and monitor-traffic › Watch the live rate"
[6b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/interface-stats-and-monitor-traffic/#technical-details "Interface stats and monitor-traffic › Technical details"

---

**Previous:** [C.07 — Verify and Troubleshoot Connectivity](../../C-basic-internet-connectivity/07-verify-and-troubleshoot-connectivity/README.md) · **Next:** [D.02 — Bridge Ports and Host Table](../02-bridge-ports-and-host-table/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
