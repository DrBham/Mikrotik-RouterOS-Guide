<div align="center">

# Neighbor Discovery and SLAAC

*Chapter P — IPv6 Networking | Topic P.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCIPv6E › Module 2 IPv6 Protocol](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=2) — stateless auto-configuration, neighbor discovery · [MTCIPv6E › Module 4 IPv6 Security](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=3) — router solicitation and advertisement, M and O flags, duplicate address detection

</div>

## 📝 Overview

IPv6 hosts can configure their own addresses from router advertisements, without DHCP. This topic explains Neighbor Discovery (ND) and stateless address autoconfiguration (SLAAC), then gives the LAN an IPv6 subnet so the laptop configures itself.

## 🎯 Why This Matters

ND replaces ARP and the gateway part of DHCP. Understanding it explains why IPv6 clients get addresses even without a DHCP server, and what the router must advertise for them to work.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [P.01 — IPv6 Addressing](../01-ipv6-addressing/README.md) | Prefixes, link-local, `/64`. |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | What ND replaces. |

## 📚 Theory

### Neighbor Discovery

ND defines Router Solicitation and Advertisement, Neighbor Solicitation and Advertisement, and Redirect messages. [[1a]] It combines the functions of IPv4's ARP, ICMP Router Discovery, and ICMP Redirect. [[1b]] Address resolution works by multicasting a Neighbor Solicitation instead of broadcasting. [[1c]] RFC 8415 likewise describes ND as replacing and enhancing ARP. [[2]]

| Message | Sent by | Purpose | In IPv4 |
| --- | --- | --- | --- |
| Router Solicitation (RS) | Host | "Is there a router?" | — |
| Router Advertisement (RA) | Router, regularly or as an answer | Prefix, flags, lifetimes, MTU | Partly DHCP |
| Neighbor Solicitation (NS) | Any node | "Who has this address?" Also used for the check whether an address is free and whether a neighbour still answers | ARP request |
| Neighbor Advertisement (NA) | Any node | Answer to an NS | ARP reply |
| Redirect | Router | "For this destination, use another router" | ICMP Redirect |

Sources: [[1a]] [[7a]]. ND does more than ARP: with Neighbor Unreachability Detection, a node keeps checking that the neighbours it sends to still answer. [[1d]]

### SLAAC

Routers advertise prefixes; hosts generate an interface identifier and combine the two to form an address. [[3a]] Hosts send Router Solicitations to ask for advertisements. [[3b]] A link-local address is the `fe80::` prefix plus the interface identifier. [[3c]] Duplicate Address Detection must be performed on every unicast address before it is used. [[3d]]

### Three flags decide where the address comes from

| You want | A (in the prefix) | M | O |
| --- | --- | --- | --- |
| SLAAC only | On | Off | Off |
| Address from SLAAC, DNS servers from DHCPv6 | On | Off | On |
| Address from DHCPv6 | Off, or on for both | On | Not needed |

Source: [[7b]]. In RouterOS, A is `autonomous` in `/ipv6/nd/prefix`, M is `managed-address-configuration`, and O is `other-configuration`. The default gateway always comes from the RA [[3e]], because DHCPv6 does not provide one. [[13]]

### The life of an address

| State | Meaning |
| --- | --- |
| Tentative | The host checks that nobody else uses the address |
| Preferred | Normal use |
| Deprecated | Still valid, but not used for new connections |
| Invalid | No longer usable |

The RA carries the two lifetimes that end the preferred and the valid state. [[7c]]

### RouterOS settings

| Setting | Where | Meaning |
| --- | --- | --- |
| `advertise=yes` | `/ipv6/address` | Advertise this prefix for SLAAC; on by default for a `/64`. [[4]] |
| `ra-interval`, `ra-lifetime` | `/ipv6/nd` | How often to advertise; lifetime 0 means "not a default router". [[5]] |
| `advertise-dns` | `/ipv6/nd` | `yes` sends the IPv6 addresses of DNS servers, for example those in `dns`. `self` sends the link-local address of the router, so the hosts ask the router. [[7d]] |
| `managed-address-configuration`, `other-configuration` | `/ipv6/nd` | Tell hosts to use DHCPv6 for addresses or other settings. [[5]] |

### How it connects

