<div align="center">

# DNS Static Entries and Forwarding

*Chapter E — DHCP & Network Services | Topic E.03*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DNS · [MTCTCE › Module 4 DNS Client, Cache](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — static DNS entries

</div>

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

Static entries answer queries from the router's clients without asking any upstream server. [[1a]] An IPv4 address creates an A record and an IPv6 address an AAAA record, and the router also answers the matching reverse (PTR) query. [[1b]] `match-subdomain=yes` makes an entry answer for all names below it as well. [[1b]] Other types include CNAME, MX, TXT, and NXDOMAIN (answer "no such name"). [[1c]]

### Forwarding (FWD)

A `type=FWD` entry sends queries for one domain to a chosen server instead of the normal upstream servers. [[1d]] A named forwarder is a group of servers that the router queries in turn. [[1d]]

### Which entry wins

| Entries for the name | The router answers |
| --- | --- |
| None | From the cache or the upstream servers |
| Static A record | From the entry; other record types still come from upstream |
| FWD | From the `forward-to` server |
| FWD and A | From the A record |
| NXDOMAIN | "No such name" for all record types |

The second row explains a common surprise: a static A record does not hide the IPv6 (AAAA) address of a real domain. [[1a]]

### The cache

`/ip/dns/cache/print` shows what the router has cached and `/ip/dns/cache/flush` empties it, which is useful after changing an entry. [[1e]] Static entries have a default TTL of one day. [[1f]]

### Encrypted upstream queries

Normal DNS queries leave the router in clear text. With DNS over HTTPS (DoH) the router sends them encrypted to one server [[1g]]:

```routeros
/ip/dns/set use-doh-server=https://cloudflare-dns.com/dns-query verify-doh-cert=yes
```

| Parameter | What it does here |
| --- | --- |
| `use-doh-server=https://cloudflare-dns.com/dns-query` | URL of the DNS over HTTPS server that receives every query. |
| `verify-doh-cert=yes` | Checks the certificate of that server before it is trusted. |

Full argument list: [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns)

Keep a normal upstream server configured, because the router needs it to look up the name of the DoH server. There is no fallback: when the DoH server cannot be reached, devices get an error. FWD entries keep using their own servers. [[1g]]

### Prerequisite: serving the LAN

Clients only use these entries if they use the router as their DNS server and `allow-remote-requests=yes` is set (C.05). [[1h]]

### How it connects

```text
E.03 local names ──► Chapter I hairpin NAT is often avoided with a static DNS entry
                 ──► Chapter M VPN: forward the office domain to the office DNS server
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration + A.03 internet |
| Laptop | ether2, DNS `192.168.88.1` from DHCP |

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
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>DNS 192.168.88.1"]
```

## 💻 Method A — CLI

### Step 1 — Add local names

```routeros
/ip/dns/static/add name=nas.lan address=192.168.88.20
/ip/dns/static/add name=files.lan type=CNAME cname=nas.lan
/ip/dns/static/print
```

| Parameter | What it does here |
| --- | --- |
| `cname=nas.lan` | The name that this alias points to. |

Full argument list: [`/ip/dns/static`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/static/#ip-dns-static) · Source: [[1b]]

### Step 2 — Test from the laptop

```powershell
nslookup nas.lan 192.168.88.1
nslookup files.lan 192.168.88.1
nslookup 192.168.88.20 192.168.88.1
```

The last line tests the reverse lookup. [[1b]]

### Step 3 — Block a name

```routeros
/ip/dns/static/add name=tracker.example.com type=NXDOMAIN
```

CLI reference: [`/ip/dns/static`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/static/#ip-dns-static) · Source: [[1c]]

`nslookup tracker.example.com 192.168.88.1` now returns "non-existent domain".

### Step 4 — Forward one domain

```routeros
/ip/dns/static/add name=example.org type=FWD forward-to=9.9.9.9 match-subdomain=yes
```

CLI reference: [`/ip/dns/static`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/static/#ip-dns-static) · Source: [[1d]]

Queries for `example.org` and its subdomains now go to `9.9.9.9`.

### Step 5 — Inspect and flush the cache

```routeros
/ip/dns/cache/print
/ip/dns/cache/flush
```

CLI reference: [`/ip/dns/cache`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/cache/#ip-dns-cache) · [`/ip/dns/cache/flush`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/cache/flush/#ip-dns-cache-flush) · Source: [[1e]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `nas.lan` | `192.168.88.20` |
| `files.lan` | CNAME to `nas.lan` |
| Reverse `192.168.88.20` | `nas.lan` |
| `tracker.example.com` | Non-existent domain |

## 🔄 Reset Before Method B

Remove only the entries this topic added:

```routeros
/ip/dns/static/remove [find name=nas.lan]
/ip/dns/static/remove [find name=files.lan]
/ip/dns/static/remove [find name=tracker.example.com]
/ip/dns/static/remove [find name=example.org]
/ip/dns/cache/flush
```

CLI reference: [`/ip/dns/static`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/static/#ip-dns-static) · [`/ip/dns/cache/flush`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/cache/flush/#ip-dns-cache-flush)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Static entries

**IP → DNS → Static → +**: Name `nas.lan`, Address `192.168.88.20`. Add the CNAME, NXDOMAIN, and FWD entries with the **Type** field.

### Step 2 — Cache

**IP → DNS → Cache**, then **Flush Cache**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Local name not found | Laptop uses another DNS server | `ipconfig /all` DNS must be `192.168.88.1`. |
| Old answer still returned | Cache on the router or laptop | `/ip/dns/cache/flush`; `ipconfig /flushdns`. [[1e]] |
| LAN cannot use the router's DNS | `allow-remote-requests=no` | Enable it. [[1h]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Static DNS entries only affect clients that use the router as their DNS server.

## 🔬 Evidence from My Other Labs

A static name on the router was used across two sites:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 resolves `isp.lab` through its router | `192.168.100.1`, 5 of 5 replies | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |
| PC2 at the branch resolves the same name | Resolved, 5 of 5 replies | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |
| Test name `lab02.test` on the ISP router | Resolved to `8.8.8.1`, 7 of 7 replies | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/dns/static/add name= address=` | Local A/AAAA + PTR [[1b]] |
| `type=CNAME`, `NXDOMAIN`, `FWD` | Alias, block, forward [[1c]] |
| `match-subdomain=yes` | Also answer names below [[1b]] |
| `/ip/dns/cache/flush` | Clear cached answers [[1e]] |

## 💡 Key Takeaways

- Static entries give LAN devices names without a separate DNS server.
- FWD entries split DNS by domain.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You add `nas.lan` on the router, but one phone cannot resolve it. What do you check?</b></summary>

Which DNS server the phone uses. Static entries only work for devices that ask the router. [[1i]]

</details>

<details>
<summary><b>2. `nslookup 192.168.88.20` returns `nas.lan`, but you never created a PTR record. Why?</b></summary>

The router answers reverse lookups for static addresses by itself. [[1b]]

</details>

<details>
<summary><b>3. You changed an entry and still get the old address. What do you flush, and in which order?</b></summary>

First the router with `/ip/dns/cache/flush` [[1e]], then the laptop with `ipconfig /flushdns`.

</details>

<details>
<summary><b>4. What is the difference between NXDOMAIN and a FWD entry without `forward-to`?</b></summary>

NXDOMAIN says that the name does not exist. FWD without a server sends the query to the normal upstream servers. [[1d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[1a]] How the router answers a query · [[1b]] Local names · [[1c]] More record types and regular expressions · [[1d]] Send a domain to another DNS server · [[1e]] Check and troubleshoot · [[1f]] Cache · [[1g]] DNS over HTTPS · [[1h]] Use the router as the DNS server for your network · [[1i]] top of the page

[1a]: https://manual.mikrotik.com/docs/network-management/dns/#how-the-router-answers-a-query "DNS › How the router answers a query"
[1b]: https://manual.mikrotik.com/docs/network-management/dns/#local-names "DNS › Local names"
[1c]: https://manual.mikrotik.com/docs/network-management/dns/#more-record-types-and-regular-expressions "DNS › More record types and regular expressions"
[1d]: https://manual.mikrotik.com/docs/network-management/dns/#send-a-domain-to-another-dns-server "DNS › Send a domain to another DNS server"
[1e]: https://manual.mikrotik.com/docs/network-management/dns/#check-and-troubleshoot "DNS › Check and troubleshoot"
[1f]: https://manual.mikrotik.com/docs/network-management/dns/#cache "DNS › Cache"
[1g]: https://manual.mikrotik.com/docs/network-management/dns/#dns-over-https "DNS › DNS over HTTPS"
[1h]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"
[1i]: https://manual.mikrotik.com/docs/network-management/dns/ "DNS › top of the page"

---

**Previous:** [E.02 — DHCP Relay](../02-dhcp-relay/README.md) · **Next:** [E.04 — NTP, Clock, and Identity](../04-ntp-clock-and-identity/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
