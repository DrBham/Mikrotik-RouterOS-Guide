<div align="center">

# SNMP Monitoring

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — SNMP read, MIB database

</div>

## 📝 Overview

SNMP lets a monitoring system read counters such as interface traffic, CPU, and uptime from many devices at once, and receive alerts (traps). This topic enables SNMP on the router, restricts it to one collector, and reads it from the laptop.

## 🎯 Why This Matters

Tools like Zabbix, LibreNMS, PRTG, and The Dude collect data by SNMP. A router that answers SNMP only to the monitoring server is visible in those dashboards without being exposed to everyone.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [Q.02 — Resources, Profiler, and Graphing](../02-resources-profiler-and-graphing/README.md) | What is worth monitoring. |
| [H.02 — Protecting the Router](../../H-firewall-and-network-security/02-protecting-the-router/README.md) | Restricting management protocols. |

## 📚 Theory

### Agent, collector, communities

The router's SNMP agent answers on UDP 161; traps are sent to UDP 162. [[1a]] SNMPv1/v2c use a community name as a simple password; SNMPv3 adds authentication and encryption. [[1b]]

### The default community

The default `public` community is readable from any address (`::/0`), so restrict it or replace it. [[1c]] Write access (`write-access=yes`) allows changing the identity, running scripts, and rebooting; the manual calls it dangerous. [[1d]]

### The manual's configuration

```routeros
/snmp/set enabled=yes contact="NOC" location="Server room"
/snmp/community/add name=monit addresses=192.0.2.0/24 security=none read-access=yes
```

| Parameter | What it does here |
| --- | --- |
| `enabled=yes` | Lets the SNMP agent answer queries and send traps. |
| `contact="NOC"` | Contact text that any collector can read. |
| `location="Server room"` | Location text that any collector can read. |
| `read-access=yes` | Collectors may read values. |

