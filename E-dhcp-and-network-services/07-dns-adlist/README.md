<div align="center">

# DNS Adlist

*Chapter E — DHCP & Network Services | Topic E.07*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DNS

</div>

## 📝 Overview

The router's DNS resolver can block ad and tracker domains for every device on the LAN, using public block lists. This topic sizes the DNS cache, adds an adlist, tests a blocked name, and allows one name back.

## 🎯 Why This Matters

Blocking at the router covers phones, TVs, and other devices where installing an ad blocker is not possible. It builds directly on the DNS features from B.08, E.03, and I.03.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [E.03 — DNS Static Entries and Forwarding](../03-dns-static-entries-and-forwarding/README.md) | Static and FWD entries. |
| [I.03 — Redirect, Netmap, and NAT Helpers](../../I-network-address-translation/03-redirect-netmap-and-nat-helpers/README.md) | Forcing devices to use the router's DNS. |

## 📚 Theory

### How blocking works

For a name on an adlist, A queries are answered with `0.0.0.0` and AAAA queries with `::`; other record types still come from upstream. [[1a]] Only the exact listed name is blocked, not names below it, and blocked answers have a 2-second TTL. [[1b]]

### Cache size first

Adlist names are stored in the DNS cache, at roughly 75 bytes per name (about 6 MiB for 75,000 names), so the cache must be raised before adding a list. [[1c]] If the cache is too small, the import stops with "adlist read: max cache size reached"; raising the size afterwards does not finish it, so remove and re-add the list. [[1d]] On the 32 MB hAP lite, choose small lists. [[2]]

### Sources and limits

A list is an HTTPS URL or a file on the router, with one name per line in hosts format or plain. [[1b]] Certificates are checked by default (`ssl-verify=yes`). [[1b]] Up to 64 adlists are supported; names must be lower case and wildcards are not supported. [[1b]] Devices that use another DNS server bypass the router's adlists. [[1e]]

### Allowing a name

There is no allow list. A static FWD entry for the name makes the router resolve it upstream, because FWD entries do not apply adlists. [[1a]]

### Maintenance

Lists are checked for changes every 4 hours; `reload` checks immediately and `pause` stops all adlists for a set time. [[1b]] Disabling a list does not free its memory; only removing it does. [[1b]]

### Adlist, NXDOMAIN, or firewall?

| Method | What the client sees | Names below the entry | Good for |
| --- | --- | --- | --- |
| Adlist | Address `0.0.0.0` or `::` [[1d]] | Not blocked [[1b]] | Thousands of names from a list |
| Static NXDOMAIN entry (E.03) | "No such name" [[1a]] | Blocked with `match-subdomain=yes` [[1f]] | A few names of your own |
| Firewall rule with an address list (Chapter H) | A connection that fails | Depends on the list | Devices that do not use the router's DNS |

The first two are DNS answers, so they only work for devices that ask the router. [[1e]]

### How it connects

```text
Builds on   E.03 DNS Static Entries and Forwarding · I.03 Redirect, Netmap, and NAT Helpers
This topic  E.07 DNS Adlist
Leads to    E.08 Back To Home
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, default configuration + A.03 |
| Client | Laptop using `192.168.88.1` for DNS |
| List | A small file-based list first (Step 2), then a URL list if memory allows |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | The better choice for long lists, because you can give a virtual machine more memory. |
| hAP lite | ⚠️ Partly | Only short lists. The router has 32 MB of RAM. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>DNS 192.168.88.1"]
    UP --- LIST(("Public block list"))
```

## 💻 Method A — CLI

### Step 1 — Raise the cache

```routeros
/system/resource/print
/ip/dns/set cache-size=16384
```

