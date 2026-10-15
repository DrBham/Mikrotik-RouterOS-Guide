<div align="center">

# WAN via DHCP Client

*Chapter C — Basic Internet Connectivity | Topic C.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DHCP client

</div>

## 📝 Overview

Starting from an empty configuration, this topic connects the router itself to the internet with a DHCP client on the WAN interface. At the end, the router can ping `8.8.8.8` and `google.com`. The LAN comes in C.05.

## 🎯 Why This Matters

Most home and office uplinks hand out addresses by DHCP: a home router, a phone hotspot, most cable and fibre modems in router mode. This is the most common WAN type and the one the default configuration uses on ether1. [[1a]]

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.01 — Lab Topology and Planning](../01-lab-topology-and-planning/README.md) | Interface plan and lists. |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | DORA, leases, options. |
| [A.03 — Lab Internet Access](../../A-mikrotik-fundamentals/03-lab-internet-access/README.md) | Wireless station steps, if your WAN is wlan1. |

## 📚 Theory

### What the DHCP client does

The DHCP client on the WAN interface asks the upstream network for an address. When it gets a lease, RouterOS adds the address to the interface as a dynamic address and removes it when the lease is lost or the client is disabled. [[2a]]

| Property | Default | Effect |
| --- | --- | --- |
| `add-default-route` | `yes` | Adds a default route through the received gateway (option 3), or the classless routes (option 121) if the server sends them. [[2b]] |
| `default-route-distance` | `1` | Distance of that route (B.07). [[2c]] |
| `use-peer-dns` | `yes` | Received DNS servers become the router's dynamic DNS servers. [[2a]][[3a]] |
| `use-peer-ntp` | | Received NTP servers go to the NTP client. [[2a]] |

The status moves through `searching...` and `requesting...` to `bound`. [[4]]

### The router's own DNS

The router resolves names for itself using its DNS servers; static `servers` are tried before dynamic ones. [[3a]] Serving DNS to the LAN (`allow-remote-requests`) is a separate setting used in C.05. [[3b]]

### Marking the WAN

The interface that faces the internet goes into the `WAN` interface list, so C.06's NAT rule and Chapter H's firewall can refer to it by role. [[5]][[6]]

### How it connects

```text
Builds on   C.01 Lab Topology and Planning · B.09 DHCP Concepts · A.03 Lab Internet Access
This topic  C.02 WAN via DHCP Client
Leads to    C.03 WAN via Static IP, Route, and DNS · C.04 WAN via PPPoE Client · C.05 LAN Bridge, IP, and DHCP Server
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| WAN | ether1 (cable) or wlan1 (station, see A.03) |
| Laptop | ether2, WinBox by MAC |
| Starting state | Empty configuration |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Use `ether1`. If it already has a DHCP client, remove it first: `/ip/dhcp-client/remove [find]`. |
| hAP lite | ✅ Yes | By cable or by Wi-Fi. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"WAN: ether1 or wlan1<br/>DHCP client"| R["hAP lite<br/>empty configuration"]
    R ---|"ether2, WinBox by MAC"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — Start from an empty configuration

```routeros
/system/reset-configuration no-defaults=yes skip-backup=yes
```

| Parameter | What it does here |
| --- | --- |
| `no-defaults=yes` | The router starts empty: the default configuration is not loaded after the reset. |
| `skip-backup=yes` | No `auto-before-reset.backup` file is saved first. |

Full argument list: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration) · Source: [[7]]

After the reboot, connect with WinBox by MAC address and open **New Terminal**. [[8]]

### Step 2 — Create the interface lists

```routeros
/interface/list add name=WAN
/interface/list add name=LAN
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the interface list that firewall and NAT rules refer to. |

Full argument list: [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list) · Source: [[6]]

### Step 3 — Prepare the WAN interface

**ether1:** connect the upstream cable. Nothing else to do.

**wlan1:** repeat A.03 Steps 3 and 5 (security profile and station mode). In an empty configuration wlan1 is not in any bridge, so A.03 Step 4 is not needed. [[9]]

### Step 4 — Add the DHCP client

```routeros
/ip/dhcp-client/add interface=ether1
/ip/dhcp-client/print detail
```

CLI reference: [`/ip/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client) · Source: [[2c]]

Use `interface=wlan1` if that is your WAN. Wait for `status=bound`. [[2c]]

### Step 5 — Put the WAN interface in the WAN list

```routeros
/interface/list/member add list=WAN interface=ether1
```

CLI reference: [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · Source: [[6]]

### Step 6 — Check address, route, and DNS

```routeros
/ip/address/print
/ip/route/print
/ip/dns/print
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns)

Expect a dynamic address on the WAN, a default route `0.0.0.0/0` with the DHCP flag and distance 1, and dynamic DNS servers. [[2c]][[3a]][[10]]

### Step 7 — Test from the router

