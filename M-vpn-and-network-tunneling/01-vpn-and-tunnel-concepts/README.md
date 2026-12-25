<div align="center">

# VPN and Tunnel Concepts

*Chapter M — VPN & Network Tunneling | Topic M.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCRE › Module 3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) — types of VPN, IPIP, EoIP, PPTP, SSTP, L2TP, PPPoE · [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — secure communication with remote networks

</div>

## 📝 Overview

A tunnel carries packets of one network inside packets of another, so two distant networks behave as if connected directly. A VPN is a tunnel that is also authenticated and, usually, encrypted. This topic compares the tunnel types RouterOS offers and when each fits.

## 🎯 Why This Matters

Branch offices, working from home, and managing routers safely all depend on tunnels. Choosing the wrong one gives problems with speed, MTU, security, or NAT that are hard to fix later.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.02 — OSI and TCP/IP Models](../../B-network-fundamentals/02-osi-and-tcp-ip-models/README.md) | Layer 2 vs layer 3, encapsulation. |
| [G.01 — Static Routes](../../G-routing-fundamentals/01-static-routes/README.md) | Routing traffic into a tunnel. |

## 📚 Theory

### Layer 2 and layer 3 tunnels

| Type | Carries | RouterOS examples |
| --- | --- | --- |
| Layer 3 | IP packets only; each side is a separate subnet, joined by routes | GRE carries IPv4 and IPv6 only. [[1a]] WireGuard. [[2a]] |
| Layer 2 | Whole Ethernet frames, including broadcasts; both sides can be one bridged LAN | EoIP carries full Ethernet frames over IP. [[3a]] |

### Encryption

GRE and EoIP do not encrypt; both can be protected with an `ipsec-secret`. [[3b]][[4a]] L2TP does not encrypt either, and the manual says to use IPsec on untrusted paths. [[5a]] WireGuard and IPsec encrypt by design. [[2b]][[4b]]

### Overhead and MTU

Every tunnel adds headers, which lowers the usable MTU:

| Tunnel | Overhead | MTU on a 1500-byte path |
| --- | --- | --- |
| GRE over IPv4 | 24 bytes | 1476 [[1b]] |
| IPIP over IPv4 | 20 bytes | 1480 [[10a]] |
| EoIP | 42 bytes | 1458 [[3c]] |
| L2TP | | 1450 default [[5b]] |
| PPTP | | 1450 default [[7a]] |

The numbers add up. A GRE tunnel over a PPPoE link has 1492 − 24 = 1468 bytes. Packets that are too large must be fragmented, and packets that must not be fragmented are lost. For TCP, lower the segment size with an MSS rule (C.04). [[11]]

### What the firewall sees

| Tunnel | Runs over | Encrypted by itself? |
| --- | --- | --- |
| WireGuard | UDP, the port that you choose in `listen-port` | Yes |
| IPsec | UDP 500; UDP 4500 with NAT in between; ESP, IP protocol 50 [[8]] | Yes |
| L2TP | UDP 1701 [[5a]] | No |
| SSTP | TCP 443, inside TLS [[9]] | Yes |
| PPTP | TCP 1723 and GRE [[7b]] | Weak, not secure [[7b]] |
| GRE, EoIP | IP protocol 47 [[1c]] [[3c]] | No |
| IPIP | IP protocol 4 [[10a]] | No |

The RouterOS firewall calls protocol 4 `ipencap`. The name `ipip` means protocol 94, so a rule with `protocol=ipip` never matches an IPIP tunnel. [[10b]]

### Keys and peers

WireGuard identifies each peer by its public key; the private key never leaves the router, and only public keys are exchanged. [[2c]] IPsec uses a pre-shared key or certificates, with phase 1 and phase 2 parameters that must match on both sides. [[4c]]

### Which to choose

