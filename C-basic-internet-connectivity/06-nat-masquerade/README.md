<div align="center">

# NAT Masquerade

*Chapter C — Basic Internet Connectivity | Topic C.06*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — source NAT, masquerade and src-nat

</div>

## 📝 Overview

The router is online and the LAN works, but the laptop still cannot reach the internet. One NAT rule fixes that. This topic adds it, watches it work, and closes the DNS hole that C.05 opened.

## 🎯 Why This Matters

This is the last piece of a working home gateway. It also shows clearly that "the router has internet" and "the LAN has internet" are two different things.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.05 — LAN Bridge, IP, and DHCP Server](../05-lan-bridge-ip-and-dhcp-server/README.md) | A working LAN. |
| [B.10 — NAT Concepts](../../B-network-fundamentals/10-nat-concepts/README.md) | srcnat, masquerade, conntrack. |

## 📚 Theory

### Why the laptop has no internet yet

The laptop sends packets from `192.168.88.x`, a private address (B.06). The router forwards them out of the WAN, but the upstream network has no route back to `192.168.88.0/24`, so replies never return. Source NAT replaces the private source address with the router's WAN address. [[1a]][[2]]

### The rule

The manual's masquerade rule:

```routeros
/ip/firewall/nat add chain=srcnat action=masquerade src-address=10.0.0.0/24 out-interface-list=WAN comment="Masquerade the local network"
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1b]]

`masquerade` suits a WAN whose address can change (DHCP, PPPoE), and its connections are cleared when the interface goes down. [[1b]] `out-interface-list=WAN` means the rule follows whatever interface is in the `WAN` list, whether ether1, wlan1, or `pppoe-out1`. [[1b]][[3]]

### Masquerade or src-nat?

Both actions replace the source address. They differ in where the new address comes from:

| Action | New source address | Use it when |
| --- | --- | --- |
| `masquerade` | The address of the outgoing interface at that moment [[1b]] | The WAN address can change: DHCP or PPPoE [[1b]] |
| `src-nat` | The address you write in `to-addresses` [[1c]] | The provider gave you a fixed address |

This lab gets its WAN address by DHCP, so it uses `masquerade`.

### Only the first packet

The rule matches only the first packet of each connection; connection tracking applies the translation to the rest. [[1d]][[4a]]

### DNS from the WAN

C.05 enabled `allow-remote-requests`, so the router answers DNS on every address, including the WAN. The DNS manual says to drop DNS from the WAN when you write your own firewall, or the router becomes an open resolver. [[5]] Its rules are added here; the rest of the firewall comes in Chapter H.

### How it connects

```text
Builds on   C.05 LAN Bridge, IP, and DHCP Server · B.10 NAT Concepts
This topic  C.06 NAT Masquerade
Leads to    C.07 Verify and Troubleshoot Connectivity · G.02 Policy Routing · H.01 Firewall Concepts and Packet Flow · H.02 Protecting the Router · N.01 WAN Failover
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | C.02 + C.05 complete |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from C.05. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"WAN (C.02), masquerade"| R["hAP lite"]
    R ---|"bridge-lan<br/>192.168.88.0/24"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — Confirm the problem

From the laptop:

```powershell
ping 192.168.88.1
ping 8.8.8.8
```

The first works, the second fails.

### Step 2 — Add the masquerade rule

```routeros
/ip/firewall/nat add chain=srcnat action=masquerade src-address=192.168.88.0/24 out-interface-list=WAN comment="Masquerade the local network"
/ip/firewall/nat/print
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1b]]

### Step 3 — Test and watch the translations

```powershell
ping 8.8.8.8
ping google.com
```

```routeros
/ip/firewall/nat/print stats
/ip/firewall/connection/print count-only
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/ip/firewall/connection`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/connection/#ip-firewall-connection) · Source: [[1c]][[4b]]

The rule's packet counter grows only with new connections.

### Step 4 — Drop DNS requests from the WAN

```routeros
/ip/firewall/filter/add chain=input in-interface-list=WAN protocol=udp dst-port=53 action=drop comment="drop DNS from WAN"
/ip/firewall/filter/add chain=input in-interface-list=WAN protocol=tcp dst-port=53 action=drop comment="drop DNS from WAN"
```

| Parameter | What it does here |
| --- | --- |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=53` | Destination port 53 (DNS). |
| `protocol=tcp` | Only TCP packets. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[5]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Laptop ping 8.8.8.8 / google.com | Replies |
| Browser | This guide opens |
| NAT stats | Counters increase [[1c]] |
| DNS drop rules | Present, input chain |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/nat/remove [find comment="Masquerade the local network"]
/ip/firewall/filter/remove [find comment="drop DNS from WAN"]
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Add the masquerade rule

