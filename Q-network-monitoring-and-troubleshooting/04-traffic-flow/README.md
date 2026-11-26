<div align="center">

# Traffic Flow

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCIPv6E › Module 6 Interoperability](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=4) — Traffic Flow in the tools list

</div>

## 📝 Overview

SNMP counts how much traffic passes an interface; Traffic Flow says who talked to whom. RouterOS exports flow records in NetFlow and IPFIX formats to a collector. This topic enables Traffic Flow and sends it to a collector on the laptop.

## 🎯 Why This Matters

"Who is using all the bandwidth?" is answered by flows, not by interface counters. Torch (C.07) shows this live on the router; Traffic Flow keeps a history on another machine.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.07 — Verify and Troubleshoot Connectivity](../../C-basic-internet-connectivity/07-verify-and-troubleshoot-connectivity/README.md) | Torch, the live equivalent. |
| [Q.03 — SNMP Monitoring](../03-snmp-monitoring/README.md) | Monitoring basics. |

## 📚 Theory

### What a flow is

A flow is a group of packets that pass the router within a certain time and have common properties, such as the same addresses, ports, and protocol. [[4a]] The router does not store the packets. It counts them and sends one record: who, to whom, how many packets, how many bytes, from when to when.

Two timeouts decide when a record is finished: [[7]]

| Timeout | Default | Meaning |
| --- | --- | --- |
| `inactive-flow-timeout` | 15 seconds | No packet for this long: the flow is over |
| `active-flow-timeout` | 30 minutes | The flow is still running, but a record is sent anyway |

| Traffic | What the collector gets |
| --- | --- |
| A DNS question | One small record, about 15 seconds later |
| A download of 5 minutes | One record, about 15 seconds after the end |
| A video call of 100 minutes | Records after 30, 60, and 90 minutes, and one at the end |

### What is exported

RouterOS exports flows as NetFlow v1, v5, v9, or IPFIX. [[1a]] Only traffic that passes through the CPU is counted. Traffic that the switch chip forwards on its own never shows up. [[1a]] Frames from a mirror port are dropped before they can be counted. [[1b]]

### FastTrack hides traffic

FastTrack packets skip Traffic Flow, just as they skip the queues. [[2]] The default configuration has a FastTrack rule, so the collector would see the start of a download but not the rest. This lab switches the rule off. The router then needs more CPU for the same traffic.

### The manual's configuration

```routeros
/ip/traffic-flow/set enabled=yes
/ip/traffic-flow/target/add dst-address=192.168.0.2 port=2055 version=9
/ip/traffic-flow/monitor duration=3
```

