<div align="center">

# L2TP over IPsec

*Chapter M — VPN & Network Tunneling | Topic M.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — Quick Set VPN with L2TP · [MTCSE › Module 6 Secure Tunnels](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=3) — L2TP + IPsec · [MTCUME › Module 2 PPTP, L2TP](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=2) — L2TP server configuration

</div>

## 📝 Overview

L2TP is a PPP-based tunnel that Windows, macOS, Android, and iOS support without extra apps. On its own it does not encrypt, so it is combined with IPsec. This topic builds an L2TP/IPsec server with PPP accounts from L.01 and a MikroTik client.

## 🎯 Why This Matters

Windows and other systems have a client for L2TP/IPsec built in, so you do not have to install a program. [[4]] Check on your phone first if this VPN type is still in its settings. If not, use WireGuard (M.03). It also reuses everything learned about PPP profiles and secrets.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [L.01 — PPPoE Server, Profiles, and Secrets](../../L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md) | PPP profiles and secrets. |
| [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) | Encryption and MTU. |

## 📚 Theory

### Server and client

The manual's server: a pool, a PPP profile, a secret with `service=l2tp`, and the L2TP server enabled. [[1a]]

```routeros
/ip/pool/add name=vpn-pool ranges=10.0.0.10-10.0.0.100
/ppp/profile/add name=vpn local-address=10.0.0.1 remote-address=vpn-pool
/ppp/secret/add name=alice password=Example-pass-1 profile=vpn service=l2tp
/interface/l2tp-server/server/set enabled=yes default-profile=vpn
```

A RouterOS client [[1a]]:

```routeros
/interface/l2tp-client/add name=l2tp-office connect-to=203.0.113.1 user=alice password=Example-pass-1 disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `name=vpn-pool` | Name of the address pool. |
| `ranges=10.0.0.10-10.0.0.100` | First and last address the pool can hand out. |
| `name=vpn` | Name of the profile that users refer to. |
| `local-address=10.0.0.1` | The router's own address inside the tunnel. |
| `remote-address=vpn-pool` | The pool that gives the client its address inside the tunnel. |
| `name=alice` | The user name the client logs in with. |
| `password=Example-pass-1` | The password for that user name. |
| `profile=vpn` | The PPP profile applied to this user. |
| `default-profile=vpn` | The PPP profile used for tunnels to this server. |
| `name=l2tp-office` | Name of the tunnel interface on the client. |
| `connect-to=203.0.113.1` | Address of the L2TP server. |
| `user=alice` | The user name from the server's PPP secret. |
| `password=Example-pass-1` | The password from the server's PPP secret. |

Full argument list: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile) · [`/ppp/secret`](https://manual.mikrotik.com/docs/cli-reference/ppp/secret/#ppp-secret) · [`/interface/l2tp-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-server/server/#interface-l2tp-server-server) · [`/interface/l2tp-client`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-client/#interface-l2tp-client)

### Adding IPsec

L2TP does not encrypt traffic, so the manual recommends IPsec on untrusted paths. [[1b]] With `use-ipsec`, the server and client build the IPsec configuration themselves; both need the same `ipsec-secret`. [[1c]] `use-ipsec=yes` accepts clients with or without IPsec; `required` refuses clients without it. [[1c]]

```routeros
/interface/l2tp-server/server/set use-ipsec=required ipsec-secret=Example-ipsec-secret-1
/interface/l2tp-client/set l2tp-office use-ipsec=yes ipsec-secret=Example-ipsec-secret-1
```

