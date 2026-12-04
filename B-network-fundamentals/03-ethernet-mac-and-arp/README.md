<div align="center">

# Ethernet, MAC Addresses, and ARP

*Chapter B — Network Fundamentals & IP Addressing | Topic B.03*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — ARP modes and the ARP table · [MTCSWE › Module 1 Introduction](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — unicast, multicast, broadcast, MAC learning

</div>

## 📝 Overview

Inside one local network, devices do not deliver frames by IP address. They use hardware (MAC) addresses. This topic explains MAC addresses, how IP travels inside Ethernet frames, how ARP connects an IP address to a MAC address, and how a bridge learns where each MAC address lives.

## 🎯 Why This Matters

A.02 logged in by MAC address, A.03 put a laptop and a bridge on the same LAN, and every ping on that LAN starts with ARP. When "the IP is right but nothing answers", the ARP table is one of the first places to look.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.02 — OSI and TCP/IP Models](../02-osi-and-tcp-ip-models/README.md) | The link layer and encapsulation. |

## 📚 Theory

### MAC addresses

A globally unique 48-bit MAC address is also called an EUI-48 identifier. [[1a]] It starts with a prefix that identifies the organisation. The common prefix is 24 bits long, the first 3 octets; smaller blocks use 28 or 36 bits. [[1a]] Two bits in the first octet have a special meaning [[1a]]:

| Bit | 0 | 1 |
| --- | --- | --- |
| Group bit (lowest bit of the first octet) | Unicast: one device | Group: multicast or broadcast |
| Local bit | Globally administered by the prefix owner | Locally administered |

Documentation uses the reserved range `00:00:5E:00:53:00` to `00:00:5E:00:53:FF`, so examples never point at a real device. [[1b]] This guide uses that range in every example.

### IP inside Ethernet

An IP datagram is carried inside an Ethernet frame whose type field is `0x0800`. [[2a]] The largest IP datagram sent over Ethernet is 1500 octets. [[2a]] This number is the Ethernet MTU you will see on every RouterOS Ethernet interface.

### Unicast, broadcast, and multicast

The destination MAC address decides who accepts a frame [[8a]]:

| Delivery | Destination address | Who accepts the frame |
| --- | --- | --- |
| Unicast | The MAC address of one device | Only that device |
| Broadcast | `FF:FF:FF:FF:FF:FF` | Every device on the layer 2 network; switches forward it to all ports |
| Multicast | A multicast address | The devices that listen to that address |

### ARP: from IP address to MAC address

To send a frame to `192.168.88.1`, a host needs the router's MAC address. ARP finds it. The sender broadcasts an ARP request that contains its own addresses and the IP address it is looking for. The device that owns that IP address answers with an ARP reply sent directly to the requester. [[3]] RFC 894 strongly recommends ARP for IP over Ethernet. [[2b]]

```text
Laptop ── broadcast: "Who has 192.168.88.1? Tell 192.168.88.254" ──► everyone on the LAN
Router ── unicast:  "192.168.88.1 is at 00:00:5E:00:53:01"      ──► laptop
```

The answer is cached in an ARP table, so the next packets do not need a new request.

### Bridges and MAC learning

A bridge joins several Ethernet segments so that hosts on them behave as one LAN. Bridges are transparent: they do not show up in a traceroute. [[4a]] The bridge keeps a host table of which MAC address was seen on which port. [[4b]] The `ageing-time` setting controls how long an entry is kept; the default is 5 minutes. [[7]]

### How it connects

```text
B.03 MAC + ARP (deliver within one LAN)
  └─► B.04 IPv4 addresses (who is on which network)
       └─► B.07 gateways (deliver to another network: ARP for the gateway's MAC, not the destination's)
```

## 🔍 How It Appears in RouterOS

```routeros
/interface/ethernet/print
/ip/arp/print
/interface/bridge/host/print
```

