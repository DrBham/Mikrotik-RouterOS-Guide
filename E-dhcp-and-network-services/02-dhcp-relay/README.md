<div align="center">

# DHCP Relay

*Chapter E — DHCP & Network Services | Topic E.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCTCE › Module 5 DHCP Client, Relay, Server](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — DHCP relay configuration

</div>

## 📝 Overview

A DHCP DISCOVER is a broadcast, and routers do not forward broadcasts (B.04). A DHCP relay solves this: it listens on a LAN, forwards client requests to a DHCP server on another network, and passes the answers back. This topic builds a central DHCP server with a relay in front of it.

## 🎯 Why This Matters

Larger networks keep one DHCP server for many subnets or branches instead of one server per router. The relay is what makes that possible, and it is the same idea behind DHCP in many enterprise and ISP networks.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | Broadcast DISCOVER. |
| [E.01 — DHCP Static Leases and Options](../01-dhcp-static-leases-and-options/README.md) | DHCP server parts. |

## 📚 Theory

### How the relay works

The relay forwards requests to every DHCP server in its list and writes its own `local-address` into the request (the `giaddr` field). [[1a]] The server uses that address to know which network the client is on, and it must be configured with `relay=` set to that address. [[1a]] New relays are created disabled, so add `disabled=no`. [[1a]]

### The manual's example

Relay router, two LANs, one central server `192.168.0.1` [[1b]]:

```routeros
/ip/dhcp-relay/add name=Local1-Relay interface=Local1 dhcp-server=192.168.0.1 local-address=192.168.1.1 disabled=no
/ip/dhcp-relay/add name=Local2-Relay interface=Local2 dhcp-server=192.168.0.1 local-address=192.168.2.1 disabled=no
```

Server side, one pool per relayed network [[1c]]:

```routeros
/ip/pool/add name=Local1-Pool ranges=192.168.1.11-192.168.1.100
/ip/dhcp-server/add interface=To-DHCP-Relay relay=192.168.1.1 address-pool=Local1-Pool name=DHCP-1
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the relay. |
| `interface` | The interface where the relay listens for client requests. |
| `name=Local1-Pool` | Name of the address pool. |
| `ranges=192.168.1.11-192.168.1.100` | First and last address the pool can hand out. |
| `interface=To-DHCP-Relay` | The interface the server listens on; it must have an IP address. |
| `address-pool=Local1-Pool` | The pool that clients get their addresses from. |
| `name=DHCP-1` | Name of the DHCP server. |

Full argument list: [`/ip/dhcp-relay`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-relay/#ip-dhcp-relay) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server)

The relay can also add option 82 (relay information) with `add-relay-info=yes`. [[1d]]

### How it connects

```text
Client ── broadcast ──► Relay ── unicast ──► Central DHCP server
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Relay | A CHR or the hAP lite, LAN `192.168.1.1/24` on ether3 (laptop) |
| Server | A second CHR, `192.168.0.1/24` on `ether1` |
| Link | Relay `ether4` `192.168.0.2/24` ↔ server `ether1` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. One is the relay and takes the place of the hAP lite, the other one is the server. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as the relay. The server is always a CHR, and it needs a cable to the hAP lite. |

**Topology**

```mermaid
flowchart LR
    PC["Laptop<br/>DHCP client"] ---|"ether3<br/>192.168.1.1/24"| R["Relay"]
    R ---|"ether4 192.168.0.2/24"| S["DHCP server<br/>192.168.0.1/24"]
```

## 💻 Method A — CLI

### Step 1 — Addresses

On the relay. If `ether3` and `ether4` are in a bridge, remove them first, as in B.11:

```routeros
/ip/address/add address=192.168.1.1/24 interface=ether3
/ip/address/add address=192.168.0.2/24 interface=ether4
/interface/list/member/add list=LAN interface=ether3
/interface/list/member/add list=LAN interface=ether4
```

The two list entries are needed with the default firewall: it drops everything to the router that does not come from the `LAN` list [[3]], and only the bridge is in that list. Without them the laptop gets no DNS answers from `192.168.1.1`.

On the server:

```routeros
/ip/address/add address=192.168.0.1/24 interface=ether1
/ip/route/add dst-address=192.168.1.0/24 gateway=192.168.0.2
```

| Parameter | What it does here |
| --- | --- |
| `interface` | The interface that gets the address. |
| `list=LAN` | The list that the interface joins. |
| `interface` | The interface that joins the list. |
| `dst-address=192.168.1.0/24` | The network this route leads to; `0.0.0.0/0` is the default route. |
| `gateway=192.168.0.2` | The next hop, or the tunnel interface, that the packets go to. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

The route is only for your own tests, such as a ping from the server to the laptop. The DHCP server does not need it. [[1c]]

### Step 2 — The DHCP server

```routeros
/ip/pool/add name=Local1-Pool ranges=192.168.1.11-192.168.1.100
/ip/dhcp-server/network/add address=192.168.1.0/24 gateway=192.168.1.1 dns-server=192.168.1.1
/ip/dhcp-server/add interface=ether1 relay=192.168.1.1 address-pool=Local1-Pool name=DHCP-1
```

| Parameter | What it does here |
| --- | --- |
| `gateway=192.168.1.1` | Default gateway sent to clients (DHCP option 3). |
| `dns-server=192.168.1.1` | DNS server sent to clients (DHCP option 6). |
| `interface=ether1` | The interface the server listens on; it must have an IP address. |

Full argument list: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · Source: [[1c]][[2]]

### Step 3 — The relay

```routeros
/ip/dhcp-relay/add name=Local1-Relay interface=ether3 dhcp-server=192.168.0.1 local-address=192.168.1.1 disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `interface=ether3` | The interface where the relay listens for client requests. |

Full argument list: [`/ip/dhcp-relay`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-relay/#ip-dhcp-relay) · Source: [[1b]]

### Step 4 — Test

Renew the laptop on `ether3`.

On the relay, watch the requests and replies pass [[1b]]:

```routeros
/ip/dhcp-relay/monitor [find] once
```

On the server, look at the lease:

```routeros
/ip/dhcp-server/lease/print
```

CLI reference: [`/ip/dhcp-relay/monitor`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-relay/monitor/#ip-dhcp-relay-monitor) · [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Laptop address | From `192.168.1.11–100` |
| Lease shown on | The server, not the relay |

## 🔄 Reset Before Method B

Remove the relay and the server:

```routeros
/ip/dhcp-relay/remove Local1-Relay
```

```routeros
/ip/dhcp-server/remove DHCP-1
```

CLI reference: [`/ip/dhcp-relay`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-relay/#ip-dhcp-relay) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server)

## 🪟 Method B — WinBox (GUI)

### Step 1 — The server

**IP → DHCP Server → +**: Interface `ether1`, Relay `192.168.1.1`, Address Pool `Local1-Pool`.

### Step 2 — The relay

**IP → DHCP Relay → +**: Interface `ether3`, DHCP Server `192.168.0.1`, Local Address `192.168.1.1`, enabled.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No address on the laptop | Relay still disabled | `disabled=no`. [[1b]] |
| Server ignores relayed requests | `relay=` missing or wrong on the server | Must equal the relay's `local-address`. [[1c]] |
| The lease on the server stays `offered` | The reply does not reach the relay | Check `/ip/dhcp-relay/monitor` and the firewall of the relay. A route is not the reason: the server sends its replies back to the router the request came from. [[1c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/dhcp-relay/add … dhcp-server= local-address=` | Forward DHCP to another network [[1b]] |
| `relay=` on the server | Match relayed requests [[1c]] |
| `giaddr` | Relay address written into the request [[1a]] |

## 💡 Key Takeaways

- A relay turns a local broadcast into a routed unicast to a central server.
- The server matches the relay by its `local-address`.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why can a DHCP server not serve another network without a relay?</b></summary>

The client asks with a broadcast, and routers do not forward broadcasts. The relay turns the request into a message to the server. [[1a]]

</details>

<details>
<summary><b>2. One server has pools for two relayed networks. How does it choose the pool?</b></summary>

By the relay address in `giaddr`: each server entry answers only the requests from the relay in its `relay` property. [[1c]]

</details>

<details>
<summary><b>3. The relay counters show requests but no replies. Which side do you check?</b></summary>

The server side: its `relay=` value, its pool, and the link between relay and server.

</details>

<details>
<summary><b>4. A relay was added, but nothing is forwarded. What is the first thing to look at?</b></summary>

Whether it is enabled. New relays are created disabled. [[1b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — DHCP Relay](https://manual.mikrotik.com/docs/network-management/dhcp/relay/): [[1a]] DHCPv4 Relay · [[1b]] DHCP relay setup · [[1c]] DHCP server setup · [[1d]] Relay agent information (option 82)
2. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[2]] Manual configuration
3. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[3]] defconf: drop all not coming from LAN

[1a]: https://manual.mikrotik.com/docs/network-management/dhcp/relay/#dhcpv4-relay "DHCP Relay › DHCPv4 Relay"
[1b]: https://manual.mikrotik.com/docs/network-management/dhcp/relay/#dhcp-relay-setup "DHCP Relay › DHCP relay setup"
[1c]: https://manual.mikrotik.com/docs/network-management/dhcp/relay/#dhcp-server-setup "DHCP Relay › DHCP server setup"
[1d]: https://manual.mikrotik.com/docs/network-management/dhcp/relay/#relay-agent-information-option-82 "DHCP Relay › Relay agent information (option 82)"
[2]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#manual-configuration "DHCP Server › Manual configuration"
[3]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20drop%20all%20not%20coming%20from%20LAN "default configuration script, router mode › defconf: drop all not coming from LAN"

---

**Previous:** [E.01 — DHCP Static Leases and Options](../01-dhcp-static-leases-and-options/README.md) · **Next:** [E.03 — DNS Static Entries and Forwarding](../03-dns-static-entries-and-forwarding/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
