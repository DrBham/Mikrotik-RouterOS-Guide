<div align="center">

# WireGuard Road Warrior

*Chapter M — VPN & Network Tunneling | Topic M.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — secure communication with remote networks

</div>

## 📝 Overview

A "road warrior" is a single device, such as a laptop or phone, that connects to the home or office network from anywhere. This topic sets up the MikroTik as a WireGuard server for phones and laptops, following the manual's example, and exports a client configuration.

## 🎯 Why This Matters

This is the safe way to manage the router and reach home devices from outside: the management ports stay closed (H.02), and only one encrypted UDP port is open.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [M.02 — WireGuard Site-to-Site](../02-wireguard-site-to-site/README.md) | Interfaces, peers, keys. |
| [E.05 — IP Cloud and DDNS](../../E-dhcp-and-network-services/05-ip-cloud-and-ddns/README.md) | A name for the endpoint. |

## 📚 Theory

### The manual's road-warrior setup

```routeros
/interface/wireguard add listen-port=13231 name=wireguard1
/ip/address add address=192.168.100.1/24 interface=wireguard1
/interface/wireguard/peers add allowed-address=192.168.100.2/32 interface=wireguard1 public-key="<paste public key from remote device here>"
/ip/firewall/filter add chain=input action=accept comment="allow WireGuard" dst-port=13231 protocol=udp place-before=([find chain=input]->0)
/interface/list/member add interface=wireguard1 list=LAN
```

| Parameter | What it does here |
| --- | --- |
| `listen-port=13231` | The UDP port where this router accepts WireGuard sessions. |
| `name=wireguard1` | Name of the WireGuard interface. |
| `public-key="<paste public key from remote device here>"` | The public key of the other side; it identifies the peer. |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `dst-port=13231` | Destination port 13231 (the WireGuard port chosen in this lab). |
| `protocol=udp` | Only UDP packets. |
| `place-before=([find chain=input]->0)` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |
| `list=LAN` | The list that the interface joins. |