CLI reference: [`/interface/ethernet`](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/#interface-ethernet) · [`/ip/arp`](https://manual.mikrotik.com/docs/cli-reference/ip/arp/#ip-arp) · [`/interface/bridge/host`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/host/#interface-bridge-host)

| Command | What to look for |
| --- | --- |
| `/interface/ethernet/print` | MTU and MAC address of each port [[5]] |
| `/ip/arp/print` | IP-to-MAC entries. Flags: `D` dynamic, `C` complete, `H` added by the DHCP server, `P` published. Status values such as `reachable`, `stale`, `failed`. [[6]] |
| `/interface/bridge/host/print` | Which MAC address was learned on which bridge port [[4c]] |

Each interface also has an `arp` mode [[5]], which decides how the router uses ARP there [[8b]]:

| Mode | What the router does | Typical use |
| --- | --- | --- |
| `enabled` | Resolves addresses and adds dynamic entries. This is the default. | Normal LAN |
| `disabled` | Neither asks nor answers. Both sides need static entries. | Fixed links with static ARP |
| `reply-only` | Answers requests but learns nothing, so it reaches only neighbours with a static entry. | Blocking devices that set their own address |
| `proxy-arp` | Also answers for addresses it reaches through another interface. | VPN and PPP clients with addresses from the LAN range |
| `local-proxy-arp` | Does proxy ARP for traffic that enters and leaves the same interface. | Ports or clients that are isolated from each other |

From the laptop, the Windows ARP cache shows the router's entry:

```powershell
arp -a
```

## 🔬 Evidence from My Other Labs

Bridge learning and the `reply-only` mode were tested on a CHR with three PCs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| MAC learning on `bridge-lan` | PC1 seen on `ether2`, PC3 on `ether4` | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| ARP table after `arp=reply-only` | Only the DHCP clients stay, with flags `DCH` | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| PC3 with a manual address | 5 of 5 timeouts | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| The same PC3 after a static ARP entry | 5 of 5 replies | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| MAC / EUI-48 | 48-bit hardware address; starts with the prefix of the vendor, usually 24 bits [[1a]] |
| Group bit | 0 unicast, 1 multicast/broadcast [[1a]] |
| Ethertype `0x0800` | IPv4 inside an Ethernet frame [[2a]] |
| 1500 | Maximum IP datagram on Ethernet [[2a]] |
| ARP request / reply | Broadcast "who has", unicast answer [[3]] |
| Host table | Bridge's MAC-to-port memory, 5 min ageing [[4b]] |

## 💡 Key Takeaways

- Inside a LAN, frames are delivered by MAC address; ARP turns an IP address into one.
- An ARP entry that is `failed` or missing means the device did not answer at layer 2.
- A bridge learns MAC addresses per port and is invisible to IP tools like traceroute.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The laptop `192.168.88.254` pings `8.8.8.8`. Whose MAC address does it ask for with ARP?</b></summary>

The gateway's. ARP only finds hosts on the same local network [[8c]], and `8.8.8.8` is not on it, so the frame goes to `192.168.88.1`.

</details>

<details>
<summary><b>2. Is the ARP request a broadcast or a unicast? And the reply?</b></summary>

The request is broadcast to all devices. The reply is sent only to the requester. [[8c]]

</details>

<details>
<summary><b>3. You set `arp=reply-only` on the LAN bridge. What happens to a device with a manual address?</b></summary>

It loses contact with the router: the router learns no dynamic entry for it and has no static one. [[8b]]

</details>

<details>
<summary><b>4. Why do bridges not appear in a traceroute?</b></summary>

They are transparent: hosts cannot tell that a bridge is on the path. [[4a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 9542 — IANA Considerations and IETF Protocol Usage for IEEE 802 Parameters, §1.1, §2.1](https://www.rfc-editor.org/rfc/rfc9542.html): [[1a]] §2.1 48-Bit MAC Identifiers, OUIs, and Other Prefixes · [[1b]] §2.1.4 48-Bit MAC Documentation Values
2. [RFC 894 — IP Datagrams over Ethernet Networks](https://www.rfc-editor.org/rfc/rfc894.html): [[2a]] Frame Format · [[2b]] Address Mappings
3. [RFC 826 — An Ethernet Address Resolution Protocol](https://www.rfc-editor.org/rfc/rfc826.html): [[3]] Packet Reception
4. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[4a]] top of the page · [[4b]] Hosts table · [[4c]] Print the hosts table
5. [RouterOS CLI Reference — interface/ethernet](https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/): [[5]] interface/ethernet
6. [RouterOS CLI Reference — ip/arp](https://manual.mikrotik.com/docs/cli-reference/ip/arp/): [[6]] ip/arp
7. [RouterOS CLI Reference — interface/bridge](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/): [[7]] interface/bridge
8. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[8a]] Ethernet · [[8b]] ARP modes · [[8c]] ARP and Tying It All Together

[1a]: https://www.rfc-editor.org/rfc/rfc9542.html#section-2.1 "IANA Considerations and IETF Protocol Usage for IEEE 802 Parameters, §1.1, §2.1 › §2.1 48-Bit MAC Identifiers, OUIs, and Other Prefixes"
[1b]: https://www.rfc-editor.org/rfc/rfc9542.html#section-2.1.4 "IANA Considerations and IETF Protocol Usage for IEEE 802 Parameters, §1.1, §2.1 › §2.1.4 48-Bit MAC Documentation Values"
[2a]: https://www.rfc-editor.org/rfc/rfc894.html#:~:text=Frame%20Format "IP Datagrams over Ethernet Networks › Frame Format"
[2b]: https://www.rfc-editor.org/rfc/rfc894.html#page-2 "IP Datagrams over Ethernet Networks › Address Mappings"
[3]: https://www.rfc-editor.org/rfc/rfc826.html#:~:text=Packet%20Reception%3A "An Ethernet Address Resolution Protocol › Packet Reception"
[4a]: https://manual.mikrotik.com/docs/bridging-and-switching/ "Bridging and Switching › top of the page"
[4b]: https://manual.mikrotik.com/docs/bridging-and-switching/#hosts-table "Bridging and Switching › Hosts table"
[4c]: https://manual.mikrotik.com/docs/bridging-and-switching/#print-the-hosts-table "Bridging and Switching › Print the hosts table"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/ethernet/#interface-ethernet "interface/ethernet › interface/ethernet"
[6]: https://manual.mikrotik.com/docs/cli-reference/ip/arp/#ip-arp "ip/arp › ip/arp"
[7]: https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge "interface/bridge › interface/bridge"
[8a]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#ethernet "Networking Fundamentals › Ethernet"
[8b]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#arp-modes "Networking Fundamentals › ARP modes"
[8c]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#arp-and-tying-it-all-together "Networking Fundamentals › ARP and Tying It All Together"

---

**Previous:** [B.02 — OSI and TCP/IP Models](../02-osi-and-tcp-ip-models/README.md) · **Next:** [B.04 — IPv4 Addresses and Subnet Masks](../04-ipv4-addresses-and-subnet-masks/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
