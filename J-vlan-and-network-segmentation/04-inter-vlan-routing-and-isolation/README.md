<div align="center">

# Inter-VLAN Routing and Isolation

*Chapter J — VLAN & Network Segmentation | Topic J.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSWE › Module 3 VLAN](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) — inter-VLAN routing · [MTCSWE › Module 6 Port Isolation](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) — isolation

</div>

## 📝 Overview

J.02 and J.03 built VLANs, and the router routes between them freely. This topic adds the policy: both VLANs reach the internet, the staff VLAN may reach the guest VLAN's printer, and guests reach nothing internal.

## 🎯 Why This Matters

Separation is only real when the firewall enforces it. Without rules, VLANs are just tidier subnets that can still talk to each other through the router.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [J.02 — VLAN Interfaces on a Router](../02-vlan-interfaces-on-a-router/README.md) | The VLANs to separate. |
| [H.03 — Protecting the LAN](../../H-firewall-and-network-security/03-protecting-the-lan/README.md) | Forward chain and first-match order. |

## 📚 Theory

### Interface lists as roles

Interface lists group interfaces for the firewall. [[1a]] Putting each VLAN interface in a role list (`STAFF`, `GUEST`) lets rules refer to roles instead of interface names. [[2]]

### Forward rules

Traffic between VLANs passes the `forward` chain, where rules are checked top to bottom and the first match decides. [[1b]] The policy is written as: accept established/related first (H.03), then the specific allows, then a drop for everything else between internal networks.

A packet that matches no rule is accepted. [[1b]] A list of allows is therefore useless without a final drop. With that drop, everything you forgot is blocked, and you notice it at once. Without it, everything you forgot is open, and nobody notices.

### Example policy

| From → To | Action |
| --- | --- |
| Any VLAN → internet (WAN) | Accept |
| STAFF → GUEST printer `10.10.30.50` | Accept |
| GUEST → STAFF | Drop |
| Any → any else internal | Drop |

### The router is still open

`forward` rules protect the devices behind the router, not the router itself. [[1b]] A guest can still open the login page on `10.10.30.1`, and also on `10.10.20.1`, because both addresses belong to the router. Add rules in the `input` chain, too. Guests need only DNS from the router; DHCP works without a rule. [[1c]]

```routeros
/ip/firewall/filter/add chain=input action=accept protocol=udp dst-port=53 in-interface-list=GUEST comment="DNS for guests"
/ip/firewall/filter/add chain=input action=accept protocol=tcp dst-port=53 in-interface-list=GUEST comment="DNS for guests"
/ip/firewall/filter/add chain=input action=drop connection-state=new in-interface-list=GUEST comment="Guests may not open the router"
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=53` | Destination port 53 (DNS). |
| `in-interface-list=GUEST` | Packets that arrive on an interface in the `GUEST` list. |
| `protocol=tcp` | Only TCP packets. |
| `action=drop` | Discards the packet without telling the sender. |
| `connection-state=new` | Packets that start a new connection. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

Enter them after Step 1, because they use the `GUEST` list. On a router with the default firewall, the last rule already exists in another form: it drops everything that does not come from the `LAN` list. [[1d]]

### How it connects

```text
J.04 VLAN policy ──► Chapter K per-VLAN queues ──► Chapter L HotSpot on the guest VLAN
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | R1 from J.02 (VLAN20 = STAFF, VLAN30 = GUEST), with a WAN for internet |
| Hosts | PC-20 (staff), PC-30 (guest, also plays the printer at `10.10.30.50`) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | The two CHRs from J.02. |
| hAP lite | ⚠️ Partly | Only as R2. |

**Topology**

```mermaid
flowchart LR
    NET["WAN"] ---|"ether2"| R1["R1<br/>VLAN20 STAFF, VLAN30 GUEST"]
    R1 ---|"trunk"| R2["R2<br/>switch role"]
    R2 ---|"VLAN 20"| P20["PC-20 staff"]
    R2 ---|"VLAN 30"| P30["PC-30 guest<br/>printer 10.10.30.50"]
```

**Prepare the WAN on R1.** A CHR has no `WAN` list and no NAT rule. Connect `ether2` of R1 to a GNS3 NAT node, then enter:

```routeros
/ip/dhcp-client/add interface=ether2
/interface/list/add name=WAN
/interface/list/member/add list=WAN interface=ether2
/ip/firewall/nat/add chain=srcnat action=masquerade out-interface-list=WAN comment="Masquerade to the internet"
```

| Parameter | What it does here |
| --- | --- |
| `interface=ether2` | The interface that asks the upstream network for an address. |
| `name=WAN` | Name of the interface list that firewall and NAT rules refer to. |
| `list=WAN` | The list that the interface joins. |
| `interface=ether2` | The interface that joins the list. |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=masquerade` | Rewrites the source to the current address of the outgoing interface. |
| `out-interface-list=WAN` | Packets about to leave through an interface in the `WAN` list. |

