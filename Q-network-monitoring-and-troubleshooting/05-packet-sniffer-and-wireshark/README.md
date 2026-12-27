<div align="center">

# Packet Sniffer and Wireshark

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.05*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — packet sniffer, Torch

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

| Mode | Command [[1a]] |
| --- | --- |
| Live view | `/tool/sniffer/quick interface=ether1 port=bootps,bootpc duration=10s` |
| Save to file | `/tool/sniffer/start …`, `/tool/sniffer/stop`, `/tool/sniffer/save file-name=capture.pcap` |
| Stream to Wireshark | `/tool/sniffer/set streaming-enabled=yes streaming-server=…` then `start` |

Streaming uses TZSP on UDP 37008; in Wireshark, filter with `udp.port==37008`. [[1b]] From RouterOS 7.20, saved files are pcapng. [[2]]

### Where to capture

The sniffer sees received packets before the firewall and NAT, and sent packets after them. [[1c]] The same ping from the laptop to `8.8.8.8` looks like this:

| Capture on | Source | Destination |
| --- | --- | --- |
| `bridge` (LAN) | `192.168.88.50` | `8.8.8.8` |
| `ether1` (WAN) | The WAN address of the router | `8.8.8.8` |

- A filter for the address of the laptop finds nothing on the WAN side. Capture on the LAN side. [[1d]]
- A packet that the firewall drops is still visible, but only as received. [[1c]] So you can tell "never arrived" from "dropped here".
- Traffic between two ports of the switch chip never reaches the CPU and is not captured. [[1c]] Use port mirroring for that (D.04).

### Cost

While it runs, the router turns off the IPv4 fast path, and with it FastTrack, so all traffic needs more CPU. [[1c]] On a small router, capture briefly and with filters.

### What to look for in Wireshark

| Problem | Display filter | A fault looks like this |
| --- | --- | --- |
| No address | `dhcp` [[4]] | DISCOVER repeats without an OFFER: no server answers |
| A name does not open | `dns.flags.rcode != 0` [[5]] | The server answers with an error, for example 3: the name does not exist [[6]] |
| No connection | `tcp.flags.syn == 1` [[7]] | SYN repeats without SYN, ACK: the host is off, or a firewall drops the packets |
| Refused at once | `tcp.flags.reset == 1` [[7]] | RST right after SYN: the host is there, but nothing listens on this port [[8]] |
| Slow transfer | `tcp.analysis.retransmission` [[7]] | Many repeats: packets are lost on the way |
| Ping | `icmp` [[9]] | Requests without replies |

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
| Device | MikroTik hAP lite or a CHR, default configuration |
| Laptop | `192.168.88.50` with Wireshark |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. |
| hAP lite | ✅ Yes | Allow the sniffer in device mode first, see the note below. |

**Topology**

```mermaid
flowchart LR
    R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50<br/>Wireshark"]
```

> [!IMPORTANT]
> The sniffer does not work in the device mode `home`, which home routers such as the hAP lite have. [[1a]] [[3a]] Check it with `/system/device-mode/print`. To allow it, run `/system/device-mode/update sniffer=yes` and press the reset or mode button, or unplug the power, within 5 minutes. [[3b]] The CHR in my lab allowed the sniffer without a change ([MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md)).

## 💻 Method A — CLI

### Step 1 — Live view of DHCP

```routeros
/tool/sniffer/quick interface=bridge port=bootps,bootpc duration=10s
```

