<div align="center">

# Logs and Remote Syslog

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — logging, history · [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=7) — supout.rif, contacting MikroTik support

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

A new router has four rules: [[1a]]

| Topic | Action | What happens |
| --- | --- | --- |
| `info` | `memory` | Kept in RAM |
| `warning` | `memory` | Kept in RAM |
| `error` | `memory` | Kept in RAM |
| `critical` | `echo` | Printed on open terminals, or at the next login |

The memory buffer keeps the newest 1000 entries and is lost on reboot. [[1a]] Debug messages are not logged by default. [[1b]]

### Read one entry

```text
2026-10-02 17:35:45 system,error,critical login failure for user admin from 192.168.88.17 via ssh
```

| Part | Meaning |
| --- | --- |
| `2026-10-02 17:35:45` | When it happened, by the clock of the router |
| `system` | Which part of RouterOS wrote it |
| `error,critical` | How important it is |
| The rest | Who, from which address, and with which service |

This entry has three topics, so it matches two of the default rules: it is printed on the terminal and also kept in memory. [[1c]]

### Rules and actions

Logging is built from **rules** (`/system/logging`: which topics) and **actions** (`/system/logging/action`: where to send them). [[1a]] A rule matches an entry only if the entry has all the listed topics; `!` excludes a topic. [[1d]]

| Action target | Where entries go [[1a]] |
| --- | --- |
| `memory` | RAM buffer (default 1000 lines) |
| `disk` | Files `log.0.txt`, `log.1.txt` in `/file` (1000 lines, 2 files by default) |
| `remote` | Syslog server; default `remote=0.0.0.0`, UDP 514 |
| `email`, `script` | Mail or a script |

### What the server receives

The format decides what is left of an entry. The same failed login: [[1e]]

| `remote-log-format` | On the server |
| --- | --- |
| `default` | `system,error,critical login failure for user guest from 192.168.88.17 via ssh` |
| `syslog` | `<27>Nov 18 10:43:49 MikroTik login failure for user guest from 192.168.88.17 via ssh` |

`<27>` is the priority: the facility times 8 plus the severity. Here that is 3 (daemon) × 8 + 3 (error) = 27. [[1e]]

- The format `syslog` leaves out the topics. `add-topics-string=yes` puts them in front of the message. [[1f]]
- The time has no year and no time zone, so the clock of the router must be right (E.04). [[1f]]
- Over UDP, entries are lost while the server is unreachable. [[1f]] To encrypt the log, use `remote-protocol=tls` with `check-certificate=yes`. [[1g]]

### Debug and secrets

Debug messages can contain secrets; the manual warns, for example, that `ssh,debug` logs session keys. Keep debug output out of remote and email actions. [[1h]]

### When you need MikroTik support

The support file is a snapshot of the router for the engineers of MikroTik: the configuration, the log, the state of the processes, and crash data. [[3a]] Create it while the problem is present, before you reboot or upgrade:

```routeros
/system/sup-output name=support
```

