<div align="center">

# EoIP and GRE Tunnels

*Chapter M — VPN & Network Tunneling | Topic M.05*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — EoIP, site-to-site tunnels · [MTCUME › Module 4 Bridging](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=3) — bridging two sites with EoIP

</div>

## 📝 Overview

EoIP and GRE are lightweight tunnels without built-in encryption. GRE carries IP packets between two routed networks; EoIP carries whole Ethernet frames so two sites can share one bridged LAN. This topic builds a GRE tunnel first, then an EoIP tunnel bridged into the LAN.

## 🎯 Why This Matters

GRE is the standard tunnel between vendors and is often combined with IPsec or routing protocols. EoIP is how MikroTik networks stretch one LAN across a link, for example to extend a network over a point-to-point wireless bridge.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) | Layer 2 vs layer 3, MTU. |
| [D.02 — Bridge Ports and Host Table](../../D-interface-and-bridge/02-bridge-ports-and-host-table/README.md) | Bridging the EoIP interface. |

## 📚 Theory

### GRE

GRE is a layer-3 tunnel that carries only IPv4 and IPv6 packets. [[1a]] It is stateless, with a keepalive of 10 seconds and 10 retries by default. [[1b]] It adds 24 bytes over IPv4, so the tunnel MTU on a 1500-byte link is 1476. [[1b]] The manual's two-site example: [[1c]]

```routeros
/interface/gre/add name=myGre remote-address=192.168.90.1 local-address=192.168.80.1
/ip/address/add address=172.16.1.1/30 interface=myGre
/ip/route/add dst-address=10.1.202.0/24 gateway=172.16.1.2
```

| Parameter | What it does here |
| --- | --- |
| `local-address=192.168.80.1` | The address on this router where the tunnel starts. |
| `dst-address=10.1.202.0/24` | The network this route leads to; `0.0.0.0/0` is the default route. |
| `gateway=172.16.1.2` | The next hop, or the tunnel interface, that the packets go to. |

