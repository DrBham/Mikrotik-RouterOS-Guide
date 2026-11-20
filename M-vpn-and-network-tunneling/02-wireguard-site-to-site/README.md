<div align="center">

# WireGuard Site-to-Site

*Chapter M — VPN & Network Tunneling | Topic M.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — site-to-site connectivity with tunnels

</div>

## 📝 Overview

This topic joins two office LANs with an encrypted WireGuard tunnel, following the manual's site-to-site example: an interface and key pair on each router, a peer pointing at the other side, tunnel addresses, routes, and a firewall rule.

## 🎯 Why This Matters

WireGuard is simple, fast, and built into RouterOS 7. Two offices connected this way share printers, servers, and cameras as if they were one network, routed and encrypted.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) | Keys and layer 3 tunnels. |
| [G.01 — Static Routes](../../G-routing-fundamentals/01-static-routes/README.md) | Routes to the remote LAN. |
| [H.02 — Protecting the Router](../../H-firewall-and-network-security/02-protecting-the-router/README.md) | Allowing the WireGuard port. |

## 📚 Theory

### Interface and keys

Adding a WireGuard interface generates its key pair automatically; only public keys are exchanged between routers. [[1a]] `listen-port` sets the UDP port, 13231 in the manual. [[1b]]

### Peers

A peer is identified by its public key and the local interface. [[1c]] `allowed-address` decides which traffic may go through the tunnel to that peer; `endpoint-address` and `endpoint-port` say where to reach it. [[1c]]

`allowed-address` works in both directions [[3]]:

| Direction | What the router does |
| --- | --- |
| Outgoing | Sends the packet to the peer whose `allowed-address` contains the destination |
| Incoming | Accepts the packet from the peer only if the source is in its `allowed-address` |

The ranges of two peers on the same interface must not overlap. [[3]]

### One office behind NAT

WireGuard has no fixed server or client. Both sides send handshakes when they know an endpoint. [[1d]] If Office 2 is behind NAT, only Office 2 can start the connection:

- **Office 2** keeps `endpoint-address` and adds `persistent-keepalive=25s`. The empty packets keep the NAT entry open. [[3]]
- **Office 1** leaves `endpoint-address` empty. It learns the address from the first correct packet and shows it as `current-endpoint-address`. [[3]]

### Routing and firewall

The tunnel gets its own small subnet, and each router needs a route to the other LAN through the WireGuard interface. [[1e]] The router's input firewall must accept the WireGuard UDP port from the peer. [[1f]]

### The manual's Office 1 configuration

```routeros
/interface/wireguard add listen-port=13231 name=wireguard1
/interface/wireguard/peers add allowed-address=10.1.101.0/24,10.255.255.2/32 endpoint-address=192.168.80.1 endpoint-port=13231 interface=wireguard1 public-key="<Office2-public-key>"
/ip/address add address=10.255.255.1/30 interface=wireguard1
/ip/route add dst-address=10.1.101.0/24 gateway=wireguard1
/ip/firewall/filter add chain=input action=accept dst-port=13231 protocol=udp src-address=192.168.80.1 place-before=([find chain=input]->0)
```

| Parameter | What it does here |
| --- | --- |
| `name=wireguard1` | Name of the WireGuard interface. |
| `dst-address=10.1.101.0/24` | The network this route leads to; `0.0.0.0/0` is the default route. |
| `gateway=wireguard1` | The next hop, or the tunnel interface, that the packets go to. |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `dst-port=13231` | Destination port 13231 (the WireGuard port chosen in this lab). |
| `protocol=udp` | Only UDP packets. |
| `src-address=192.168.80.1` | Packets that come from `192.168.80.1`. |