CLI reference: [`/interface/l2tp-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-server/server/#interface-l2tp-server-server) · [`/interface/l2tp-client`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-client/#interface-l2tp-client) · Source: [[1c]]

### Firewall

The server's input chain must accept IKE (UDP 500 and 4500), ESP, and UDP 1701 when it comes through IPsec. [[1d]]

### What a connected user can reach

With the default firewall, a connected user reaches the devices of the LAN, but not the services of the router. [[1d]] If you want to manage the router over the VPN, let the profile add each user to the `LAN` list [[5a]]:

```routeros
/ppp/profile/set vpn interface-list=LAN
```

| Parameter | What it does here |
| --- | --- |
| `interface-list=LAN` | Adds the interface of each connected user to the list `LAN`. |

Full argument list: [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile)

To allow less than the whole LAN, use the profile setting `incoming-filter`. [[5b]]

### MTU

The default L2TP MTU is 1450. [[1e]]

### The quick way: Quick Set

On a home router, the **VPN** option of Quick Set builds an L2TP/IPsec server for the user `vpn` and gives you a name to connect to. [[6]] It also turns on PPTP, which is not secure. Turn it off again [[6]]:

```routeros
/interface/pptp-server/server/set enabled=no
```

CLI reference: [`/interface/pptp-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/pptp-server/server/#interface-pptp-server-server)

### When the tunnel is down

IPsec protects the tunnel, not the traffic that misses it. When the tunnel is down, its route is inactive, and the packets for the other office follow the default route to the provider without encryption. This happened in [MTCRE LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-08%20PPTP%20and%20L2TP%20Site-to-Site/README.md#-results). A route with `blackhole` [[7]] and a higher distance for the same network drops them instead. The lab did not test this cure.

### How it connects

```text
Builds on   L.01 PPPoE Server, Profiles, and Secrets · M.01 VPN and Tunnel Concepts
This topic  M.04 L2TP over IPsec
Leads to    M.05 EoIP and GRE Tunnels
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Server | CHR or hAP lite, H.02 firewall |
| Client | Second CHR (or Windows built-in VPN client) |
| Server address | Documentation address `203.0.113.1` in commands; replace with yours |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs, or one CHR and Windows. |
| hAP lite | ✅ Yes | As the server. The client is a Windows PC in the network of `ether1`. |

**Topology**

```mermaid
flowchart LR
    C["Client<br/>second CHR or Windows"] ---|"L2TP/IPsec"| S["Server<br/>CHR or hAP lite, 203.0.113.1"]
    S --- LAN["Server LAN"]
```

## 💻 Method A — CLI

### Step 1 — Server

Enter the four server commands. [[1a]]

### Step 2 — Require IPsec

```routeros
/interface/l2tp-server/server/set use-ipsec=required ipsec-secret=Example-ipsec-secret-1
```

CLI reference: [`/interface/l2tp-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-server/server/#interface-l2tp-server-server) · Source: [[1c]]

### Step 3 — Firewall

```routeros
/ip/firewall/filter add chain=input action=accept protocol=udp dst-port=500,4500 in-interface-list=WAN comment="accept IKE" place-before=[find comment="defconf: drop all not coming from LAN"]
/ip/firewall/filter add chain=input action=accept protocol=ipsec-esp in-interface-list=WAN comment="accept IPsec ESP" place-before=[find comment="defconf: drop all not coming from LAN"]
/ip/firewall/filter add chain=input action=accept protocol=udp dst-port=1701 ipsec-policy=in,ipsec in-interface-list=WAN comment="accept L2TP over IPsec" place-before=[find comment="defconf: drop all not coming from LAN"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=500,4500` | Destination port 500,4500 (IKE and IPsec NAT traversal). |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `protocol=ipsec-esp` | Only ESP packets, the encrypted part of IPsec. |
| `dst-port=1701` | Destination port 1701 (L2TP). |
| `ipsec-policy=in,ipsec` | Only packets that arrived inside an IPsec tunnel (`in` is the direction, `ipsec` the policy). |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

The rules must stand above the rule that drops everything else, and all three are needed. [[1d]]

| Your firewall | Use this |
| --- | --- |
| Default configuration | The commands as shown [[1d]] |
| The firewall of H.02 | `place-before=[find comment="Drop everything else"]` |
| Empty CHR | No rules drop anything, so this step is not needed |

UDP port 4500 carries the traffic when there is NAT between the client and the server. Without NAT, ESP does. [[3]]

### Step 4 — Client and test

On the client router:

```routeros
/interface/l2tp-client/add name=l2tp-office connect-to=203.0.113.1 user=alice password=Example-pass-1 use-ipsec=yes ipsec-secret=Example-ipsec-secret-1 disabled=no
```

On the server:

```routeros
/ppp/active/print
/ip/ipsec/active-peers/print
```

CLI reference: [`/interface/l2tp-client`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-client/#interface-l2tp-client) · [`/ppp/active`](https://manual.mikrotik.com/docs/cli-reference/ppp/active/#ppp-active) · [`/ip/ipsec/active-peers`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/active-peers/#ip-ipsec-active-peers) · Source: [[1a]][[2]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `/ppp/active` | alice connected |
| IPsec active peer | Present |
| Client without IPsec | Refused (`required`) [[1c]] |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find comment~"IKE|ESP|L2TP"]
/interface/l2tp-server/server/set enabled=no use-ipsec=no
/ppp/secret/remove alice
/ppp/profile/remove vpn
/ip/pool/remove vpn-pool
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/l2tp-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/l2tp-server/server/#interface-l2tp-server-server) · [`/ppp/secret`](https://manual.mikrotik.com/docs/cli-reference/ppp/secret/#ppp-secret) · [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool)

On the client: `/interface/l2tp-client/remove l2tp-office`.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Pool, profile, secret

As in L.01, with Service `l2tp`.

### Step 2 — L2TP server

**PPP → Interface → L2TP Server**: Enabled, Default Profile `vpn`, Use IPsec `required`, IPsec Secret.

### Step 3 — Firewall and client

Firewall rules as in Method A; on Windows: **Settings → VPN → Add**, type L2TP/IPsec with pre-shared key.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No IPsec peer | UDP 500/4500 or ESP blocked | Firewall rules. [[1d]] |
| IPsec up, L2TP fails | UDP 1701 rule missing | Third rule. [[1d]] |
| Large transfers stall | MTU 1450 | MSS clamping. [[1e]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- L2TP without IPsec does not encrypt traffic; this lesson requires IPsec.
- Several clients behind the same NAT address cannot be connected with L2TP/IPsec at the same time. [[1c]]

## 🔬 Evidence from My Other Labs

L2TP/IPsec was built three times, on CHR and on the hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Windows laptop to CHR | Connected, got `10.20.20.20` from the pool, 4 of 4 replies from a PC in the LAN | [MTCNA LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-11%20PPPoE%20and%20Tunnels/README.md) |
| Quick Set VPN on the hAP lite, laptop on the WAN side | 4 timeouts before, 4 of 4 replies over the VPN. An extra rule for ESP was needed, because there was no NAT in between | [MTCNA LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-11%20PPPoE%20and%20Tunnels/README.md) |
| Two routers, `use-ipsec=required` | Connected; Wireshark showed only IKE and ESP | [MTCRE LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-08%20PPTP%20and%20L2TP%20Site-to-Site/README.md#-results) |
| Tunnel switched off | The pings left unencrypted through the default route | [MTCRE LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-08%20PPTP%20and%20L2TP%20Site-to-Site/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/l2tp-server/server/set enabled=yes` | L2TP server [[1a]] |
| `use-ipsec=required ipsec-secret=` | Encrypted only [[1c]] |
| Accept UDP 500, 4500, ESP, 1701 | Firewall [[1d]] |
| `/ppp/active`, `/ip/ipsec/active-peers` | Status [[1a]][[2]] |

## 💡 Key Takeaways

- Never run L2TP without IPsec on the internet.
- L2TP users are ordinary PPP secrets.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. `encoding` is empty in `/ppp/active/print`. What does that tell you?</b></summary>

The link is not encrypted. [[1a]]

</details>

<details>
<summary><b>2. The IPsec peer is established, but no user appears in `/ppp/active`. Which rule is missing?</b></summary>

The one for UDP port 1701 with `ipsec-policy=in,ipsec`. The client connects only when it is in place. [[1d]]

</details>

<details>
<summary><b>3. Two colleagues in the same hotel cannot be connected at the same time. Why?</b></summary>

They share one NAT address, and L2TP with IPsec does not support that. [[1c]]

</details>

<details>
<summary><b>4. What is the difference between `use-ipsec=yes` and `use-ipsec=required` on the server?</b></summary>

`yes` also accepts clients without encryption. `required` refuses them. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — L2TP](https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/): [[1a]] Set up a server and a client · [[1b]] top of the page · [[1c]] Protect the tunnel with IPsec · [[1d]] Allow L2TP in the firewall · [[1e]] Send large packets and bridge Ethernet
2. [RouterOS Manual — IPsec site-to-site](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/): [[2]] Check the tunnel
3. [RouterOS Manual — Firewall and routing for IPsec](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/firewall-and-routing/): [[3]] Allow IKE and ESP
4. [RouterOS Manual — Virtual Private Networks](https://manual.mikrotik.com/docs/virtual-private-networks/)
5. [RouterOS Manual — PPP AAA](https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/): [[5a]] Put the addresses of users in an address list · [[5b]] Filter the traffic of users
6. [RouterOS Manual — Quick Set](https://manual.mikrotik.com/docs/management-tools/quick-set/): [[6]] VPN
7. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/): [[7]] ip/route

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#set-up-a-server-and-a-client "L2TP › Set up a server and a client"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/ "L2TP › top of the page"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#protect-the-tunnel-with-ipsec "L2TP › Protect the tunnel with IPsec"
[1d]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#allow-l2tp-in-the-firewall "L2TP › Allow L2TP in the firewall"
[1e]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#send-large-packets-and-bridge-ethernet "L2TP › Send large packets and bridge Ethernet"
[2]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#check-the-tunnel "IPsec site-to-site › Check the tunnel"
[3]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/firewall-and-routing/#allow-ike-and-esp "Firewall and routing for IPsec › Allow IKE and ESP"
[4]: https://manual.mikrotik.com/docs/virtual-private-networks/ "Virtual Private Networks › top of the page"
[5a]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#put-the-addresses-of-users-in-an-address-list "PPP AAA › Put the addresses of users in an address list"
[5b]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#filter-the-traffic-of-users "PPP AAA › Filter the traffic of users"
[6]: https://manual.mikrotik.com/docs/management-tools/quick-set/#vpn "Quick Set › VPN"
[7]: https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route "ip/route › ip/route"

---

**Previous:** [M.03 — WireGuard Road Warrior](../03-wireguard-road-warrior/README.md) · **Next:** [M.05 — EoIP and GRE Tunnels](../05-eoip-and-gre-tunnels/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
