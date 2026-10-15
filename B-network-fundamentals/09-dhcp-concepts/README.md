<div align="center">

# DHCP Concepts

*Chapter B — Network Fundamentals & IP Addressing | Topic B.09*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DHCP server and client · [MTCTCE › Module 5 DHCP Client, Relay, Server](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — DHCP communication analysis

</div>

## 📝 Overview

Every device on a network needs an address, a mask, a gateway, and DNS servers. The Dynamic Host Configuration Protocol (DHCP) hands all of them out automatically. This topic explains the four-message exchange, leases, the options that carry the gateway and DNS, and both sides of DHCP on a MikroTik: the server on the LAN and the client on the WAN.

## 🎯 Why This Matters

Your laptop got `192.168.88.x` from the hAP lite's DHCP server in A.02, and the hAP lite got its wlan1 address from the home router's DHCP server in A.03. Knowing how that exchange works explains the `searching...` and `bound` states, the `169.254.x.x` fallback from B.06, and why a second DHCP server on the same LAN causes chaos.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.04 — IPv4 Addresses and Subnet Masks](../04-ipv4-addresses-and-subnet-masks/README.md) | Broadcast and "this host" addresses. |
| [B.07 — Gateway and Default Route](../07-gateway-and-default-route/README.md) | The gateway a client receives. |
| [B.08 — DNS Concepts](../08-dns-concepts/README.md) | The DNS servers a client receives. |

## 📚 Theory

### What DHCP gives a client

DHCP delivers a network address and the other configuration parameters a host needs to operate. [[1a]] The parameters travel as options; three of them matter for every LAN [[2a]]:

| Option | Code | Carries |
| --- | --- | --- |
| Subnet Mask | 1 | The client's subnet mask [[2b]] |
| Router | 3 | Routers (gateways) on the client's subnet, in order of preference [[2c]] |
| Domain Name Server | 6 | DNS servers, in order of preference [[2d]] |

### The four messages (DORA)

| Step | Message [[1b]] | Sent by |
| --- | --- | --- |
| 1 | DHCPDISCOVER | Client, broadcast on its local subnet |
| 2 | DHCPOFFER | Each server that can offer an address |
| 3 | DHCPREQUEST | Client, asking for the chosen offer |
| 4 | DHCPACK | Server, confirming the address and parameters |

DHCP uses UDP. Clients send to the DHCP server port 67, and servers reply to the client port 68. [[1c]] Before it has an address, a client sends with source address `0` and broadcasts the DISCOVER to `255.255.255.255`. [[1c]] This is the "this host on this network" and limited broadcast address from B.04.

Other messages include DHCPNAK (the server refuses), DHCPDECLINE (the address is already in use), DHCPRELEASE, and DHCPINFORM. [[1b]]

Both sides check that an address is free. Before its offer, the RouterOS server sends an ARP request and a ping for the address. If a host answers, the server marks the address as `conflict` and offers another one. A client that finds the address in use sends DHCPDECLINE. Static leases are not probed. [[7]]

### Leases

An address is given for a limited time, a lease. The client can extend it or give it back early. [[1d]] By default the client tries to renew at T1, half the lease time, and asks any server (rebinding) at T2, 87.5% of the lease time. [[1e]]

### A second DHCP server on the LAN

DISCOVER is a broadcast, so every DHCP server on the LAN answers it. If someone plugs in a home router, some clients take its offer and get their address, gateway, and DNS servers from that device instead of from yours. [[3a]] RouterOS has two answers:

| Feature | What it does | Limit |
| --- | --- | --- |
| DHCP alert | Logs replies from servers that are not on its list and can run a script. [[3b]] | It only reports the server. It does not stop it. [[3a]] |
| DHCP snooping | A bridge drops DHCP server messages that arrive on ports you did not mark as trusted. [[6]] | It only protects ports of a bridge that you manage. |

### How it connects

```text
LAN side:  hAP lite DHCP server ──► laptop gets 192.168.88.x, gateway .1, DNS .1   (C.05)
WAN side:  home router DHCP server ──► hAP lite wlan1 gets an address and a default route  (A.03, C.02)
```

