<div align="center">

# WAN Failover

*Chapter N — Load Balancing & High Availability | Topic N.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 1 Static Routing](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — gateway reachability check, route distance, recursive next hop, scope

</div>

## 📝 Overview

With two internet connections, the second should take over when the first fails. This topic builds failover with route distances and `check-gateway`, then improves it by checking hosts on the internet rather than only the ISP's gateway, as the manual describes.

## 🎯 Why This Matters

A second line is only useful if traffic moves to it automatically. Checking only the gateway misses the most common failure: the ISP's router answers, but the internet behind it does not.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [G.01 — Static Routes](../../G-routing-fundamentals/01-static-routes/README.md) | Distance and check-gateway. |
| [C.06 — NAT Masquerade](../../C-basic-internet-connectivity/06-nat-masquerade/README.md) | NAT on each WAN. |

## 📚 Theory

### Method 1: distance and check-gateway

The route with the lower distance is used while it is active. With `check-gateway=ping`, the router pings the gateway; if it stops answering, the route becomes inactive and the next distance takes over, in about 20 seconds with default timing. [[1a]]

```routeros
/ip/route add distance=1 gateway=10.111.0.1 check-gateway=ping
/ip/route add distance=2 gateway=10.112.0.1 check-gateway=ping
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1a]]

The time comes from three settings, which apply to all routes with `check-gateway=ping`:

| `/routing/settings` | Default [[2]] | Faster example [[1b]] |
| --- | --- | --- |
| `check-gateway-ping-interval` | 10 s | 1 s |
| `check-gateway-ping-timeout` | 1 s | 500 ms |
| `check-gateway-ping-count` | 2, so the third missed ping counts | 1, so the second missed ping counts |
| Time until the change | About 20 s [[1a]] | About 2 s |

Short times also react to a short loss of replies. Choose values that fit the quality of the line. [[1b]]

### The limitation

A gateway that answers does not prove the provider has internet access. [[1b]]

### Method 2: check a host behind each link

The manual's second method pins one public host to each link with a host route of `scope=10`, then uses that host as a recursive gateway for the default route with `target-scope=11`. If the host stops answering through that link, the default route through it fails over. [[1c]]

```routeros
/ip/route add dst-address=8.8.8.8 scope=10 gateway=10.111.0.1
/ip/route add dst-address=8.8.4.4 scope=10 gateway=10.112.0.1
/ip/route add distance=1 gateway=8.8.8.8 target-scope=11 check-gateway=ping
/ip/route add distance=2 gateway=8.8.4.4 target-scope=11 check-gateway=ping
```

| Parameter | What it does here |
| --- | --- |
| `dst-address` | The network this route leads to; `0.0.0.0/0` is the default route. |

Full argument list: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1c]]

Static routes have scope 30 by default, which is why the host routes need `scope=10` to be usable as gateways. [[1c]]

### Links with DHCP or PPPoE

Here the provider gives you the gateway, and the client adds the default route itself. [[1d]]

| You want to | Setting |
| --- | --- |
| Make a link the backup | `default-route-distance=2` on its DHCP or PPPoE client [[1d]] |
| Check the gateway of a DHCP link | `check-gateway=ping` on the DHCP client, but only if the gateway answers a ping [[1d]] |
| Check a host on the internet | `add-default-route=no`, and a script on the DHCP client that writes the gateway into the host route [[1e]] |
| Have NAT and firewall on a PPPoE link | Add the PPPoE interface to the `WAN` list, not the port below it [[1d]] |

### Two hosts for each link

With one host, a failure of that host alone moves the traffic, although the link is fine. Give each link two hosts and two default routes with the same distance. The traffic moves only when both hosts are silent. [[1f]]

### NAT and open connections

Every WAN port needs NAT: its own masquerade rule, or a place in the `WAN` list of the default configuration. [[1g]] Connections open at the moment of failover can break. [[1h]]

### How it connects

```text
Builds on   G.01 Static Routes · C.06 NAT Masquerade
This topic  N.01 WAN Failover
Leads to    N.02 PCC Load Balancing · N.04 Netwatch
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | CHR in GNS3 (or hAP lite with two uplinks) |
| ISP1 | ether1, gateway `10.111.0.1` (CHR) |
| ISP2 | ether2, gateway `10.112.0.1` (CHR) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Three CHRs: two providers and your router. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Two uplinks on one router: `ether1` by cable, and `wlan1` on a phone hotspot (A.03). Both gateways then come from DHCP. |

**Topology**

```mermaid
flowchart LR
    I1["ISP1 CHR<br/>10.111.0.1"] ---|"ether1"| R["Router"]
    I2["ISP2 CHR<br/>10.112.0.1"] ---|"ether2"| R
    R --- LAN["LAN"]
```

## 💻 Method A — CLI

### Before you start — the two providers

Each provider is one CHR. Its `ether1` leads to the real internet (a NAT node in GNS3), and its `ether2` leads to your router. ISP1:

```routeros
/ip/dhcp-client/add interface=ether1
/ip/address/add address=10.111.0.1/24 interface=ether2
/ip/firewall/nat/add chain=srcnat action=masquerade out-interface=ether1
```

ISP2 gets the same commands with `10.112.0.1/24`. Your router, if it is a CHR:

```routeros
/ip/address/add address=10.111.0.2/24 interface=ether1
/ip/address/add address=10.112.0.2/24 interface=ether2
/ip/address/add address=192.168.88.1/24 interface=ether3
```

| Parameter | What it does here |
| --- | --- |
| `address` | The router's address and prefix length on that interface. |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=masquerade` | Rewrites the source to the current address of the outgoing interface. |
| `out-interface=ether1` | Packets about to leave through `ether1`. |

Full argument list: [`/ip/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

The two gateways are the ones of the manual. [[1i]] The other addresses are our choice for this lab. A new CHR can already have a DHCP client on `ether1`. Keep it on the provider routers, and remove it on your router.

### Step 1 — Second WAN and NAT

**Default configuration.** The masquerade rule and the firewall already work with the list `WAN`. Take the port out of the bridge and add it to the list. Without this, the second link has no NAT and no protection. [[1g]]

```routeros
/interface/bridge/port/remove [find interface=ether2]
/interface/list/member/add list=WAN interface=ether2
```

**Empty CHR.** There is no bridge, no list, and no NAT. Add one rule for each link [[1g]]:

```routeros
/ip/firewall/nat/add chain=srcnat action=masquerade out-interface=ether1
/ip/firewall/nat/add chain=srcnat action=masquerade out-interface=ether2
```

| Parameter | What it does here |
| --- | --- |
| `list=WAN` | The list that the interface joins. |
| `out-interface=ether2` | Packets about to leave through `ether2`. |

Full argument list: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

### Step 2 — Method 1 routes

Enter the two default routes with distances 1 and 2. [[1a]]

### Step 3 — Test Method 1

Disconnect ISP1's gateway. Within about 20 seconds the distance-2 route becomes active. [[1a]]

```routeros
/ip/route/print where dst-address=0.0.0.0/0
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

### Step 4 — Method 2 routes

Remove the default routes of Method 1:

```routeros
/ip/route/remove [find dst-address=0.0.0.0/0]
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

Then add the four routes of Method 2 from the theory section. [[1c]] On ISP1, run `/interface/disable ether1`. The gateway `10.111.0.1` still answers, but `8.8.8.8` does not. Method 1 would keep the dead link. Method 2 moves the traffic to ISP2.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Both up | Distance-1 route active |
| ISP1 gateway down | Distance-2 active (~20 s) [[1a]] |
| ISP1 upstream down (Method 2) | Distance-2 active |

## 🔄 Reset Before Method B

Method B repeats only the routes, so the addresses and the NAT stay.

```routeros
/ip/route/remove [find dst-address=0.0.0.0/0]
/ip/route/remove [find dst-address=8.8.8.8/32]
/ip/route/remove [find dst-address=8.8.4.4/32]
```

CLI reference: [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Routes

**IP → Routes → +**: Gateway, Distance, Check Gateway `ping`; for Method 2, also Scope and Target Scope.

### Step 2 — Test

Disconnect ISP1 and watch the route flags change.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No failover when ISP1's internet fails | Only the gateway is checked | Method 2. [[1c]] |
| Method 2 routes inactive | Host routes left at scope 30 | `scope=10`. [[1c]] |
| The route changes, but the internet still fails | No NAT on `ether2`, or `ether2` is not in the `WAN` list | Step 1. [[1g]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## 🔬 Evidence from My Other Labs

Both methods were measured on CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Link behind the gateway fails, no check | No failover; pings lost until the repair | [MTCRE LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-03%20Gateway%20Check%20and%20Failover/README.md#-results) |
| `check-gateway=ping`, gateway fails | Failover after about 20 s, 11 pings lost | [MTCRE LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-03%20Gateway%20Check%20and%20Failover/README.md#-results) |
| Provider fails behind a gateway that still answers, check on the gateway | No failover; the route stayed active | [MTCRE LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-05%20Recursive%20Next-Hop%20and%20Scope/README.md#-results) |
| Same failure, check on a host behind it | Failover, 14 pings lost | [MTCRE LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-05%20Recursive%20Next-Hop%20and%20Scope/README.md#-results) |
| Host route with `scope=30` | Default route unreachable (`USI`) | [MTCRE LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-05%20Recursive%20Next-Hop%20and%20Scope/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Distance 1 / 2 + `check-gateway=ping` | Basic failover [[1a]] |
| Host routes `scope=10` + `target-scope=11` | Check the internet, not the gateway [[1c]] |
| One masquerade per WAN | NAT [[1g]] |

## 💡 Key Takeaways

- Check something beyond the ISP's router to detect real outages.
- Expect existing connections to drop at the switch-over.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The modem of ISP1 answers pings, but no website opens. Which method notices this?</b></summary>

Method 2. It pings a host on the internet through that link. [[1c]] Method 1 only asks the gateway. [[1b]]

</details>

<details>
<summary><b>2. You add the four routes of Method 2 but forget `scope=10`. What do you see?</b></summary>

The default routes stay inactive, because a host route with the default scope of 30 cannot resolve their gateway. [[1c]]

</details>

<details>
<summary><b>3. Why is `8.8.8.8` a bad check host if your LAN uses it as DNS server?</b></summary>

The host is reachable only through its own link. When that link is down, the DNS server is gone for the LAN too. [[1c]]

</details>

<details>
<summary><b>4. A video call drops at the moment of the failover. Is the setup wrong?</b></summary>

No. Open connections can break when the route changes. New ones use the other link. [[1h]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Failover (WAN Backup)](https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/): [[1a]] Check the gateways · [[1b]] Change the gateway check timing · [[1c]] Check hosts on the internet · [[1d]] Use the default routes of the clients · [[1e]] Check hosts on the internet · [[1f]] Check two hosts for each link · [[1g]] Prepare NAT · [[1h]] What happens to open connections · [[1i]] top of the page
2. [RouterOS CLI Reference — routing/settings](https://manual.mikrotik.com/docs/cli-reference/routing/settings/): [[2]] routing/settings

[1a]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#check-the-gateways "Failover (WAN Backup) › Check the gateways"
[1b]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#change-the-gateway-check-timing "Failover (WAN Backup) › Change the gateway check timing"
[1c]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#check-hosts-on-the-internet "Failover (WAN Backup) › Check hosts on the internet"
[1d]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#use-the-default-routes-of-the-clients "Failover (WAN Backup) › Use the default routes of the clients"
[1e]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#check-hosts-on-the-internet-1 "Failover (WAN Backup) › Check hosts on the internet"
[1f]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#check-two-hosts-for-each-link "Failover (WAN Backup) › Check two hosts for each link"
[1g]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#prepare-nat "Failover (WAN Backup) › Prepare NAT"
[1h]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/#what-happens-to-open-connections "Failover (WAN Backup) › What happens to open connections"
[1i]: https://manual.mikrotik.com/docs/high-availability-solutions/load-balancing/failover-wan-backup/ "Failover (WAN Backup) › top of the page"
[2]: https://manual.mikrotik.com/docs/cli-reference/routing/settings/#routing-settings "routing/settings › routing/settings"

---

**Previous:** [M.06 — IPsec Site-to-Site](../../M-vpn-and-network-tunneling/06-ipsec-site-to-site/README.md) · **Next:** [N.02 — PCC Load Balancing](../02-pcc-load-balancing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
