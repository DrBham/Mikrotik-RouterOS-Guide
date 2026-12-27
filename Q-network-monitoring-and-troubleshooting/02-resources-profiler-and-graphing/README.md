<div align="center">

# Resources, Profiler, and Graphing

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — Profiler, resources, health, graphs

</div>

## 📝 Overview

When a router feels slow, the question is whether it is the router or the network. This topic reads CPU and memory, finds which process uses the CPU with the profiler, and turns on graphs for interface traffic and resources over time.

## 🎯 Why This Matters

The hAP lite has one 650 MHz core and 32 MB of RAM. [[4]] Firewall rules, queues, or a packet capture can saturate it, and only the resource tools show it.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.08 — Upgrading RouterOS and Packages](../../A-mikrotik-fundamentals/08-upgrading-routeros-and-packages/README.md) | `/system/resource/print` basics. |
| [K.01 — Queue Concepts and HTB](../../K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md) | What loads the CPU. |

## 📚 Theory

### Resources

| Command | What it shows |
| --- | --- |
| `/system/resource/print` | Version, uptime, CPU load, memory, and storage [[1a]] |
| `/system/resource/monitor` | CPU and free memory, live [[1b]] |
| `/system/resource/cpu/print` | The load of every core [[1c]] |

`cpu-load` is the average of all cores. [[1d]] On a router with four cores, 25 % can mean that one core is completely busy and the other three do nothing. Such a router is slow, although the number looks good. Check the cores.

### Profiler

`/tool/profile` shows which parts of RouterOS use the CPU, grouped by classifiers such as `console`, `wireless`, `bridging`, and `firewall`. [[2a]] `cpu=total` is the default; `cpu=all` or a core number shows individual cores. [[2a]]

The name at the top tells you where to look next. The meanings come from the manual [[2b]], the advice is my own:

| Classifier | Meaning | Look at |
| --- | --- | --- |
| `firewall` | Packets go through the firewall rules | FastTrack (H.03), the number of rules |
| `queuing` | Packets wait in queues | Queues that nobody needs (K.02) |
| `ethernet`, `bridging`, `wireless` | Packets are moved between ports | Normal during a transfer; hardware offload (D.02) |
| `encrypting`, `ipsec`, `wireguard` | A VPN encrypts the traffic | The speed that this router can reach (M.02) |
| `console` | A script or an open terminal | A script that never ends (E.06) |
| `idle` | Free CPU time | Nothing |

### Graphing

Nothing is graphed by default; rules for interfaces, resources, and queues are added under `/tool/graphing`. [[3a]] Graphs are served by the router's web service at `/graphs/`, with averages kept for a day, week, month, and year. [[3b]] The default `allow-address` is `0.0.0.0/0`, so always restrict it. [[3c]]

```routeros
/tool/graphing/interface/add interface=ether1 allow-address=192.168.88.10/32
/tool/graphing/resource/add allow-address=192.168.88.10/32
```

| Parameter | What it does here |
| --- | --- |
| `interface=ether1` | The interface to graph. |

