<div align="center">

# Netwatch

*Chapter N — Load Balancing & High Availability | Topic N.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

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

Netwatch probe types are `simple`, `icmp`, `tcp-conn`, `http-get`, `https-get`, and `dns`. [1] The default interval is 60 seconds for `simple` and 10 seconds for the others. [1] Examples from the manual: [1]

```routeros
/tool/netwatch/add host=8.8.8.8 type=icmp thr-avg=10ms
/tool/netwatch/add host=8.8.8.8 type=tcp-conn port=53
/tool/netwatch/add host=mikrotik.com type=dns dns-server=8.8.8.8 record-type=A
```

### Scripts

`up-script` and `down-script` run when the state changes. They run as the system user with only the `read`, `write`, `test`, and `reboot` policies. [1] `/tool/netwatch/print stats` shows each probe's status. [1]

### How it connects

```text
N.04 Netwatch ──► E.06 scripts ──► Chapter Q logs and alerts
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, default configuration + A.03 |
| LAN server | Laptop `192.168.88.50` |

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

[1][2]

### Step 2 — Watch a LAN service

```routeros
/tool/netwatch/add host=192.168.88.50 type=tcp-conn port=80 down-script=":log warning \"web server down\""
```

Source: [1]

Run the web server from I.01 on the laptop.

### Step 3 — Trigger and observe

Stop the laptop's web server, wait about 10 seconds, then:

```routeros
/tool/netwatch/print stats
/log/print where message~"down|up"
```

[1][2]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Web server stopped | Status down; log entry |
| Web server started | Status up |

## 🔄 Reset Before Method B

```routeros
/tool/netwatch/remove [find]
```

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
| Script does nothing | Needs a policy netwatch does not have [1] | Use commands within read/write/test/reboot. |
| Flapping up/down | Thresholds too tight | Relax `thr-*` values or interval. [1] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Netwatch reports only whether each watched host is up or down; finding the cause still needs the tools from C.07.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/tool/netwatch/add host= type=` | Probe a host or service [1] |
| `up-script`, `down-script` | React to changes [1] |
| `print stats` | Current status [1] |

## 💡 Key Takeaways

- Netwatch watches services, not just gateways.
- Keep scripts small and log every change.

## 📖 References

1. [RouterOS Manual — Netwatch](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/netwatch/)
2. [RouterOS Manual — Logs](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/)

---

**Previous:** [N.03 — VRRP Gateway Redundancy](../03-vrrp-gateway-redundancy/README.md) · **Next:** [O.01 — Dynamic Routing and OSPF Concepts](../../O-dynamic-routing/01-dynamic-routing-and-ospf-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
