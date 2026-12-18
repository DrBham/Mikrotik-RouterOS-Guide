<div align="center">

# Netwatch

*Chapter N — Load Balancing & High Availability | Topic N.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — Netwatch

</div>

## 📝 Overview

Netwatch monitors hosts and runs a script when one goes down or comes back. This topic watches an internet host and a LAN server, logs their state changes, and uses a down script to switch something off.

## 🎯 Why This Matters

Routes with `check-gateway` react to gateway failures only. Netwatch can react to anything you can probe, such as a website or a DNS server, and can do anything a script can do: log, disable an interface, or switch a route.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [E.06 — Scheduler and Scripts](../../E-dhcp-and-network-services/06-scheduler-and-scripts/README.md) | Scripts. |
| [N.01 — WAN Failover](../01-wan-failover/README.md) | What failover is for. |

## 📚 Theory

### Probe types

Netwatch tests a host again and again, by default every 10 seconds, and runs a script when the state changes. [[1a]] Choose the type by the question that you have:

| Question | `type` | `down` means |
| --- | --- | --- |
| Does the host answer? | `simple` | One ping without an answer [[1b]] |
| Is the link slow or losing packets? | `icmp` | A limit is crossed, for example an average above 100 ms (`thr-avg`) [[1c]] |
| Does the service accept connections? | `tcp-conn` | No TCP connection to the port [[1d]] |
| Does the web server work? | `http-get`, `https-get` | The answer has a code outside 100–299. A redirect also counts as `down` [[1e]] |
| Does a name resolve? | `dns` | The record does not come back [[1f]] |

Three of the manual's examples:

```routeros
/tool/netwatch/add host=8.8.8.8 type=icmp thr-avg=10ms
/tool/netwatch/add host=8.8.8.8 type=tcp-conn port=53
/tool/netwatch/add host=mikrotik.com type=dns dns-server=8.8.8.8 record-type=A
```

| Parameter | What it does here |
| --- | --- |
| `port=53` | The TCP port the probe connects to. |
| `dns-server=8.8.8.8` | The DNS server the probe asks. |
| `record-type=A` | The DNS record type to ask for. |