Full argument list: [`/tool/graphing/interface`](https://manual.mikrotik.com/docs/cli-reference/tool/graphing/interface/#tool-graphing-interface) · [`/tool/graphing/resource`](https://manual.mikrotik.com/docs/cli-reference/tool/graphing/resource/#tool-graphing-resource) · Source: [[3b]]

Each point in a graph is an average: [[3b]]

| Graph | One point covers |
| --- | --- |
| Daily | 5 minutes |
| Weekly | 30 minutes |
| Monthly | 2 hours |
| Yearly | 1 day |

That hides short peaks. A download of one minute at 50 Mbit/s appears as 10 Mbit/s in the daily graph (50 × 1 ÷ 5) and is almost invisible in the weekly one.

With `store-on-disk=yes`, the default, the graphs survive a reboot but write to the flash storage. For a short test on a router with little storage, set it to `no`. [[3d]]

> [!NOTE]
> A.06 disabled the `www` service. Graphs need it, so this lab re-enables it for the LAN only (Step 4).

### Health

`/system/health/print` shows the temperature, the voltage, and the fans, if the board has sensors for them. A CHR has none, and boards without sensors print nothing. [[6]] The hAP lite is one of them ([MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results)).

A tip of my own: on a router with sensors, look here first after an unexpected reboot. A low voltage points to the power supply, and a high temperature to a hot place or a broken fan.

### How it connects

```text
Builds on   A.08 Upgrading RouterOS and Packages · K.01 Queue Concepts and HTB
This topic  Q.02 Resources, Profiler, and Graphing
Leads to    Q.03 SNMP Monitoring · Q.06 Bandwidth Test
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, A.03 + A.06 |
| Laptop | `192.168.88.50` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. There are no sensors, and the load is the one of a virtual processor. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50"]
```

## 💻 Method A — CLI

### Step 1 — Baseline

```routeros
/system/resource/print
/system/resource/cpu/print
```

CLI reference: [`/system/resource`](https://manual.mikrotik.com/docs/cli-reference/system/resource/#system-resource) · [`/system/resource/cpu`](https://manual.mikrotik.com/docs/cli-reference/system/resource/cpu/#system-resource-cpu) · Source: [[1c]]

### Step 2 — Load the CPU and watch

Start a large download on the laptop, then:

```routeros
/system/resource/monitor duration=10
```

CLI reference: [`/system/resource/monitor`](https://manual.mikrotik.com/docs/cli-reference/system/resource/monitor/#system-resource-monitor) · Source: [[1b]]

### Step 3 — Find the cause

```routeros
/tool/profile cpu=total duration=5
```

CLI reference: [`/tool/profile`](https://manual.mikrotik.com/docs/cli-reference/tool/profile/#tool-profile) · Source: [[2c]]

Note which classifiers use the most CPU during the download.

### Step 4 — Turn on graphs

```routeros
/ip/service/enable www
/ip/service/set www available-from=192.168.88.0/24
/tool/graphing/interface/add interface=ether1 allow-address=192.168.88.50/32 store-on-disk=no
/tool/graphing/resource/add allow-address=192.168.88.50/32 store-on-disk=no
```

CLI reference: [`/ip/service`](https://manual.mikrotik.com/docs/cli-reference/ip/service/#ip-service) · [`/tool/graphing/interface`](https://manual.mikrotik.com/docs/cli-reference/tool/graphing/interface/#tool-graphing-interface) · [`/tool/graphing/resource`](https://manual.mikrotik.com/docs/cli-reference/tool/graphing/resource/#tool-graphing-resource) · Source: [[3b]][[5]]

After a few minutes, open `http://192.168.88.1/graphs/` on the laptop.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| CPU during the download | Clearly higher than in Step 1 |
| Top entry of the profiler | A classifier that handles packets, for example `ethernet`, `firewall`, or `networking` |
| `/graphs/` from laptop | Interface and resource graphs |
| `/graphs/` from another address | The page opens but lists no graphs [[3c]] |

## 🔄 Reset Before Method B

```routeros
/tool/graphing/interface/remove [find]
/tool/graphing/resource/remove [find]
/ip/service/set www available-from=""
/ip/service/disable www
```

CLI reference: [`/tool/graphing/interface`](https://manual.mikrotik.com/docs/cli-reference/tool/graphing/interface/#tool-graphing-interface) · [`/tool/graphing/resource`](https://manual.mikrotik.com/docs/cli-reference/tool/graphing/resource/#tool-graphing-resource) · [`/ip/service`](https://manual.mikrotik.com/docs/cli-reference/ip/service/#ip-service)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Resources

**System → Resources**, and the CPU graph in the WinBox status bar.

### Step 2 — Profile

**Tools → Profile → Start**.

### Step 3 — Graphing

**Tools → Graphing → Interface Rules → +** and **Resource Rules → +**, Allow Address `192.168.88.50/32`, Store on Disk off.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| CPU at 100% during transfers | Firewall, queues, or no FastTrack | Profile; review Chapters H and K. [[2c]] |
| `/graphs/` does not open | `www` disabled or `available-from` excludes the laptop | Step 4. [[3c]] |
| Graphs visible to everyone | `allow-address` left at `0.0.0.0/0` | Restrict it. [[3c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The profiler and graphs show this one router only; they do not monitor other devices.

## 🔬 Evidence from My Other Labs

Two labs on a CHR and one on the hAP lite used these tools:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Profiler on a CHR during one ping per second | CPU 5 %, all of it `ethernet` | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| Daily graph of the interface with that ping | At most 976 bits/s in each direction; the page needs the service `www` | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| Profiler on the hAP lite during a download of about 37 Mbit/s between two LAN ports | Switch chip: no extra CPU load. Bridge VLAN filtering: 5.0 points more | [MTCRE LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-11%20VLAN%20and%20Switch%20Chip%20on%20hAP%20lite/README.md#-results) |
| Health and resources of the hAP lite | No sensors; 650 MHz, 32 MiB of RAM, 16 MiB of storage | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/system/resource/print`, `monitor`, `cpu/print` | Load and memory [[1a]] |
| `/tool/profile` | CPU by function [[2a]] |
| `/tool/graphing/…/add allow-address=` | Graphs over time [[3b]] |
| `/graphs/` | Where to view them [[3e]] |

## 💡 Key Takeaways

- Check the CPU before blaming the network.
- Restrict graph access; it shows your traffic.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. `cpu-load` shows 25 % on a router with four cores, but transfers are slow. What do you check?</b></summary>

The single cores. One of them can be at 100 % while the average stays at 25 %. [[1d]] Use `/system/resource/cpu/print` or `/tool/profile cpu=all`.

</details>

<details>
<summary><b>2. The profiler shows `console` at the top, and nobody is logged in. Where do you look?</b></summary>

At the scripts and the scheduler. A script that runs in a loop shows up as `console`. [[2c]]

</details>

<details>
<summary><b>3. A user downloads for one minute at full speed. Why is the peak in the daily graph so low?</b></summary>

Every point is an average of 5 minutes, so the other four minutes pull it down. [[3b]]

</details>

<details>
<summary><b>4. Which password protects `/graphs/`?</b></summary>

None. The pages need no login. Only `allow-address` decides who sees a graph. [[3c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Resource](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/): [[1a]] top of the page · [[1b]] Watch usage live · [[1c]] Read per-core breakdown · [[1d]] Technical details
2. [RouterOS Manual — Profiler](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/profiler/): [[2a]] top of the page · [[2b]] Classifiers · [[2c]] Find a busy process
3. [RouterOS Manual — Graphing](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/graphing/): [[3a]] top of the page · [[3b]] Graph an interface and the router's resources · [[3c]] Control who can see the graphs · [[3d]] Keep the graphs across reboots · [[3e]] Web pages
4. [MikroTik — hAP lite (RB941-2nD)](https://mikrotik.com/product/RB941-2nD)
5. [RouterOS Manual — Securing your router](https://manual.mikrotik.com/docs/getting-started/securing-your-router/): [[5]] Management service ports
6. [RouterOS Manual — Health](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/health/)

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/ "Resource › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/#watch-usage-live "Resource › Watch usage live"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/#read-per-core-breakdown "Resource › Read per-core breakdown"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/#technical-details "Resource › Technical details"
[2a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/profiler/ "Profiler › top of the page"
[2b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/profiler/#classifiers "Profiler › Classifiers"
[2c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/profiler/#find-a-busy-process "Profiler › Find a busy process"
[3a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/graphing/ "Graphing › top of the page"
[3b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/graphing/#graph-an-interface-and-the-routers-resources "Graphing › Graph an interface and the router's resources"
[3c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/graphing/#control-who-can-see-the-graphs "Graphing › Control who can see the graphs"
[3d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/graphing/#keep-the-graphs-across-reboots "Graphing › Keep the graphs across reboots"
[3e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/graphing/#web-pages "Graphing › Web pages"
[4]: https://mikrotik.com/product/RB941-2nD "hAP lite (RB941-2nD) › top of the page"
[5]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#management-service-ports "Securing your router › Management service ports"
[6]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/health/ "Health › top of the page"

---

**Previous:** [Q.01 — Logs and Remote Syslog](../01-logs-and-remote-syslog/README.md) · **Next:** [Q.03 — SNMP Monitoring](../03-snmp-monitoring/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