CLI reference: [`/system/resource`](https://manual.mikrotik.com/docs/cli-reference/system/resource/#system-resource) · [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns) · Source: [[1d]]

Check free memory first and record it.

### Step 2 — A small test list from a file

```routeros
/file/add name=adlist.txt contents="0.0.0.0 ads.example.net\ntracker.example.net\n"
/ip/dns/adlist/add file=adlist.txt
/ip/dns/adlist/print
```

| Parameter | What it does here |
| --- | --- |
| `name=adlist.txt` | Name of the file to create. |
| `contents="0.0.0.0 ads.example.net\ntracker.example.n…` | The text written to the file; `\n` starts a new line. |

Full argument list: [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file) · [`/ip/dns/adlist`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/adlist/#ip-dns-adlist) · Source: [[1d]]

### Step 3 — Test

```powershell
nslookup ads.example.net 192.168.88.1
```

The answer is `0.0.0.0`. [[1a]]

### Step 4 — Allow one name

```routeros
/ip/dns/static/add name=ads.example.net type=FWD
```

| Parameter | What it does here |
| --- | --- |
| `name=ads.example.net` | The name to answer; upper and lower case are treated the same. |
| `type=FWD` | Record type. `FWD` without `forward-to` sends the query to the normal upstream servers. |

Full argument list: [`/ip/dns/static`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/static/#ip-dns-static) · Source: [[1d]]

The name now resolves normally.

### Step 5 — A public list (optional)

```routeros
/ip/dns/adlist/add url=https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts
/ip/dns/adlist/print
```

CLI reference: [`/ip/dns/adlist`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/adlist/#ip-dns-adlist) · Source: [[1d]]

Watch memory with `/system/resource/print`. If the import stops, remove the list; it is too large for this device.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `ads.example.net` | `0.0.0.0` |
| After FWD entry | Normal answer |
| `match-count` | Increases with blocked queries [[1d]] |

## 🔄 Reset Before Method B

```routeros
/ip/dns/adlist/remove [find]
/ip/dns/static/remove [find name=ads.example.net]
/file/remove adlist.txt
```

CLI reference: [`/ip/dns/adlist`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/adlist/#ip-dns-adlist) · [`/ip/dns/static`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/static/#ip-dns-static) · [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Cache size

**IP → DNS**: Cache Size `16384`.

### Step 2 — Adlist

**IP → DNS → Adlist → +**: File or URL.

### Step 3 — Allow a name

**IP → DNS → Static → +**: Name, Type `FWD`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| "max cache size reached" in the log | Cache too small | Raise it, then remove and re-add the list. [[1d]] |
| Some devices still see ads | They use another DNS server | I.03 redirect; check DHCP DNS. [[1e]] |
| Subdomains not blocked | Only exact names are blocked [[1b]] | Add those names. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Large public lists may not fit in the hAP lite's memory, so the lesson starts with a small file-based list.
- Up to 64 adlists are supported, names must be lower case, and wildcards are not supported.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `cache-size` first | ~75 bytes per name [[1c]] |
| `/ip/dns/adlist/add url=` / `file=` | Add a list [[1d]] |
| Blocked → `0.0.0.0` / `::` | Behaviour [[1a]] |
| FWD static entry | Allow a name [[1a]] |
| `pause`, `reload` | Maintenance [[1b]] |

## 💡 Key Takeaways

- Size the cache before adding a list, especially on small devices.
- Router-level blocking only works for devices that use the router's DNS.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You add a list with 75,000 names. How large must the cache be at least?</b></summary>

About 6 MiB for the names alone, plus room for the normal cache. The manual uses `cache-size=16384`. [[1d]]

</details>

<details>
<summary><b>2. The log says `max cache size reached`. You raise the cache. Is the list complete now?</b></summary>

No. The import stopped. Remove the adlist and add it again. [[1d]]

</details>

<details>
<summary><b>3. `example.com` is on the list. Is `ads.example.com` blocked too?</b></summary>

No, only the exact name. [[1b]]

</details>

<details>
<summary><b>4. One site must work although it is on the list. What do you add?</b></summary>

A static entry with `type=FWD` for the name. Adlists do not apply to FWD entries. [[1a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[1a]] How the router answers a query · [[1b]] Adlists · [[1c]] Cache · [[1d]] Block ads with adlists · [[1e]] top of the page · [[1f]] Local names
2. [MikroTik — hAP lite (RB941-2nD)](https://mikrotik.com/product/RB941-2nD)

[1a]: https://manual.mikrotik.com/docs/network-management/dns/#how-the-router-answers-a-query "DNS › How the router answers a query"
[1b]: https://manual.mikrotik.com/docs/network-management/dns/#adlists "DNS › Adlists"
[1c]: https://manual.mikrotik.com/docs/network-management/dns/#cache "DNS › Cache"
[1d]: https://manual.mikrotik.com/docs/network-management/dns/#block-ads-with-adlists "DNS › Block ads with adlists"
[1e]: https://manual.mikrotik.com/docs/network-management/dns/ "DNS › top of the page"
[1f]: https://manual.mikrotik.com/docs/network-management/dns/#local-names "DNS › Local names"
[2]: https://mikrotik.com/product/RB941-2nD "hAP lite (RB941-2nD) › top of the page"

---

**Previous:** [E.06 — Scheduler and Scripts](../06-scheduler-and-scripts/README.md) · **Next:** [E.08 — Back To Home](../08-back-to-home/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