Full argument list: [`/tool/netwatch`](https://manual.mikrotik.com/docs/cli-reference/tool/netwatch/#tool-netwatch)

### Scripts

`up-script` and `down-script` run when the state changes. They run as the system user with only the `read`, `write`, `test`, and `reboot` policies. [[1g]] `/tool/netwatch/print stats` shows each probe's status. [[1h]]

A script can switch a route, restart a tunnel, send an e-mail, or write to the log. [[1g]] For a command that needs another policy, put it into `/system/script` with `dont-require-permissions=yes` and start it from the Netwatch script. [[1g]] On the hAP lite, e-mail must first be allowed in device-mode. [[3]]

### After a restart

Netwatch waits 5 minutes after a reboot before the first test (`startup-delay`), and about 3 seconds after you add a probe (`start-delay`). [[1i]] Until then, the state is `unknown`. [[1a]]

### How it connects

```text
N.04 Netwatch ──► E.06 scripts ──► Chapter Q logs and alerts
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, default configuration + A.03 |
| LAN server | Laptop `192.168.88.50` |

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
    R ---|"ether2<br/>192.168.88.0/24"| PC["LAN server<br/>192.168.88.50"]
    UP --- H(("Internet host"))
```

## 💻 Method A — CLI

### Step 1 — Watch the internet

```routeros
/tool/netwatch/add host=8.8.8.8 type=icmp up-script=":log info \"internet up\"" down-script=":log warning \"internet down\""
```

CLI reference: [`/tool/netwatch`](https://manual.mikrotik.com/docs/cli-reference/tool/netwatch/#tool-netwatch) · Source: [[1c]][[2a]]

### Step 2 — Watch a LAN service

```routeros
/tool/netwatch/add host=192.168.88.50 type=tcp-conn port=80 down-script=":log warning \"web server down\""
```

| Parameter | What it does here |
| --- | --- |
| `port=80` | The TCP port the probe connects to. |

Full argument list: [`/tool/netwatch`](https://manual.mikrotik.com/docs/cli-reference/tool/netwatch/#tool-netwatch) · Source: [[1d]]

Run the web server from I.01 on the laptop.

### Step 3 — Trigger and observe

Stop the laptop's web server, wait about 10 seconds, then:

```routeros
/tool/netwatch/print stats
/log/print where message~"down|up"
```

CLI reference: [`/tool/netwatch`](https://manual.mikrotik.com/docs/cli-reference/tool/netwatch/#tool-netwatch) · [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log) · Source: [[1h]][[2b]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Web server stopped | Status down; log entry |
| Web server started | Status up |

## 🔄 Reset Before Method B

```routeros
/tool/netwatch/remove [find]
```

CLI reference: [`/tool/netwatch`](https://manual.mikrotik.com/docs/cli-reference/tool/netwatch/#tool-netwatch)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Netwatch entry

**Tools → Netwatch → +**: Host, Type, and the Up/Down scripts.

### Step 2 — Observe

Watch the Status column and **Log**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Script does nothing | Needs a policy netwatch does not have [[1g]] | Use commands within read/write/test/reboot. |
| Flapping up/down | Thresholds too tight | Relax `thr-*` values or interval. [[1c]] |
| `icmp` says `down`, but the host answers | The average is above 100 ms, the default of `thr-avg` | Compare `print stats` with the limits, then raise `thr-avg`. [[1h]] |
| `http-get` says `down`, but the page opens | The server answers with a redirect such as 302 | Widen the range: `http-codes=100-399`. [[1e]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Netwatch reports only whether each watched host is up or down; finding the cause still needs the tools from C.07.

## 🔬 Evidence from My Other Labs

Netwatch ran in two of my projects:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| LAN port of the other router disabled, `simple`, 10 s | `down` after about 10 s; both scripts wrote to the log | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| E-mail from a Netwatch script on the hAP lite | One mail for `down`, one for `up` | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| Web server in another office stopped and started | Log shows `UP`, `DOWN`, `UP` | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/tool/netwatch/add host= type=` | Probe a host or service [[1a]] |
| `up-script`, `down-script` | React to changes [[1g]] |
| `print stats` | Current status [[1h]] |

## 💡 Key Takeaways

- Netwatch watches services, not just gateways.
- Keep scripts small and log every change.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The web server answers a ping, but its website is down. Which probe type notices this?</b></summary>

`http-get` or `https-get`. They check the answer of the web server, not only the connection. [[1e]]

</details>

<details>
<summary><b>2. The router was restarted two minutes ago, and every probe says `unknown`. What do you do?</b></summary>

Wait. The first test starts 5 minutes after a reboot. [[1i]]

</details>

<details>
<summary><b>3. Where do you see when the last outage began?</b></summary>

In `since` of `/tool/netwatch/print stats`, and in the log with the topic `netwatch`. [[1h]]

</details>

<details>
<summary><b>4. A down-script needs a policy that Netwatch does not have. What are your options?</b></summary>

Use other commands, or a script in `/system/script` with `dont-require-permissions=yes`. [[1g]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Netwatch](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/): [[1a]] top of the page · [[1b]] Simple probe · [[1c]] ICMP probe · [[1d]] TCP-conn probe · [[1e]] HTTP-GET probe · [[1f]] DNS probe · [[1g]] Scripts · [[1h]] Check and troubleshoot · [[1i]] Technical details
2. [RouterOS Manual — Logs](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/): [[2a]] Feature topics · [[2b]] Read the log
3. [RouterOS Manual — Device-mode](https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/): [[3]] Available device-mode modes

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/ "Netwatch › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#simple-probe "Netwatch › Simple probe"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#icmp-probe "Netwatch › ICMP probe"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#tcp-conn-probe "Netwatch › TCP-conn probe"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#http-get-probe "Netwatch › HTTP-GET probe"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#dns-probe "Netwatch › DNS probe"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#scripts "Netwatch › Scripts"
[1h]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#check-and-troubleshoot "Netwatch › Check and troubleshoot"
[1i]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/#technical-details "Netwatch › Technical details"
[2a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#feature-topics "Logs › Feature topics"
[2b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#read-the-log "Logs › Read the log"
[3]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#available-device-mode-modes "Device-mode › Available device-mode modes"

---

**Previous:** [N.03 — VRRP Gateway Redundancy](../03-vrrp-gateway-redundancy/README.md) · **Next:** [O.01 — Dynamic Routing and OSPF Concepts](../../O-dynamic-routing/01-dynamic-routing-and-ospf-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