CLI reference: [`/system/sup-output`](https://manual.mikrotik.com/docs/cli-reference/system/sup-output/#system-sup-output)

- Download `support.rif` from **Files** and send it only through the MikroTik support page. It contains your whole configuration.
- After a crash, RouterOS writes `autosupout.rif` by itself. Send that file too. [[3b]]
- You can look inside with the Supout.rif viewer of your MikroTik account. [[3a]]
- If the file list has a `flash` folder, files outside it are lost on reboot. Use `name=flash/support`. [[3c]]

### How it connects

```text
Q.01 logs ──► Q.02 resources and graphs ──► Q.03 SNMP ──► Q.05 packet capture when logs are not enough
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, default configuration + A.03 |
| Syslog receiver | Laptop `192.168.88.50` with Wireshark: capture filter `udp port 514`, display filter `syslog` [[2]] |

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
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50<br/>syslog receiver"]
```

## 💻 Method A — CLI

### Step 1 — Read and filter the log

```routeros
/log/print where topics~"interface|dhcp"
/log/print follow-only where topics~"critical"
```

The first command lists link changes and DHCP events. While the second one runs, open another WinBox window and log in with a wrong password. The failed login appears at once, with your address and the service. [[1c]] Press Ctrl+C to stop.

Two more searches that help after a problem:

```routeros
/log/print where time>"2026-12-28 01:00:00" and time<"2026-12-28 06:00:00"
/log/print where topics~"system" and message~" by "
```

CLI reference: [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log)

The first one shows one night. [[1i]] The second one shows every change of the configuration, with the user and the command. [[1j]]

When the uplink stays up but the provider stops forwarding, the log shows nothing. Use Netwatch (N.04) to log such outages. [[1i]]

### Step 2 — A separate debug buffer

```routeros
/system/logging/action/add name=dhcpdebug target=memory memory-lines=2000
/system/logging/add topics=dhcp,debug action=dhcpdebug
/log/print where buffer=dhcpdebug
```

| Parameter | What it does here |
| --- | --- |
| `target=memory` | Keeps the messages in a memory buffer on the router. |
| `memory-lines=2000` | Size of the buffer in entries; the oldest entry is dropped when it is full. |

Full argument list: [`/system/logging/action`](https://manual.mikrotik.com/docs/cli-reference/system/logging/action/#system-logging-action) · [`/system/logging`](https://manual.mikrotik.com/docs/cli-reference/system/logging/#system-logging) · [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log) · Source: [[1h]]

Renew the laptop's address (`ipconfig /renew`) and read the DHCP conversation.

### Step 3 — Keep logs across reboots

```routeros
/system/logging/add topics=info action=disk
/system/logging/add topics=warning action=disk
/system/logging/add topics=error action=disk
/system/logging/add topics=critical action=disk
/file/print where name~"^log"
```

Each topic needs its own rule. One rule with `topics=info,warning` would match only entries that have both topics, and that is none. [[1f]]

Reboot, then read the entries from before the reboot: [[1k]]

```routeros
/log/print where buffer=disk
```

CLI reference: [`/system/logging`](https://manual.mikrotik.com/docs/cli-reference/system/logging/#system-logging) · [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file) · [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log)

### Step 4 — Send the log to a syslog server

```routeros
/system/logging/action/set remote remote=192.168.88.50 remote-log-format=syslog
/system/logging/add topics=info action=remote
/system/logging/add topics=warning action=remote
/system/logging/add topics=error action=remote
/system/logging/add topics=critical action=remote
/log/warning "syslog test"
```

CLI reference: [`/system/logging/action`](https://manual.mikrotik.com/docs/cli-reference/system/logging/action/#system-logging-action) · [`/system/logging`](https://manual.mikrotik.com/docs/cli-reference/system/logging/#system-logging) · [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log)

The last command writes an entry of your own, so that you can see it arrive. [[1f]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Filtered print | Only interface/DHCP lines |
| Debug buffer | DORA messages for the laptop |
| After reboot | Old entries in `log.0.txt` |
| Wireshark on the laptop | An entry with the text `syslog test` |

## 🔄 Reset Before Method B

```routeros
/system/logging/remove [find action=dhcpdebug]
/system/logging/action/remove dhcpdebug
/system/logging/remove [find action=disk]
/system/logging/remove [find action=remote]
/system/logging/action/set remote remote=0.0.0.0 remote-log-format=default
```

CLI reference: [`/system/logging`](https://manual.mikrotik.com/docs/cli-reference/system/logging/#system-logging) · [`/system/logging/action`](https://manual.mikrotik.com/docs/cli-reference/system/logging/action/#system-logging-action) · Source: [[1h]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Log window

Open **Log** and type `dhcp` in the filter box.

### Step 2 — Actions and rules

**System → Logging → Actions → +**: `dhcpdebug`, Type `memory`, Lines `2000`. **Rules → +**: Topics `dhcp`, `debug`, Action `dhcpdebug`.

### Step 3 — Remote

Edit the `remote` action: Remote Address `192.168.88.50`, format `syslog`. Add one rule for each of `info`, `warning`, `error`, and `critical`, all with the action `remote`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Log empty after reboot | Only the memory action is used [[1l]] | Add a disk or remote action. |
| Rule never matches | Entry lacks one of the listed topics [[1d]] | A rule needs all its topics. |
| Every entry shows twice | Two actions store it, for example memory and disk | Add `where buffer=memory`. [[1l]] |
| `action name can contain only letters and numbers` | The name has a `-` or `_` | Use a name such as `dhcpdebug`. [[1l]] |
| Syslog receiver gets nothing | Laptop firewall blocks UDP 514 | Allow it on the laptop. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Logs kept in RAM are lost on reboot unless they are written to disk or sent to syslog.

## 🔬 Evidence from My Other Labs

I used the log in a GNS3 lab with a firewall rule, Netwatch, and a support file:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| A firewall rule logs dropped pings to memory and to a file | Each entry appears twice in the log, and `lab12-log.0.txt` (579 bytes) is on the disk | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| Netwatch writes a line when a neighbour is gone | Entry about 10 seconds after the port was disabled, and another one when it came back | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| Support file | `supout.rif`, 422.0 KiB; kept private | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/log/print where topics~"…"` | Filter the log [[1c]] |
| `/system/logging` / `/action` | Rules / destinations [[1a]] |
| `memory`, `disk`, `remote` | RAM, files, syslog [[1a]] |
| `debug` topics | Off by default; may contain secrets [[1h]] |

## 💡 Key Takeaways

- Memory logs vanish on reboot; send important topics to disk or a syslog server.
- Turn debug on for one topic at a time, and never send it off the router.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You add one rule with `topics=info,warning,error action=disk`, and the file stays empty. Why?</b></summary>

The rule matches only entries that have all three topics. Add one rule for each topic. [[1d]]

</details>

<details>
<summary><b>2. The router rebooted at night. Where can you still find the entries from before?</b></summary>

Only in the files on the disk or on the syslog server. The memory buffer is lost on reboot. [[1a]]

</details>

<details>
<summary><b>3. A failed login has the topics `system,error,critical`. Where does a new router put it?</b></summary>

In two places: the rule for `error` keeps it in memory, and the rule for `critical` prints it on the terminal. [[1a]] Every matching rule passes its own copy. [[1d]]

</details>

<details>
<summary><b>4. The internet was down for an hour, but the log shows nothing. Is the log broken?</b></summary>

No. The link to the provider stayed up, so nothing happened on the router itself. Netwatch can log this. [[1i]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Logs](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/): [[1a]] top of the page · [[1b]] Importance topics · [[1c]] Read the log · [[1d]] How rules match entries · [[1e]] Message formats · [[1f]] Send the log to a syslog server · [[1g]] Send the log over TLS · [[1h]] Log debug messages for one feature · [[1i]] Find what happened at a certain time · [[1j]] Find out who changed the configuration · [[1k]] Keep the log across reboots · [[1l]] Troubleshoot
2. [Wireshark Display Filter Reference — syslog](https://www.wireshark.org/docs/dfref/s/syslog.html)
3. [RouterOS Manual — Supout.rif](https://manual.mikrotik.com/docs/getting-started/supout-rif/): [[3a]] top of the page · [[3b]] Automatic supout after a crash · [[3c]] Create the file

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/ "Logs › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#importance-topics "Logs › Importance topics"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#read-the-log "Logs › Read the log"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#how-rules-match-entries "Logs › How rules match entries"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#message-formats "Logs › Message formats"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#send-the-log-to-a-syslog-server "Logs › Send the log to a syslog server"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#send-the-log-over-tls "Logs › Send the log over TLS"
[1h]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#log-debug-messages-for-one-feature "Logs › Log debug messages for one feature"
[1i]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#find-what-happened-at-a-certain-time "Logs › Find what happened at a certain time"
[1j]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#find-out-who-changed-the-configuration "Logs › Find out who changed the configuration"
[1k]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#keep-the-log-across-reboots "Logs › Keep the log across reboots"
[1l]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/log/#troubleshoot "Logs › Troubleshoot"
[2]: https://www.wireshark.org/docs/dfref/s/syslog.html "syslog › top of the page"
[3a]: https://manual.mikrotik.com/docs/getting-started/supout-rif/ "Supout.rif › top of the page"
[3b]: https://manual.mikrotik.com/docs/getting-started/supout-rif/#automatic-supout-after-a-crash "Supout.rif › Automatic supout after a crash"
[3c]: https://manual.mikrotik.com/docs/getting-started/supout-rif/#create-the-file "Supout.rif › Create the file"

---

**Previous:** [P.04 — IPv6 Firewall](../../P-ipv6-networking/04-ipv6-firewall/README.md) · **Next:** [Q.02 — Resources, Profiler, and Graphing](../02-resources-profiler-and-graphing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