```text
Builds on   P.01 IPv6 Addressing · B.03 Ethernet, MAC Addresses, and ARP
This topic  P.02 Neighbor Discovery and SLAAC
Leads to    P.03 DHCPv6 Prefix Delegation
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, default configuration |
| Prefix | ULA `fd00:88::/64` (works without ISP IPv6) |
| Client | Laptop on ether2 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    R["hAP lite<br/>fd00:88::/64, router advertisements"] ---|"ether2"| PC["Laptop<br/>SLAAC address"]
```

> [!NOTE]
> A ULA prefix gives working IPv6 inside the LAN without internet IPv6. P.03 adds a global prefix from the ISP.
>
> `fd00:88::/64` is easy to read, but use it only in the lab. In a real network, the 40 bits after `fd` must be random, so that two networks can be joined later without a conflict. [[11]] This command makes ten random hexadecimal digits [[12]]: `:put [:rndstr from="0123456789abcdef" length=10]`. The result `3f9c01a2b7`, for example, gives the prefix `fd3f:9c01:a2b7::/48`.

## 💻 Method A — CLI

### Step 1 — Look at link-local addresses

```routeros
/ipv6/address/print
```

CLI reference: [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address)

### Step 2 — Add a LAN prefix

```routeros
/ipv6/address/add address=fd00:88::1/64 interface=bridge advertise=yes
```

For a `/64`, `advertise=yes` is the default. It is written out here because the whole lesson depends on it. [[4]]

Check what the router now advertises:

```routeros
/ipv6/nd/prefix/print
```

| Parameter | What it does here |
| --- | --- |
| `interface=bridge` | The interface that gets the address. |