```routeros
/ping 8.8.8.8 count=3
/ping google.com count=3
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · Source: [[11]][[1b]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| DHCP client | `bound` [[2c]] |
| Default route | `0.0.0.0/0`, distance 1 [[2b]] |
| DNS | Dynamic servers listed [[3a]] |
| Ping 8.8.8.8 and google.com | Replies |

## 🔄 Reset Before Method B

```routeros
/system/reset-configuration no-defaults=yes skip-backup=yes
```

CLI reference: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration)

Reconnect by MAC. For wlan1, repeat the station steps first.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Create the interface lists

**Interfaces → Interface List → Lists → +**: `WAN`, then `LAN`.

### Step 2 — Add the DHCP client

**IP → DHCP Client → +**: Interface `ether1` (or `wlan1`). Leave **Use Peer DNS** and **Add Default Route** on. Click **OK** and wait for **Bound**. [[2c]]

### Step 3 — Put the WAN interface in the WAN list

**Interfaces → Interface List → +**: List `WAN`, Interface `ether1`.

### Step 4 — Check routes and DNS

Open **IP → Routes** and **IP → DNS**.

### Step 5 — Test

**Tools → Ping**: `8.8.8.8`, then `google.com`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Status stays `searching...` | No link, wrong interface, or no DHCP server upstream [[4]] | Check the cable or the wlan1 registration table. |
| `bound` but no default route | `add-default-route=no` | Set it to `yes`. [[2b]] |
| Ping 8.8.8.8 works, google.com fails | No DNS servers | `use-peer-dns=yes`, or set static `servers`. [[2a]][[3a]] |
| WAN address is in `192.168.88.0/24` | Upstream uses the planned LAN subnet | Change the LAN plan (C.01). |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The upstream network must not use `192.168.88.0/24`, the LAN subnet used later in C.05.

## 🔬 Evidence from My Other Labs

The same client was run on a CHR router against a simulated ISP:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Status of the client | `bound`, `192.168.100.254/24`, gateway and DNS `192.168.100.1` | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |
| Router to the ISP gateway | 6 of 6 replies | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |
| Router resolves the test name `lab02.test` | Resolved, 7 of 7 replies | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/dhcp-client/add interface=ether1` | WAN by DHCP [[2c]] |
| `bound` | Lease received [[4]] |
| `add-default-route=yes`, distance 1 | Default route from DHCP [[2b]] |
| `use-peer-dns=yes` | Router uses upstream DNS [[2a]][[3a]] |
| `WAN` list member | Role used by NAT and firewall [[6]] |

## 💡 Key Takeaways

- One DHCP client gives the router an address, a default route, and DNS servers.
- Test the router itself before building the LAN.
- Put the WAN interface in the `WAN` list now so later rules work unchanged.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The client is `bound`, but `ping 8.8.8.8` fails with no route. Which property do you check?</b></summary>

`add-default-route`. With `yes`, the client adds a default route or the classless routes the server sends. [[2b]]

</details>

<details>
<summary><b>2. Your router has `servers=1.1.1.1` and also gets DNS servers by DHCP. Which one is asked first?</b></summary>

The static server. The dynamic servers come after it. [[3a]]

</details>

<details>
<summary><b>3. Why does this lab put ether1 into the `WAN` list if nothing uses the list yet?</b></summary>

The NAT rule in C.06 and the firewall in Chapter H refer to the list, so they work without naming the port. [[6]]

</details>

<details>
<summary><b>4. The address in `/ip/address/print` has the `D` flag. Who added it?</b></summary>

The DHCP client. It removes the address when the lease is lost or the client is disabled. [[2a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration): [[1a]] DHCP / Dynamic IP (most common) · [[1b]] Verify Internet Connectivity
2. [RouterOS Manual — DHCP Client](https://manual.mikrotik.com/docs/network-management/dhcp/client/): [[2a]] top of the page · [[2b]] Routes from the lease · [[2c]] Simple DHCP client
3. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[3a]] Upstream servers · [[3b]] Use the router as the DNS server for your network
4. [RouterOS CLI Reference — ip/dhcp-client](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/): [[4]] ip/dhcp-client
5. [RouterOS CLI Reference — interface/list](https://manual.mikrotik.com/docs/cli-reference/interface/list/): [[5]] interface/list
6. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[6]] Build an IPv4 firewall
7. [RouterOS Manual — Configuration Management](https://manual.mikrotik.com/docs/getting-started/configuration-management/): [[7]] Reset the configuration
8. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/)
9. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/): [[9]] Security profiles
10. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[10]] Default route
11. [RouterOS Manual — Ping](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/): [[11]] Check that a host is reachable

[1a]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#dhcp--dynamic-ip-most-common "First Time Configuration › DHCP / Dynamic IP (most common)"
[1b]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#verify-internet-connectivity "First Time Configuration › Verify Internet Connectivity"
[2a]: https://manual.mikrotik.com/docs/network-management/dhcp/client/ "DHCP Client › top of the page"
[2b]: https://manual.mikrotik.com/docs/network-management/dhcp/client/#routes-from-the-lease "DHCP Client › Routes from the lease"
[2c]: https://manual.mikrotik.com/docs/network-management/dhcp/client/#simple-dhcp-client "DHCP Client › Simple DHCP client"
[3a]: https://manual.mikrotik.com/docs/network-management/dns/#upstream-servers "DNS › Upstream servers"
[3b]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"
[4]: https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client "ip/dhcp-client › ip/dhcp-client"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list "interface/list › interface/list"
[6]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#build-an-ipv4-firewall "Filter › Build an IPv4 firewall"
[7]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#reset-the-configuration "Configuration Management › Reset the configuration"
[8]: https://manual.mikrotik.com/docs/management-tools/mac-server/ "MAC server › top of the page"
[9]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#security-profiles "Wireless Interface › Security profiles"
[10]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#default-route "Routing decision › Default route"
[11]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#check-that-a-host-is-reachable "Ping › Check that a host is reachable"

---

**Previous:** [C.01 — Lab Topology and Planning](../01-lab-topology-and-planning/README.md) · **Next:** [C.03 — WAN via Static IP, Route, and DNS](../03-wan-static-ip-route-and-dns/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
