<div align="center">

# Packet Sniffer and Wireshark

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.05*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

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

## 📖 References

1. [RouterOS Manual — Packet Sniffer](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/)

---

**Previous:** [Q.04 — Traffic Flow](../04-traffic-flow/README.md) · **Next:** [Q.06 — Bandwidth Test](../06-bandwidth-test/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