## 🔍 How It Appears in RouterOS

### DHCP server (LAN)

A RouterOS DHCP server is three objects working together: an address pool, a network entry with the gateway and DNS to hand out, and the server bound to an interface. [[3c]] The `setup` command creates all three at once. [[3d]]

```routeros
/ip/pool/print
/ip/dhcp-server/network/print
/ip/dhcp-server/print
/ip/dhcp-server/lease/print
```

CLI reference: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease)

The pool must not include the router's own address. [[3c]] Leases learned dynamically disappear when they expire or are released; static leases stay. [[3e]]

### DHCP client (WAN)

```routeros
/ip/dhcp-client/print detail
```

CLI reference: [`/ip/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client)

The status goes through `searching...` and `requesting...` to `bound`. [[5]] `add-default-route=yes` (the default) installs a default route from the router option, with distance 1, and `use-peer-dns=yes` passes the DNS servers to the router's resolver. [[4]][[5]]

On the laptop:

```powershell
ipconfig /renew
ipconfig
```

## 🔬 Evidence from My Other Labs

Both roles, client and server, were tested on CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| DHCP client on the WAN port | `bound`, `192.168.100.254/24`, gateway and DNS `192.168.100.1` | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |
| PC1 as a client of the router | `192.168.10.100/24`, gateway and DNS `192.168.10.1` | [MTCNA LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-05%20DHCP%20Server%20%26%20LAN%20Client%20Management/README.md#-results) |
| Lease table on the router | Entry with status `bound` on server `DHCP-LAN` | [MTCNA LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-05%20DHCP%20Server%20%26%20LAN%20Client%20Management/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| DORA | Discover, Offer, Request, Ack [[1b]] |
| UDP 67 / 68 | Server port / client port [[1c]] |
| Options 1, 3, 6 | Mask, gateway, DNS [[2e]] |
| Lease, T1, T2 | Address on loan; renew at 50%, rebind at 87.5% [[1e]] |
| Pool + network + server | RouterOS DHCP server parts [[3c]] |
| `bound` | RouterOS DHCP client has a lease [[5]] |

## 💡 Key Takeaways

- One DHCP exchange gives a client its address, gateway, and DNS together.
- A client stuck in `searching...` never got an offer: check the link and the server.
- Only one DHCP server should answer on a LAN.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. In which order do the four DHCP messages appear, and who sends the first?</b></summary>

Discover, Offer, Request, Ack. The client starts with a broadcast DHCPDISCOVER. [[1b]]

</details>

<details>
<summary><b>2. The lease time is 10 minutes. When does the client first try to renew?</b></summary>

After 5 minutes: T1 is half of the lease time by default. [[1e]]

</details>

<details>
<summary><b>3. Why must the router's own address stay out of the pool?</b></summary>

The server could lease it to a client. The manual tells you not to include it. [[3c]]

</details>

<details>
<summary><b>4. Clients suddenly get a gateway that is not your router. What do you look for?</b></summary>

A second DHCP server on the LAN. A DHCP alert logs it with its MAC address. [[3b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 2131 — Dynamic Host Configuration Protocol, §2, §3.1, §4.1, §4.4.1, §4.4.5](https://www.rfc-editor.org/rfc/rfc2131.html): [[1a]] §1 Introduction · [[1b]] §3.1 Client-server interaction - allocating a network address · [[1c]] §4.1 Constructing and sending DHCP messages · [[1d]] §2.2 Dynamic allocation of network addresses · [[1e]] §4.4.5 Reacquisition and expiration
2. [RFC 2132 — DHCP Options and BOOTP Vendor Extensions, §3.3, §3.5, §3.8](https://www.rfc-editor.org/rfc/rfc2132.html): [[2a]] §2 BOOTP Extension/DHCP Option Field Format · [[2b]] §3.3 Subnet Mask · [[2c]] §3.5 Router Option · [[2d]] §3.8 Domain Name Server Option · [[2e]] §3 RFC 1497 Vendor Extensions
3. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[3a]] Detect a rogue DHCP server · [[3b]] Alerts · [[3c]] Manual configuration · [[3d]] Setup · [[3e]] Leases
4. [RouterOS Manual — DHCP Client](https://manual.mikrotik.com/docs/network-management/dhcp/client/): [[4]] Simple DHCP client
5. [RouterOS CLI Reference — ip/dhcp-client](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/): [[5]] ip/dhcp-client
6. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[6]] DHCP snooping and DHCP option 82
7. [RouterOS Manual — DHCP](https://manual.mikrotik.com/docs/network-management/dhcp/): [[7]] Address conflict checks

[1a]: https://www.rfc-editor.org/rfc/rfc2131.html#section-1 "Dynamic Host Configuration Protocol, §2, §3.1, §4.1, §4.4.1, §4.4.5 › §1 Introduction"
[1b]: https://www.rfc-editor.org/rfc/rfc2131.html#section-3.1 "Dynamic Host Configuration Protocol, §2, §3.1, §4.1, §4.4.1, §4.4.5 › §3.1 Client-server interaction - allocating a network address"
[1c]: https://www.rfc-editor.org/rfc/rfc2131.html#section-4.1 "Dynamic Host Configuration Protocol, §2, §3.1, §4.1, §4.4.1, §4.4.5 › §4.1 Constructing and sending DHCP messages"
[1d]: https://www.rfc-editor.org/rfc/rfc2131.html#section-2.2 "Dynamic Host Configuration Protocol, §2, §3.1, §4.1, §4.4.1, §4.4.5 › §2.2 Dynamic allocation of network addresses"
[1e]: https://www.rfc-editor.org/rfc/rfc2131.html#section-4.4.5 "Dynamic Host Configuration Protocol, §2, §3.1, §4.1, §4.4.1, §4.4.5 › §4.4.5 Reacquisition and expiration"
[2a]: https://www.rfc-editor.org/rfc/rfc2132.html#section-2 "DHCP Options and BOOTP Vendor Extensions, §3.3, §3.5, §3.8 › §2 BOOTP Extension/DHCP Option Field Format"
[2b]: https://www.rfc-editor.org/rfc/rfc2132.html#section-3.3 "DHCP Options and BOOTP Vendor Extensions, §3.3, §3.5, §3.8 › §3.3 Subnet Mask"
[2c]: https://www.rfc-editor.org/rfc/rfc2132.html#section-3.5 "DHCP Options and BOOTP Vendor Extensions, §3.3, §3.5, §3.8 › §3.5 Router Option"
[2d]: https://www.rfc-editor.org/rfc/rfc2132.html#section-3.8 "DHCP Options and BOOTP Vendor Extensions, §3.3, §3.5, §3.8 › §3.8 Domain Name Server Option"
[2e]: https://www.rfc-editor.org/rfc/rfc2132.html#section-3 "DHCP Options and BOOTP Vendor Extensions, §3.3, §3.5, §3.8 › §3 RFC 1497 Vendor Extensions"
[3a]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#detect-a-rogue-dhcp-server "DHCP Server › Detect a rogue DHCP server"
[3b]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#alerts "DHCP Server › Alerts"
[3c]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#manual-configuration "DHCP Server › Manual configuration"
[3d]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#setup "DHCP Server › Setup"
[3e]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#leases "DHCP Server › Leases"
[4]: https://manual.mikrotik.com/docs/network-management/dhcp/client/#simple-dhcp-client "DHCP Client › Simple DHCP client"
[5]: https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client "ip/dhcp-client › ip/dhcp-client"
[6]: https://manual.mikrotik.com/docs/bridging-and-switching/#dhcp-snooping-and-dhcp-option-82 "Bridging and Switching › DHCP snooping and DHCP option 82"
[7]: https://manual.mikrotik.com/docs/network-management/dhcp/#address-conflict-checks "DHCP › Address conflict checks"

---

**Previous:** [B.08 — DNS Concepts](../08-dns-concepts/README.md) · **Next:** [B.10 — NAT Concepts](../10-nat-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