Full argument list: [`/interface/wireguard`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/#interface-wireguard) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · Source: [[1a]]

Each client gets one `/32` in `allowed-address`. Adding `wireguard1` to the `LAN` list lets clients manage the router and reach the LAN under the H.02 rules. [[1a]]

### Client configuration

`/interface/wireguard/peers/show-client-config` prints the configuration for the phone as text or as a QR code. [[1b]] It uses the `client-*` values of the peer, so set them first:

| Value of the peer | In this lab | Without it |
| --- | --- | --- |
| `client-address` | `192.168.100.2/32` | `192.168.177.2/24`, which does not fit this lab [[1b]] |
| `client-allowed-address` | `192.168.88.0/24,192.168.100.0/24` | `0.0.0.0/0, ::/0`: all traffic of the phone goes through the tunnel [[1b]] |
| `client-endpoint` | Your DDNS name; the port is added by the router | The phone does not know where to connect [[2]] |
| `client-dns` | `192.168.100.1` | No DNS server in the configuration [[2]] |
| `private-key` | `auto`: the router makes the key pair [[2]] | The key must come from the app |

The two ways differ in one point. When the app makes the keys, the private key never leaves the phone. When the router makes them, the QR code contains the private key. Treat it like a password. [[1c]]

### How much goes through the tunnel?

| Allowed IPs in the app | Result |
| --- | --- |
| `192.168.88.0/24, 192.168.100.0/24` | Only traffic for home uses the tunnel. The rest leaves the phone directly |
| `0.0.0.0/0` | All traffic goes through the tunnel [[1d]] |

### How much may the phone do?

| Setting on the router | Result |
| --- | --- |
| `wireguard1` in the `LAN` list | The phone gets the access of a LAN device, also to the router itself [[1a]] |
| Not in the list, with your own rules for `192.168.100.0/24` | The phone gets only what you accept [[1a]] |

### Reachability

The phone starts the connection, so UDP port 13231 of the router must be reachable from the internet.

- **Behind a home router:** forward the port there to the address of the hAP lite. [[1d]]
- **Behind carrier-grade NAT (B.06):** incoming connections do not work, and you cannot forward a port yourself. [[3]] Let the hAP lite connect out to a router with a public address, as in M.02, and connect the phone to that router.

### How it connects

```text
Builds on   M.02 WireGuard Site-to-Site · E.05 IP Cloud and DDNS
This topic  M.03 WireGuard Road Warrior
Leads to    E.08 Back To Home
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Server | MikroTik hAP lite or a CHR, H.02 firewall |
| Client | Phone with the official WireGuard app, on mobile data |
| Endpoint | DDNS name (E.05) or public address |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | This also works without a public address. Set Adapter 1 to **Bridged Adapter**. `ether1` is then part of your home network, and any device there can play the outside. A phone in your home Wi-Fi is the client, and the endpoint is the address of `ether1`. |
| hAP lite | ✅ Yes | From mobile data it needs a public address (E.05). Without one, test it like the CHR: a phone in the Wi-Fi of the home router is outside too. |

**Topology**

```mermaid
flowchart LR
    PH["Phone, WireGuard app<br/>mobile data"] --- NET(("Internet"))
    NET ---|"DDNS name or public address"| R["hAP lite<br/>WireGuard server"]
    R --- LAN["Home LAN"]
```

## 💻 Method A — CLI

### Step 1 — Interface and address

```routeros
/interface/wireguard add listen-port=13231 name=wireguard1
/ip/address add address=192.168.100.1/24 interface=wireguard1
```

CLI reference: [`/interface/wireguard`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/#interface-wireguard) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · Source: [[1e]]

### Step 2 — Client keys and peer

Create a tunnel in the phone app; it generates its own key pair. Copy the phone's public key into:

```routeros
/interface/wireguard/peers add allowed-address=192.168.100.2/32 interface=wireguard1 public-key="<phone-public-key>"
```

| Parameter | What it does here |
| --- | --- |
| `public-key="<phone-public-key>"` | The public key of the other side; it identifies the peer. |

Full argument list: [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers) · Source: [[1e]]

### Step 3 — Firewall and LAN membership

```routeros
/ip/firewall/filter add chain=input action=accept comment="allow WireGuard" dst-port=13231 protocol=udp place-before=([find chain=input]->0)
/interface/list/member add interface=wireguard1 list=LAN
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · Source: [[1a]]

Add a port forward for UDP 13231 on the home router if the hAP lite is behind it.

### Step 4 — Phone settings

In the app: address `192.168.100.2/32`, DNS `192.168.100.1`; peer public key = router's public key; endpoint = DDNS name `:13231`; allowed IPs `192.168.88.0/24, 192.168.100.0/24`.

### Step 5 — Test

On mobile data, connect and open WinBox Mobile or ping `192.168.88.1`. On the router:

```routeros
/interface/wireguard/peers/print detail
```

CLI reference: [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Handshake | Recent |
| Phone reaches `192.168.88.1` | Yes |
| WinBox port from internet | Still closed |

## 🔄 Reset Before Method B

```routeros
/interface/list/member/remove [find interface=wireguard1]
/ip/firewall/filter/remove [find comment="allow WireGuard"]
/interface/wireguard/peers/remove [find]
/ip/address/remove [find interface=wireguard1]
/interface/wireguard/remove wireguard1
```

CLI reference: [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/wireguard/peers`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/wireguard`](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/#interface-wireguard)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Interface, address, peer

**WireGuard → +**, **IP → Addresses → +**, **WireGuard → Peers → +** as in Method A.

### Step 2 — Client config

Create the peer with Private Key `auto`, Allowed Address `192.168.100.2/32`, and the client values from the table in the theory section. Then use **Show Client Config** and scan the QR code with the app. [[1b]] Do not share a picture of the QR code: it contains the private key.

### Step 3 — Firewall and list

As in Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No handshake from mobile data | UDP 13231 not reachable (home router, CGN) | Port forward upstream; see B.06. |
| Connected but cannot reach LAN | Phone's allowed IPs too narrow, or wireguard1 not in `LAN` | Fix both. [[1a]] |
| Names do not resolve | DNS not set in the app | DNS `192.168.100.1`. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Behind carrier-grade NAT, inbound connections are not possible; use the site-to-site direction instead.

## 🔬 Evidence from My Other Labs

WireGuard itself is not tested yet. One related result exists:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Back to Home, MikroTik's ready-made WireGuard VPN, on the hAP lite | Not offered on this model (RouterOS 7.25.2) | [MTCNA LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-11%20PPPoE%20and%20Tunnels/README.md) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| One `/32` per client in `allowed-address` | Road-warrior peers [[1e]] |
| `wireguard1` in `LAN` | Clients treated as LAN [[1a]] |
| `show-client-config` | Export for the app [[1b]] |

## 💡 Key Takeaways

- A road-warrior VPN replaces open management ports.
- Inbound VPN needs a reachable public address.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The phone reaches a printer at home, but not the DNS server of the router. What is missing?</b></summary>

The input chain drops the requests. Add `wireguard1` to the `LAN` list, or accept the WireGuard network there. [[1a]]

</details>

<details>
<summary><b>2. The generated configuration has the address `192.168.177.2/24`. Why?</b></summary>

`client-address` of the peer is empty. [[1b]]

</details>

<details>
<summary><b>3. Can two phones share one peer entry with `192.168.100.2/32`?</b></summary>

Give each phone its own peer and address. A peer is identified by one public key [[1f]], and the addresses of two peers must not overlap. [[2]]

</details>

<details>
<summary><b>4. Your provider uses carrier-grade NAT. Does a port forward on your home router help?</b></summary>

No. The provider's router also needs a forward, and you cannot set it. [[3]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — WireGuard](https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/): [[1a]] Firewall considerations · [[1b]] Exporting client configurations · [[1c]] Exporting a WireGuard interface · [[1d]] iOS configuration · [[1e]] RouterOS configuration · [[1f]] Peer configuration
2. [RouterOS CLI Reference — interface/wireguard/peers](https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/): [[2]] interface/wireguard/peers
3. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[3]] CGNAT (NAT444)

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#firewall-considerations-1 "WireGuard › Firewall considerations"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#exporting-client-configurations "WireGuard › Exporting client configurations"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#exporting-a-wireguard-interface "WireGuard › Exporting a WireGuard interface"
[1d]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#ios-configuration "WireGuard › iOS configuration"
[1e]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#routeros-configuration "WireGuard › RouterOS configuration"
[1f]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#peer-configuration "WireGuard › Peer configuration"
[2]: https://manual.mikrotik.com/docs/cli-reference/interface/wireguard/peers/#interface-wireguard-peers "interface/wireguard/peers › interface/wireguard/peers"
[3]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#cgnat-nat444 "NAT › CGNAT (NAT444)"

---

**Previous:** [M.02 — WireGuard Site-to-Site](../02-wireguard-site-to-site/README.md) · **Next:** [M.04 — L2TP over IPsec](../04-l2tp-over-ipsec/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
