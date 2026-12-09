<div align="center">

# Redirect, Netmap, and NAT Helpers

*Chapter I — Network Address Translation (NAT) | Topic I.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — the redirect action · [MTCTCE › Module 2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — NAT helpers, UPnP

</div>

## 📝 Overview

Besides masquerade and dst-nat, RouterOS has NAT actions for special jobs. This topic uses `redirect` to force every LAN device to use the router's DNS, explains `netmap` for 1:1 mapping of a whole subnet, and shows the NAT helpers that fix protocols which carry addresses inside their data.

## 🎯 Why This Matters

Devices with hard-coded DNS servers ignore DHCP and bypass the router's local names and filtering (E.03). Redirect brings them back. Netmap and helpers appear in office networks with public subnets, VoIP, and FTP.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [I.01 — Port Forwarding with dst-nat](../01-port-forwarding-with-dst-nat/README.md) | dstnat basics. |
| [E.03 — DNS Static Entries and Forwarding](../../E-dhcp-and-network-services/03-dns-static-entries-and-forwarding/README.md) | The local DNS to redirect to. |

## 📚 Theory

### Redirect

`action=redirect` is a dstnat that sends the packet to the router itself, on the port given in `to-ports`. [[1a]] The manual's example forces LAN DNS to the router, together with `allow-remote-requests=yes` [[1a]]:

```routeros
/ip/dns set allow-remote-requests=yes
/ip/firewall/nat add chain=dstnat action=redirect protocol=udp dst-port=53 in-interface-list=LAN to-ports=53 comment="DNS to the router"
```

| Parameter | What it does here |
| --- | --- |
| `chain=dstnat` | Holds the rules that rewrite the destination of a connection, applied as packets arrive. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=53` | Destination port 53 (DNS). |
| `in-interface-list=LAN` | Packets that arrive on an interface in the `LAN` list. |

Full argument list: [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

The manual adds the same rule for TCP. [[1a]]

### Netmap

`action=netmap` maps a whole public subnet to a local subnet one to one, in both directions, using a pair of rules. It must be placed before the masquerade rule. [[1b]] The manual warns that it makes every port of the mapped hosts reachable from the internet. [[1b]]

```routeros
/ip/firewall/nat add chain=dstnat action=netmap dst-address=172.16.16.8/29 in-interface-list=WAN to-addresses=10.0.0.8/29 comment="1:1 NAT, to the local addresses"
/ip/firewall/nat add chain=srcnat action=netmap src-address=10.0.0.8/29 out-interface-list=WAN to-addresses=172.16.16.8/29 comment="1:1 NAT, to the public addresses" place-before=[find comment="Masquerade the local network"]
```

| Parameter | What it does here |
| --- | --- |
| `dst-address=172.16.16.8/29` | Packets whose destination address is in `172.16.16.8/29`. |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `to-addresses` | The range to translate to; each address keeps its position in the range. |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `src-address=10.0.0.8/29` | Packets whose source address is in `10.0.0.8/29`. |
| `out-interface-list=WAN` | Packets about to leave through an interface in the `WAN` list. |
| `place-before=[find comment="Masquerade the local network"]` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1b]]

### NAT helpers

Some protocols send addresses and ports inside their data, which plain NAT does not change. RouterOS includes helpers for FTP, TFTP, IRC, H.323, SIP, PPTP, and RTSP under `/ip/firewall/service-port`. [[1c]] The SIP helper has options such as `sip-direct-media` (default on) and a one-hour `sip-timeout`. [[1c]]

| Helper | Default | Ports |
| --- | --- | --- |
| `ftp`, `tftp` | On | 21, 69 |
| `sip` | On | 5060, 5061 |
| `h323`, `pptp` | On | Not listed |
| `irc`, `rtsp` | Off | 6667, 554 |

This is the state in the manual's output. [[1c]] FTP shows why a helper is needed: the client and the server agree on a second connection inside the first one. Without help, the router does not know that this second connection belongs to it. With the FTP helper, connection tracking gives it the state `related` (H.01).

### UPnP

With UPnP, an application asks the router for a port forward, and the router creates a dynamic dstnat rule. [[2a]] It is off by default. [[2a]]

```routeros
/ip/upnp/set enabled=yes
/ip/upnp/interfaces/add interface=ether1 type=external
/ip/upnp/interfaces/add interface=bridge type=internal
```

| Parameter | What it does here |
| --- | --- |
| `enabled=yes` | Turns UPnP on, so devices on an internal interface can ask for a port forward. |
| `interface` | The interface the entry is about. |
| `type=external` | This side leads to the internet; ports are opened here. |
| `type=internal` | Clients on this side may ask for a port forward. |

Full argument list: [`/ip/upnp`](https://manual.mikrotik.com/docs/cli-reference/ip/upnp/#ip-upnp) · [`/ip/upnp/interfaces`](https://manual.mikrotik.com/docs/cli-reference/ip/upnp/interfaces/#ip-upnp-interfaces)

The price is control: any device on the internal interface can open a port without a login, even for another device. [[2b]] Leave it off unless you need it. To see what it opened, print the dynamic rules: `/ip/firewall/nat/print where dynamic`. [[2c]]

### How it connects

```text
I.03 redirect ──► E.03 local DNS for every device ──► Chapter K, L HotSpot also redirects DNS and HTTP
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, default configuration + A.03 |
| Laptop | DNS set manually to `8.8.8.8` to simulate a hard-coded device |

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
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>DNS set to 8.8.8.8"]
    R ---|"DNS redirected to the router"| R
```

## 💻 Method A — CLI

### Step 1 — Show the bypass

Set the laptop's DNS to `8.8.8.8` manually. Run `nslookup nas.lan` (the E.03 entry, re-add it if needed): it fails, because the router is bypassed.

### Step 2 — Redirect DNS

```routeros
/ip/firewall/nat add chain=dstnat action=redirect protocol=udp dst-port=53 in-interface-list=LAN to-ports=53 comment="DNS to the router"
/ip/firewall/nat add chain=dstnat action=redirect protocol=tcp dst-port=53 in-interface-list=LAN to-ports=53 comment="DNS to the router"
```

| Parameter | What it does here |
| --- | --- |
| `protocol=tcp` | Only TCP packets. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1a]]

### Step 3 — Test

`nslookup nas.lan` now answers, even though the laptop still asks `8.8.8.8`.

### Step 4 — Look at the NAT helpers

```routeros
/ip/firewall/service-port print
```

CLI reference: [`/ip/firewall/service-port`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/service-port/#ip-firewall-service-port) · Source: [[1c]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `nas.lan` with DNS `8.8.8.8` | Answered by the router |
| Redirect counters | Increase |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/nat/remove [find comment="DNS to the router"]
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Redirect rules

**IP → Firewall → NAT → +**: Chain `dstnat`, Protocol `udp`, Dst. Port `53`, In. Interface List `LAN`, Action `redirect`, To Ports `53`. Repeat for `tcp`.

### Step 2 — Service ports

**IP → Firewall → Service Ports**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Set the laptop DNS back to automatic.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Redirect works but names fail | `allow-remote-requests=no` | Enable it. [[1a]] |
| Some apps still bypass the router | They use DNS over HTTPS or DNS over TLS, which use other ports [[1a]] | A redirect cannot catch them. Turn off encrypted DNS in the app. |
| VoIP one-way audio | SIP helper behaviour | Check `/ip/firewall/service-port` sip settings. [[1c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- `redirect` catches only plain DNS; encrypted DNS (DoH, DoT) from a device is not redirected.

## 🔬 Evidence from My Other Labs

The DNS redirect was tested on a CHR router:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC with DNS `8.8.8.8` asks for a name that only the router knows | `isp.lab` resolved to `192.168.100.1` | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `action=redirect to-ports=` | Send to the router itself [[1a]] |
| `action=netmap` | 1:1 mapping of a subnet [[1b]] |
| `/ip/firewall/service-port` | NAT helpers for FTP, SIP, etc. [[1c]] |

## 💡 Key Takeaways

- Redirect enforces the router's DNS for devices that ignore DHCP.
- Netmap exposes every port of the mapped hosts; filter it.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A smart TV has `8.8.8.8` built in. How do you make it use the router's DNS server?</b></summary>

Redirect TCP and UDP port 53 from the LAN to the router, and let the router answer with `allow-remote-requests=yes`. [[1a]]

</details>

<details>
<summary><b>2. What is the difference between `redirect` and `dst-nat`?</b></summary>

`redirect` always sends the connection to the router itself. [[1a]] `dst-nat` sends it to the address in `to-addresses`. [[1d]]

</details>

<details>
<summary><b>3. Why must the second `netmap` rule stand before the masquerade rule?</b></summary>

The masquerade rule would match first, and the hosts would leave with the shared address. [[1b]]

</details>

<details>
<summary><b>4. A camera appears on the internet, but you never added a port forward. What do you check?</b></summary>

UPnP. Look for dynamic dstnat rules, and turn the service off. [[2c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[1a]] Redirect DNS requests to the router · [[1b]] Map a public subnet to local addresses · [[1c]] NAT helpers · [[1d]] Destination NAT
2. [RouterOS Manual — UPnP](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/upnp/): [[2a]] top of the page · [[2b]] Security considerations · [[2c]] Configuration example

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#redirect-dns-requests-to-the-router "NAT › Redirect DNS requests to the router"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#map-a-public-subnet-to-local-addresses "NAT › Map a public subnet to local addresses"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#nat-helpers "NAT › NAT helpers"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#destination-nat "NAT › Destination NAT"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/upnp/ "UPnP › top of the page"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/upnp/#security-considerations "UPnP › Security considerations"
[2c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/upnp/#configuration-example "UPnP › Configuration example"

---

**Previous:** [I.02 — Hairpin NAT](../02-hairpin-nat/README.md) · **Next:** [J.01 — VLAN Concepts](../../J-vlan-and-network-segmentation/01-vlan-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
