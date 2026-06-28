<div align="center">

# Logs and Remote Syslog

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

The log is the first place to look when something changed and nobody knows why. This topic reads and filters the RouterOS log, keeps a separate debug buffer for one feature, saves logs to disk, and sends them to a syslog server on the laptop.

## 🎯 Why This Matters

The default log lives in memory and disappears on reboot, which is exactly when you need it most. Keeping logs on disk or on another machine turns "it rebooted and stopped working" into something you can investigate.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [E.04 — NTP, Clock, and Identity](../../E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) | Log timestamps must be correct. |
| [E.06 — Scheduler and Scripts](../../E-dhcp-and-network-services/06-scheduler-and-scripts/README.md) | Scripts write to the log. |

## 📚 Theory

### Default logging

By default, `info`, `error`, and `warning` messages go to `memory`, and `critical` messages go to `echo` (the console). [1] The memory buffer keeps the newest 1000 entries and is lost on reboot. [1] Debug messages are not logged by default. [1]

### Rules and actions

Logging is built from **rules** (`/system/logging`: which topics) and **actions** (`/system/logging/action`: where to send them). [1] A rule matches an entry only if the entry has all the listed topics; `!` excludes a topic. [1]

| Action target | Where entries go [1] |
| --- | --- |
| `memory` | RAM buffer (default 1000 lines) |
| `disk` | Files `log.0.txt`, `log.1.txt` in `/file` (1000 lines, 2 files by default) |
| `remote` | Syslog server; default `remote=0.0.0.0`, UDP 514 |
| `email`, `script` | Mail or a script |

### Debug and secrets

Debug messages can contain secrets; the manual warns, for example, that `ssh,debug` logs session keys. Keep debug output out of remote and email actions. [1]

### How it connects

```text
Q.01 logs ──► Q.02 resources and graphs ──► Q.03 SNMP ──► Q.05 packet capture when logs are not enough
```

## 📖 References

1. [RouterOS Manual — Logs](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/)

---

**Previous:** [P.04 — IPv6 Firewall](../../P-ipv6-networking/04-ipv6-firewall/README.md) · **Next:** [Q.02 — Resources, Profiler, and Graphing](../02-resources-profiler-and-graphing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
