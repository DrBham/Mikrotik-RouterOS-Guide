<div align="center">

# Packet Sniffer and Wireshark

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.05*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

When logs and counters cannot explain a problem, look at the packets. RouterOS has a built-in packet sniffer that can show packets live, save them to a file, or stream them to Wireshark on the laptop. This topic captures a DHCP exchange three ways.

## 🎯 Why This Matters

Seeing the actual DORA exchange (B.09), a failing TCP handshake, or a missing DNS reply ends guessing. Capturing on the router also sees traffic of devices you cannot install Wireshark on.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | What to look for in the capture. |
| [D.04 — Port Mirroring with the Switch Chip](../../D-interface-and-bridge/04-port-mirroring-with-the-switch-chip/README.md) | The hardware alternative. |

## 📚 Theory

### Three ways to capture

| Mode | Command [1] |
| --- | --- |
| Live view | `/tool/sniffer/quick interface=ether1 port=bootps,bootpc duration=10s` |
| Save to file | `/tool/sniffer/start …`, `/tool/sniffer/stop`, `/tool/sniffer/save file-name=capture.pcap` |
| Stream to Wireshark | `/tool/sniffer/set streaming-enabled=yes streaming-server=…` then `start` |

Streaming uses TZSP on UDP 37008; in Wireshark, filter with `udp.port==37008`. [1] From RouterOS 7.20, saved files are pcapng. [1]

### Cost

While running, the sniffer disables the IPv4 fast path. [1] On a small router, capture briefly and with filters.

### Privacy

Captures contain addresses, host names, and sometimes unencrypted content. Do not publish raw capture files.

### How it connects

```text
Builds on   B.09 DHCP Concepts · D.04 Port Mirroring with the Switch Chip
This topic  Q.05 Packet Sniffer and Wireshark
Leads to    Q.06 Bandwidth Test
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, `TODO` version, default configuration |
| Laptop | `192.168.88.50` with Wireshark |

**Topology**

```mermaid
flowchart LR
    R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50<br/>Wireshark"]
```

## 💻 Method A — CLI

### Step 1 — Live view of DHCP

```routeros
/tool/sniffer/quick interface=bridge port=bootps,bootpc duration=10s
```

[1] While it runs, `ipconfig /renew` on the laptop.

> [!CAUTION]
> **Privacy:** cover MAC addresses and host names. See the [privacy checklist](../../TOPIC-TEMPLATE.md#screenshot--privacy-checklist).

`TODO` 📷 *Screenshot pending:* `images/cli/01-quick.png`

### Step 2 — Save to a file

```routeros
/tool/sniffer/start interface=bridge ip-address=192.168.88.50/32
/tool/sniffer/stop
/tool/sniffer/save file-name=capture.pcap
```

[1] Download `capture.pcap` (A.07) and open it in Wireshark.

`TODO` 📷 *Screenshot pending:* `images/cli/02-file.png`

### Step 3 — Stream to Wireshark

```routeros
/tool/sniffer/set streaming-enabled=yes streaming-server=192.168.88.50 filter-stream=yes
/tool/sniffer/start interface=ether1
```

[1] In Wireshark, capture on the laptop's Ethernet with filter `udp.port==37008`. Stop with `/tool/sniffer/stop`.

`TODO` 📷 *Screenshot pending:* `images/cli/03-stream.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Live view | DISCOVER, OFFER, REQUEST, ACK | `TODO` |
| Saved file | Opens in Wireshark | `TODO` |
| Stream | Packets arrive in Wireshark | `TODO` |

## 🔄 Reset Before Method B

```routeros
/tool/sniffer/stop
/tool/sniffer/set streaming-enabled=no
/file/remove capture.pcap
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Sniffer settings

**Tools → Packet Sniffer**: General (file name), Streaming (server), Filter (interface, address, port).

`TODO` 📷 *Screenshot pending:* `images/gui/01-sniffer.png`

### Step 2 — Start, stop, view

**Start**, renew the laptop, **Stop**, then **Packets** to view or download the file from **Files**.

`TODO` 📷 *Screenshot pending:* `images/gui/02-packets.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Router slows during capture | Fast path off while sniffing [1] | Filter tightly; capture briefly. |
| Wireshark shows nothing | Laptop firewall blocks UDP 37008, or wrong filter | Allow it; `udp.port==37008`. [1] |
| Old Wireshark cannot open the file | pcapng from 7.20+ [1] | Update Wireshark. |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Capturing on the router uses its CPU, and captures can contain private data.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/tool/sniffer/quick` | Live view [1] |
| `start` / `stop` / `save` | Capture to file [1] |
| `streaming-server=` | TZSP to Wireshark, UDP 37008 [1] |

## 💡 Key Takeaways

- Packets settle arguments that logs cannot.
- Capture briefly with filters; a small router feels the load.

## 📖 References

1. [RouterOS Manual — Packet Sniffer](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/)

---

**Previous:** [Q.04 — Traffic Flow](../04-traffic-flow/README.md) · **Next:** [Q.06 — Bandwidth Test](../06-bandwidth-test/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