CLI reference: [`/ip/traffic-flow`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/#ip-traffic-flow) · [`/ip/traffic-flow/target`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/target/#ip-traffic-flow-target) · [`/ip/traffic-flow/monitor`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/monitor/#ip-traffic-flow-monitor)

Source: [[1c]]

With packet sampling, the router counts only a part of the packets. `sampling-interval=2222 sampling-space=1111` counts 2222 packets and then skips 1111. [[1d]] The totals are then too low by about one third, so leave it off unless you need it.

### The right tool for the question

| Question | Tool |
| --- | --- |
| How much passes this port? | Graphs (Q.02) or SNMP (Q.03) |
| Who uses the line right now? | Torch (C.07): live, nothing is stored [[8]] |
| Who used the line yesterday? | Traffic Flow with a collector [[1a]] |
| What exactly is in the packets? | Packet sniffer (Q.05) |

### Privacy

Flow records list every address and port your devices contact. Treat the collector's data as private.

### How it connects

```text
Builds on   C.07 Verify and Troubleshoot Connectivity · Q.03 SNMP Monitoring
This topic  Q.04 Traffic Flow
Leads to    Q.05 Packet Sniffer and Wireshark
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, A.03 |
| Collector | Laptop `192.168.88.50` with Wireshark, UDP 2055, NetFlow v9 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50<br/>NetFlow v9 collector, UDP 2055"]
```

## 💻 Method A — CLI

### Step 1 — Enable and add a target

```routeros
/ip/firewall/filter/disable [find action=fasttrack-connection]
/ip/traffic-flow/set enabled=yes
/ip/traffic-flow/target/add dst-address=192.168.88.50 port=2055 version=9
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/traffic-flow`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/#ip-traffic-flow) · [`/ip/traffic-flow/target`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/target/#ip-traffic-flow-target) · Source: [[1c]]

### Step 2 — Monitor the export

```routeros
/ip/traffic-flow/monitor duration=3
```

CLI reference: [`/ip/traffic-flow/monitor`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/monitor/#ip-traffic-flow-monitor) · Source: [[1e]]

### Step 3 — Read flows on the collector

1. In Wireshark, capture on the Ethernet port of the laptop with the capture filter `udp port 2055`.
2. Open a few websites on a phone.
3. Set the display filter `cflow`. [[3]] Open a packet and look at the source, the destination, and the number of bytes of each flow.

Version 9 describes its own format in a template, and Wireshark can read the flows only after it has seen one. [[4b]] The router repeats the template after every 20 export packets. [[5]] Until then, Wireshark reports that no template was found. That is normal.

If Wireshark shows only UDP, select **Analyze → Decode As** and choose CFLOW for port 2055. [[6]]

Wireshark is enough to see how it works. For lists and diagrams over weeks, you need a real collector. ntopng, for example, needs the paid nProbe to read the flows of a MikroTik router. [[1c]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Monitor | Flows being exported |
| Collector | Records from the phone's address |

## 🔄 Reset Before Method B

```routeros
/ip/traffic-flow/target/remove [find]
/ip/traffic-flow/set enabled=no
/ip/firewall/filter/enable [find action=fasttrack-connection]
```

CLI reference: [`/ip/traffic-flow/target`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/target/#ip-traffic-flow-target) · [`/ip/traffic-flow`](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/#ip-traffic-flow) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Traffic Flow

First switch FastTrack off: **IP → Firewall → Filter Rules**, select the rule with the action `fasttrack connection`, and select **Disable**. Enable it again when you have finished.

**IP → Traffic Flow**: Enabled. **Targets → +**: Address `192.168.88.50`, Port `2055`, Version `9`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No flows at the collector | Laptop firewall blocks UDP 2055, or wrong version | Match version and port. [[1c]] |
| A large download appears with only a few bytes | FastTrack is on, and its packets are not counted | Disable the rule while you measure. [[2]] |
| Bridged LAN traffic missing | Hardware offload bypasses the CPU [[1a]] | Expected. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Flow records contain who talked to whom, so treat the collector's data as private.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/traffic-flow/set enabled=yes` | Start exporting [[1f]] |
| `target/add dst-address= port= version=` | Where to send [[1g]] |
| NetFlow v1/v5/v9, IPFIX | Formats [[1a]] |
| CPU traffic only | Offloaded traffic is invisible [[1a]] |

## 💡 Key Takeaways

- Flows answer "who talked to whom"; counters only say "how much".
- Flow data is personal data; protect the collector.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The collector shows only a few kilobytes of a large download. The router has the default configuration. Why?</b></summary>

FastTrack. Its packets skip Traffic Flow. [[2]]

</details>

<details>
<summary><b>2. A backup runs between two PCs on the same router, but no flow appears. Why?</b></summary>

The switch chip forwards the frames without the CPU, and only traffic through the CPU is counted. [[1a]]

</details>

<details>
<summary><b>3. Wireshark receives the packets but reports that no template was found. What do you do?</b></summary>

Wait. The flows can be read as soon as the next template arrives. [[4b]] The router repeats it after 20 packets. [[5]]

</details>

<details>
<summary><b>4. Can Traffic Flow show which page of a website was opened?</b></summary>

No. A record has addresses, ports, and counters, not the content of the packets. [[4a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Traffic Flow](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/): [[1a]] top of the page · [[1b]] Notes · [[1c]] Minimal end-to-end example · [[1d]] Packet sampling · [[1e]] Watch the flow counters · [[1f]] Enable Traffic Flow and choose interfaces · [[1g]] Add export targets
2. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[2]] FastTrack
3. [Wireshark Display Filter Reference — cflow](https://www.wireshark.org/docs/dfref/c/cflow.html)
4. [RFC 3954 — Cisco Systems NetFlow Services Export Version 9](https://www.rfc-editor.org/rfc/rfc3954.html): [[4a]] §2 Terminology · [[4b]] §9 The Collector Side
5. [RouterOS CLI Reference — ip/traffic-flow/target](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/target/): [[5]] ip/traffic-flow/target
6. [Wireshark User's Guide — Control Protocol Dissection](https://www.wireshark.org/docs/wsug_html_chunked/ChCustProtocolDissectionSection.html): [[6]] User Specified Decodes
7. [RouterOS CLI Reference — ip/traffic-flow](https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/): [[7]] ip/traffic-flow
8. [RouterOS Manual — Torch](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/torch/)

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/ "Traffic Flow › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/#notes "Traffic Flow › Notes"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/#minimal-end-to-end-example "Traffic Flow › Minimal end-to-end example"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/#packet-sampling "Traffic Flow › Packet sampling"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/#watch-the-flow-counters "Traffic Flow › Watch the flow counters"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/#enable-traffic-flow-and-choose-interfaces "Traffic Flow › Enable Traffic Flow and choose interfaces"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/#add-export-targets "Traffic Flow › Add export targets"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#fasttrack "Packet Flow in RouterOS › FastTrack"
[3]: https://www.wireshark.org/docs/dfref/c/cflow.html "cflow › top of the page"
[4a]: https://www.rfc-editor.org/rfc/rfc3954.html#section-2 "Cisco Systems NetFlow Services Export Version 9 › §2 Terminology"
[4b]: https://www.rfc-editor.org/rfc/rfc3954.html#section-9 "Cisco Systems NetFlow Services Export Version 9 › §9 The Collector Side"
[5]: https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/target/#ip-traffic-flow-target "ip/traffic-flow/target › ip/traffic-flow/target"
[6]: https://www.wireshark.org/docs/wsug_html_chunked/ChCustProtocolDissectionSection.html#ChAdvDecodeAs "Control Protocol Dissection › User Specified Decodes"
[7]: https://manual.mikrotik.com/docs/cli-reference/ip/traffic-flow/#ip-traffic-flow "ip/traffic-flow › ip/traffic-flow"
[8]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/torch/ "Torch › top of the page"

---

**Previous:** [Q.03 — SNMP Monitoring](../03-snmp-monitoring/README.md) · **Next:** [Q.05 — Packet Sniffer and Wireshark](../05-packet-sniffer-and-wireshark/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