Full argument list: [`/ip/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client) · [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

The DHCP client also adds the default route (E.02). Masquerade gives the VLANs access through the address of the router. [[3]]

## 💻 Method A — CLI

### Step 1 — Role lists

```routeros
/interface/list add name=STAFF
/interface/list add name=GUEST
/interface/list/member add list=STAFF interface=VLAN20
/interface/list/member add list=GUEST interface=VLAN30
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the interface list that firewall and NAT rules refer to. |
| `list` | The list that the interface joins. |
| `interface` | The interface that joins the list. |

Full argument list: [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · Source: [[1c]]

### Step 2 — Forward policy

```routeros
/ip/firewall/filter add chain=forward action=accept connection-state=established,related,untracked comment="Accept established, related, untracked"
/ip/firewall/filter add chain=forward action=drop connection-state=invalid comment="Drop invalid"
/ip/firewall/filter add chain=forward action=accept in-interface-list=STAFF dst-address=10.10.30.50 comment="Staff to printer"
/ip/firewall/filter add chain=forward action=accept out-interface-list=WAN comment="All VLANs to internet"
/ip/firewall/filter add chain=forward action=drop comment="Drop everything else"
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `connection-state=established,related,untracked` | Packets of known connections, or packets excluded from connection tracking. |
| `connection-state=invalid` | Packets that connection tracking cannot assign to any connection. |
| `in-interface-list=STAFF` | Packets that arrive on an interface in the `STAFF` list. |
| `dst-address=10.10.30.50` | Packets sent to `10.10.30.50`. |
| `out-interface-list=WAN` | Packets about to leave through an interface in the `WAN` list. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1e]]

The first two rules are the manual's standard start. [[1e]]

> [!WARNING]
> The last rule also drops new connections from the WAN into the VLANs, which is the intended default. Add port-forward exceptions (Chapter I) above it if needed.

### Step 3 — Test the policy

| From | Test | Expected |
| --- | --- | --- |
| PC-20 | `ping 10.10.30.50` | Works |
| PC-30 | `ping 10.10.20.x` | Fails |
| Both | `ping 8.8.8.8` | Works |

```routeros
/ip/firewall/filter/print stats where chain=forward
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Staff → printer | Allowed |
| Guest → staff | Dropped |
| Both → internet | Allowed |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find chain=forward]
/ip/firewall/filter/remove [find in-interface-list=GUEST]
/interface/list/member/remove [find list=STAFF]
/interface/list/member/remove [find list=GUEST]
/interface/list/remove STAFF
/interface/list/remove GUEST
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Lists

**Interfaces → Interface List → Lists → +** `STAFF`, `GUEST`; then add the members.

### Step 2 — Rules

**IP → Firewall → Filter Rules → +** for each rule, in the order above.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Nothing works after the drop rule | Established rule missing or below | Order matters. [[1b]] |
| Printer unreachable from staff | Allow rule below the drop | Move it up. [[1b]] |
| Replies from printer dropped | No established/related rule | Rule 1. [[1e]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.

## 🔬 Evidence from My Other Labs

A default-drop policy between sites was tested in the Small Office project:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Branch PC pings an address it may not reach | 5 timeouts and 5 log entries from the drop rule | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Role interface lists | Rules by role [[1c]][[2]] |
| Established first, drop last | Default-deny between VLANs [[1b]] |
| Specific allows in between | The actual policy |

## 💡 Key Takeaways

- VLANs separate traffic; the forward chain decides what may cross.
- Write the policy as a table first, then turn each row into a rule.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. PC-30 cannot ping PC-20, but it can open WebFig on `10.10.20.1`. Why?</b></summary>

`10.10.20.1` is an address of the router, so the packets go through `input`, not `forward`. [[1b]]

</details>

<details>
<summary><b>2. Why does the staff VLAN get answers from the printer although no rule allows printer to staff?</b></summary>

The answers belong to a connection that the staff opened, so the first rule accepts them as `established`. [[1e]]

</details>

<details>
<summary><b>3. You add a third VLAN and no rule for it. What can it reach?</b></summary>

The internet, because the allow rule for `WAN` has no source. Everything else falls to the last drop.

</details>

<details>
<summary><b>4. What is the advantage of lists over interface names?</b></summary>

You add a new VLAN to a list, and all rules apply to it without a change. Lists group interfaces for the firewall and other menus. [[2]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[1a]] Build an IPv4 firewall · [[1b]] Chains and rule order · [[1c]] Keep a guest network away from the local network · [[1d]] Protect the router · [[1e]] Protect the devices of the local network
2. [RouterOS CLI Reference — interface/list](https://manual.mikrotik.com/docs/cli-reference/interface/list/): [[2]] interface/list
3. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[3]] Masquerade

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#build-an-ipv4-firewall "Filter › Build an IPv4 firewall"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#chains-and-rule-order "Filter › Chains and rule order"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#keep-a-guest-network-away-from-the-local-network "Filter › Keep a guest network away from the local network"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-router "Filter › Protect the router"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-devices-of-the-local-network "Filter › Protect the devices of the local network"
[2]: https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list "interface/list › interface/list"
[3]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#masquerade "NAT › Masquerade"

---

**Previous:** [J.03 — Bridge VLAN Filtering](../03-bridge-vlan-filtering/README.md) · **Next:** [K.01 — Queue Concepts and HTB](../../K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
