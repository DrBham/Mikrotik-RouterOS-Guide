<div align="center">

# WAN via Static IP, Route, and DNS

*Chapter C — Basic Internet Connectivity | Topic C.03*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 4 Routing](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — creating routes, setting the default route · [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DNS

</div>

## 📝 Overview

Some ISPs give a fixed address instead of DHCP. Then the three things a DHCP client did automatically in C.02 must be set by hand: the address, the default route, and DNS. This topic does exactly that.

## 🎯 Why This Matters

Business lines, data-centre uplinks, and links between routers often use static addresses. Doing it by hand also proves you understand what DHCP delivered: if any of the three pieces is missing or wrong, the symptom tells you which one.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.02 — WAN via DHCP Client](../02-wan-dhcp-client/README.md) | Same lab, same lists. |
| [B.07 — Gateway and Default Route](../../B-network-fundamentals/07-gateway-and-default-route/README.md) | The default route. |
| [B.08 — DNS Concepts](../../B-network-fundamentals/08-dns-concepts/README.md) | DNS servers. |

## 📚 Theory

### The three pieces

The official guide configures a static WAN with three commands [[1]]:

```routeros
/ip/address/add address=203.0.113.100/24 interface=ether1
/ip/route/add gateway=203.0.113.1
/ip/dns/set servers=8.8.8.8
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns)

| Command | Replaces from DHCP | Theory |
| --- | --- | --- |
| `/ip/address/add` | The leased address | B.04 |
| `/ip/route/add gateway=…` | `add-default-route` | B.07 |
| `/ip/dns/set servers=…` | `use-peer-dns` | B.08 |

A route added with only a `gateway` is a default route: the manual adds it with `/ip/route/add gateway=203.0.113.1` and no destination. [[1]] Written in full, the destination is `dst-address=0.0.0.0/0`. [[2a]]

On a router with the default configuration, disable the DHCP client on ether1 first. Otherwise it adds an address and a default route of its own. [[1]]

### Values come from the provider

The ISP gives the address, prefix, gateway, and DNS servers. In this lab the "provider" is your upstream network, so pick an address in its subnet that its DHCP server will not hand to anyone else.

> [!WARNING]
> A static address that is also in the upstream DHCP pool can be given to another device, which causes an address conflict. Check the upstream router's DHCP range first.

### Watching the gateway

With a static default route, RouterOS keeps using it even if the gateway stops answering, unless `check-gateway` is set. With `check-gateway` the router verifies the gateway with ARP, ICMP, or BFD and stops using the route when it fails. [[2b]] Chapter N builds failover on this.

### How it connects

```text
Builds on   C.02 WAN via DHCP Client · B.07 Gateway and Default Route · B.08 DNS Concepts
This topic  C.03 WAN via Static IP, Route, and DNS
Leads to    C.04 WAN via PPPoE Client
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| WAN | ether1 or wlan1 |
| Upstream subnet | For example 192.168.1.0/24, gateway 192.168.1.1 |
| Chosen static address | Outside the upstream DHCP pool |
| Starting state | Empty configuration + `WAN`/`LAN` lists (C.02 Steps 1–3, 5) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | With Adapter 1 on **NAT**, use the values of VirtualBox: address `10.0.2.15/24`, gateway `10.0.2.2`, DNS `10.0.2.3`. [[6]] |
| hAP lite | ✅ Yes | By cable or by Wi-Fi. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>e.g. 192.168.1.0/24, gateway 192.168.1.1"]
    UP ---|"WAN: ether1 or wlan1<br/>static address"| R["hAP lite"]
    R ---|"ether2, WinBox by MAC"| PC["Laptop"]
```

The examples below use `192.168.1.50/24` and gateway `192.168.1.1`. Replace them with your values.

## 💻 Method A — CLI

### Step 1 — Prepare

Reset to an empty configuration, create the lists, prepare wlan1 if used, and add the WAN interface to the `WAN` list, as in C.02 Steps 1, 2, 3, and 5. Do not add a DHCP client.

### Step 2 — Add the WAN address

```routeros
/ip/address/add address=192.168.1.50/24 interface=ether1
/ip/address/print
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · Source: [[1]][[3]]

### Step 3 — Test the gateway before routing

```routeros
/ping 192.168.1.1 count=3
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping)

The gateway is on the connected network, so this works without any route. [[4]]

### Step 4 — Add the default route

```routeros
/ip/route/add gateway=192.168.1.1
/ip/route/print
/ping 8.8.8.8 count=3
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · Source: [[1]][[2a]]

### Step 5 — Set DNS

```routeros
/ip/dns/set servers=8.8.8.8
/ping google.com count=3
```

CLI reference: [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · Source: [[1]][[5a]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Ping gateway | Replies (Step 3) |
| Ping 8.8.8.8 | Replies only after Step 4 |
| Ping google.com | Replies only after Step 5 |
| `/ip/route/print` | Static `0.0.0.0/0` via your gateway |

## 🔄 Reset Before Method B

```routeros
/system/reset-configuration no-defaults=yes skip-backup=yes
```

| Parameter | What it does here |
| --- | --- |
| `no-defaults=yes` | The router starts empty: the default configuration is not loaded after the reset. |
| `skip-backup=yes` | No `auto-before-reset.backup` file is saved first. |

Full argument list: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration)

Repeat Method A Step 1 preparation (lists and WAN membership) in WinBox or the terminal.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Add the WAN address

**IP → Addresses → +**: Address `192.168.1.50/24`, Interface `ether1`.

### Step 2 — Add the default route

**IP → Routes → +**: Dst. Address `0.0.0.0/0`, Gateway `192.168.1.1`.

### Step 3 — Set DNS

**IP → DNS**: Servers `8.8.8.8`.

### Step 4 — Test

**Tools → Ping**: the gateway, `8.8.8.8`, then `google.com`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Gateway does not answer | Wrong prefix or address, or link down | Compare with the upstream subnet (B.04). |
| Gateway answers, 8.8.8.8 does not | No default route, or gateway typo | `/ip/route/print`. [[2a]] |
| 8.8.8.8 answers, names fail | No DNS server | `/ip/dns/print`. [[5b]] |
| Works for a while, then another device loses access | Static address inside upstream DHCP pool | Choose an address outside the pool. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The upstream values are examples; use the address, gateway, and DNS your provider gives you.
- A static default route stays active when the gateway stops answering unless `check-gateway` is set.

## 🔬 Evidence from My Other Labs

Static addresses and routes between routers, from my own labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Static routes between HQ and BRANCH | PC1 to PC2 10 of 10 replies, and 10 of 10 back | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |
| Name `isp.lab` through the router's DNS | Resolved, 5 of 5 replies | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |
| `check-gateway` on a default route | Failover after about 20 seconds, 11 pings lost | [MTCRE LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-03%20Gateway%20Check%20and%20Failover/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/address/add address=a/p interface=wan` | Static WAN address [[1]] |
| `/ip/route/add gateway=g` | Default route [[1]][[2a]] |
| `/ip/dns/set servers=d` | Router DNS [[1]][[5a]] |
| `check-gateway` | Stop using a dead gateway [[2b]] |

## 💡 Key Takeaways

- Static WAN = address + default route + DNS; test after each one.
- The symptom points to the missing piece: no gateway reply, no internet IP, or no names.
- Never pick a static address from another device's DHCP pool.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Which three values does the provider have to give you for a static WAN?</b></summary>

An address with its prefix, the gateway, and at least one DNS server. [[1]]

</details>

<details>
<summary><b>2. After Step 2 the gateway answers, but `8.8.8.8` does not. Is something wrong?</b></summary>

No. The gateway is on the connected network [[4]], and the default route comes only in Step 4.

</details>

<details>
<summary><b>3. The gateway stops answering. Does the static default route disappear?</b></summary>

Not by itself. `check-gateway` makes the router test the gateway and stop using the route. [[2b]]

</details>

<details>
<summary><b>4. You configure a static WAN on a router with the default configuration and see two default routes. Why?</b></summary>

The DHCP client on ether1 is still active and added its own. Disable it first. [[1]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration): [[1]] Static IP
2. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[2a]] Default route · [[2b]] Nexthop lookup
3. [RouterOS CLI Reference — ip/address](https://manual.mikrotik.com/docs/cli-reference/ip/address/): [[3]] ip/address
4. [RFC 1122 — Requirements for Internet Hosts, §3.3.1](https://www.rfc-editor.org/rfc/rfc1122.html): [[4]] §3.3.1.1 Local/Remote Decision
5. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[5a]] Upstream servers · [[5b]] Check and troubleshoot
6. [VirtualBox User Guide — Networking](https://www.virtualbox.org/manual/topics/networkingdetails.html): [[6]] Configuring the Address of a NAT Network Interface

[1]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#static-ip "First Time Configuration › Static IP"
[2a]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#default-route "Routing decision › Default route"
[2b]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#nexthop-lookup "Routing decision › Nexthop lookup"
[3]: https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address "ip/address › ip/address"
[4]: https://www.rfc-editor.org/rfc/rfc1122.html#page-47 "Requirements for Internet Hosts, §3.3.1 › §3.3.1.1 Local/Remote Decision"
[5a]: https://manual.mikrotik.com/docs/network-management/dns/#upstream-servers "DNS › Upstream servers"
[5b]: https://manual.mikrotik.com/docs/network-management/dns/#check-and-troubleshoot "DNS › Check and troubleshoot"
[6]: https://www.virtualbox.org/manual/topics/networkingdetails.html#changenat "Networking › Configuring the Address of a NAT Network Interface"

---

**Previous:** [C.02 — WAN via DHCP Client](../02-wan-dhcp-client/README.md) · **Next:** [C.04 — WAN via PPPoE Client](../04-wan-pppoe-client/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