CLI reference: [`/tool/sniffer/quick`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/quick/#tool-sniffer-quick) · Source: [[1e]]

While it runs, `ipconfig /renew` on the laptop.

### Step 2 — Save to a file

```routeros
/tool/sniffer/start interface=bridge ip-address=192.168.88.50/32
```

Now open a website on the laptop, so that there is something to capture. Then stop and save:

```routeros
/tool/sniffer/stop
/tool/sniffer/save file-name=capture.pcap
```

| Parameter | What it does here |
| --- | --- |
| `ip-address=192.168.88.50/32` | Captures only packets from or to this address. |

Full argument list: [`/tool/sniffer/start`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/start/#tool-sniffer-start) · [`/tool/sniffer/stop`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/stop/#tool-sniffer-stop) · [`/tool/sniffer/save`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/save/#tool-sniffer-save)

Download `capture.pcap` from **Files** (A.07) and open it in Wireshark. [[1d]]

Without Wireshark, look at the same packets on the router. They stay in memory for 10 minutes after the stop: [[1f]]

| Command | Shows |
| --- | --- |
| `/tool/sniffer/packet/print` | The packets, one line each |
| `/tool/sniffer/protocol/print` | How much each protocol and port sent |
| `/tool/sniffer/host/print` | How much each address sent and received |
| `/tool/sniffer/connection/print` | TCP connections with their resends |

### Step 3 — Stream to Wireshark

```routeros
/tool/sniffer/set streaming-enabled=yes streaming-server=192.168.88.50 filter-stream=yes
/tool/sniffer/start interface=ether1
```

CLI reference: [`/tool/sniffer`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/#tool-sniffer) · [`/tool/sniffer/start`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/start/#tool-sniffer-start)

In Wireshark, start a capture on the Ethernet port of the laptop with the capture filter `udp port 37008`. If the capture already runs, use the display filter `udp.port==37008`. Wireshark unpacks the stream and shows the packets of `ether1` inside. [[1b]]

`filter-stream=yes` is important: without it, the sniffer can capture its own stream and send it again, in a loop. [[1b]] Stop with `/tool/sniffer/stop`.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Live view | DISCOVER, OFFER, REQUEST, ACK |
| Saved file | Opens in Wireshark |
| Stream | Packets arrive in Wireshark |

## 🔄 Reset Before Method B

```routeros
/tool/sniffer/stop
/tool/sniffer/reset
/file/remove capture.pcap
```

CLI reference: [`/tool/sniffer/stop`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/stop/#tool-sniffer-stop) · [`/tool/sniffer`](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/#tool-sniffer) · [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file)

`reset` clears all settings of the sniffer. Otherwise, a saved filter would also apply to the next capture. [[1g]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Sniffer settings

**Tools → Packet Sniffer**: General (file name), Streaming (server), Filter (interface, address, port).

### Step 2 — Start, stop, view

**Start**, renew the laptop, **Stop**, then **Packets** to view or download the file from **Files**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Router slows during capture | Fast path off while sniffing [[1c]] | Filter tightly; capture briefly. |
| `not allowed by device-mode` | The device mode is `home` | Allow `sniffer`, see the note above Method A. [[1a]] |
| Wireshark shows nothing | Laptop firewall blocks UDP 37008, or wrong filter | Allow it; `udp.port==37008`. [[1b]] |
| Old Wireshark cannot open the file | pcapng from 7.20+ [[2]] | Update Wireshark. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Capturing on the router uses its CPU, and captures can contain private data.

## 🔬 Evidence from My Other Labs

I used captures in several labs to prove what a configuration really does. The first one was made with the RouterOS sniffer, the other two on the links in GNS3:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Does traffic between two sites skip NAT? | 12 packets; all ten packets of the ping keep the address `192.168.10.100`, so the exception works | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| The same tunnel without and with IPsec | Without: the inner addresses are readable. With: only ESP and IKE | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| A ping between two VLANs on a trunk | The request passes twice, first with tag 10, then with tag 20 | [MTCRE LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-10%20VLAN%2C%20Managed%20Switch%20and%20QinQ/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/tool/sniffer/quick` | Live view [[1e]] |
| `start` / `stop` / `save` | Capture to file [[1d]] |
| `streaming-server=` | TZSP to Wireshark, UDP 37008 [[1b]] |

## 💡 Key Takeaways

- Packets settle arguments that logs cannot.
- Capture briefly with filters; a small router feels the load.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You filter for `192.168.88.50` on `ether1` and see nothing, but the laptop is online. Why?</b></summary>

NAT has already replaced the address with the one of the router. Capture on the LAN side. [[1d]]

</details>

<details>
<summary><b>2. A packet from the internet appears as received on `ether1` and never as sent. What happened to it?</b></summary>

It arrived, and the router did not forward it, most likely because of a firewall rule. The sniffer sees received packets before the firewall. [[1c]]

</details>

<details>
<summary><b>3. The laptop sends a SYN and gets an RST at once. Is the host reachable?</b></summary>

Yes. Something answered. Nothing listens on that port. [[8]]

</details>

<details>
<summary><b>4. Why does streaming need `filter-stream=yes`?</b></summary>

Otherwise the sniffer captures its own stream packets and streams them again, in a loop. [[1b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Packet Sniffer](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/): [[1a]] top of the page · [[1b]] Stream packets to Wireshark · [[1c]] What the sniffer sees · [[1d]] Capture packets and open them in Wireshark · [[1e]] Watch packets live · [[1f]] Look at a capture in the console · [[1g]] Choose what to capture
2. [RouterOS CLI Reference — tool/sniffer/save](https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/save/): [[2]] tool/sniffer/save
3. [RouterOS Manual — Device Mode](https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/): [[3a]] top of the page · [[3b]] Change device-mode
4. [Wireshark Display Filter Reference — dhcp](https://www.wireshark.org/docs/dfref/d/dhcp.html)
5. [Wireshark Display Filter Reference — dns](https://www.wireshark.org/docs/dfref/d/dns.html)
6. [RFC 1035 — Domain Names: Implementation and Specification](https://www.rfc-editor.org/rfc/rfc1035.html): [[6]] §4.1.1 Header section format
7. [Wireshark Display Filter Reference — tcp](https://www.wireshark.org/docs/dfref/t/tcp.html)
8. [RFC 9293 — Transmission Control Protocol (TCP)](https://www.rfc-editor.org/rfc/rfc9293.html): [[8]] §3.5.2 Reset Generation
9. [Wireshark Display Filter Reference — icmp](https://www.wireshark.org/docs/dfref/i/icmp.html)

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/ "Packet Sniffer › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/#stream-packets-to-wireshark "Packet Sniffer › Stream packets to Wireshark"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/#what-the-sniffer-sees "Packet Sniffer › What the sniffer sees"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/#capture-packets-and-open-them-in-wireshark "Packet Sniffer › Capture packets and open them in Wireshark"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/#watch-packets-live "Packet Sniffer › Watch packets live"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/#look-at-a-capture-in-the-console "Packet Sniffer › Look at a capture in the console"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/packet-sniffer/#choose-what-to-capture "Packet Sniffer › Choose what to capture"
[2]: https://manual.mikrotik.com/docs/cli-reference/tool/sniffer/save/#tool-sniffer-save "tool/sniffer/save › tool/sniffer/save"
[3a]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/ "Device Mode › top of the page"
[3b]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#change-device-mode "Device Mode › Change device-mode"
[4]: https://www.wireshark.org/docs/dfref/d/dhcp.html "dhcp › top of the page"
[5]: https://www.wireshark.org/docs/dfref/d/dns.html "dns › top of the page"
[6]: https://www.rfc-editor.org/rfc/rfc1035.html#section-4.1.1 "Domain Names: Implementation and Specification › §4.1.1 Header section format"
[7]: https://www.wireshark.org/docs/dfref/t/tcp.html "tcp › top of the page"
[8]: https://www.rfc-editor.org/rfc/rfc9293.html#section-3.5.2 "Transmission Control Protocol (TCP) › §3.5.2 Reset Generation"
[9]: https://www.wireshark.org/docs/dfref/i/icmp.html "icmp › top of the page"

---

**Previous:** [Q.04 — Traffic Flow](../04-traffic-flow/README.md) · **Next:** [Q.06 — Bandwidth Test](../06-bandwidth-test/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
