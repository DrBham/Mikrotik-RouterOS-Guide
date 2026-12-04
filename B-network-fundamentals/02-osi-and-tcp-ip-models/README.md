<div align="center">

# OSI and TCP/IP Models

*Chapter B — Network Fundamentals & IP Addressing | Topic B.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Prerequisites](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=1) — OSI layers 1, 2, and 3

</div>

## 📝 Overview

Network protocols are described in layers. Each layer solves one part of the problem of moving data between programs on different computers, and uses the layer below it. This topic introduces the two layer models you will meet everywhere: the four-layer Internet (TCP/IP) model and the seven-layer OSI reference model.

## 🎯 Why This Matters

Troubleshooting is easier when you can say which layer is failing. "The cable is unplugged", "the laptop has no IP address", "the port is blocked", and "the website name does not resolve" are problems at different layers, and RouterOS puts the tools for each in different menus.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.01 — What Is a Computer Network](../01-what-is-a-computer-network/README.md) | Hosts, routers, and packets. |

## 📚 Theory

### The Internet protocol suite: four layers

RFC 1122 describes the Internet protocol suite as four layers. [[1]]

| Layer | What it does [[1]] | Examples [[1]] |
| --- | --- | --- |
| Application | The top layer. The Internet suite does not split it further; it covers what OSI calls the presentation and application layers. | Telnet, FTP, SMTP, DNS |
| Transport | End-to-end communication between applications. | TCP (reliable, connection oriented), UDP (connectionless datagrams) |
| Internet | Carries datagrams from the source host to the destination host. Includes addressing and fragmentation. | IP, ICMP, IGMP |
| Link | The protocol used on the directly connected network. | Ethernet |

IP itself is connectionless and does not guarantee end-to-end delivery. [[1]] Reliability, when an application needs it, comes from TCP in the transport layer. [[1]]

### The OSI reference model: seven layers

ITU-T Recommendation X.200 defines the Open Systems Interconnection (OSI) Basic Reference Model. Clause 7 describes its seven layers, from top to bottom [[2]]:

| # | OSI layer [[2]] | Function [[2]] | Closest Internet layer |
| --- | --- | --- | --- |
| 7 | Application | The only way for an application process to reach the OSI environment. | Application [[1]] |
| 6 | Presentation | A common representation of the data that applications exchange, so they do not depend on its syntax. | Application [[1]] |
| 5 | Session | Organizes and synchronizes the dialogue between two presentation entities and manages their data exchange. | Partly Application, partly Transport [[4a]] |
| 4 | Transport | Transparent, reliable, and cost effective transfer of data between session entities, end to end. | Transport [[4a]] |
| 3 | Network | Transfers data between transport entities and hides routing and relaying from them. | Internet |
| 2 | Data Link | Transfers data between network entities over physical connections, and detects and possibly corrects Physical Layer errors. | Link [[4a]] |
| 1 | Physical | Mechanical, electrical, functional, and procedural means to activate, maintain, and deactivate physical connections for bit transmission. | Below Link (the media) [[4a]] |

The functions come from the "Purpose" clauses 7.1.2 to 7.7.2 of X.200. [[2]] RFC 1812 places some OSI Session functions in the Internet application layer and the rest in the transport layer. [[4a]] It describes the Link layer as everything below the Internet layer and above the Physical Layer. [[4a]]

The OSI model is a reference for naming layers. The protocols actually used on the internet follow the four-layer suite above. [[1]]

The RouterOS manual uses the same four layers, but it counts OSI layers 1 and 2 together as the Link layer. [[11a]] RFC 1812 keeps the Physical layer below the Link layer. [[4a]] Both describe the same cable and the same frame; only the border between the names differs.

### Encapsulation

Each layer adds its own header in front of the data from the layer above. IP over Ethernet is a concrete example: an IP datagram travels inside an Ethernet frame whose type field is `0x0800`. [[3]]

When a router forwards a packet, it removes the link-layer header, changes the IP header, and adds a new link-layer header for the next network. [[4b]] The IP header survives from source to destination; the link-layer header only lives for one hop.

```text
 Application data
 [ TCP/UDP header | data ]                      Transport
 [ IP header | TCP/UDP header | data ]          Internet
 [ Ethernet header | IP packet ]                Link
```

### How a TCP connection opens

TCP sends no data until both sides agreed to talk. This three-way handshake returns in Chapter H, where the firewall tells a new connection from an established one [[11b]]:

| Step | Packet | From | Meaning |
| --- | --- | --- | --- |
| 1 | SYN | Client | Asks to open a connection and proposes a sequence number |
| 2 | SYN-ACK | Server | Accepts and answers with its own number |
| 3 | ACK | Client | Confirms; the connection is established |

UDP has no handshake. It is connectionless and sends its data right away. [[11c]]

### How it connects

Every topic in this chapter sits on one layer:

| Topic | Layer |
| --- | --- |
| B.03 Ethernet, MAC, and ARP | Link |
| B.04–B.07 IPv4, subnets, private addresses, gateways | Internet |
| B.08 DNS, B.09 DHCP | Application |
| B.10 NAT | Internet and Transport (addresses and ports) |

## 🔍 How It Appears in RouterOS

RouterOS menus follow the same layers. These commands only read information:

| Layer | Where in RouterOS | Command |
| --- | --- | --- |
| Link | Interfaces, Ethernet, bridge | `/interface/print` [[5]] |
| Internet | IP addresses and routes | `/ip/address/print`, `/ip/route/print` [[6]][[7]] |
| Transport | Firewall rules match `protocol` and ports | `/ip/firewall/nat/print` [[8]] |
| Application | DNS resolver, management services | `/ip/dns/print`, `/ip/service/print` [[9]][[10]] |