Full argument list: [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address) · [`/ipv6/nd/prefix`](https://manual.mikrotik.com/docs/cli-reference/ipv6/nd/prefix/#ipv6-nd-prefix)

Because of `advertise=yes`, the list has a dynamic entry for `fd00:88::/64` with `autonomous=yes`, a valid lifetime of 30 days (`4w2d`), and a preferred lifetime of 7 days (`1w`). [[7e]]

### Step 3 — Advertise DNS

```routeros
/ipv6/nd/print
/ipv6/nd/set [find interface=all] dns="" advertise-dns=self
```

CLI reference: [`/ipv6/nd`](https://manual.mikrotik.com/docs/cli-reference/ipv6/nd/#ipv6-nd)

An advertisement can carry only IPv6 addresses of DNS servers. [[8]] The router in this lab knows only the IPv4 servers of your upstream network, so `yes` alone would send nothing useful. With `self`, the router answers the queries. That needs `allow-remote-requests=yes` in `/ip/dns`, which the default configuration sets. [[7d]] [[9]]

### Step 4 — Laptop

```powershell
ipconfig
ping fd00:88::1
nslookup mikrotik.com fd00:88::1
```

The laptop shows a `fd00:88::` address it built itself, and the router's link-local address as the IPv6 default gateway. It can show a second, temporary address, which it uses for privacy. [[10]] `nslookup` asks the router for a name over IPv6.

### Step 5 — The neighbour table

```routeros
/ipv6/neighbor/print
```

CLI reference: [`/ipv6/neighbor`](https://manual.mikrotik.com/docs/cli-reference/ipv6/neighbor/#ipv6-neighbor)

`/ipv6/neighbor` lists the nodes discovered by IPv6 Neighbor Discovery, with their address, MAC address, and interface. [[6]] The laptop appears with its link-local and ULA addresses.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Laptop IPv6 | `fd00:88::…` from SLAAC [[3f]] |
| Laptop gateway | Router `fe80::` address |
| Ping `fd00:88::1` | Replies |

## 🔄 Reset Before Method B

```routeros
/ipv6/address/remove [find address="fd00:88::1/64"]
/ipv6/nd/set [find interface=all] dns="" advertise-dns=no
```

CLI reference: [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address) · [`/ipv6/nd`](https://manual.mikrotik.com/docs/cli-reference/ipv6/nd/#ipv6-nd)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Address

**IPv6 → Addresses → +**: `fd00:88::1/64`, Interface `bridge`, Advertise ticked.

### Step 2 — ND

**IPv6 → ND → all**: leave DNS empty and set Advertise DNS to `self`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Laptop gets no IPv6 | `advertise=no`, or prefix not `/64` | SLAAC needs an advertised `/64`. [[3f]] |
| Prefix missing in `/ipv6/nd/prefix/print` | The address has `advertise=no` | `/ipv6/address/set [find address="fd00:88::1/64"] advertise=yes`. [[7e]] |
| Address but no gateway | `ra-lifetime=0` | Router not advertised as default. [[5]] |
| Address shows "duplicate" | DAD found a conflict [[3g]] | Change the address. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The lab uses a ULA prefix, which works without IPv6 from the ISP but does not reach the IPv6 internet.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| RS / RA / NS / NA | ND messages [[1a]] |
| SLAAC | Prefix from RA + own interface ID [[3a]] |
| DAD | Check uniqueness first [[3d]] |
| `advertise=yes` | Offer the prefix [[4]] |
| `advertise-dns=self` | The router announces itself as DNS server [[7d]] |

## 💡 Key Takeaways

- IPv6 clients configure themselves from router advertisements.
- The default gateway in IPv6 is the router's link-local address.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The router has no DHCPv6 server. How does the laptop get an address?</b></summary>

It takes the prefix from the Router Advertisement and adds an interface identifier. [[3a]]

</details>

<details>
<summary><b>2. You set the flag `managed-address-configuration` but have no DHCPv6 server. What happens?</b></summary>

Hosts ask for an address by DHCPv6 and get no answer. They still use SLAAC if the prefix has the A flag. [[7b]]

</details>

<details>
<summary><b>3. The laptop has an `fd00:88::` address but no gateway. Which setting do you check?</b></summary>

`ra-lifetime`. With 0, the router says that it is not a default router. [[5]]

</details>

<details>
<summary><b>4. Why does IPv6 need no broadcast to find a MAC address?</b></summary>

The Neighbor Solicitation goes to a multicast group that only nodes with the same last 24 address bits have joined. [[1c]] [[14]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 4861 — Neighbor Discovery for IP version 6](https://www.rfc-editor.org/rfc/rfc4861.html): [[1a]] §3 Protocol Overview · [[1b]] §3.1 Comparison with IPv4 · [[1c]] §7.2.2 Sending Neighbor Solicitations · [[1d]] §7.3 Neighbor Unreachability Detection
2. [RFC 8415 — Dynamic Host Configuration Protocol for IPv6, §3](https://www.rfc-editor.org/rfc/rfc8415.html): [[2]] §3 Background
3. [RFC 4862 — IPv6 Stateless Address Autoconfiguration](https://www.rfc-editor.org/rfc/rfc4862.html): [[3a]] §1 Introduction · [[3b]] §5.5.1 Soliciting Router Advertisements · [[3c]] §5.3 Creation of Link-Local Addresses · [[3d]] §5.4 Duplicate Address Detection · [[3e]] §5.5.2 Absence of Router Advertisements · [[3f]] §5.5.3 Router Advertisement Processing · [[3g]] §5.4.5 When Duplicate Address Detection Fails
4. [RouterOS CLI Reference — ipv6/address](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/): [[4]] ipv6/address
5. [RouterOS CLI Reference — ipv6/nd](https://manual.mikrotik.com/docs/cli-reference/ipv6/nd/): [[5]] ipv6/nd
6. [RouterOS CLI Reference — ipv6/neighbor](https://manual.mikrotik.com/docs/cli-reference/ipv6/neighbor/): [[6]] ipv6/neighbor
7. [RouterOS Manual — IPv6 Neighbor Discovery](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/): [[7a]] Neighbor discovery · [[7b]] Stateless address autoconfiguration · [[7c]] Address states · [[7d]] Advertising DNS servers · [[7e]] Stateless autoconfiguration example
8. [RFC 8106 — IPv6 Router Advertisement Options for DNS Configuration](https://www.rfc-editor.org/rfc/rfc8106.html): [[8]] §5.1 Recursive DNS Server Option
9. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[9]] allow-remote-requests=yes
10. [RFC 8981 — Temporary Address Extensions for SLAAC](https://www.rfc-editor.org/rfc/rfc8981.html): [[10]] §1.2 Problem Statement
11. [RFC 4193 — Unique Local IPv6 Unicast Addresses](https://www.rfc-editor.org/rfc/rfc4193.html): [[11]] §3.2.1 Locally Assigned Global IDs
12. [RouterOS Manual — Scripting](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[12]] Global commands
13. [RouterOS Manual — DHCPv6 Client](https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-client/)
14. [RouterOS Manual — IPv6 Addresses](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/): [[14]] Multicast Address

[1a]: https://www.rfc-editor.org/rfc/rfc4861.html#section-3 "Neighbor Discovery for IP version 6 › §3 Protocol Overview"
[1b]: https://www.rfc-editor.org/rfc/rfc4861.html#section-3.1 "Neighbor Discovery for IP version 6 › §3.1 Comparison with IPv4"
[1c]: https://www.rfc-editor.org/rfc/rfc4861.html#section-7.2.2 "Neighbor Discovery for IP version 6 › §7.2.2 Sending Neighbor Solicitations"
[1d]: https://www.rfc-editor.org/rfc/rfc4861.html#section-7.3 "Neighbor Discovery for IP version 6 › §7.3 Neighbor Unreachability Detection"
[2]: https://www.rfc-editor.org/rfc/rfc8415.html#section-3 "Dynamic Host Configuration Protocol for IPv6, §3 › §3 Background"
[3a]: https://www.rfc-editor.org/rfc/rfc4862.html#section-1 "IPv6 Stateless Address Autoconfiguration › §1 Introduction"
[3b]: https://www.rfc-editor.org/rfc/rfc4862.html#section-5.5.1 "IPv6 Stateless Address Autoconfiguration › §5.5.1 Soliciting Router Advertisements"
[3c]: https://www.rfc-editor.org/rfc/rfc4862.html#section-5.3 "IPv6 Stateless Address Autoconfiguration › §5.3 Creation of Link-Local Addresses"
[3d]: https://www.rfc-editor.org/rfc/rfc4862.html#section-5.4 "IPv6 Stateless Address Autoconfiguration › §5.4 Duplicate Address Detection"
[3e]: https://www.rfc-editor.org/rfc/rfc4862.html#section-5.5.2 "IPv6 Stateless Address Autoconfiguration › §5.5.2 Absence of Router Advertisements"
[3f]: https://www.rfc-editor.org/rfc/rfc4862.html#section-5.5.3 "IPv6 Stateless Address Autoconfiguration › §5.5.3 Router Advertisement Processing"
[3g]: https://www.rfc-editor.org/rfc/rfc4862.html#section-5.4.5 "IPv6 Stateless Address Autoconfiguration › §5.4.5 When Duplicate Address Detection Fails"
[4]: https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address "ipv6/address › ipv6/address"
[5]: https://manual.mikrotik.com/docs/cli-reference/ipv6/nd/#ipv6-nd "ipv6/nd › ipv6/nd"
[6]: https://manual.mikrotik.com/docs/cli-reference/ipv6/neighbor/#ipv6-neighbor "ipv6/neighbor › ipv6/neighbor"
[7a]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/#neighbor-discovery "IPv6 Neighbor Discovery › Neighbor discovery"
[7b]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/#stateless-address-autoconfiguration "IPv6 Neighbor Discovery › Stateless address autoconfiguration"
[7c]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/#address-states "IPv6 Neighbor Discovery › Address states"
[7d]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/#advertising-dns-servers "IPv6 Neighbor Discovery › Advertising DNS servers"
[7e]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/#stateless-autoconfiguration-example "IPv6 Neighbor Discovery › Stateless autoconfiguration example"
[8]: https://www.rfc-editor.org/rfc/rfc8106.html#section-5.1 "IPv6 Router Advertisement Options for DNS Configuration › §5.1 Recursive DNS Server Option"
[9]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=allow-remote-requests%3Dyes "default configuration script, router mode › allow-remote-requests=yes"
[10]: https://www.rfc-editor.org/rfc/rfc8981.html#section-1.2 "Temporary Address Extensions for SLAAC › §1.2 Problem Statement"
[11]: https://www.rfc-editor.org/rfc/rfc4193.html#section-3.2.1 "Unique Local IPv6 Unicast Addresses › §3.2.1 Locally Assigned Global IDs"
[12]: https://manual.mikrotik.com/docs/developer-guides/scripting/#global-commands "Scripting › Global commands"
[13]: https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-client/ "DHCPv6 Client › top of the page"
[14]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#multicast-address "IPv6 Addresses › Multicast Address"

---

**Previous:** [P.01 — IPv6 Addressing](../01-ipv6-addressing/README.md) · **Next:** [P.03 — DHCPv6 Prefix Delegation](../03-dhcpv6-prefix-delegation/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
