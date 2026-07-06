<div align="center">

# Traffic Flow

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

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

### What is exported

RouterOS exports flows as NetFlow v1, v5, v9, or IPFIX. [1] Only traffic that passes through the CPU is counted; hardware-offloaded bridged traffic and mirrored ports are not seen. [1]

### The manual's configuration

```routeros
/ip/traffic-flow/set enabled=yes
/ip/traffic-flow/target/add dst-address=192.168.0.2 port=2055 version=9
/ip/traffic-flow/monitor duration=3
```

Source: [1]

Packet sampling reduces load on busy routers. [1]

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
| Device | MikroTik hAP lite, A.03 |
| Collector | Laptop `192.168.88.50`, UDP 2055, NetFlow v9 collector |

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
/ip/traffic-flow/set enabled=yes
/ip/traffic-flow/target/add dst-address=192.168.88.50 port=2055 version=9
```

Source: [1]

### Step 2 — Monitor the export

```routeros
/ip/traffic-flow/monitor duration=3
```

Source: [1]

### Step 3 — Read flows on the collector

Browse a few websites from a phone, then look at the collector's top talkers.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Monitor | Flows being exported |
| Collector | Records from the phone's address |

## 🔄 Reset Before Method B

```routeros
/ip/traffic-flow/target/remove [find]
/ip/traffic-flow/set enabled=no
```

## 🪟 Method B — WinBox (GUI)

### Step 1 — Traffic Flow

**IP → Traffic Flow**: Enabled. **Targets → +**: Address `192.168.88.50`, Port `2055`, Version `9`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📖 References

1. [RouterOS Manual — Traffic Flow](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traffic-flow/)

---

**Previous:** [Q.03 — SNMP Monitoring](../03-snmp-monitoring/README.md) · **Next:** [Q.05 — Packet Sniffer and Wireshark](../05-packet-sniffer-and-wireshark/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