Full argument list: [`/snmp`](https://manual.mikrotik.com/docs/cli-reference/snmp/#snmp) · [`/snmp/community`](https://manual.mikrotik.com/docs/cli-reference/snmp/community/#snmp-community)

Source: [[1c]]

### OIDs and MIB files

Every value has a number, the **OID**. A **MIB** file gives names to the numbers. The usual values are in standard MIBs. The values that only RouterOS has are below `1.3.6.1.4.1.14988`, and MikroTik publishes the file for them with every release. [[1e]]

You do not have to search for the numbers. RouterOS prints them for every menu, for example with `/interface/print oid where name=ether1`. [[1e]]

| OID | Value |
| --- | --- |
| `1.3.6.1.2.1.1.5.0` | Name of the router [[1f]] |
| `1.3.6.1.2.1.2.2.1.8.<n>` | Is the interface up? [[1e]] |
| `1.3.6.1.2.1.31.1.1.1.6.<n>` and `….10.<n>` | Bytes in and bytes out [[1e]] |
| `1.3.6.1.2.1.2.2.1.14.<n>` | Receive errors [[1e]] |
| `1.3.6.1.4.1.14988.1.1.3.<index>.0` | Temperature, voltage, and fans [[4]] |

`<n>` is the number of the interface on this router. It differs from router to router. [[1e]]

### From counters to Mbit/s

A byte counter only grows. The collector reads it twice and calculates the speed itself:

```text
10:00:00   bytes-in = 1,200,000,000
10:01:00   bytes-in = 1,275,000,000

75,000,000 bytes × 8 bits ÷ 60 seconds = 10,000,000 bit/s = 10 Mbit/s
```

The old counters have 32 bits and start again at zero when they are full. At 100 Mbit/s that takes only 5.7 minutes, and a collector that asks less often gets wrong values. [[5a]] The two byte counters in the table above are the 64-bit versions. [[5b]]

### Traps

A collector asks every few minutes. A trap is the other direction: the router reports an event at once, to UDP port 162. [[1g]]

`trap-target`, `trap-community`, and `trap-version` say where and how to send. `trap-generators` says when: [[1g]]

| Generator | Sends a trap when |
| --- | --- |
| `temp-exception` | The CPU gets too hot; the only one that is on by default |
| `interfaces` | An interface goes up or down |
| `start-trap` | The SNMP service starts |

`/snmp/send-trap` sends one trap by hand, to test the path. [[1g]]

### How it connects

```text
Builds on   Q.02 Resources, Profiler, and Graphing · H.02 Protecting the Router
This topic  Q.03 SNMP Monitoring
Leads to    Q.04 Traffic Flow
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR |
| Collector | The router itself for the first test; then the laptop `192.168.88.50` with an SNMP tool such as `snmpwalk` |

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
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50<br/>SNMP collector"]
```

## 💻 Method A — CLI

### Step 1 — Enable SNMP with a restricted community

```routeros
/snmp/set enabled=yes contact="Lab" location="Desk"
/snmp/community/add name=monit addresses=192.168.88.50/32,192.168.88.1/32 security=none read-access=yes
/snmp/community/set [find name=public] addresses=192.168.88.50/32
```

| Parameter | What it does here |
| --- | --- |
| `contact="Lab"` | Contact text that any collector can read. |
| `location="Desk"` | Location text that any collector can read. |

Full argument list: [`/snmp`](https://manual.mikrotik.com/docs/cli-reference/snmp/#snmp) · [`/snmp/community`](https://manual.mikrotik.com/docs/cli-reference/snmp/community/#snmp-community) · Source: [[1c]]

### Step 2 — Find an OID

```routeros
/interface print oid where name=ether1
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface) · Source: [[1e]]

### Step 3 — Read the values

The router can ask itself, as long as its own address is allowed in the community: [[1b]]

```routeros
/tool/snmp-get address=192.168.88.1 version=2c community=monit oid=1.3.6.1.2.1.1.5.0
/tool/snmp-walk address=192.168.88.1 version=2c community=monit oid=1.3.6.1.2.1.2.2.1.2
```

| Parameter | What it does here |
| --- | --- |
| `address=192.168.88.1` | The router to ask. |

Full argument list: [`/tool/snmp-get`](https://manual.mikrotik.com/docs/cli-reference/tool/snmp-get/#tool-snmp-get) · [`/tool/snmp-walk`](https://manual.mikrotik.com/docs/cli-reference/tool/snmp-walk/#tool-snmp-walk)

The first command returns the name of the router, the second one the names of all interfaces.

Then ask from the laptop. With net-snmp, the second command is: [[1c]]

```text
snmpwalk -v2c -c monit 192.168.88.1 1.3.6.1.2.1.2.2.1.2
```

### Step 4 — Send a test trap

```routeros
/snmp/set trap-target=192.168.88.50 trap-community=monit trap-version=2 trap-generators=temp-exception,interfaces
/snmp/send-trap oid=1.3.6.1.2.1.1.5.0 type=string value="test trap"
```

| Parameter | What it does here |
| --- | --- |
| `type=string` | Data type of the value, here text. |
| `value="test trap"` | The text the trap carries. |

Full argument list: [`/snmp`](https://manual.mikrotik.com/docs/cli-reference/snmp/#snmp) · [`/snmp/send-trap`](https://manual.mikrotik.com/docs/cli-reference/snmp/send-trap/#snmp-send-trap)

Wireshark on the laptop shows the trap with the capture filter `udp port 162`. [[1g]] Then unplug the cable of a second LAN device and plug it in again: two more traps arrive, link down and link up.

### Step 5 — Repeat the query with SNMPv3

The name of a v2c community is sent in clear text with every query. [[1c]] SNMPv3 can hide it: [[1b]]

| `security` | Protection | Who can ask |
| --- | --- | --- |
| `none` | Only the name | v1 and v2c |
| `authorized` | Password | v3 only |
| `private` | Password and encryption | v3 only |

```routeros
/snmp/community/add name=monitv3 security=private addresses=192.168.88.50/32,192.168.88.1/32 authentication-protocol=SHA256 authentication-password="YOUR_AUTH_PASSWORD" encryption-protocol=AES encryption-password="YOUR_ENCRYPTION_PASSWORD"
/tool/snmp-get address=192.168.88.1 version=3 security=private community=monitv3 authentication-protocol=SHA256 authentication-password="YOUR_AUTH_PASSWORD" encryption-protocol=AES encryption-password="YOUR_ENCRYPTION_PASSWORD" oid=1.3.6.1.2.1.1.5.0
```

| Parameter | What it does here |
| --- | --- |
| `authentication-protocol=SHA256` | How the password is checked; the same on both sides. |
| `authentication-password="YOUR_AUTH_PASSWORD"` | The password for the login, at least 8 characters. |
| `encryption-protocol=AES` | How the values are encrypted; the same on both sides. |
| `encryption-password="YOUR_ENCRYPTION_PASSWORD"` | The password for the encryption, at least 8 characters. |

Full argument list: [`/snmp/community`](https://manual.mikrotik.com/docs/cli-reference/snmp/community/#snmp-community) · [`/tool/snmp-get`](https://manual.mikrotik.com/docs/cli-reference/tool/snmp-get/#tool-snmp-get)

Both passwords need at least 8 characters. [[1b]] The answer is the same as in Step 3, but nobody on the way can read it.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `/tool/snmp-get` on the router | The name of the router |
| `snmpwalk` on the laptop | The names of the interfaces |
| Query from another address | No answer |
| Test trap | Received on UDP 162 |

## 🔄 Reset Before Method B

```routeros
/snmp/set enabled=no trap-community=public trap-version=1 trap-generators=temp-exception
/snmp/set !trap-target
/snmp/community/remove [find name~"^monit"]
/snmp/community/set [find name=public] addresses=::/0
```

| Parameter | What it does here |
| --- | --- |
| `enabled=no` | Turns the SNMP agent off. |

Full argument list: [`/snmp`](https://manual.mikrotik.com/docs/cli-reference/snmp/#snmp) · [`/snmp/community`](https://manual.mikrotik.com/docs/cli-reference/snmp/community/#snmp-community)

The trap community must exist, so it goes back to `public` before `monit` is removed. [[1g]] A `!` in front of a parameter unsets it. [[2]] If your version refuses that line, skip it: the agent sends no traps while it is off. [[3]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — SNMP settings

**IP → SNMP**: Enabled, Contact, Location, Trap settings.

### Step 2 — Communities

**IP → SNMP → Communities**: add `monit` with the Addresses `192.168.88.50/32` and `192.168.88.1/32`, Read Access.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No answer from the router | Community address list excludes the collector, or SNMP disabled | Check `addresses`. [[1a]] |
| A v2c tool gets no answer from `monitv3` | The levels `authorized` and `private` need SNMPv3 | Use v3, or a separate community for v2c. [[1a]] |
| All settings are right, still no answer | A firewall drops UDP 161 | Allow it from the collector only. [[1a]] |
| Answers to anyone | `public` left open | Restrict or remove it. [[1h]] |
| Traps not received | Collector firewall blocks UDP 162 | Allow it. [[1a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- SNMPv1 and v2c use only a community name as a password; restrict access to one collector, or use SNMPv3.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| UDP 161 / 162 | Queries / traps [[1a]] |
| Community `addresses=` | Who may query [[1i]] |
| `public` | Open by default; restrict it [[1h]] |
| `write-access` | Dangerous [[1d]] |

## 💡 Key Takeaways

- Enable SNMP read-only, for the collector's address only.
- Never leave the default community open.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A wrong community name and a router without power look the same to the collector. Why?</b></summary>

The router does not answer a request that matches no community. The collector sees a timeout in both cases. [[1i]]

</details>

<details>
<summary><b>2. Two readings of `bytes-in`, 10 seconds apart, differ by 12,500,000 bytes. How fast is the traffic?</b></summary>

12,500,000 × 8 ÷ 10 = 10,000,000 bit/s, so 10 Mbit/s.

</details>

<details>
<summary><b>3. Why is a community with `write-access=yes` a risk?</b></summary>

Everyone who knows its name can change the identity, run scripts, and reboot the router. [[1d]]

</details>

<details>
<summary><b>4. You set `trap-target`, but no trap arrives when `ether3` goes down. What is missing?</b></summary>

`trap-generators=interfaces`. By default, only the temperature trap is on. [[1g]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — SNMP](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/): [[1a]] Check and troubleshoot · [[1b]] SNMPv3 security · [[1c]] Enable SNMP for a collector · [[1d]] SNMP write · [[1e]] Find an OID · [[1f]] Change the identity · [[1g]] Receive traps · [[1h]] top of the page · [[1i]] Restrict a community
2. [RouterOS Manual — Scripting (Common commands)](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[2]] Common commands
3. [RouterOS CLI Reference — snmp](https://manual.mikrotik.com/docs/cli-reference/snmp/): [[3]] snmp
4. [RouterOS Manual — Health](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/health/): [[4]] SNMP OIDs
5. [RFC 2863 — The Interfaces Group MIB](https://www.rfc-editor.org/rfc/rfc2863.html): [[5a]] §3.1.6 Counter Size · [[5b]] §6 Interfaces Group Definitions

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#check-and-troubleshoot "SNMP › Check and troubleshoot"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#snmpv3-security "SNMP › SNMPv3 security"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#enable-snmp-for-a-collector "SNMP › Enable SNMP for a collector"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#snmp-write "SNMP › SNMP write"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#find-an-oid "SNMP › Find an OID"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#change-the-identity "SNMP › Change the identity"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#receive-traps "SNMP › Receive traps"
[1h]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/ "SNMP › top of the page"
[1i]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/snmp/#restrict-a-community "SNMP › Restrict a community"
[2]: https://manual.mikrotik.com/docs/developer-guides/scripting/#common-commands "Scripting (Common commands) › Common commands"
[3]: https://manual.mikrotik.com/docs/cli-reference/snmp/#snmp "snmp › snmp"
[4]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/health/#snmp-oids "Health › SNMP OIDs"
[5a]: https://www.rfc-editor.org/rfc/rfc2863.html#section-3.1.6 "The Interfaces Group MIB › §3.1.6 Counter Size"
[5b]: https://www.rfc-editor.org/rfc/rfc2863.html#section-6 "The Interfaces Group MIB › §6 Interfaces Group Definitions"

---

**Previous:** [Q.02 — Resources, Profiler, and Graphing](../02-resources-profiler-and-graphing/README.md) · **Next:** [Q.04 — Traffic Flow](../04-traffic-flow/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