**IP → Firewall → NAT → +**. General: Chain `srcnat`, Src. Address `192.168.88.0/24`, Out. Interface List `WAN`. Action: `masquerade`. Comment: `Masquerade the local network`.

### Step 2 — Test

Ping and browse from the laptop. Watch the rule's **Packets** and **Bytes** columns.

### Step 3 — Drop DNS from the WAN

**IP → Firewall → Filter Rules → +** twice: Chain `input`, Protocol `udp` (then `tcp`), Dst. Port `53`, In. Interface List `WAN`, Action `drop`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Rule counters stay at 0 | WAN interface not in the `WAN` list | `/interface/list/member/print`. [[3]] |
| Works with ether1 WAN, not after switching to wlan1 or PPPoE | New WAN interface not in the list | Add it to `WAN`. [[3]] |
| Ping by IP works, browser does not | DNS (C.05 Step 4) or MTU with PPPoE (C.04) | Check each. |
| Old connections still use a removed rule | Conntrack keeps existing translations [[4a]] | `/ip/firewall/connection/remove [find]`. [[4c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.

## 🔬 Evidence from My Other Labs

The effect of masquerade was measured on a CHR router:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 to the ISP router through NAT | 4 of 4 replies, `ttl=63` | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| Counter of the NAT rule during the ping | Rose from 5 to 10 packets | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| `src-nat` to the fixed address `192.168.100.254` | 5 of 5 replies, connections flagged `s` | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `chain=srcnat action=masquerade out-interface-list=WAN` | LAN to internet [[1b]] |
| `src-address=192.168.88.0/24` | Translate only the LAN |
| `print stats` | Rule counters [[1c]] |
| Drop UDP/TCP 53 from WAN | No open resolver [[5]] |

## 💡 Key Takeaways

- The router being online does not mean the LAN is; NAT connects the two.
- Use the `WAN` list so the rule survives a change of uplink.
- Every service you enable for the LAN must be blocked from the WAN.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The router can ping `8.8.8.8`, but the laptop cannot. Why does this prove a NAT problem and not a routing problem?</b></summary>

The default route works, because the router uses it. The laptop's private source address has no way back until NAT replaces it. [[2]]

</details>

<details>
<summary><b>2. A laptop downloads a large file through the masquerade rule. Why does the packet counter of the rule grow by only one?</b></summary>

A NAT rule matches only the first packet of a connection. Connection tracking translates all the others. [[1d]]

</details>

<details>
<summary><b>3. You removed the NAT rule, but an open download continues. Why?</b></summary>

Connection tracking still holds the translation of that connection. `/ip/firewall/connection/remove [find]` clears it. [[4c]]

</details>

<details>
<summary><b>4. Why does the lab drop port 53 from the WAN right after enabling DNS for the LAN?</b></summary>

The router answers DNS on all its addresses. Without the rule it would be an open resolver for the internet. [[5]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[1a]] Types of NAT and chains · [[1b]] Masquerade · [[1c]] Source NAT to a fixed address · [[1d]] top of the page
2. [RFC 3022 — Traditional IP Network Address Translator, §2.2](https://www.rfc-editor.org/rfc/rfc3022.html): [[2]] §2.2 Overview of NAPT
3. [RouterOS CLI Reference — interface/list](https://manual.mikrotik.com/docs/cli-reference/interface/list/): [[3]] interface/list
4. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[4a]] top of the page · [[4b]] View the connections · [[4c]] Remove connections
5. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[5]] Use the router as the DNS server for your network

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#types-of-nat-and-chains "NAT › Types of NAT and chains"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#masquerade "NAT › Masquerade"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#source-nat-to-a-fixed-address "NAT › Source NAT to a fixed address"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/ "NAT › top of the page"
[2]: https://www.rfc-editor.org/rfc/rfc3022.html#section-2.2 "Traditional IP Network Address Translator, §2.2 › §2.2 Overview of NAPT"
[3]: https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list "interface/list › interface/list"
[4a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/ "Connection tracking › top of the page"
[4b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#view-the-connections "Connection tracking › View the connections"
[4c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#remove-connections "Connection tracking › Remove connections"
[5]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"

---

**Previous:** [C.05 — LAN Bridge, IP, and DHCP Server](../05-lan-bridge-ip-and-dhcp-server/README.md) · **Next:** [C.07 — Verify and Troubleshoot Connectivity](../07-verify-and-troubleshoot-connectivity/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