## 🔬 Evidence from My Other Labs

Each layer can be tested on its own. These results come from my own labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Link: `ether4` after connecting a cable | Interface flag shows running | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| Internet: PC1 to the ISP router | 4 of 4 replies, `ttl=63`, so one router was on the path | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| Application: PC1 resolves `isp.lab` | Resolved to `192.168.100.1`, 5 of 5 replies | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Internet suite | Application, Transport, Internet, Link [[1]] |
| OSI | Application, Presentation, Session, Transport, Network, Data Link, Physical [[2]] |
| TCP / UDP | Reliable connection oriented / connectionless datagrams [[1]] |
| IP | Connectionless delivery between hosts, with addressing and fragmentation [[1]] |
| Encapsulation | Each layer adds a header; routers replace only the link-layer header [[4b]] |

## 💡 Key Takeaways

- The internet runs on the four-layer suite; OSI gives names used in documentation.
- IP delivers between hosts, TCP and UDP between applications.
- A router keeps the IP packet and swaps the link-layer frame at every hop.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The link light is on, but the laptop has no IP address. Which layer do you check first?</b></summary>

The Internet layer: addressing belongs there. [[1]] The Link layer already works, because the interface is up.

</details>

<details>
<summary><b>2. Where does the Internet model put the OSI Presentation layer?</b></summary>

Inside the Application layer. The Internet suite does not split that layer further. [[1]]

</details>

<details>
<summary><b>3. What does the type field `0x0800` in an Ethernet frame tell the receiver?</b></summary>

That the frame carries an IP datagram. [[3]]

</details>

<details>
<summary><b>4. Which packet follows a SYN-ACK, and what is true once it arrives?</b></summary>

An ACK from the client. When the server receives it, the connection is established. [[11b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 1122 — Requirements for Internet Hosts: Communication Layers, §1.1.3](https://www.rfc-editor.org/rfc/rfc1122.html): [[1]] §1.1.3 Internet Protocol Suite
2. [ITU-T X.200 (07/94) — OSI Basic Reference Model (PDF)](https://www.itu.int/rec/dologin_pub.asp?lang=e&id=T-REC-X.200-199407-I!!PDF-E&type=items): [[2]] Clauses 7.1 to 7.7, PDF pages 36 to 53
3. [RFC 894 — IP Datagrams over Ethernet Networks](https://www.rfc-editor.org/rfc/rfc894.html): [[3]] Frame Format
4. [RFC 1812 — Requirements for IP Version 4 Routers, §1 and §2.2.1](https://www.rfc-editor.org/rfc/rfc1812.html): [[4a]] §2.2.1 Protocol Layering · [[4b]] §1 INTRODUCTION
5. [RouterOS CLI Reference — interface](https://manual.mikrotik.com/docs/cli-reference/interface/): [[5]] interface
6. [RouterOS CLI Reference — ip/address](https://manual.mikrotik.com/docs/cli-reference/ip/address/): [[6]] ip/address
7. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/): [[7]] ip/route
8. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[8]] Redirect DNS requests to the router
9. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[9]] Check and troubleshoot
10. [RouterOS Manual — Services](https://manual.mikrotik.com/docs/system-information-and-utilities/services/): [[10]] See what the router listens on
11. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[11a]] TCP/IP model · [[11b]] TCP Protocol Operation · [[11c]] Transport Layer

[1]: https://www.rfc-editor.org/rfc/rfc1122.html#page-8 "Requirements for Internet Hosts: Communication Layers, §1.1.3 › §1.1.3 Internet Protocol Suite"
[2]: https://www.itu.int/rec/dologin_pub.asp?lang=e&id=T-REC-X.200-199407-I!!PDF-E&type=items#page=36 "OSI Basic Reference Model (PDF) › Clauses 7.1 to 7.7, PDF pages 36 to 53"
[3]: https://www.rfc-editor.org/rfc/rfc894.html#:~:text=Frame%20Format "IP Datagrams over Ethernet Networks › Frame Format"
[4a]: https://www.rfc-editor.org/rfc/rfc1812.html#section-2.2.1 "Requirements for IP Version 4 Routers, §1 and §2.2.1 › §2.2.1 Protocol Layering"
[4b]: https://www.rfc-editor.org/rfc/rfc1812.html#section-1 "Requirements for IP Version 4 Routers, §1 and §2.2.1 › §1 INTRODUCTION"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/#interface "interface › interface"
[6]: https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address "ip/address › ip/address"
[7]: https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route "ip/route › ip/route"
[8]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#redirect-dns-requests-to-the-router "NAT › Redirect DNS requests to the router"
[9]: https://manual.mikrotik.com/docs/network-management/dns/#check-and-troubleshoot "DNS › Check and troubleshoot"
[10]: https://manual.mikrotik.com/docs/system-information-and-utilities/services/#see-what-the-router-listens-on "Services › See what the router listens on"
[11a]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#tcpip-model "Networking Fundamentals › TCP/IP model"
[11b]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#tcp-protocol-operation "Networking Fundamentals › TCP Protocol Operation"
[11c]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#transport-layer "Networking Fundamentals › Transport Layer"

---

**Previous:** [B.01 — What Is a Computer Network](../01-what-is-a-computer-network/README.md) · **Next:** [B.03 — Ethernet, MAC Addresses, and ARP](../03-ethernet-mac-and-arp/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