| Need | Good fit |
| --- | --- |
| Two sites or remote users, strong encryption, little configuration | WireGuard (M.02, M.03) [[6]] |
| Remote users with a name and a password, client built into Windows | L2TP with IPsec (M.04), or SSTP [[6]] |
| Remote users in a network where only web traffic passes | SSTP, or OpenVPN over TCP [[6]] |
| A device of another vendor, standard and encrypted | IPsec (M.06) [[6]] |
| IP packets between two routers, no encryption needed | GRE or IPIP (M.05) [[6]] |
| Ethernet frames between two sites | EoIP (M.05), or L2TP Ether [[6]] |

PPTP is still in RouterOS, but it is not secure. Use it only for old clients that support nothing else. [[7b]]

### How it connects

```text
M.01 concepts ──► M.02–M.06 builds ──► E.05 DDNS name as the endpoint ──► H.02 allow the VPN port in input
```

## 🔍 How It Appears in RouterOS

| Tunnel | Menu |
| --- | --- |
| WireGuard | `/interface/wireguard`, `/interface/wireguard/peers` [[2c]] |
| L2TP | `/interface/l2tp-server`, `/interface/l2tp-client` [[5c]] |
| EoIP / GRE | `/interface/eoip`, `/interface/gre` [[3a]][[1a]] |
| IPsec | `/ip/ipsec/...` [[4d]] |

