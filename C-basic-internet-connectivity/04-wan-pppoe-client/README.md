<div align="center">

# WAN via PPPoE Client

*Chapter C — Basic Internet Connectivity | Topic C.04*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — PPPoE client, service-name · [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — PPPoE · [MTCUME › Module 3 PPPoE](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=3) — PPPoE client configuration

</div>

## 📝 Overview

Many fibre and DSL providers authenticate customers with PPPoE: the router logs in with a user name and password and receives its address that way. This topic configures a RouterOS PPPoE client. Because most learners have no PPPoE line to practise on, the lab also builds a small PPPoE "ISP" on a Cloud Hosted Router (CHR).

## 🎯 Why This Matters

When a provider's modem is set to bridge mode, the MikroTik must dial PPPoE itself. PPPoE also changes two things you learned earlier: the WAN interface is a new virtual interface, not ether1, and its MTU is smaller than 1500.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.02 — WAN via DHCP Client](../02-wan-dhcp-client/README.md) | WAN list and testing. |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | Ethernet MTU 1500. |

## 📚 Theory

### PPP over Ethernet

PPPoE carries PPP sessions over Ethernet (RFC 2516), and RouterOS has both a client and a server. [[1a]] A session has two phases. In the discovery phase the client finds a server [[1b]]:

| Packet | Sent by | Purpose |
| --- | --- | --- |
| PADI | Client, as a broadcast | Asks which servers are there, with the service name if one is set |
| PADO | Server | Offers its service |
| PADR | Client | Requests a session from one server |
| PADS | Server | Confirms and gives the session ID |

The session phase then runs PPP: LCP negotiates the link, the client authenticates with PAP, CHAP, or MS-CHAP, and IPCP gives it an IP address. [[1c]] A client that stays in discovery has a cabling, VLAN, or service-name problem; a client that fails later usually has a wrong password.

### The client

| Property | Effect |
| --- | --- |
| `interface` | The Ethernet port facing the provider. [[2]] |
| `user`, `password` | The account from the provider. [[2]] |
| `add-default-route=yes` | Install a default route over the session. [[1d]][[2]] |
| `use-peer-dns=yes` | Use the provider's DNS servers. [[1d]][[2]] |
| `service-name` | Blank connects to any server. [[2]] |

The PPPoE session is its own interface (for example `pppoe-out1`), and that interface, not ether1, goes into the `WAN` list so NAT and the firewall use it. [[1d]]

### MTU 1492

PPPoE uses 6 bytes of each Ethernet frame and PPP another 2, so a PPPoE link has an MTU of 1492 bytes. [[1e]] The client's `max-mtu` and `max-mru` set to `auto` give 1492 on a 1500-byte Ethernet link. [[2]] Slow web pages while ping still works is a typical MTU symptom; MSS clamping in the PPP profiles is the fix the manual describes. [[1e]]

### Prove the MTU

Once the session is up, two pings from the client show the limit. `size` is the whole IP packet, and `do-not-fragment` forbids splitting it [[3]]:

```routeros
/ping 10.0.0.1 size=1492 do-not-fragment count=2
/ping 10.0.0.1 size=1500 do-not-fragment count=2
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping)

The first gets replies. The second fails with `packet too large and cannot be fragmented`, because the packet is larger than the MTU of the outgoing interface. [[3]]

### How it connects

```text
Builds on   C.02 WAN via DHCP Client · B.03 Ethernet, MAC Addresses, and ARP
This topic  C.04 WAN via PPPoE Client
Leads to    L.01 PPPoE Server, Profiles, and Secrets
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Client | A CHR or the hAP lite, empty configuration + `WAN`/`LAN` lists (C.02 Steps 1, 2) |
| "ISP" | A second CHR |
| Link | Client `ether1` ↔ ISP `ether3` |
| Account | user `alice`, password `Example-pass-1` (from the manual's example) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. One is the ISP, the other one takes the place of the hAP lite. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as the client. The ISP is always a CHR, and it needs a cable to the hAP lite. |

**Topology**

```mermaid
flowchart LR
    ISP["ISP: CHR<br/>PPPoE server, pool 10.0.0.10-100"]
    ISP ---|"ether3 to ether1<br/>PPPoE session"| R["Client router<br/>PPPoE client"]
    R ---|"ether2, WinBox by MAC"| PC["Laptop"]
```

### ISP side (CHR)

These are the manual's server commands. [[1f]]

```routeros
/ip/pool/add name=pppoe-pool ranges=10.0.0.10-10.0.0.100
/ppp/profile/add name=subscribers local-address=10.0.0.1 remote-address=pppoe-pool
/ppp/secret/add name=alice password=Example-pass-1 profile=subscribers service=pppoe
/interface/pppoe-server/server/add service-name=internet interface=ether3 default-profile=subscribers disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `ranges=10.0.0.10-10.0.0.100` | First and last address the pool can hand out. |
| `local-address=10.0.0.1` | The router's own address inside the tunnel. |
| `remote-address=pppoe-pool` | The pool that gives the client its address inside the tunnel. |
| `profile=subscribers` | The PPP profile applied to this user. |
| `default-profile=subscribers` | The PPP profile used for sessions on this server. |

Full argument list: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile) · [`/ppp/secret`](https://manual.mikrotik.com/docs/cli-reference/ppp/secret/#ppp-secret) · [`/interface/pppoe-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-server/server/#interface-pppoe-server-server)

Do not give the server interface an IP address or a DHCP server. [[1f]]

## 💻 Method A — CLI

### Step 1 — Scan for PPPoE servers

```routeros
/interface/pppoe-client/scan ether1 duration=5
```

CLI reference: [`/interface/pppoe-client/scan`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/scan/#interface-pppoe-client-scan) · Source: [[1d]]

The `internet` service of the ISP should appear.

### Step 2 — Add the client

```routeros
/interface/pppoe-client/add name=pppoe-out1 interface=ether1 user=alice password=Example-pass-1 add-default-route=yes use-peer-dns=yes disabled=no
```

CLI reference: [`/interface/pppoe-client`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/#interface-pppoe-client) · Source: [[1d]]

### Step 3 — Check the session

```routeros
/interface/pppoe-client/monitor pppoe-out1 once
```

CLI reference: [`/interface/pppoe-client/monitor`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/monitor/#interface-pppoe-client-monitor)

Expect `status: connected` and `mtu: 1492`. [[1d]]

### Step 4 — Make it the WAN

```routeros
/interface/list/member/add list=WAN interface=pppoe-out1
/ip/address/print
/ip/route/print
```

CLI reference: [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1d]]

The address from the pool and a default route via `pppoe-out1` appear.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Monitor | `connected`, MTU 1492 [[1d]] |
| Address | From `10.0.0.10–100` |
| Default route | Via `pppoe-out1` |
| Ping CHR `10.0.0.1` | Replies |

## 🔄 Reset Before Method B

```routeros
/interface/pppoe-client/remove pppoe-out1
/interface/list/member/remove [find interface=pppoe-out1]
```

CLI reference: [`/interface/pppoe-client`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/#interface-pppoe-client) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Add the client

**PPP → Interface → + → PPPoE Client**. General: Interface `ether1`. Dial Out: User `alice`, Password, tick **Use Peer DNS** and **Add Default Route**. **OK**.

### Step 2 — Check the status

Open the client and look at **Status**: connected, MTU 1492.

### Step 3 — Make it the WAN

**Interfaces → Interface List → +**: List `WAN`, Interface `pppoe-out1`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Client stays disconnected | No server reachable on that port | Run the scan. [[1g]] |
| Authentication fails | Wrong user or password | Check `/ppp/secret` on the server. |
| Ping works, some websites hang | MTU 1492 | MSS clamping (`change-tcp-mss`) in the PPP profile. [[1e]] |
| LAN has no internet after switching to PPPoE | NAT still points at ether1 | Put `pppoe-out1` in the `WAN` list. [[1d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Most learners have no PPPoE line, so the provider side is a CHR running the manual's example server.

## 🔬 Evidence from My Other Labs

PPPoE was built twice in other labs, with CHR routers on both sides:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Session after dialling | Up, MTU and MRU 1492 | [MTCRE LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-09%20SSTP%20and%20PPPoE%20Links/README.md#-results) |
| Largest packet that passes | 1492 bytes: 5 of 5; 1493 bytes: `packet too large and cannot be fragmented` | [MTCRE LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-09%20SSTP%20and%20PPPoE%20Links/README.md#-results) |
| Discovery seen in Wireshark | PADI, PADO, PADR, PADS in this order | [MTCRE LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-09%20SSTP%20and%20PPPoE%20Links/README.md#-results) |
| PPPoE uplink of an office site | Up, MTU 1492 | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/pppoe-client/add …` | Dial PPPoE [[1d]] |
| `monitor … once` | Status and MTU [[1d]] |
| MTU 1492 | 1500 minus PPPoE 6 and PPP 2 [[1e]] |
| WAN list | `pppoe-out1`, not ether1 [[1d]] |
| `scan` | Find PPPoE servers [[1d]] |

## 💡 Key Takeaways

- With PPPoE, the WAN is the virtual `pppoe-out1` interface.
- The PPPoE MTU is 1492, which explains a class of "half-working" internet problems.
- A CHR makes a good practice ISP.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Where does the number 1492 come from?</b></summary>

An Ethernet frame carries 1500 bytes. PPPoE uses 6 of them and PPP 2. [[1e]]

</details>

<details>
<summary><b>2. The session is up, but the LAN has no internet. ether1 is in the `WAN` list. What is missing?</b></summary>

The PPPoE client interface. It is the real WAN now and must be a member of the list. [[1d]]

</details>

<details>
<summary><b>3. `scan` shows no server. Is the password wrong?</b></summary>

That cannot be known yet. The scan only uses the discovery phase, before any login. Check cable, interface, and VLAN. [[1g]]

</details>

<details>
<summary><b>4. Ping works, but some websites hang. Which PPP profile setting helps?</b></summary>

`change-tcp-mss=yes`, which lowers the segment size of TCP connections on the link. [[1e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — PPPoE](https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/): [[1a]] top of the page · [[1b]] Discovery · [[1c]] Session · [[1d]] Connect to an internet provider · [[1e]] Send full-size packets · [[1f]] Run a PPPoE server · [[1g]] Troubleshoot
2. [RouterOS CLI Reference — interface/pppoe-client](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/): [[2]] interface/pppoe-client
3. [RouterOS Manual — Ping](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/): [[3]] Find the path MTU

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/ "PPPoE › top of the page"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#discovery "PPPoE › Discovery"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#session "PPPoE › Session"
[1d]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#connect-to-an-internet-provider "PPPoE › Connect to an internet provider"
[1e]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#send-full-size-packets "PPPoE › Send full-size packets"
[1f]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#run-a-pppoe-server "PPPoE › Run a PPPoE server"
[1g]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#troubleshoot "PPPoE › Troubleshoot"
[2]: https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-client/#interface-pppoe-client "interface/pppoe-client › interface/pppoe-client"
[3]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#find-the-path-mtu "Ping › Find the path MTU"

---

**Previous:** [C.03 — WAN via Static IP, Route, and DNS](../03-wan-static-ip-route-and-dns/README.md) · **Next:** [C.05 — LAN Bridge, IP, and DHCP Server](../05-lan-bridge-ip-and-dhcp-server/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