Full argument list: [`/interface/gre`](https://manual.mikrotik.com/docs/cli-reference/interface/gre/#interface-gre) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

### EoIP

EoIP is a MikroTik protocol that carries full Ethernet frames, including broadcasts and non-IP traffic, over IP using GRE encapsulation (IP protocol 47). [[2a]] Both ends must use the same `tunnel-id`. [[2a]] It adds 42 bytes, giving an MTU of 1458 on a 1500-byte path. [[2a]] Each EoIP interface on a bridge needs its own MAC address. [[2b]]

```routeros
/interface/eoip/add name=eoip-remote remote-address=10.0.0.2 tunnel-id=1
/interface/bridge/port/add bridge=bridge1 interface=eoip-remote
```

CLI reference: [`/interface/eoip`](https://manual.mikrotik.com/docs/cli-reference/interface/eoip/#interface-eoip) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · Source: [[2c]]

### IPIP

IPIP is the simplest of the three. It puts one IPv4 packet into another and nothing else. [[4a]] The configuration is the same as for GRE, with another menu:

```routeros
/interface/ipip/add name=ipip1 local-address=192.168.80.1 remote-address=192.168.90.1
```

| Parameter | What it does here |
| --- | --- |
| `local-address=192.168.80.1` | The address of this router on the side of the other router. |

Full argument list: [`/interface/ipip`](https://manual.mikrotik.com/docs/cli-reference/interface/ipip/#interface-ipip)

| | GRE | IPIP | EoIP |
| --- | --- | --- | --- |
| Carries | IPv4 and IPv6 [[1a]] | IPv4 only [[4a]] | Ethernet frames [[2d]] |
| Overhead over IPv4 | 24 bytes | 20 bytes [[4a]] | 42 bytes |
| Name in the firewall | `gre` | `ipencap` [[4b]] | `gre` |
| Other end | Any vendor [[1a]] | Any vendor; turn `keepalive` off if it does not answer [[4c]] | MikroTik only [[2d]] |

All three have a keepalive. When the other end stops answering, the `R` flag disappears after about 100 seconds. [[1b]] For a faster change, use `keepalive=1s,2`: about two seconds. [[2a]]

### Encryption

Both tunnels can be encrypted with the same `ipsec-secret` on both ends. The router then creates the IPsec peer and the policy by itself. [[2e]] FastPath and IPsec do not work together, so turn FastPath off first, for EoIP [[2e]] and for GRE [[3]]:

```routeros
/interface/gre/set myGre allow-fast-path=no
/interface/gre/set myGre ipsec-secret=Example-ipsec-secret-1
```

| Parameter | What it does here |
| --- | --- |
| `allow-fast-path=no` | Turns FastPath off for this tunnel, because IPsec does not work with it. |

Full argument list: [`/interface/gre`](https://manual.mikrotik.com/docs/cli-reference/interface/gre/#interface-gre)

### How it connects

```text
Builds on   M.01 VPN and Tunnel Concepts · D.02 Bridge Ports and Host Table
This topic  M.05 EoIP and GRE Tunnels
Leads to    M.06 IPsec Site-to-Site
```

## 🧪 Lab Environment

```text
LAN-A ─ [R1] 192.168.80.1 ─── 192.168.90.1 [R2] ─ LAN-B
```

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3 |
| Part 1 (GRE) | LAN-A `10.1.101.0/24`, LAN-B `10.1.202.0/24` |
| Part 2 (EoIP) | Both LANs in one subnet `10.1.1.0/24` via bridge1 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as one of the two routers. The other one is always a CHR, and it needs a cable to the hAP lite. |

## 💻 Method A — CLI

### Before you start — addresses

Two empty CHRs have no addresses yet. `ether1` is the link between the routers, and `ether2` is the LAN.

R1:

```routeros
/ip/address/add address=192.168.80.1/20 interface=ether1
/ip/address/add address=10.1.101.1/24 interface=ether2
```

R2:

```routeros
/ip/address/add address=192.168.90.1/20 interface=ether1
/ip/address/add address=10.1.202.1/24 interface=ether2
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

The manual only gives the addresses. The mask `/20` is our choice for this lab: `192.168.80.0/20` contains both WAN addresses, so the routers reach each other without a provider router (B.04). Connect a PC to `ether2` on each side, so that the LAN interfaces are running.

### Step 1 — GRE on both routers

R1:

```routeros
/interface/gre/add name=myGre remote-address=192.168.90.1 local-address=192.168.80.1
/ip/address/add address=172.16.1.1/30 interface=myGre
/ip/route/add dst-address=10.1.202.0/24 gateway=172.16.1.2
```

R2:

```routeros
/interface/gre/add name=myGre remote-address=192.168.80.1 local-address=192.168.90.1
/ip/address/add address=172.16.1.2/30 interface=myGre
/ip/route/add dst-address=10.1.101.0/24 gateway=172.16.1.1
```

| Parameter | What it does here |
| --- | --- |
| `local-address=192.168.90.1` | The address on this router where the tunnel starts. |
| `dst-address=10.1.101.0/24` | The network this route leads to; `0.0.0.0/0` is the default route. |
| `gateway=172.16.1.1` | The next hop, or the tunnel interface, that the packets go to. |

Full argument list: [`/interface/gre`](https://manual.mikrotik.com/docs/cli-reference/interface/gre/#interface-gre) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · Source: [[1c]]

### Step 2 — Test GRE

```routeros
/ping 172.16.1.2
/ping 10.1.202.1 src-address=10.1.101.1
/interface/gre/print where name=myGre
```

| Parameter | What it does here |
| --- | --- |
| `src-address=10.1.101.1` | The address the ping is sent from, so the reply must come back through the tunnel. |

Full argument list: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · [`/interface/gre`](https://manual.mikrotik.com/docs/cli-reference/interface/gre/#interface-gre) · Source: [[1c]]

### Step 3 — EoIP with matching tunnel IDs

R1: `/interface/eoip/add name=eoip-remote remote-address=192.168.90.1 tunnel-id=1`
R2: `/interface/eoip/add name=eoip-main remote-address=192.168.80.1 tunnel-id=1`

Source: [[2c]]

### Step 4 — Bridge EoIP into the LAN

Both LANs become one network, so the old LAN address goes first. Then create `bridge1` with the LAN port and the EoIP interface [[2c]].

R1:

```routeros
/ip/address/remove [find interface=ether2]
/interface/bridge/add name=bridge1
/interface/bridge/port/add bridge=bridge1 interface=ether2
/interface/bridge/port/add bridge=bridge1 interface=eoip-remote
/ip/address/add address=10.1.1.10/24 interface=bridge1
```

R2:

```routeros
/ip/address/remove [find interface=ether2]
/interface/bridge/add name=bridge1
/interface/bridge/port/add bridge=bridge1 interface=ether2
/interface/bridge/port/add bridge=bridge1 interface=eoip-main
/ip/address/add address=10.1.1.11/24 interface=bridge1
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port)

Test from R2 with `/ping 10.1.1.10`. If the router already has a LAN bridge, add the EoIP interface to that bridge and do not create a second one. Only one of the two routers may be the DHCP server and the gateway. [[2c]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| GRE running | `R` flag; ping 172.16.1.2 |
| EoIP running | `R` flag on both ends [[2a]] |
| PC on LAN-A gets DHCP from R2 (one LAN) | Yes, if R2 serves DHCP |

## 🔄 Reset Before Method B

On both routers. The last line is for R1; on R2 use `10.1.202.1/24`.

```routeros
/ip/address/remove [find interface=bridge1]
/interface/bridge/port/remove [find bridge=bridge1]
/interface/bridge/remove bridge1
/interface/eoip/remove [find]
/ip/route/remove [find dst-address~"^10.1." static]
/ip/address/remove [find interface=myGre]
/interface/gre/remove myGre
/ip/address/add address=10.1.101.1/24 interface=ether2
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/eoip`](https://manual.mikrotik.com/docs/cli-reference/interface/eoip/#interface-eoip) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/interface/gre`](https://manual.mikrotik.com/docs/cli-reference/interface/gre/#interface-gre)

## 🪟 Method B — WinBox (GUI)

### Step 1 — GRE

**Interfaces → + → GRE Tunnel**: Local and Remote Address. Then the address and route.

### Step 2 — EoIP

**Interfaces → + → EoIP Tunnel**: Remote Address, Tunnel ID `1`. Add it to **Bridge → Ports**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| EoIP not running | Tunnel IDs differ, or protocol 47 blocked | Match IDs; allow GRE. [[2f]] |
| Large frames fail | MTU 1476/1458 | Account for overhead. [[1b]][[2a]] |
| Routing over GRE flaps with check-gateway | `arp` check on a GRE gateway | Do not use `arp` there. [[1b]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- GRE and EoIP do not encrypt; add IPsec for untrusted paths.

## 🔬 Evidence from My Other Labs

IPIP and EoIP were built between two CHRs with a provider router in between:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| IPIP, PC to PC | 5 of 5 replies, `actual-mtu` 1480 | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| IPIP with `ipsec-secret` | Peer `established`, `actual-mtu` 1438, only ESP in Wireshark | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| EoIP, PC to PC in one subnet | 5 of 5 replies, `actual-mtu` 1458 | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| Bridge host table with EoIP | The remote PC is learned on the tunnel interface | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| GRE | L3, IP only, 24 bytes [[1b]] |
| EoIP | L2, full Ethernet, matching `tunnel-id`, 42 bytes [[2a]] |
| `ipsec-secret` | Encrypt either [[2e]] |

## 💡 Key Takeaways

- Route through GRE; bridge through EoIP.
- Neither encrypts unless you add IPsec.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The other router is switched off. After how long does a GRE tunnel lose its `R` flag?</b></summary>

After about 100 seconds, with the default keepalive of 10 seconds and 10 tries. [[1b]]

</details>

<details>
<summary><b>2. Both offices used DHCP before. What do you change when EoIP joins the LANs?</b></summary>

Only one router may stay DHCP server and gateway. Turn the server off on the other one. [[2c]]

</details>

<details>
<summary><b>3. The EoIP interface has no `R` flag, but the other router answers a ping. What do you compare?</b></summary>

`tunnel-id` on both routers. Keepalives with another ID are dropped. [[2f]]

</details>

<details>
<summary><b>4. You need IPv6 through the tunnel. Can you use IPIP?</b></summary>

No. IPIP carries IPv4 only. Use GRE. [[4a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — GRE](https://manual.mikrotik.com/docs/virtual-private-networks/gre/): [[1a]] top of the page · [[1b]] How the tunnel works · [[1c]] Example: connect two sites
2. [RouterOS Manual — EoIP](https://manual.mikrotik.com/docs/virtual-private-networks/eoip/): [[2a]] How the tunnel works · [[2b]] MAC addresses · [[2c]] Example: bridge two sites over a wireless link · [[2d]] top of the page · [[2e]] Encrypting the tunnel · [[2f]] Troubleshooting
3. [RouterOS CLI Reference — interface/gre](https://manual.mikrotik.com/docs/cli-reference/interface/gre/): [[3]] interface/gre
4. [RouterOS Manual — IPIP](https://manual.mikrotik.com/docs/virtual-private-networks/ipip/): [[4a]] top of the page · [[4b]] Filter tunnel traffic · [[4c]] Keepalive

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/gre/ "GRE › top of the page"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/gre/#how-the-tunnel-works "GRE › How the tunnel works"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/gre/#example-connect-two-sites "GRE › Example: connect two sites"
[2a]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#how-the-tunnel-works "EoIP › How the tunnel works"
[2b]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#mac-addresses "EoIP › MAC addresses"
[2c]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#example-bridge-two-sites-over-a-wireless-link "EoIP › Example: bridge two sites over a wireless link"
[2d]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/ "EoIP › top of the page"
[2e]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#encrypting-the-tunnel "EoIP › Encrypting the tunnel"
[2f]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#troubleshooting "EoIP › Troubleshooting"
[3]: https://manual.mikrotik.com/docs/cli-reference/interface/gre/#interface-gre "interface/gre › interface/gre"
[4a]: https://manual.mikrotik.com/docs/virtual-private-networks/ipip/ "IPIP › top of the page"
[4b]: https://manual.mikrotik.com/docs/virtual-private-networks/ipip/#filter-tunnel-traffic "IPIP › Filter tunnel traffic"
[4c]: https://manual.mikrotik.com/docs/virtual-private-networks/ipip/#keepalive "IPIP › Keepalive"

---

**Previous:** [M.04 — L2TP over IPsec](../04-l2tp-over-ipsec/README.md) · **Next:** [M.06 — IPsec Site-to-Site](../06-ipsec-site-to-site/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
