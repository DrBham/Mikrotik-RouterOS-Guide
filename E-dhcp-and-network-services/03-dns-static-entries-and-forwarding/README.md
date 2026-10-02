<div align="center">

# DNS Static Entries and Forwarding

*Chapter E — DHCP & Network Services | Topic E.03*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

The router's DNS resolver (B.08) can do more than cache answers. This topic adds local names for LAN devices, forwards one domain to a different DNS server, blocks a name, and inspects and flushes the cache.

## 🎯 Why This Matters

Typing `nas.lan` is easier than remembering `192.168.88.20`, and a small office often needs its internal domain answered by its own server while everything else goes to the internet. These are all features of the same `/ip/dns` menu the LAN already uses.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.08 — DNS Concepts](../../B-network-fundamentals/08-dns-concepts/README.md) | Records, caching, TTL. |
| [E.01 — DHCP Static Leases and Options](../01-dhcp-static-leases-and-options/README.md) | A device with a fixed address to name. |

## 📚 Theory

### Static entries

Static entries answer queries from the router's clients without asking any upstream server. [1] An IPv4 address creates an A record and an IPv6 address an AAAA record, and the router also answers the matching reverse (PTR) query. [1] `match-subdomain=yes` makes an entry answer for all names below it as well. [1] Other types include CNAME, MX, TXT, and NXDOMAIN (answer "no such name"). [1]

### Forwarding (FWD)

A `type=FWD` entry sends queries for one domain to a chosen server instead of the normal upstream servers. [1] A named forwarder is a group of servers that the router queries in turn. [1]

### The cache

`/ip/dns/cache/print` shows what the router has cached and `/ip/dns/cache/flush` empties it, which is useful after changing an entry. [1] Static entries have a default TTL of one day. [1]

### Prerequisite: serving the LAN

Clients only use these entries if they use the router as their DNS server and `allow-remote-requests=yes` is set (C.05). [1]

### How it connects

```text
E.03 local names ──► Chapter I hairpin NAT is often avoided with a static DNS entry
                 ──► Chapter M VPN: forward the office domain to the office DNS server
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| RouterOS version | `TODO` |
| Starting state | Default configuration + A.03 internet |
| Laptop | ether2, DNS `192.168.88.1` from DHCP |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>DNS 192.168.88.1"]
```

## 💻 Method A — CLI

### Step 1 — Add local names

```routeros
/ip/dns/static/add name=nas.lan address=192.168.88.20
/ip/dns/static/add name=files.lan type=CNAME cname=nas.lan
/ip/dns/static/print
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/01-static.png`

### Step 2 — Test from the laptop

```powershell
nslookup nas.lan 192.168.88.1
nslookup files.lan 192.168.88.1
nslookup 192.168.88.20 192.168.88.1
```

The last line tests the reverse lookup. [1]

`TODO` 📷 *Screenshot pending:* `images/cli/02-nslookup.png`

### Step 3 — Block a name

```routeros
/ip/dns/static/add name=tracker.example.com type=NXDOMAIN
```

[1] `nslookup tracker.example.com 192.168.88.1` now returns "non-existent domain".

`TODO` 📷 *Screenshot pending:* `images/cli/03-nxdomain.png`

### Step 4 — Forward one domain

```routeros
/ip/dns/static/add name=example.org type=FWD forward-to=9.9.9.9 match-subdomain=yes
```

[1] Queries for `example.org` and its subdomains now go to `9.9.9.9`.

`TODO` 📷 *Screenshot pending:* `images/cli/04-fwd.png`

### Step 5 — Inspect and flush the cache

```routeros
/ip/dns/cache/print
/ip/dns/cache/flush
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/05-cache.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| `nas.lan` | `192.168.88.20` | `TODO` |
| `files.lan` | CNAME to `nas.lan` | `TODO` |
| Reverse `192.168.88.20` | `nas.lan` | `TODO` |
| `tracker.example.com` | Non-existent domain | `TODO` |

## 🔄 Reset Before Method B

Remove only the entries this topic added:

```routeros
/ip/dns/static/remove [find name=nas.lan]
/ip/dns/static/remove [find name=files.lan]
/ip/dns/static/remove [find name=tracker.example.com]
/ip/dns/static/remove [find name=example.org]
/ip/dns/cache/flush
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Static entries

**IP → DNS → Static → +**: Name `nas.lan`, Address `192.168.88.20`. Add the CNAME, NXDOMAIN, and FWD entries with the **Type** field.

`TODO` 📷 *Screenshot pending:* `images/gui/01-static.png`

### Step 2 — Cache

**IP → DNS → Cache**, then **Flush Cache**.

`TODO` 📷 *Screenshot pending:* `images/gui/02-cache.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Local name not found | Laptop uses another DNS server | `ipconfig /all` DNS must be `192.168.88.1`. |
| Old answer still returned | Cache on the router or laptop | `/ip/dns/cache/flush`; `ipconfig /flushdns`. [1] |
| LAN cannot use the router's DNS | `allow-remote-requests=no` | Enable it. [1] |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Static DNS entries only affect clients that use the router as their DNS server.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/dns/static/add name= address=` | Local A/AAAA + PTR [1] |
| `type=CNAME`, `NXDOMAIN`, `FWD` | Alias, block, forward [1] |
| `match-subdomain=yes` | Also answer names below [1] |
| `/ip/dns/cache/flush` | Clear cached answers [1] |

## 💡 Key Takeaways

- Static entries give LAN devices names without a separate DNS server.
- FWD entries split DNS by domain.

## 📖 References

1. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/)

---

**Previous:** [E.02 — DHCP Relay](../02-dhcp-relay/README.md) · **Next:** [E.04 — NTP, Clock, and Identity](../04-ntp-clock-and-identity/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
