<div align="center">

# Bandwidth Test

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.06*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

</div>

## 📝 Overview

Bandwidth Test measures throughput between two MikroTik devices, such as across a wireless link or a VPN tunnel. This topic runs a test between the hAP lite and a CHR with a dedicated test user, then closes the server again.

## 🎯 Why This Matters

Speed tests on the internet measure the whole path. Bandwidth Test measures one link you control, which tells you whether a slow tunnel or wireless bridge is the bottleneck.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.06 — Users and Basic Router Security](../../A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) | A.06 disabled the bandwidth server. |
| [Q.02 — Resources, Profiler, and Graphing](../02-resources-profiler-and-graphing/README.md) | Watching CPU during the test. |

## 📚 Theory

### Client and server

One side runs the client (`/tool/bandwidth-test`); the other runs the server (`/tool/bandwidth-server`). [[1a]] The server uses TCP 2000 for control and UDP 2000–65535 for data. [[1b]] It requires authentication by default, and can be restricted with `allowed-addresses4` and `allowed-addresses6`. [[1c]]

### A dedicated user

The manual creates a user that can only run tests: [[1b]]

```routeros
/user/group/add name=btest policy=test,winbox
/user/add name=btest group=btest password=...
```

### Device mode

Device mode must allow `bandwidth-test`; the `home` and `basic` modes turn it off. [[1b]]

### CPU limits

Generating traffic is CPU-heavy, so a small device may measure its own CPU limit instead of the link. Watch the CPU (Q.02) during the test.

### How it connects

```text
Builds on   A.06 Users and Basic Router Security · Q.02 Resources, Profiler, and Graphing
This topic  Q.06 Bandwidth Test
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Server | CHR on the laptop's network |
| Client | hAP lite |
| Path | hAP lite LAN ↔ CHR (wired), later through the M.02 tunnel |

**Topology**

```mermaid
flowchart LR
    R["hAP lite<br/>bandwidth-test client"] ---|"wired"| S["CHR<br/>bandwidth-test server"]
    R -.-|"later: M.02 tunnel"| S
```

## 💻 Method A — CLI

### Step 1 — Server side (CHR)

```routeros
/user/group/add name=btest policy=test,winbox
/user/add name=btest group=btest password="YOUR_TEST_PASSWORD"
/tool/bandwidth-server/set enabled=yes allowed-addresses4=192.168.88.0/24
```

Source: [[1b]]

### Step 2 — Run a test (hAP lite)

```routeros
/tool/bandwidth-test address=<CHR-address> user=btest password="YOUR_TEST_PASSWORD" protocol=tcp direction=both duration=10s
```

Source: [[1g]]

### Step 3 — Compare UDP and watch CPU

Repeat with `protocol=udp local-tx-speed=50M remote-tx-speed=50M` while `/system/resource/monitor` runs in a second session. [[1g]][[2]]

### Verify (CLI)

## 🔄 Reset Before Method B

On the CHR:

```routeros
/tool/bandwidth-server/set enabled=no
/user/remove btest
/user/group/remove btest
```

## 🪟 Method B — WinBox (GUI)

### Step 1 — Server

On the CHR: **Tools → BTest Server**: Enabled, Authenticate; create the `btest` group and user in **System → Users**.

### Step 2 — Client

On the hAP lite: **Tools → Bandwidth Test**: Test To, Protocol, Direction, User, Password, **Start**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Connection refused | Server disabled (A.06) or address not allowed | Step 1. [[1h]] |
| Not available | Device mode `home` or `basic` [[1b]] | Check device mode. |
| Result far below the link speed | CPU at 100% | Test between faster devices. [[1d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Generating traffic is CPU-heavy, so the hAP lite may measure its own CPU limit instead of the link.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/tool/bandwidth-test address= protocol= direction=` | Client [[1g]] |
| `/tool/bandwidth-server` + `allowed-addresses4` | Server, restricted [[1c]] |
| TCP 2000 + UDP 2000–65535 | Ports [[1b]] |
| `btest` user with `test` policy | Least privilege [[1b]] |

## 💡 Key Takeaways

- Measure one link at a time with Bandwidth Test.
- Turn the server off again after testing.

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bandwidth Test](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/): [[1a]] top of the page · [[1b]] Prerequisites · [[1c]] Secure the server · [[1d]] Read the results · [[1g]] Test a link · [[1h]] Troubleshoot
2. [RouterOS Manual — Resource](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/): [[2]] Watch usage live

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/ "Bandwidth Test › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#prerequisites "Bandwidth Test › Prerequisites"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#secure-the-server "Bandwidth Test › Secure the server"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#read-the-results "Bandwidth Test › Read the results"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#test-a-link "Bandwidth Test › Test a link"
[1h]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#troubleshoot "Bandwidth Test › Troubleshoot"
[2]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/#watch-usage-live "Resource › Watch usage live"

---

**Previous:** [Q.05 — Packet Sniffer and Wireshark](../05-packet-sniffer-and-wireshark/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
