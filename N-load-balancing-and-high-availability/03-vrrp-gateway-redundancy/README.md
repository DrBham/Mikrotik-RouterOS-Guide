<div align="center">

# VRRP Gateway Redundancy

*Chapter N — Load Balancing & High Availability | Topic N.03*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

</div>

## 📝 Overview

Clients have one default gateway. If that router fails, the LAN is offline even when a second router is ready. The Virtual Router Redundancy Protocol (VRRP) lets two routers share one virtual gateway address, so the backup takes over automatically.

## 🎯 Why This Matters

N.01 and N.02 made the internet link redundant. VRRP makes the router itself redundant, which matters for any network that cannot afford an outage while a router is replaced or rebooted.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.07 — Gateway and Default Route](../../B-network-fundamentals/07-gateway-and-default-route/README.md) | The default gateway. |
| [B.03 — Ethernet, MAC Addresses, and ARP](../../B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | Virtual MAC addresses. |

## 📚 Theory

### How VRRP works

RouterOS supports VRRPv2 (RFC 3768) and VRRPv3 (RFC 5798, IPv4 and IPv6). [[1a]] Routers in one group send advertisements to `224.0.0.18` (IP protocol 112). [[1b]] The group shares a virtual MAC, `00:00:5E:00:01:<VRID>` for IPv4. [[1c]]

| Setting | Default [[1d]] |
| --- | --- |
| `vrid` | 1 |
| `priority` | 100 (1–254) |
| `interval` | 1 s |
| `preemption-mode` | `yes`: a router with a higher priority takes over when it returns [[1e]] |

The router with the highest priority becomes master; on a tie, the one with the higher primary IP wins. [[1e]]

### How long does the takeover take?

| What happens to the master | The backup takes over |
| --- | --- |
| You disable its VRRP interface | At once. The master says goodbye with priority 0 [[2a]] |
| Power or cable fails | After three advertisement intervals plus a small extra time that depends on the priority [[1f]]: a little more than 3 seconds with the default interval of 1 s |

The LAN devices notice nothing. The virtual MAC address stays the same, so their ARP entry is still correct. [[2a]]

### Addresses

Each router needs a real address on the parent interface; without it, VRRP reports "No IPv4 address!". [[1d]] The virtual address goes on the VRRP interface, as a `/32` if it is in the same subnet as another interface. [[1d]] The manual's example: [[1d]]

```routeros
/interface/vrrp add name=vrrp1 interface=ether5
/ip/address add address=192.168.1.2/24 interface=ether5
/ip/address add address=192.168.1.1/32 interface=vrrp1
```

| Parameter | What it does here |
| --- | --- |
| `name=vrrp1` | Name of the VRRP interface; the shared address goes on it. |

Full argument list: [`/interface/vrrp`](https://manual.mikrotik.com/docs/cli-reference/interface/vrrp/#interface-vrrp) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

### Use both routers

With one group, the backup only waits. Two groups share the work [[2b]]:

| Group | Virtual address | Master | Backup |
| --- | --- | --- | --- |
| VRID 49 | `192.168.1.253` | R1 | R2 |
| VRID 77 | `192.168.1.254` | R2 | R1 |

Half of the LAN devices use the first address as gateway, the other half the second. If one router fails, the other one takes both addresses.

### Routers that also do NAT

Then the LAN side and the internet side must change together. If one router is master for the LAN and the other for the internet, NAT fails. Put both VRRP interfaces into one group with `group-authority`, and use the LAN interface as the authority. [[1g]]

### Connection tracking sync

`sync-connection-tracking=yes` copies connection state to the backup so NAT sessions survive a failover; it uses UDP 8275. [[1h]]

### How it connects

```text
Builds on   B.07 Gateway and Default Route · B.03 Ethernet, MAC Addresses, and ARP
This topic  N.03 VRRP Gateway Redundancy
Leads to    N.04 Netwatch
```

## 🧪 Lab Environment

```text
          ┌── R1 ether5 192.168.1.2  (priority 200) ──┐
LAN ──────┤        virtual 192.168.1.1                 ├── upstream
          └── R2 ether5 192.168.1.3  (priority 100) ──┘
```

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3 |
| Client | VPCS: `ip 192.168.1.100/24 192.168.1.1` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs and one VPCS. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ❌ No | The lab needs two routers. |

## 💻 Method A — CLI

### Step 1 — Real addresses

R1: `/ip/address add address=192.168.1.2/24 interface=ether5`
R2: `/ip/address add address=192.168.1.3/24 interface=ether5`

Source: [[1d]]

### Step 2 — VRRP interfaces

R1:

```routeros
/interface/vrrp add name=vrrp1 interface=ether5 priority=200
/ip/address add address=192.168.1.1/32 interface=vrrp1
```

R2:

```routeros
/interface/vrrp add name=vrrp1 interface=ether5
/ip/address add address=192.168.1.1/32 interface=vrrp1
```

CLI reference: [`/interface/vrrp`](https://manual.mikrotik.com/docs/cli-reference/interface/vrrp/#interface-vrrp) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · Source: [[1d]]

### Step 3 — Check roles

```routeros
/interface/vrrp print
```

CLI reference: [`/interface/vrrp`](https://manual.mikrotik.com/docs/cli-reference/interface/vrrp/#interface-vrrp) · Source: [[1d]]

R1 is master, R2 backup.

### Step 4 — Fail over

Run a continuous ping from the client to `192.168.1.1`, then test both cases:

1. On R1, run `/interface/vrrp/disable vrrp1`. R2 takes over at once. Enable it again: R1 takes the role back. [[2a]]
2. Stop R1 in GNS3, as in a power failure. Count the lost pings and compare them with the time in the theory section. [[1f]]

### In a real network

- Set the virtual address as the gateway in the DHCP server, not the real address of a router. [[1d]]
- Allow IP protocol 112 between the routers in the input chain of both. [[1i]]
- Use the same RouterOS version on both. [[1a]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Normal | R1 master |
| R1 down | R2 master; gateway keeps answering |
| R1 back | R1 master again [[1e]] |

## 🔄 Reset Before Method B

On both routers. The real addresses on `ether5` stay.

```routeros
/ip/address/remove [find interface=vrrp1]
/interface/vrrp/remove vrrp1
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/vrrp`](https://manual.mikrotik.com/docs/cli-reference/interface/vrrp/#interface-vrrp)

## 🪟 Method B — WinBox (GUI)

### Step 1 — VRRP interface

**Interfaces → + → VRRP**: Interface `ether5`, VRID `1`, Priority (200 on R1).

### Step 2 — Virtual address

**IP → Addresses → +**: `192.168.1.1/32` on `vrrp1`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| "No IPv4 address!" | No real address on the parent | Step 1. [[1j]] |
| R1 is back, but R2 stays master | `preemption-mode=no` on R2 | Set the same value on both routers. [[1e]] |
| Both routers master | Advertisements not seen (filtered or different VRID) | Allow protocol 112; match VRID. [[1i]] |
| Traffic to the virtual address dropped | `rp-filter=strict` | Use `loose`. [[1d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- Each router needs its own real address on the parent interface for VRRP to work.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/vrrp add interface=` | VRRP group member [[1d]] |
| Virtual address on vrrp interface | Shared gateway [[1d]] |
| Highest priority = master | Default 100 [[1e]] |
| `sync-connection-tracking` | Keep sessions on failover [[1h]] |

## 💡 Key Takeaways

- VRRP makes the gateway address survive a router failure.
- Each router still needs its own real address.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Both routers show the flag `M`. What do you compare?</b></summary>

VRID, virtual address, interval, and version on both, and whether a firewall drops IP protocol 112. [[1i]]

</details>

<details>
<summary><b>2. Which MAC address does a PC have for the gateway with VRID 1, and what is it after a failover?</b></summary>

`00:00:5E:00:01:01`, before and after. The last part is the VRID in hexadecimal. [[1c]]

</details>

<details>
<summary><b>3. You set the virtual address with `/24` instead of `/32`. What goes wrong?</b></summary>

The master gets a second connected route to the same network, and its own traffic alternates between the two interfaces. [[1d]]

</details>

<details>
<summary><b>4. Can you give R1 the priority 255?</b></summary>

No. RouterOS accepts 1 to 254. [[1e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — VRRP](https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/): [[1a]] top of the page · [[1b]] How VRRP works · [[1c]] Virtual MAC address · [[1d]] IPv4 · [[1e]] Master election and preemption · [[1f]] Router states · [[1g]] Group authority · [[1h]] Connection tracking synchronization · [[1i]] All routers are master · [[1j]] The VRRP interface is invalid
2. [RouterOS Manual — VRRP Configuration Examples](https://manual.mikrotik.com/docs/high-availability-solutions/user-guides/vrrp-configuration-examples/): [[2a]] Check the result · [[2b]] Load sharing

[1a]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/ "VRRP › top of the page"
[1b]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#how-vrrp-works "VRRP › How VRRP works"
[1c]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#virtual-mac-address "VRRP › Virtual MAC address"
[1d]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#ipv4 "VRRP › IPv4"
[1e]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#master-election-and-preemption "VRRP › Master election and preemption"
[1f]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#router-states "VRRP › Router states"
[1g]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#group-authority "VRRP › Group authority"
[1h]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#connection-tracking-synchronization "VRRP › Connection tracking synchronization"
[1i]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#all-routers-are-master "VRRP › All routers are master"
[1j]: https://manual.mikrotik.com/docs/high-availability-solutions/vrrp/#the-vrrp-interface-is-invalid "VRRP › The VRRP interface is invalid"
[2a]: https://manual.mikrotik.com/docs/high-availability-solutions/user-guides/vrrp-configuration-examples/#check-the-result "VRRP Configuration Examples › Check the result"
[2b]: https://manual.mikrotik.com/docs/high-availability-solutions/user-guides/vrrp-configuration-examples/#load-sharing "VRRP Configuration Examples › Load sharing"

---

**Previous:** [N.02 — PCC Load Balancing](../02-pcc-load-balancing/README.md) · **Next:** [N.04 — Netwatch](../04-netwatch/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
