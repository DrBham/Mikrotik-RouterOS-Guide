<div align="center">

# LAN Bridge, IP, and DHCP Server

*Chapter C — Basic Internet Connectivity | Topic C.05*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 2 Bridging](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — creating a bridge, adding ports and an address · [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DHCP server setup, IP pool

</div>

## 📝 Overview

The router is online (C.02–C.04). Now the LAN side: join ether2–ether4 in a bridge, give the bridge the LAN address, run a DHCP server so clients configure themselves, and let the router answer their DNS queries.

## 🎯 Why This Matters

This is the half of the default configuration that every client depends on. Without it, a laptop plugged into the router gets `169.254.x.x` (B.06) and cannot even reach the router by IP.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.02 — WAN via DHCP Client](../02-wan-dhcp-client/README.md) | A working WAN and the `LAN` list. |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | Bridges. |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | Pool, options, leases. |

## 📚 Theory

### The bridge

To combine several ports into one network, RouterOS creates a bridge interface and adds the ports to it. [[1a]] The bridge learns which MAC address is behind which port (B.03). [[1b]] The LAN address goes on the bridge, as the manual's DHCP example does with `interface=bridge1`. [[2a]]

### The DHCP server's three parts

| Part | Holds | Command menu [[2a]] |
| --- | --- | --- |
| Pool | The range of addresses to lease | `/ip/pool` |
| Network | Gateway and DNS server sent to clients (options 3 and 6) | `/ip/dhcp-server/network` |
| Server | Which interface it answers on, and which pool it uses | `/ip/dhcp-server` |

The `setup` command builds all three at once, but needs the IP address on the interface first. [[2b]] The pool must not contain the router's own address. [[2a]] On a bridge, the server needs at least one real port that receives packets. [[2c]]

### DNS for the LAN

Clients will be told to use `192.168.88.1` as their DNS server. For the router to answer them, `allow-remote-requests=yes` must be set; it makes the router answer on port 53 on all its addresses. [[3a]] That is why C.06/Chapter H must block DNS from the WAN. [[3a]]

### Marking the LAN

The bridge joins the `LAN` interface list. Adding a bridge to a list is not the same as adding its ports. [[4]]

### How it connects

```text
Builds on   C.02 WAN via DHCP Client · B.03 Ethernet, MAC Addresses, and ARP · B.09 DHCP Concepts
This topic  C.05 LAN Bridge, IP, and DHCP Server
Leads to    C.06 NAT Masquerade · D.02 Bridge Ports and Host Table · E.01 DHCP Static Leases and Options · F.04 Virtual AP Guest Network · J.02 VLAN Interfaces on a Router
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | C.02 finished (WAN online, `WAN`/`LAN` lists) |
| Laptop | ether2, WinBox by MAC, Ethernet set to automatic (DHCP) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Leave out the ports that your virtual machine does not have. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"WAN (C.02)"| R["hAP lite"]
    R ---|"bridge-lan ether2-ether4<br/>192.168.88.1/24, DHCP server"| PC["Laptop<br/>DHCP client"]
```

> [!WARNING]
> Adding ether2 to the bridge can interrupt the MAC WinBox session for a moment. Reconnect from Neighbors if it drops.

## 💻 Method A — CLI

### Step 1 — Create the bridge and add ports

```routeros
/interface/bridge/add name=bridge-lan
/interface/bridge/port/add bridge=bridge-lan interface=ether2
/interface/bridge/port/add bridge=bridge-lan interface=ether3
/interface/bridge/port/add bridge=bridge-lan interface=ether4
/interface/bridge/port/print
```

| Parameter | What it does here |
| --- | --- |
| `name=bridge-lan` | Name of the new bridge interface. |

Full argument list: [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · Source: [[1c]]

### Step 2 — Add the LAN address and list membership

```routeros
/ip/address/add address=192.168.88.1/24 interface=bridge-lan
/interface/list/member/add list=LAN interface=bridge-lan
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · Source: [[2a]][[6]]

### Step 3 — Create the DHCP server

The manual's manual-build commands, adapted to this lab's names and pool: [[2a]]

```routeros
/ip/pool/add name=pool-lan ranges=192.168.88.10-192.168.88.254
/ip/dhcp-server/network/add address=192.168.88.0/24 gateway=192.168.88.1 dns-server=192.168.88.1
/ip/dhcp-server/add address-pool=pool-lan interface=bridge-lan name=dhcp-lan
```

| Parameter | What it does here |
| --- | --- |
| `name=pool-lan` | Name of the address pool. |
| `ranges=192.168.88.10-192.168.88.254` | First and last address the pool can hand out. |
| `gateway=192.168.88.1` | Default gateway sent to clients (DHCP option 3). |
| `dns-server=192.168.88.1` | DNS server sent to clients (DHCP option 6). |
| `address-pool=pool-lan` | The pool that clients get their addresses from. |
| `name=dhcp-lan` | Name of the DHCP server. |

Full argument list: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server)

Alternatively, run `/ip/dhcp-server/setup` and answer its prompts. [[2b]]

### Step 4 — Let the router answer DNS for the LAN

```routeros
/ip/dns/set allow-remote-requests=yes
```

CLI reference: [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns) · Source: [[3a]]

### Step 5 — Test from the laptop

```powershell
ipconfig /renew
ipconfig
ping 192.168.88.1
nslookup mikrotik.com 192.168.88.1
```

And on the router:

```routeros
/ip/dhcp-server/lease/print
```

CLI reference: [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease) · Source: [[2a]]

The laptop should have an address from `.10–.254`, gateway and DNS `192.168.88.1`. It cannot reach the internet yet: NAT comes in C.06.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Laptop IP | `192.168.88.10–254`, gateway `.1` |
| Lease | `bound` in the lease list [[2d]] |
| `nslookup` via 192.168.88.1 | Answer returned [[3b]] |
| `ping 8.8.8.8` from laptop | Fails (no NAT yet) |

## 🔄 Reset Before Method B

Remove what Method A added, keeping the WAN from C.02:

```routeros
/ip/dhcp-server/remove dhcp-lan
/ip/dhcp-server/network/remove [find address=192.168.88.0/24]
/ip/pool/remove pool-lan
/ip/dns/set allow-remote-requests=no
/interface/list/member/remove [find interface=bridge-lan]
/ip/address/remove [find interface=bridge-lan]
/interface/bridge/port/remove [find bridge=bridge-lan]
/interface/bridge/remove bridge-lan
```

CLI reference: [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge)

The ports are removed before the bridge, so no entry points to a bridge that no longer exists. Reconnect by MAC if needed.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Bridge and ports

**Bridge → Bridge → +**: Name `bridge-lan`. **Bridge → Ports → +** three times: ether2, ether3, ether4.

### Step 2 — Address and LAN list

**IP → Addresses → +**: `192.168.88.1/24` on `bridge-lan`. **Interfaces → Interface List → +**: List `LAN`, Interface `bridge-lan`.

### Step 3 — DHCP server

**IP → DHCP Server → DHCP Setup**: interface `bridge-lan`, address space `192.168.88.0/24`, gateway `192.168.88.1`, pool `192.168.88.10-192.168.88.254`, DNS `192.168.88.1`. [[2b]]

### Step 4 — DNS

**IP → DNS**: tick **Allow Remote Requests**. [[3a]]

### Step 5 — Test

Renew the laptop's address and repeat the tests from Method A. Check **IP → DHCP Server → Leases**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Laptop gets `169.254.x.x` | DHCP server not on the bridge, or laptop port not in the bridge | Check `/interface/bridge/port/print` and the server interface. [[2c]] |
| DHCP server shows an error on the bridge | No bridge port receiving packets | Make sure the laptop port is a running bridge member. [[2c]] |
| `nslookup` times out | `allow-remote-requests=no` | Step 4. [[3b]] |
| Address conflict reported | Pool includes a static address | Keep the router and static devices outside the pool. [[2a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The DHCP server on a bridge needs at least one real port that receives packets.

## 🔬 Evidence from My Other Labs

A bridge with a DHCP server was tested with several PCs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 and PC3 on two ports of `bridge-lan` | Leases `192.168.10.100` and `192.168.10.99` | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| PC3 to the gateway and to PC1 | 5 of 5 replies each | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |
| Lease table of the DHCP server | Status `bound`, server `DHCP-LAN` | [MTCNA LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-05%20DHCP%20Server%20%26%20LAN%20Client%20Management/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/bridge/add`, `/port/add` | Join LAN ports [[1c]][[5]] |
| Address on the bridge | LAN gateway `192.168.88.1/24` [[2a]] |
| Pool, network, server | DHCP server parts [[2a]] |
| `allow-remote-requests=yes` | Router answers LAN DNS [[3a]] |
| `LAN` list member | The bridge, not each port [[4]] |

## 💡 Key Takeaways

- The bridge is the LAN; addresses and the DHCP server belong on it.
- The DHCP network entry is where the client's gateway and DNS come from.
- After this topic the LAN works locally; it reaches the internet only after NAT.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why is `192.168.88.1/24` on `bridge-lan` and not on ether2?</b></summary>

ether2 is a bridge port. An address on a port gets the slave flag, and the router adds no route for its network. [[7]]

</details>

<details>
<summary><b>2. Which of the three DHCP objects holds the gateway that clients receive?</b></summary>

The network entry in `/ip/dhcp-server/network`. The server combines it with the pool and an interface. [[2a]]

</details>

<details>
<summary><b>3. The laptop has an address, but `nslookup` times out. Which setting do you check on the router?</b></summary>

`allow-remote-requests`. Without it the router does not answer DNS queries from other devices. [[3a]]

</details>

<details>
<summary><b>4. What does `/ip/dhcp-server/setup` need before you run it?</b></summary>

An IP address on the interface, because it suggests its values from it. [[2b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bridging and Switching](https://manual.mikrotik.com/docs/bridging-and-switching/): [[1a]] Bridge interface setup · [[1b]] Hosts table · [[1c]] Add ports to a bridge
2. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[2a]] Manual configuration · [[2b]] Setup · [[2c]] top of the page · [[2d]] Leases
3. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[3a]] Use the router as the DNS server for your network · [[3b]] Check and troubleshoot
4. [RouterOS CLI Reference — interface/list/member](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/): [[4]] interface/list/member
5. [RouterOS CLI Reference — interface/bridge/port](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/): [[5]] interface/bridge/port
6. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[6]] Build an IPv4 firewall
7. [RouterOS Manual — Networking Fundamentals](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/): [[7]] IP Networking

[1a]: https://manual.mikrotik.com/docs/bridging-and-switching/#bridge-interface-setup "Bridging and Switching › Bridge interface setup"
[1b]: https://manual.mikrotik.com/docs/bridging-and-switching/#hosts-table "Bridging and Switching › Hosts table"
[1c]: https://manual.mikrotik.com/docs/bridging-and-switching/#add-ports-to-a-bridge "Bridging and Switching › Add ports to a bridge"
[2a]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#manual-configuration "DHCP Server › Manual configuration"
[2b]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#setup "DHCP Server › Setup"
[2c]: https://manual.mikrotik.com/docs/network-management/dhcp/server/ "DHCP Server › top of the page"
[2d]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#leases "DHCP Server › Leases"
[3a]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"
[3b]: https://manual.mikrotik.com/docs/network-management/dns/#check-and-troubleshoot "DNS › Check and troubleshoot"
[4]: https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member "interface/list/member › interface/list/member"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port "interface/bridge/port › interface/bridge/port"
[6]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#build-an-ipv4-firewall "Filter › Build an IPv4 firewall"
[7]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/#ip-networking "Networking Fundamentals › IP Networking"

---

**Previous:** [C.04 — WAN via PPPoE Client](../04-wan-pppoe-client/README.md) · **Next:** [C.06 — NAT Masquerade](../06-nat-masquerade/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
