<div align="center">

# Spanning Tree Protocol

*Chapter D — Interface & Bridge | Topic D.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 4 Spanning Tree Protocol](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — STP and RSTP, bridge priority, port path cost, MSTP

</div>

## 📝 Overview

A loop between bridges or switches makes frames circulate forever and can take a network down within seconds. The Spanning Tree Protocol (STP) and its faster version RSTP prevent this by blocking redundant paths. This topic explains how a root bridge and port roles are chosen, then creates a loop on purpose and watches RSTP block it.

## 🎯 Why This Matters

Someone will eventually plug both ends of a cable into the same switch. With RSTP on (the RouterOS default), that is a non-event; without it, the whole LAN stops. Knowing how to set bridge priorities also decides which device becomes the centre of a multi-switch network.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [D.02 — Bridge Ports and Host Table](../02-bridge-ports-and-host-table/README.md) | Bridge settings and ports. |

## 📚 Theory

### Why loops are a problem

Bridges exchange BPDUs to discover redundant paths and block them so that no loop exists. [[1a]][[2a]] The bridge with the lowest bridge ID becomes the root bridge. [[1a]]

### Electing the root

| Choice | Decided by [[2b]] |
| --- | --- |
| Root bridge | Lowest bridge priority, then lowest bridge MAC |
| Root port (on every other bridge) | Lowest path cost to the root, then lowest bridge ID, then lowest port ID |

Bridge priority should be set in steps of 4096 (`0x1000`), from 0 to 61440. RouterOS stores any value up to 65535 but ignores the 12 lowest bits: `0x1400` and `0x1800` both count as `0x1000`, and then the MAC address decides. [[2b]]

Do not leave the choice to the MAC address. With default values, the failure of one bridge can leave the whole network unreachable, so set the bridge priorities, path costs, and port priorities yourself. [[1b]]

### Port settings

| Setting | Default | Meaning [[2c]] |
| --- | --- | --- |
| Port `priority` | `0x80` | Tie-breaker between ports, in steps of 16 |
| `path-cost` | Depends on speed | Cost toward the root |
| `edge` | `auto` | Edge ports face end devices, not other bridges |
| `point-to-point` | | `yes` speeds up convergence on direct links |

### RSTP is the default

New RouterOS bridges use `protocol-mode=rstp`. [[1b]] MSTP adds separate trees per group of VLANs (Chapter J). [[2d]] For STP to work through bridge filter rules, frames to `01:80:C2:00:00:00` must be allowed. [[2c]]

### STP and RSTP port states

STP can take up to 50 seconds to react to a change; RSTP needs a few seconds or less and still works with STP bridges. [[2e]] One reason is the smaller number of port states [[2e]]:

| STP state | RSTP state | Forwards traffic | Learns MAC addresses |
| --- | --- | --- | --- |
| Disabled, blocking, listening | Discarding | No | No |
| Learning | Learning | No | Yes |
| Forwarding | Forwarding | Yes | Yes |

`/interface/bridge/port/monitor` shows the state in the fields `learning` and `forwarding`, and the reason in `role`. [[2f]]

### Protecting access ports

STP needs BPDUs from both ends. Three functions cover the other cases:

| Function | Reacts to | Result |
| --- | --- | --- |
| `edge=yes` with `bpdu-guard=yes` on the port | A BPDU on a port where only end devices belong | The port is disabled until you enable it again. [[1c]] |
| Root guard | A better root bridge behind this port | The port may not become the root port. [[1d]] |
| `loop-protect=on` on the Ethernet interface | A loop protect packet that the router sent itself | The port is disabled for 5 minutes, and the log names both ports. [[3a]] |

Loop protect also finds a loop behind a cheap switch that knows nothing about STP. Enable it on every port where a loop can return, because only ports with loop protect listen for the packets. [[3a]]

### How it connects

```text
D.03 STP ──► Chapter J VLANs (MSTP per VLAN group) ──► Chapter N redundancy
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration (ether2–ether4 in `bridge`) |
| Extra | One short Ethernet cable to connect ether3 to ether4 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Use two CHRs with two links between them: `ether3` to `ether3` and `ether4` to `ether4`. Together they form the loop. The port that stops is on the router that is not the root. |
| hAP lite | ✅ Yes | One short cable from `ether3` to `ether4`. |

**Topology**

```mermaid
flowchart LR
    R["hAP lite<br/>bridge, RSTP"]
    R ---|"ether2"| PC["Laptop"]
    R ---|"ether3 to ether4<br/>short cable (loop)"| R
```

> [!WARNING]
> Do this only with RSTP enabled (check Step 1). With STP disabled, the loop floods the LAN.

## 💻 Method A — CLI

### Step 1 — Check the protocol and priority

```routeros
/interface/bridge/print detail
/interface/bridge/monitor bridge
```

CLI reference: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/monitor/#interface-bridge-monitor) · Source: [[1e]][[2f]]

`protocol-mode` should be `rstp`. The monitor shows whether this bridge is the root.

### Step 2 — Create a loop

Connect a cable from ether3 to ether4. Both are ports of the same bridge, so frames could circle back.

```routeros
/interface/bridge/port/monitor [find]
```

CLI reference: [`/interface/bridge/port/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/monitor/#interface-bridge-port-monitor) · Source: [[1f]]

One of the two ports should become an alternate or backup port and stop forwarding.

### Step 3 — Influence the choice with port priority

```routeros
/interface/bridge/port/set [find interface=ether4] priority=0x70
/interface/bridge/port/monitor [find]
```

CLI reference: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge/port/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/monitor/#interface-bridge-port-monitor)

A lower port priority wins the tie. [[2g]] Watch which port now forwards.

### Step 4 — Set the bridge priority

```routeros
/interface/bridge/set bridge priority=0x1000
```

CLI reference: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · Source: [[2b]]

On a single router this keeps it the root; in a multi-switch network it makes this device the root on purpose.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Loop cable connected | One port not forwarding |
| LAN during the loop | Still works (laptop pings 192.168.88.1) |
| After priority change | The other port blocks |

## 🔄 Reset Before Method B

```routeros
/interface/bridge/port/set [find interface=ether4] priority=0x80
/interface/bridge/set bridge priority=0x8000
```

CLI reference: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge)

