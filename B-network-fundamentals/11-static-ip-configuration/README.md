<div align="center">

# Static IP Configuration

*Chapter B — Network Fundamentals & IP Addressing | Topic B.11*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Prerequisites](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=1) — TCP/IP and subnetting · [MTCNA › Module 4 Routing](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — setting a default route

</div>

## 📝 Overview

This topic puts Chapter B into practice. We take ether3 out of the LAN bridge, give it its own static subnet, give the laptop a static address on that subnet, and test which traffic works and why.

## 🎯 Why This Matters

Routers, servers, printers, and point-to-point links use static addresses so they never change. Doing it by hand once makes every field in B.04 and B.07 concrete: the address, the prefix, the network, and the gateway the client must point to.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.04 — IPv4 Addresses and Subnet Masks](../04-ipv4-addresses-and-subnet-masks/README.md) | Address, mask, network. |
| [B.07 — Gateway and Default Route](../07-gateway-and-default-route/README.md) | Why the client needs a gateway. |
| [A.03 — Lab Internet Access](../../A-mikrotik-fundamentals/03-lab-internet-access/README.md) | Internet access for the last test. |

## 📚 Theory

### Addresses in RouterOS

An address is entered as address plus prefix, for example `192.168.88.1/24`, and RouterOS calculates the `network`. [[1]] Adding an address also creates a connected route to its network. [[2]] The default configuration puts the LAN address on the bridge, not on the individual ports. [[3a]]

### The plan

| Item | Value | Why |
| --- | --- | --- |
| Router ether3 | `10.10.10.1/24` | A new subnet, outside the LAN `192.168.88.0/24` (B.05) |
| Laptop | `10.10.10.2`, mask `255.255.255.0` | Same network as ether3 (B.04) |
| Laptop gateway | `10.10.10.1` | The router address on this subnet (B.07) |
| Laptop DNS | `10.10.10.1` | The router's resolver (B.08) |

ether3 must leave the LAN bridge first. An address on a bridge port gets the `S` (slave) flag, and the router adds no route for its network, so the address is useless there. [[9]]

### Will it reach the internet?

The router's NAT rule from the default configuration translates traffic going out of the WAN interface list. [[4]] It does not care which LAN subnet the packet came from unless the rule limits `src-address`, so traffic from `10.10.10.0/24` should also be translated. Check your rule in Step 1.

The firewall is a different matter. The default rules drop every connection to the router that does not come from the interface list `LAN`, and that list only contains `bridge`. [[8a]] When ether3 leaves the bridge, the router still answers a ping from it, because ICMP is accepted first, but it no longer answers DNS or WinBox. That is why Step 3 also adds ether3 to `LAN`.

### How it connects

```text
Builds on   B.04 IPv4 Addresses and Subnet Masks · B.07 Gateway and Default Route · A.03 Lab Internet Access
This topic  B.11 Static IP Configuration
Leads to    F.04 Virtual AP Guest Network · G.01 Static Routes
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration + A.03 (internet over wlan1) |
| Laptop | Moves from ether2 to **ether3** during the lab |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. The PC on `ether3` can be a second virtual machine or a GNS3 VPCS. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether3<br/>10.10.10.1/24"| PC["Laptop<br/>10.10.10.2/24, gateway 10.10.10.1"]
    R ---|"bridge, ether2<br/>192.168.88.0/24"| LAN["Default LAN"]
```

> [!WARNING]
> Keep the laptop on ether2 until Step 3 is done, so you do not lose access to the router.

## 💻 Method A — CLI

### Step 1 — Check the starting point

```routeros
/ip/address/print
/interface/bridge/port/print
/ip/firewall/nat/print
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

### Step 2 — Remove ether3 from the bridge

```routeros
/interface/bridge/port/remove [find interface=ether3]
```

CLI reference: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · Source: [[5]][[6]]

### Step 3 — Add the static address

```routeros
/ip/address/add address=10.10.10.1/24 interface=ether3 comment="B.11 static subnet"
/interface/list/member/add list=LAN interface=ether3 comment="B.11 static subnet"
/ip/address/print
/interface/list/member/print
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member)

The `network` column shows `10.10.10.0`.

### Step 4 — Configure the laptop

Move the cable to **ether3**. In Windows: **Settings → Network & internet → Ethernet → IP assignment → Edit → Manual**, IPv4 on, address `10.10.10.2`, subnet mask `255.255.255.0`, gateway `10.10.10.1`, DNS `10.10.10.1`. Or in an administrator PowerShell:

```powershell
netsh interface ipv4 set address name="Ethernet" static 10.10.10.2 255.255.255.0 10.10.10.1
netsh interface ipv4 set dnsservers name="Ethernet" static 10.10.10.1 primary
```

### Step 5 — Test layer by layer

```powershell
ping 10.10.10.1
ping 8.8.8.8
ping google.com
```

| Test | Proves |
| --- | --- |
| `ping 10.10.10.1` | Same subnet, ARP and addressing are right (B.03, B.04) |
| `ping 8.8.8.8` | Gateway, routing, and NAT work (B.07, B.10) |
| `ping google.com` | DNS works (B.08) |

On the router:

```routeros
/ip/route/print where connect
/ip/arp/print where interface=ether3
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/ip/arp`](https://manual.mikrotik.com/docs/cli-reference/ip/arp/#ip-arp) · Source: [[2]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Connected route | `10.10.10.0/24` on ether3 [[2]] |
| Interface list | ether3 is a member of `LAN` |
| ARP entry | Laptop address on ether3 [[7]] |
| Laptop pings | All three succeed |

## 🔄 Reset Before Method B

Undo Method A so Method B starts from the same point:

```routeros
/ip/address/remove [find comment="B.11 static subnet"]
/interface/list/member/remove [find comment="B.11 static subnet"]
/interface/bridge/port/add bridge=bridge interface=ether3
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port)

Set the laptop back to automatic (DHCP) and reconnect it to ether2.

The AP Router default configuration names the LAN bridge `bridge`. [[8b]] Your device's exact default script is shown by `/system/default-configuration/print`. [[3b]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Remove ether3 from the bridge

**Bridge → Ports**, select ether3, remove.

### Step 2 — Add the address

**IP → Addresses → +**: Address `10.10.10.1/24`, Interface `ether3`. Then **Interfaces → Interface List → +**: List `LAN`, Interface `ether3`.

### Step 3 — Configure the laptop

Same as Method A Step 4, using the Windows settings window.

### Step 4 — Test

Run the three pings from the laptop, then check **IP → Routes** and **IP → ARP** in WinBox.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Cannot ping 10.10.10.1 | ether3 still in the bridge, or wrong laptop mask | Step 2; compare networks (B.04). |
| Can ping 10.10.10.1 but not 8.8.8.8 | Wrong laptop gateway, or NAT limited to `192.168.88.0/24` | Check gateway; check NAT `src-address`. [[4]] |
| Can ping 8.8.8.8 but not google.com | Laptop DNS not set, or ether3 is not in the `LAN` list | Set DNS to `10.10.10.1`; check `/interface/list/member/print`. |
| Lost WinBox access | Laptop moved before ether3 was configured | Move back to ether2. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.

## 🔬 Evidence from My Other Labs

The same steps on a CHR, where no default firewall is in the way:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Static address on `ether2` and on PC1 | 3 of 3 replies from the router to PC1 | [MTCNA LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-01%20RouterOS%20Foundation/README.md#-results) |
| Connected route | `192.168.10.0/24` via `ether2`, flags `DAc` | [MTCNA LAB-01](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-01%20RouterOS%20Foundation/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/address/add address=x/y interface=z` | Static address; network calculated [[1]] |
| Connected route | Created automatically [[2]] |
| Bridge port | Belongs to the bridge's network [[3a]] |
| Client needs | Address, mask, gateway, DNS |
| Test order | Gateway ping, internet IP, then a name |

## 💡 Key Takeaways

- A static client needs the same four values DHCP would have given it.
- Remove a port from the bridge before giving it its own subnet.
- Test by layer: local, routed, then DNS.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. What does RouterOS add by itself when you add `10.10.10.1/24` to a running interface?</b></summary>

A connected route to `10.10.10.0/24`. [[2]]

</details>

<details>
<summary><b>2. Why does a ping to `10.10.10.1` work even when ether3 is not in the `LAN` list?</b></summary>

The default firewall accepts ICMP before the rule that drops everything not coming from `LAN`. [[8c]]

</details>

<details>
<summary><b>3. You add an address to a port that is still in the bridge. What do you see?</b></summary>

The address gets the `S` flag, and there is no route for its network. [[9]]

</details>

<details>
<summary><b>4. The laptop pings `8.8.8.8` but opens no website. Which two settings do you check?</b></summary>

The DNS server on the laptop, and whether the router accepts DNS from that interface. [[8a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS CLI Reference — ip/address](https://manual.mikrotik.com/docs/cli-reference/ip/address/): [[1]] ip/address
2. [RouterOS Manual — Routing decision](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/): [[2]] Connected networks
3. [RouterOS Manual — Default configurations](https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/): [[3a]] AP router · [[3b]] Read the default configuration of your device
4. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[4]] Masquerade
5. [RouterOS CLI Reference — interface/bridge/port](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/): [[5]] interface/bridge/port
6. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/): [[6]] Item Numbers
7. [RouterOS CLI Reference — ip/arp](https://manual.mikrotik.com/docs/cli-reference/ip/arp/): [[7]] ip/arp
8. [RouterOS Manual — Default configurations, AP Router configuration preview (RouterMode.txt)](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[8a]] defconf: drop all not coming from LAN · [[8b]] top of the page · [[8c]] defconf: accept ICMP
9. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[9]] IP Networking

[1]: https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address "ip/address › ip/address"
[2]: https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/routing-decision/#connected-networks "Routing decision › Connected networks"
[3a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/#ap-router "Default configurations › AP router"
[3b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/#read-the-default-configuration-of-your-device "Default configurations › Read the default configuration of your device"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#masquerade "NAT › Masquerade"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port "interface/bridge/port › interface/bridge/port"
[6]: https://manual.mikrotik.com/docs/management-tools/console/#item-numbers "Console › Item Numbers"
[7]: https://manual.mikrotik.com/docs/cli-reference/ip/arp/#ip-arp "ip/arp › ip/arp"
[8a]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20drop%20all%20not%20coming%20from%20LAN "Default configurations, AP Router configuration preview (RouterMode.txt) › defconf: drop all not coming from LAN"
[8b]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt "Default configurations, AP Router configuration preview (RouterMode.txt) › top of the page"
[8c]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20accept%20ICMP "Default configurations, AP Router configuration preview (RouterMode.txt) › defconf: accept ICMP"
[9]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#ip-networking "Networking Fundamentals › IP Networking"

---

**Previous:** [B.10 — NAT Concepts](../10-nat-concepts/README.md) · **Next:** [Chapter C — Basic Internet Connectivity](../../C-basic-internet-connectivity/01-lab-topology-and-planning/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