Full argument list: [`/interface/wireguard`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/#interface-wireguard) · [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1c]]

Office 2 mirrors it with `allowed-address=10.1.202.0/24,10.255.255.1/32`, endpoint `192.168.90.1`, address `10.255.255.2/30`, and a route to `10.1.202.0/24`. [[1e]]

### How it connects

```text
Builds on   M.01 VPN and Tunnel Concepts · G.01 Static Routes · H.02 Protecting the Router
This topic  M.02 WireGuard Site-to-Site
Leads to    M.03 WireGuard Road Warrior
```

## 🧪 Lab Environment

```text
LAN 10.1.202.0/24 ─ [Office1 CHR] WAN 192.168.90.1 ─── WAN 192.168.80.1 [Office2 CHR] ─ LAN 10.1.101.0/24
```

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3, WANs on one shared segment |
| Addresses | As in the manual's example |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as one of the two routers. The other one is always a CHR, and it needs a cable to the hAP lite. |

## 💻 Method A — CLI

### Before you start — addresses

Two empty CHRs have no addresses yet. `ether1` is the link between the routers, and `ether2` is the LAN.

Office 1:

```routeros
/ip/address/add address=192.168.90.1/20 interface=ether1
/ip/address/add address=10.1.202.1/24 interface=ether2
```

Office 2:

```routeros
/ip/address/add address=192.168.80.1/20 interface=ether1
/ip/address/add address=10.1.101.1/24 interface=ether2
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

The manual only gives the addresses. The mask `/20` is our choice for this lab: `192.168.80.0/20` contains both WAN addresses, so the routers reach each other without a provider router (B.04). Connect a PC to `ether2` on each side, so that the LAN interfaces are running.

Check the link before you build the tunnel: `/ping 192.168.80.1` on Office 1.

### Step 1 — Interfaces and public keys

On both routers:

```routeros
/interface/wireguard add listen-port=13231 name=wireguard1
:put [/interface/wireguard/get [find name=wireguard1] public-key]
```

CLI reference: [`/interface/wireguard`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/#interface-wireguard) · Source: [[1b]]

Copy each router's public key.

### Step 2 — Peers

Office 1 and Office 2 peer commands from the theory section, with the other side's public key. [[1c]]

### Step 3 — Addresses, routes, firewall

Enter the address, route, and firewall lines of the theory section on both routers. [[1e]]

- **Empty CHR:** there are no rules yet. Leave out `place-before`, or the command finds no rule to stand before. [[1f]]
- **Strict firewall (H.03):** also accept the traffic between the two LANs, on both routers [[1f]]:

```routeros
/ip/firewall/filter/add chain=forward action=accept src-address=10.1.101.0/24 dst-address=10.1.202.0/24 comment="WireGuard sites" place-before=([find chain=forward]->0)
/ip/firewall/filter/add chain=forward action=accept src-address=10.1.202.0/24 dst-address=10.1.101.0/24 comment="WireGuard sites" place-before=([find chain=forward]->0)
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `src-address=10.1.101.0/24` | Packets whose source address is in `10.1.101.0/24`. |
| `dst-address=10.1.202.0/24` | Packets whose destination address is in `10.1.202.0/24`. |
| `src-address=10.1.202.0/24` | Packets whose source address is in `10.1.202.0/24`. |
| `dst-address=10.1.101.0/24` | Packets whose destination address is in `10.1.101.0/24`. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

### Step 4 — Test

```routeros
/interface/wireguard/peers/print detail
/ping 10.1.101.1 src-address=10.1.202.1
```

| Parameter | What it does here |
| --- | --- |
| `src-address=10.1.202.1` | The address the ping is sent from, so the reply must come back through the tunnel. |

Full argument list: [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping)

The peer shows a recent handshake, and the ping crosses the tunnel.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Peer handshake | Recent |
| LAN-to-LAN ping | Works |
| Traceroute | One hop through the tunnel |

## 🔄 Reset Before Method B

On both routers:

```routeros
/ip/firewall/filter/remove [find dst-port=13231]
/ip/firewall/filter/remove [find comment="WireGuard sites"]
/ip/route/remove [find gateway=wireguard1]
/ip/address/remove [find interface=wireguard1]
/interface/wireguard/peers/remove [find]
/interface/wireguard/remove wireguard1
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers) · [`/interface/wireguard`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/#interface-wireguard)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Interface

**WireGuard → WireGuard → +**: Listen Port `13231`. Copy the public key.

### Step 2 — Peer

**WireGuard → Peers → +**: Interface, Public Key, Endpoint, Endpoint Port, Allowed Address.

### Step 3 — Address, route, firewall

**IP → Addresses**, **IP → Routes**, **IP → Firewall → Filter Rules** as in Method A, rule at the top of `input`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No handshake | Wrong public key, endpoint, or UDP port blocked | Check both peers and the input rule. [[1f]] |
| Handshake but no LAN traffic | `allowed-address` or route missing | Both must cover the remote LAN. [[1e]] |
| Ping works, but web pages or file copies hang | The packets are too large for the tunnel | Lower the segment size of TCP with an MSS rule on `wireguard1` (C.04). [[2]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/wireguard add listen-port=` | Interface + keys [[1b]] |
| Peer `public-key`, `endpoint-*` | Who and where [[1c]] |
| `allowed-address` | What may use the tunnel [[1c]] |
| Route + input rule | Make traffic enter; let handshakes in [[1f]] |

## 💡 Key Takeaways

- Exchange only public keys.
- `allowed-address` and routes must agree on both sides.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The handshake is recent, but a ping to the other LAN fails. Which two settings do you compare?</b></summary>

The route to the remote LAN [[1e]] and `allowed-address` on both sides. [[3]]

</details>

<details>
<summary><b>2. The other office asks for your private key to finish its peer. What do you send?</b></summary>

Only the public key. The private key is never needed on the other side. [[1b]]

</details>

<details>
<summary><b>3. Two peers on `wireguard1` both have `allowed-address=0.0.0.0/0`. Does that work?</b></summary>

No. The ranges must not overlap on one interface. [[3]]

</details>

<details>
<summary><b>4. Office 2 has a changing public address. Where do you see the current one?</b></summary>

In `current-endpoint-address` of the peer on Office 1. [[3]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — WireGuard](https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/): [[1a]] RouterOS configuration · [[1b]] WireGuard interface configuration · [[1c]] Peer configuration · [[1d]] Multi-WAN setup · [[1e]] IP and routing configuration · [[1f]] Firewall considerations
2. [RouterOS Manual — Mangle](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/): [[2]] Change MSS
3. [RouterOS CLI Reference — interface/wireguard/peers](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/): [[3]] interface/wireguard/peers

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#routeros-configuration "WireGuard › RouterOS configuration"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#wireguard-interface-configuration "WireGuard › WireGuard interface configuration"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#peer-configuration "WireGuard › Peer configuration"
[1d]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#multi-wan-setup "WireGuard › Multi-WAN setup"
[1e]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#ip-and-routing-configuration "WireGuard › IP and routing configuration"
[1f]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#firewall-considerations "WireGuard › Firewall considerations"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/#change-mss "Mangle › Change MSS"
[3]: https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers "interface/wireguard/peers › interface/wireguard/peers"

---

**Previous:** [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) · **Next:** [M.03 — WireGuard Road Warrior](../03-wireguard-road-warrior/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