Unplug the loop cable.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Check STP settings

**Bridge → bridge → STP** tab: Protocol Mode `RSTP`, Priority.

### Step 2 — Create the loop and watch the ports

Connect ether3 to ether4. **Bridge → Ports**: add the Role and Status columns.

### Step 3 — Change the port priority

Open ether4 in **Bridge → Ports → STP** and set Priority `70`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Unplug the loop cable afterwards.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| LAN freezes when a loop cable is connected | `protocol-mode=none` | Set `rstp`. [[1b]] |
| Unexpected device becomes root | Priorities left at default; lowest MAC wins [[2b]] | Set priorities manually. [[2g]] |
| STP does not work through a bridge filter | BPDUs blocked | Allow `01:80:C2:00:00:00`. [[2c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- A loop is created on purpose with one cable; do it only with RSTP enabled and on a lab router.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Root bridge | Lowest priority, then lowest MAC [[2b]] |
| Priority steps | 4096 (`0x1000`) [[2b]] |
| Port priority | `0x80` default, lower wins [[2c]] |
| `protocol-mode=rstp` | Default on new bridges [[1b]] |

## 💡 Key Takeaways

- RSTP turns an accidental loop into a blocked port instead of an outage.
- Choose the root on purpose with bridge priority.
- Never disable STP on a bridge with more than one path.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Two bridges have the priorities `0x2000` and `0x1000`. Which one becomes the root?</b></summary>

The one with `0x1000`. The lowest priority wins, and the MAC address only matters when the priorities are equal. [[2b]]

</details>

<details>
<summary><b>2. You want ether4 of the root bridge to win over ether3 toward the same switch. What do you change?</b></summary>

The port priority on the root bridge, not on the switch behind it. Port priority affects ports that face away from the root. [[2b]]

</details>

<details>
<summary><b>3. What does `role: alternate-port` with `forwarding: no` tell you?</b></summary>

The port has another path to the root bridge and is blocked on purpose. [[2f]] That is the normal result of a redundant link.

</details>

<details>
<summary><b>4. A user connects a small unmanaged switch and loops it. Does BPDU guard help?</b></summary>

Only if BPDUs come back to the port. Loop protect was made for this case. [[3b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[1a]] top of the page · [[1b]] Spanning Tree Protocol · [[1c]] Create edge ports and enable BPDU guard · [[1d]] Enable root guard · [[1e]] Monitor the bridge · [[1f]] Bridge port monitoring
2. [RouterOS Manual — Spanning Tree Protocol](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/): [[2a]] top of the page · [[2b]] Election process · [[2c]] Default values · [[2d]] Multiple Spanning Tree Protocol · [[2e]] STP and RSTP · [[2f]] Check the STP status · [[2g]] STP example
3. [RouterOS Manual — Loop Protect](https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/loop-protect/): [[3a]] Enable loop protect on access ports · [[3b]] top of the page

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/ "Bridging and Switching › top of the page"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/#spanning-tree-protocol "Bridging and Switching › Spanning Tree Protocol"
[1c]: https://manual.mikrotik.com/docs/bridging-and-switching/#create-edge-ports-and-enable-bpdu-guard "Bridging and Switching › Create edge ports and enable BPDU guard"
[1d]: https://manual.mikrotik.com/docs/bridging-and-switching/#enable-root-guard "Bridging and Switching › Enable root guard"
[1e]: https://manual.mikrotik.com/docs/bridging-and-switching/#monitor-the-bridge "Bridging and Switching › Monitor the bridge"
[1f]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-port-monitoring "Bridging and Switching › Bridge port monitoring"
[2a]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/ "Spanning Tree Protocol › top of the page"
[2b]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#election-process "Spanning Tree Protocol › Election process"
[2c]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#default-values "Spanning Tree Protocol › Default values"
[2d]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#multiple-spanning-tree-protocol "Spanning Tree Protocol › Multiple Spanning Tree Protocol"
[2e]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#stp-and-rstp "Spanning Tree Protocol › STP and RSTP"
[2f]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#check-the-stp-status "Spanning Tree Protocol › Check the STP status"
[2g]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/spanning-tree-protocol/#stp-example "Spanning Tree Protocol › STP example"
[3a]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/loop-protect/#enable-loop-protect-on-access-ports "Loop Protect › Enable loop protect on access ports"
[3b]: https://manual.mikrotik.com/docs/bridging-and-switching/user-guides/loop-protect/ "Loop Protect › top of the page"

---

**Previous:** [D.02 — Bridge Ports and Host Table](../02-bridge-ports-and-host-table/README.md) · **Next:** [D.04 — Port Mirroring with the Switch Chip](../04-port-mirroring-with-the-switch-chip/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
