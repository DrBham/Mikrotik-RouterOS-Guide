<div align="center">

# Queue Tree with Mangle

*Chapter K — Bandwidth Management & QoS | Topic K.04*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCTCE › Module 3 Quality of Service](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — HTB implementation in the queue tree · [MTCTCE › Module 2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — mangle

</div>

## 📝 Overview

Queue trees select traffic by packet mark instead of address, so they can prioritise by type of traffic. This topic marks voice traffic with mangle and gives it priority on the upload link, following the manual's example.

## 🎯 Why This Matters

A video call breaks up when someone uploads a large file. Prioritising the call's packets on the upload link fixes that, and the same pattern works for games, VoIP, or remote desktop.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [K.01 — Queue Concepts and HTB](../01-queue-concepts-and-htb/README.md) | HTB and priority. |
| [H.01 — Firewall Concepts and Packet Flow](../../H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | Where mangle runs. |

## 📚 Theory

### Mangle marks

Mangle marks packets, connections, and routes; the marks exist only inside the router. [[1a]] Marking the connection first and then its packets is cheaper than examining every packet. [[1b]] `passthrough=no` stops processing further mangle rules for that packet. [[1b]]

### Queue trees

A queue tree selects traffic by `packet-mark`; its `parent` is an interface, `global`, or another queue. [[2a]] `no-mark` matches packets without a mark. [[2a]] Queue trees have no order: each packet goes to the queue with its mark. [[2a]]

| Question | Simple queue (K.02) | Queue tree |
| --- | --- | --- |
| How is traffic selected? | By address, network, or interface | By packet mark |
| How many directions? | Both in one entry | One for each entry |
| Does the order matter? | Yes, the first match wins [[6a]] | No |
| Is FastTracked traffic limited? | No [[6b]] | Yes, when the parent is an interface [[2b]] |

The smallest useful tree limits the whole connection. It needs no mangle rules, and FastTrack can stay on [[2b]]:

```routeros
/queue/tree/add name=upload parent=ether1 packet-mark=no-mark max-limit=20M
/queue/tree/add name=download parent=bridge packet-mark=no-mark max-limit=100M
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the queue; child queues use it as their `parent`. |

Full argument list: [`/queue/tree`](https://manual.mikrotik.com/docs/cli-reference/queue/tree/#queue-tree)

Upload leaves the router through the WAN interface, download leaves through the bridge. Do not add it together with the voice example below, because both use the name `upload`.

### FastTrack and queue trees

FastTracked packets skip mangle and queues with `parent=global`. [[2c]] Queues whose parent is an interface still limit them. [[2b]] The manual restricts FastTrack to unmarked connections so marked traffic is queued: [[2c]]

```routeros
/ip/firewall/filter set [find action=fasttrack-connection] connection-mark=no-mark
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

### The manual's voice example

```routeros
/ip/firewall/mangle add chain=forward dscp=46 connection-mark=no-mark action=mark-connection new-connection-mark=voice
/ip/firewall/mangle add chain=postrouting out-interface-list=WAN connection-mark=voice action=mark-packet new-packet-mark=voice passthrough=no
/queue/tree add name=upload parent=ether1 max-limit=20M
/queue/tree add name=upload-voice parent=upload packet-mark=voice priority=1 limit-at=2M max-limit=20M
/queue/tree add name=upload-other parent=upload packet-mark=no-mark priority=8 limit-at=18M max-limit=20M
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `dscp=46` | Packets whose DSCP field has the value 46. |
| `action=mark-connection` | Puts the mark from `new-connection-mark` on the whole connection. |
| `new-connection-mark=voice` | The connection mark to set, here `voice`. |
| `chain=postrouting` | Checks packets just before they leave the router. |
| `out-interface-list=WAN` | Packets about to leave through an interface in the `WAN` list. |
| `action=mark-packet` | Puts the mark from `new-packet-mark` on this packet, for the queues to match. |
| `new-packet-mark=voice` | The packet mark to set, here `voice`; the queue tree matches it. |
| `name` | Name of the queue; child queues use it as their `parent`. |

Full argument list: [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · [`/queue/tree`](https://manual.mikrotik.com/docs/cli-reference/queue/tree/#queue-tree) · Source: [[2d]]

DSCP 46 is the value many VoIP phones put on voice packets; the manual's mangle page also shows a rule that sets it. [[1c]]

### How it connects

```text
Builds on   K.01 Queue Concepts and HTB · H.01 Firewall Concepts and Packet Flow
This topic  K.04 Queue Tree with Mangle
Leads to    N.02 PCC Load Balancing
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | MikroTik hAP lite or CHR, WAN `ether1` |
| Upload link | Set `max-limit` a little below your real upload speed |
| Voice source | An IP phone or softphone that sends DSCP 46, or any phone marked by its address (Step 2) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. The free license sends at most 1 Mbit/s on each interface [[7]], so use limits below that, for example 256k and 512k. Create the load with a second CHR and a bandwidth test (Q.06). |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    V["Voice source<br/>DSCP 46"] ---|"LAN"| R["hAP lite or CHR<br/>mangle, queue tree"]
    R ---|"ether1 upload link"| UP["Upstream"]
```

## 💻 Method A — CLI

### Step 1 — Exclude marked traffic from FastTrack

```routeros
/ip/firewall/filter set [find action=fasttrack-connection] connection-mark=no-mark
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[2c]]

### Step 2 — Mangle rules

Enter the two mangle rules. [[2d]] They use the `WAN` interface list of the default configuration.

Not every app sets DSCP 46. If the first rule counts nothing during a call, mark the connections by the address of the phone instead [[1b]]:

```routeros
/ip/firewall/mangle/add chain=forward src-address=192.168.88.60 connection-mark=no-mark action=mark-connection new-connection-mark=voice
```

| Parameter | What it does here |
| --- | --- |
| `src-address=192.168.88.60` | Packets that come from `192.168.88.60`. |

Full argument list: [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle)

### Step 3 — Queue tree

Enter the three queue tree rules with your upload speed. [[2d]] The parent has to be the interface where uploads leave the router. If your WAN is `wlan1` (A.03), write `parent=wlan1`.

### Step 4 — Test under load

Start a large upload from one device and a call from another.

```routeros
/queue/tree print stats
/ip/firewall/mangle/print stats
```

CLI reference: [`/queue/tree`](https://manual.mikrotik.com/docs/cli-reference/queue/tree/#queue-tree) · [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · Source: [[2d]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Voice counters | Increase during the call |
| Call quality during upload | Clear |

## 🔄 Reset Before Method B

```routeros
/queue/tree/remove [find]
/ip/firewall/mangle/remove [find new-connection-mark=voice]
/ip/firewall/mangle/remove [find new-packet-mark=voice]
/ip/firewall/filter set [find action=fasttrack-connection] !connection-mark
```

CLI reference: [`/queue/tree`](https://manual.mikrotik.com/docs/cli-reference/queue/tree/#queue-tree) · [`/ip/firewall/mangle`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/mangle/#ip-firewall-mangle) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

A `!` before a parameter name in `set` unsets that parameter, so the last line removes the `connection-mark` matcher from the FastTrack rule. [[4]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Mangle

**IP → Firewall → Mangle → +**: the two rules.

### Step 2 — Queue tree

**Queues → Queue Tree → +**: `upload` (parent ether1), `upload-voice` (parent upload, packet mark voice, priority 1), `upload-other` (packet mark no-mark, priority 8).

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Voice queue counts nothing | Traffic not marked DSCP 46, or FastTracked | Check mangle counters; Step 1. [[2d]] |
| No effect on call quality | `max-limit` is above the real speed of the line, so packets wait at the provider and not in your queue | Set it a little below the measured speed. [[5]] |
| Priority ignored | Queue without `max-limit`, or not a leaf | Priority needs both. [[3]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Prioritising upload works only when `max-limit` is set a little below the real upload speed.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `mark-connection` then `mark-packet` | Efficient marking [[1b]] |
| `/queue/tree … packet-mark=` | Queue by mark [[2a]] |
| `priority=1` + `limit-at` | Voice first, guaranteed share [[2d]][[3]] |
| FastTrack `connection-mark=no-mark` | Keep marked traffic queued [[2c]] |

## 💡 Key Takeaways

- Queue trees prioritise kinds of traffic; simple queues limit devices.
- The queue only helps if it is the slowest point on the link.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. FastTrack stays on. Why do voice packets still reach the queue?</b></summary>

The FastTrack rule takes only connections without a mark, and mangle has marked the voice connections. [[2c]]

</details>

<details>
<summary><b>2. Why mark the connection first instead of every packet by address?</b></summary>

The first rule looks only at the first packet of a connection. The other packets are found by the mark that connection tracking keeps. [[1b]]

</details>

<details>
<summary><b>3. Which queue gets a packet without any mark?</b></summary>

`upload-other`, because it has `packet-mark=no-mark`. [[2d]]

</details>

<details>
<summary><b>4. Do these marks help the router of your provider?</b></summary>

No. Marks exist only inside your router. [[1a]] The DSCP value is part of the packet and does travel. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Mangle](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/): [[1a]] top of the page · [[1b]] Mark connections and packets · [[1c]] Set the DSCP value
2. [RouterOS Manual — Queue Tree](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/): [[2a]] top of the page · [[2b]] Limit an Internet connection · [[2c]] Packet marks and FastTrack · [[2d]] Give priority to voice traffic
3. [RouterOS Manual — HTB (Hierarchical Token Bucket)](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/): [[3]] Priority
4. [RouterOS Manual — Scripting (Common commands)](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[4]] Common commands
5. [RouterOS Manual — CoDel and FQ-CoDel](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/codel-fq-codel/): [[5]] Limit an Internet connection with FQ-CoDel
6. [RouterOS Manual — Simple Queue](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/): [[6a]] top of the page · [[6b]] Before you start: FastTrack
7. [RouterOS Manual — CHR: Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/): [[7]] CHR License Levels

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/ "Mangle › top of the page"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/#mark-connections-and-packets "Mangle › Mark connections and packets"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/#set-the-dscp-value "Mangle › Set the DSCP value"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/ "Queue Tree › top of the page"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/#limit-an-internet-connection "Queue Tree › Limit an Internet connection"
[2c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/#packet-marks-and-fasttrack "Queue Tree › Packet marks and FastTrack"
[2d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/#give-priority-to-voice-traffic "Queue Tree › Give priority to voice traffic"
[3]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#priority "HTB (Hierarchical Token Bucket) › Priority"
[4]: https://manual.mikrotik.com/docs/developer-guides/scripting/#common-commands "Scripting (Common commands) › Common commands"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/codel-fq-codel/#limit-an-internet-connection-with-fq-codel "CoDel and FQ-CoDel › Limit an Internet connection with FQ-CoDel"
[6a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/ "Simple Queue › top of the page"
[6b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#before-you-start-fasttrack "Simple Queue › Before you start: FastTrack"
[7]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels "CHR: Licensing › CHR License Levels"

---

**Previous:** [K.03 — PCQ Fair Sharing](../03-pcq-fair-sharing/README.md) · **Next:** [K.05 — Kid Control](../05-kid-control/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