```routeros
/interface/print where type~"wg|gre|eoip|l2tp"
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface)

## 🔬 Evidence from My Other Labs

These values come from captures and interface lists of finished labs on CHR:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| IPIP tunnel, `actual-mtu` | 1480; with `ipsec-secret` 1438 | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| EoIP tunnel, `actual-mtu` | 1458 | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| SSTP tunnel, MTU | 1500 | [MTCRE LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-09%20SSTP%20and%20PPPoE%20Links/README.md#-results) |
| Wireshark on an IPIP tunnel | The private addresses are readable; with IPsec only ESP is visible | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| Wireshark on a PPTP login | The user name is readable | [MTCRE LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-08%20PPTP%20and%20L2TP%20Site-to-Site/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| L3 tunnel | Routed; IP only [[1a]] |
| L2 tunnel | Bridged; full Ethernet [[3a]] |
| GRE/EoIP/L2TP | No encryption without IPsec [[3b]][[4a]][[5a]] |
| Overhead | Lower MTU: GRE 1476, EoIP 1458 [[1b]][[3c]] |

## 💡 Key Takeaways

- Decide layer 2 or layer 3 first, then whether you need encryption.
- Every tunnel lowers the MTU; plan for it.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Site B must receive the DHCP broadcasts of site A. Which kind of tunnel do you need?</b></summary>

A layer 2 tunnel such as EoIP. It carries whole Ethernet frames, also broadcasts. [[3a]] GRE and IPIP carry only IP packets. [[1a]]

</details>

<details>
<summary><b>2. You add `protocol=ipip` to the firewall, and the IPIP tunnel still does not come up. Why?</b></summary>

`ipip` means protocol 94. The tunnel uses protocol 4, which the firewall calls `ipencap`. [[10b]]

</details>

<details>
<summary><b>3. Can you use an EoIP tunnel over the internet as it is?</b></summary>

It works, but everyone on the path can read the traffic. Set `ipsec-secret` on both ends. [[3b]]

</details>

<details>
<summary><b>4. A hotel blocks everything except web pages. Which VPN still has a chance?</b></summary>

SSTP. It uses TCP port 443, the port of HTTPS. [[9]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — GRE](https://manual.mikrotik.com/docs/virtual-private-networks/gre/): [[1a]] top of the page · [[1b]] How the tunnel works · [[1c]] Troubleshooting
2. [RouterOS Manual — WireGuard](https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/): [[2a]] The vrf parameter in the WireGuard context · [[2b]] top of the page · [[2c]] WireGuard interface configuration
3. [RouterOS Manual — EoIP](https://manual.mikrotik.com/docs/virtual-private-networks/eoip/): [[3a]] top of the page · [[3b]] Encrypting the tunnel · [[3c]] How the tunnel works
4. [RouterOS Manual — IPsec](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/): [[4a]] Choose a setup · [[4b]] top of the page · [[4c]] How IKE works · [[4d]] The configuration menus
5. [RouterOS Manual — L2TP](https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/): [[5a]] top of the page · [[5b]] Send large packets and bridge Ethernet · [[5c]] Set up a server and a client
6. [RouterOS Manual — Virtual Private Networks](https://manual.mikrotik.com/docs/virtual-private-networks/)
7. [RouterOS Manual — PPTP](https://manual.mikrotik.com/docs/virtual-private-networks/pptp/): [[7a]] MTU · [[7b]] top of the page
8. [RouterOS Manual — Firewall and routing for IPsec](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/firewall-and-routing/): [[8]] Allow IKE and ESP
9. [RouterOS Manual — SSTP](https://manual.mikrotik.com/docs/virtual-private-networks/sstp/)
10. [RouterOS Manual — IPIP](https://manual.mikrotik.com/docs/virtual-private-networks/ipip/): [[10a]] How the tunnel works · [[10b]] Filter tunnel traffic
11. [RouterOS Manual — Mangle](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/): [[11]] Change MSS

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/gre/ "GRE › top of the page"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/gre/#how-the-tunnel-works "GRE › How the tunnel works"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/gre/#troubleshooting "GRE › Troubleshooting"
[2a]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#the-vrf-parameter-in-the-wireguard-context "WireGuard › The vrf parameter in the WireGuard context"
[2b]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/ "WireGuard › top of the page"
[2c]: https://manual.mikrotik.com/docs/virtual-private-networks/wireguard/#wireguard-interface-configuration "WireGuard › WireGuard interface configuration"
[3a]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/ "EoIP › top of the page"
[3b]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#encrypting-the-tunnel "EoIP › Encrypting the tunnel"
[3c]: https://manual.mikrotik.com/docs/virtual-private-networks/eoip/#how-the-tunnel-works "EoIP › How the tunnel works"
[4a]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#choose-a-setup "IPsec › Choose a setup"
[4b]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/ "IPsec › top of the page"
[4c]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#how-ike-works "IPsec › How IKE works"
[4d]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#the-configuration-menus "IPsec › The configuration menus"
[5a]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/ "L2TP › top of the page"
[5b]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#send-large-packets-and-bridge-ethernet "L2TP › Send large packets and bridge Ethernet"
[5c]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#set-up-a-server-and-a-client "L2TP › Set up a server and a client"
[6]: https://manual.mikrotik.com/docs/virtual-private-networks/ "Virtual Private Networks › top of the page"
[7a]: https://manual.mikrotik.com/docs/virtual-private-networks/pptp/#mtu "PPTP › MTU"
[7b]: https://manual.mikrotik.com/docs/virtual-private-networks/pptp/ "PPTP › top of the page"
[8]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/firewall-and-routing/#allow-ike-and-esp "Firewall and routing for IPsec › Allow IKE and ESP"
[9]: https://manual.mikrotik.com/docs/virtual-private-networks/sstp/ "SSTP › top of the page"
[10a]: https://manual.mikrotik.com/docs/virtual-private-networks/ipip/#how-the-tunnel-works "IPIP › How the tunnel works"
[10b]: https://manual.mikrotik.com/docs/virtual-private-networks/ipip/#filter-tunnel-traffic "IPIP › Filter tunnel traffic"
[11]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/#change-mss "Mangle › Change MSS"

---

**Previous:** [L.03 — HotSpot Users and Profiles](../../L-ppp-and-hotspot/03-hotspot-users-and-profiles/README.md) · **Next:** [M.02 — WireGuard Site-to-Site](../02-wireguard-site-to-site/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
