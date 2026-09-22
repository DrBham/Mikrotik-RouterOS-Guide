<div align="center">

# BGP Basics

*Chapter O — Dynamic Routing | Topic O.04*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

BGP is the routing protocol between autonomous systems: ISPs, data centres, and large organisations. This topic introduces its key ideas and builds an eBGP session between two CHRs in different private ASes.

## 🎯 Why This Matters

A network with two ISPs and its own address space, or a small ISP connecting to an upstream, needs BGP. Even without that, understanding BGP explains how the internet chooses paths.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [O.01 — Dynamic Routing and OSPF Concepts](../01-dynamic-routing-and-ospf-concepts/README.md) | Protocol comparison. |

## 📚 Theory

### Autonomous systems

An autonomous system (AS) is a set of routers under one technical administration; its number is the ASN. Public ASNs are assigned by regional registries. [1] BGP is a path-vector protocol between ASes and uses TCP port 179. [1]

### eBGP and iBGP

eBGP connects peers in different ASes; iBGP connects peers in the same AS. [1] eBGP is normally on a directly connected link and fails by default if the peer is several hops away; iBGP is multihop by default and runs over an IGP such as OSPF. [2]

### Loop prevention and route origin

Each route carries an `AS_PATH`; a router discards a route that already contains its own ASN. [1] Routes advertised with `output.network` get origin IGP; routes from `output.redistribute` get origin incomplete. [1]

### RouterOS 7 objects

| Menu | Purpose [1][2] |
| --- | --- |
| `/routing/bgp/instance` | The local AS |
| `/routing/bgp/connection` | A neighbour; `local.role` (`ebgp`, `ibgp`, `ibgp-rr`) is mandatory |
| `/routing/bgp/session` | Live sessions; `E` means established |
| `/routing/bgp/template` | Shared settings |

RouterOS learns the remote AS from the peer's OPEN message rather than from configuration. [2] The manual's example: [2]

```routeros
/routing/bgp/instance add name=myInstance as=65531
/routing/bgp/connection add name=toR2 remote.address=192.168.1.2 instance=myInstance local.role=ebgp
```

> [!WARNING]
> BGP is not supported on SMIPS devices such as the hAP lite. [1] This lab uses CHR.

### How it connects

```text
Builds on   O.01 Dynamic Routing and OSPF Concepts
This topic  O.04 BGP Basics
Leads to    P.01 IPv6 Addressing
```

## 🧪 Lab Environment

```text
AS 65531  R1 192.168.1.1 ──── 192.168.1.2 R2  AS 65532
          LAN 10.1.1.0/24                 LAN 10.2.2.0/24
```

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3, `TODO` version |
| ASNs | Private 65531 and 65532 (from the manual) |

## 💻 Method A — CLI

### Step 1 — Instances and connections

R1:

```routeros
/routing/bgp/instance add name=myInstance as=65531
/routing/bgp/connection add name=toR2 remote.address=192.168.1.2 instance=myInstance local.role=ebgp
```

R2:

```routeros
/routing/bgp/instance add name=myInstance as=65532
/routing/bgp/connection add name=toR1 remote.address=192.168.1.1 instance=myInstance local.role=ebgp
```

[2]

`TODO` 📷 *Screenshot pending:* `images/cli/01-bgp.png`

### Step 2 — Session

```routeros
/routing/bgp/session print
```

[2] The session shows the `E` (established) flag.

`TODO` 📷 *Screenshot pending:* `images/cli/02-session.png`

### Step 3 — Advertise the LAN

Advertise each LAN with the connection's `output.network` setting. [1] Its value is the name of an address list. BGP sends a network from the list only if a matching route exists in the routing table. [3] The connected LAN route is that matching route. Address list entries take a `list` name and an `address` prefix. [4]

R1:

```routeros
/ip/firewall/address-list add list=bgp-networks address=10.1.1.0/24
/routing/bgp/connection set toR2 output.network=bgp-networks
```

R2:

```routeros
/ip/firewall/address-list add list=bgp-networks address=10.2.2.0/24
/routing/bgp/connection set toR1 output.network=bgp-networks
```

`TODO` 📷 *Screenshot pending:* `images/cli/03-advertise.png`

### Step 4 — Check routes

```routeros
/ip/route/print where bgp
```

Routes added by BGP carry the `b` (`bgp`) flag in `/ip/route`. [5] The manual filters the route list by a flag the same way, with `/ip/route print where static`. [6] R1 should have `10.2.2.0/24` from BGP.

> [!NOTE]
> The manual does not print `where bgp` verbatim. The filter applies the documented flag to the documented `where` pattern.

`TODO` 📷 *Screenshot pending:* `images/cli/04-routes.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Session | Established | `TODO` |
| Routes | Remote LAN via BGP | `TODO` |
| LAN-to-LAN ping | Works | `TODO` |

## 🔄 Reset Before Method B

```routeros
/routing/bgp/connection/remove [find]
/routing/bgp/instance/remove [find]
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Instance and connection

**Routing → BGP → Instances → +**, **Connections → +**: Remote Address, Instance, Local Role `ebgp`.

`TODO` 📷 *Screenshot pending:* `images/gui/01-bgp.png`

### Step 2 — Sessions

**Routing → BGP → Sessions**.

`TODO` 📷 *Screenshot pending:* `images/gui/02-session.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Session not established | TCP 179 blocked, wrong address, or peer not directly connected | Firewall; eBGP needs `multihop` for non-adjacent peers. [2] |
| Established but no routes | Nothing advertised | `output.network` (Step 3). [1] |
| Route rejected | Own ASN in the path | Loop prevention. [1] |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- BGP is not supported on SMIPS devices such as the hAP lite, so this lesson needs CHR or a larger router.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| AS / ASN | Administrative domain and its number [1] |
| eBGP / iBGP | Different / same AS [1] |
| TCP 179 | BGP transport [1] |
| `local.role=ebgp` | Mandatory role [2] |
| `/routing/bgp/session print` | Status [2] |

## 💡 Key Takeaways

- BGP connects networks run by different organisations.
- An established session does not advertise anything until you tell it to.

## 📖 References

1. [RouterOS Manual — Understanding BGP](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/understanding-bgp/)
2. [RouterOS Manual — BGP Peering Sessions](https://manual.mikrotik.com/docs/user-guides/routing-and-networking-protocols/unicast/bgp/peering-sessions/)
3. [RouterOS CLI Reference — routing/bgp/connection](https://manual.mikrotik.com/docs/cli-reference/routing/bgp/connection/)
4. [RouterOS CLI Reference — ip/firewall/address-list](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/)
5. [RouterOS CLI Reference — ip/route](https://manual.mikrotik.com/docs/cli-reference/ip/route/)
6. [RouterOS Help — IP Routing (Hardware Offloaded Route example)](https://help.mikrotik.com/docs/spaces/ROS/pages/328084/IP+Routing)

---

**Previous:** [O.03 — OSPF Areas and Default Route](../03-ospf-areas-and-default-route/README.md) · **Next:** [P.01 — IPv6 Addressing](../../P-ipv6-networking/01-ipv6-addressing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
