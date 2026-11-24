<div align="center">

# IPv6 Firewall

*Chapter P — IPv6 Networking | Topic P.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCIPv6E › Module 4 IPv6 Security](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=3) — IPv6 firewall, ICMPv6 · [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — IPv6 defaults

</div>

## 📝 Overview

IPv6 devices usually have global addresses, with no NAT in front of them. The firewall is therefore the only thing deciding what the internet can reach. This topic builds the IPv6 input and forward chains from MikroTik's firewall guide.

## 🎯 Why This Matters

An IPv4 LAN behind NAT is unreachable from outside by accident (B.10). An IPv6 LAN is reachable unless the firewall says otherwise, so forgetting the IPv6 firewall exposes every device.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.02 — Protecting the Router](../../H-firewall-and-network-security/02-protecting-the-router/README.md) | The same structure in IPv4. |
| [P.03 — DHCPv6 Prefix Delegation](../03-dhcpv6-prefix-delegation/README.md) | Global addresses to protect. |

## 📚 Theory

### What is different from IPv4

ICMPv6 carries Neighbor Discovery (P.02), so it cannot be dropped the way some IPv4 ICMP can; the manual's rules accept ICMPv6. [[1a]] DHCPv6 prefix delegation arrives on UDP 546 from link-local addresses, which must be accepted on the WAN. [[1a]]

ICMPv6 also reports packets that are too large for a link on the way. In IPv6, no router can split them, so the sender has to know. [[3]] The block in this lab drops new ICMPv6 from the internet to the LAN, but these reports still pass: an error message about an open connection has the state `related` [[4]], and the first rule accepts it.

### Protect the router (input)

The manual's IPv6 input chain uses an address list of allowed sources (link-local, your prefix, your ULA), accepts established/related traffic, drops invalid, accepts ICMPv6, traceroute probes (UDP 33434–33534), and DHCPv6 from `fe80::/10`, drops link-local sources arriving from the WAN, accepts the allowed list from the LAN, and drops everything else. [[1a]] Method A Steps 1 and 2 give the full block.

### Protect the LAN (forward)

Accept established, related, and untracked; drop invalid; accept ICMPv6 from the LAN; accept new connections from the LAN, from the addresses of the `allowed` list; drop everything else. [[1b]] This makes the LAN reachable only by connections it started. A LAN device whose address is not in the list can send only ICMPv6 to the internet. [[1b]]

### The default rules and this block

| | Default configuration [[2a]] | The block in this lab [[1c]] |
| --- | --- | --- |
| Ping from the internet to a LAN device | Accepted | Dropped |
| IPsec and IKE from the internet to a LAN device | Accepted | Dropped |
| Access to the router from the LAN | Every address | Only addresses in `allowed` |
| Invalid ranges such as `2001:db8::/32` | Dropped with the list `bad_ipv6` | Not checked |
| New TCP or UDP from the internet to a LAN device | Dropped | Dropped |

Both protect the LAN. The second one is stricter but needs the list `allowed` to be kept up to date.

### Lockout

The final drop rule can lock you out; keep your management address in `allowed` and its interface in `LAN`, or use safe mode. [[1a]]

### How it connects

```text
Builds on   H.02 Protecting the Router · P.03 DHCPv6 Prefix Delegation
This topic  P.04 IPv6 Firewall
Leads to    Q.01 Logs and Remote Syslog
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | P.03 customer router |
| LAN | Global prefix from P.03 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | The customer router from P.03. |
| hAP lite | ⚠️ Partly | Read and compare only. Its default configuration already has these rules. |

**Topology**

```mermaid
flowchart LR
    ISP["ISP: CHR R1"] ---|"ether1"| CE["Customer router<br/>IPv6 input and forward chains"]
    CE ---|"global /64 from P.03"| PC["LAN devices"]
```

## 💻 Method A — CLI

### Before you start

Use the customer router from P.03 as a CHR. It has no IPv6 rules, and it has no interface lists, which the rules need:

```routeros
/ipv6/firewall/filter/print
/interface/list/add name=WAN
/interface/list/add name=LAN
/interface/list/member/add list=WAN interface=ether1
/interface/list/member/add list=LAN interface=bridge
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the interface list that firewall and NAT rules refer to. |
| `interface` | The interface that joins the list. |

Full argument list: [`/ipv6/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/filter/#ipv6-firewall-filter) · [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member)

> [!WARNING]
> Do not add these rules to a hAP lite with the default configuration. It already has an IPv6 firewall that ends with a drop rule, so new rules behind it never match. [[2b]] On the hAP lite, read the rules with `/ipv6/firewall/filter/print` and compare them with the table in the theory.

### Step 1 — Safe mode and address list

Press Ctrl+X, then add the `allowed` list entries for link-local, your delegated prefix, and your ULA. [[1a]]

```routeros
/ipv6/firewall/address-list
add list=allowed address=fe80::/10 comment="Link-local"
add list=allowed address=2001:db8::/60 comment="Public prefix"
add list=allowed address=fd00:88::/64 comment="ULA prefix"
```

| Parameter | What it does here |
| --- | --- |
| `address` | The IPv6 address or prefix that joins the list; ranges are not accepted. |

Full argument list: [`/ipv6/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/address-list/#ipv6-firewall-address-list)

This is the manual's block. [[1a]] Only the two prefixes are changed: the manual uses `2001:db8:1::/48` and `fd12:672e:6f65:8899::/64` and says to replace them with your prefixes. This lab uses the ISP pool from P.03 and the ULA from P.02 (`fd00:88::/64`). In a real network, enter the prefix that `/ipv6/dhcp-client/print` shows.

### Step 2 — Input chain

Enter the manual's IPv6 input rules in order. [[1a]]

```routeros
/ipv6/firewall/filter
add chain=input action=accept \
    connection-state=established,related,untracked \
    comment="Accept established, related, untracked"
add chain=input action=drop connection-state=invalid \
    comment="Drop invalid"
add chain=input action=accept protocol=icmpv6 comment="Accept ICMPv6"
add chain=input action=accept protocol=udp dst-port=33434-33534 \
    comment="Accept UDP traceroute"
add chain=input action=accept protocol=udp dst-port=546 \
    src-address=fe80::/10 \
    comment="Accept DHCPv6 client prefix delegation"
add chain=input action=drop src-address=fe80::/10 \
    in-interface-list=WAN log=yes log-prefix=dropLL_from_public \
    comment="Drop link-local from the internet"
add chain=input action=accept src-address-list=allowed \
    in-interface-list=LAN \
    comment="Accept from the allowed addresses"
add chain=input action=drop comment="Drop everything else"
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `connection-state=established,related,untracked` | Packets of known connections, or packets excluded from connection tracking. |
| `action=drop` | Discards the packet without telling the sender. |
| `connection-state=invalid` | Packets that connection tracking cannot assign to any connection. |
| `protocol=icmpv6` | Only ICMPv6 packets, which IPv6 needs to work. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=33434-33534` | Destination port 33434-33534 (UDP traceroute). |
| `dst-port=546` | Destination port 546 (the DHCPv6 client port). |
| `src-address=fe80::/10` | Packets whose source address is in `fe80::/10`. |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `log=yes` | Writes a log entry for every matching packet. |
| `log-prefix=dropLL_from_public` | Text placed in front of those log entries, so they are easy to find. |
| `src-address-list=allowed` | Packets whose source address is in the `allowed` address list. |
| `in-interface-list=LAN` | Packets that arrive on an interface in the `LAN` list. |

Full argument list: [`/ipv6/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/filter/#ipv6-firewall-filter)

These lines are copied unchanged from the manual. [[1a]]

### Step 3 — Forward chain

```routeros
/ipv6/firewall/filter
add chain=forward action=accept \
    connection-state=established,related,untracked \
    comment="Accept established, related, untracked"
add chain=forward action=drop connection-state=invalid \
    log=yes log-prefix=ipv6,invalid comment="Drop invalid"
add chain=forward action=accept protocol=icmpv6 \
    in-interface-list=LAN comment="Accept ICMPv6 from the LAN"
add chain=forward action=accept src-address-list=allowed \
    in-interface-list=LAN comment="Accept new connections from the LAN"
add chain=forward action=drop comment="Drop everything else"
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `log-prefix=ipv6,invalid` | Text placed in front of those log entries, so they are easy to find. |

Full argument list: [`/ipv6/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/filter/#ipv6-firewall-filter)

These lines are copied unchanged from the manual's forward block. [[1b]]

### Step 4 — Test

First from the laptop: `ping 2001:db8:ffff::1` works, because connections from the LAN are allowed.

Then from R1, with the addresses that your customer router and your laptop have:

| Command on R1 | Result | Why |
| --- | --- | --- |
| `/ping 2001:db8:0:1::1` (router) | Replies | The input chain accepts ICMPv6 from everywhere |
| `/ping` to the laptop | No reply | The forward chain accepts ICMPv6 only from the LAN |
| `/system/ssh 2001:db8:0:1::1` (router) | No connection | The address of R1 is not in `allowed` |

Source for the rules: [[1a]] [[1b]]. The counters show which rule dropped the packets:

```routeros
/ipv6/firewall/filter/print stats
```

CLI reference: [`/ipv6/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/filter/#ipv6-firewall-filter)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Laptop pings `2001:db8:ffff::1` | Replies |
| R1 pings the laptop | No reply; the last forward rule counts |
| R1 opens SSH to the router | No connection; the last input rule counts |
| DHCPv6-PD after reboot | Still bound (UDP 546 accepted) |

## 🔄 Reset Before Method B

```routeros
/ipv6/firewall/filter/remove [find]
/ipv6/firewall/address-list/remove [find list=allowed]
```

CLI reference: [`/ipv6/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/filter/#ipv6-firewall-filter) · [`/ipv6/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ipv6/firewall/address-list/#ipv6-firewall-address-list)

> [!CAUTION]
> Run this only on the CHR of this lab, where every rule is your own. On a router with the default configuration, `remove [find]` deletes the default protection too, and every device in the LAN can then be reached from the internet.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Address list and rules

**IPv6 → Firewall → Address Lists** and **Filter Rules**, same order as Method A, in safe mode.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| IPv6 stops working entirely | ICMPv6 dropped, breaking ND | Accept ICMPv6. [[1a]] |
| Prefix lost after a while | DHCPv6 (UDP 546) dropped on input | Accept it from `fe80::/10`. [[1a]] |
| Locked out | Management address not in `allowed` | Safe mode. [[1a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- ICMPv6 carries Neighbor Discovery, so it cannot be dropped the way some IPv4 ICMP can.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| IPv6 needs no NAT | The firewall is the only barrier [[1b]] |
| Accept ICMPv6 | ND depends on it [[1a]] |
| Accept UDP 546 from `fe80::/10` | Prefix delegation [[1a]] |
| Forward: new from LAN only | Default deny inbound [[1b]] |

## 💡 Key Takeaways

- Every IPv6-enabled router needs an IPv6 firewall, not just an IPv4 one.
- Never drop all ICMPv6.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A friend says: "IPv6 is safe, my router does NAT." What is wrong?</b></summary>

The NAT is for IPv4. IPv6 devices usually have public addresses, and only filter rules protect them. [[1b]]

</details>

<details>
<summary><b>2. You drop all ICMPv6 on the input chain. What fails first?</b></summary>

Neighbor Discovery, and with it every IPv6 connection of the router. [[1a]]

</details>

<details>
<summary><b>3. After a new contract, the ISP delegates another prefix. The LAN can ping, but no website opens. Why?</b></summary>

The new prefix is not in `allowed`. Such devices can send only ICMPv6. [[1a]]

</details>

<details>
<summary><b>4. Why is the rule for UDP 546 limited to `fe80::/10`?</b></summary>

The ISP router next to you answers from its link-local address. Nobody farther away can use one, because link-local packets are never forwarded. [[1a]] [[5]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[1a]] Protect the router · [[1b]] Protect the devices of the local network · [[1c]] Build an IPv6 firewall
2. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[2a]] /ipv6 firewall · [[2b]] defconf: drop everything else not coming from LAN
3. [RFC 8201 — Path MTU Discovery for IP version 6](https://www.rfc-editor.org/rfc/rfc8201.html): [[3]] §3 Protocol Overview
4. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[4]] Connection states
5. [RouterOS Manual — IPv6 Addresses](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/): [[5]] Link-local Address

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-router-1 "Filter › Protect the router"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-devices-of-the-local-network-1 "Filter › Protect the devices of the local network"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#build-an-ipv6-firewall "Filter › Build an IPv6 firewall"
[2a]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=%2Fipv6%20firewall "default configuration script, router mode › /ipv6 firewall"
[2b]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20drop%20everything%20else%20not%20coming%20from%20LAN "default configuration script, router mode › defconf: drop everything else not coming from LAN"
[3]: https://www.rfc-editor.org/rfc/rfc8201.html#section-3 "Path MTU Discovery for IP version 6 › §3 Protocol Overview"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#connection-states "Connection tracking › Connection states"
[5]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#link-local-address "IPv6 Addresses › Link-local Address"

---

**Previous:** [P.03 — DHCPv6 Prefix Delegation](../03-dhcpv6-prefix-delegation/README.md) · **Next:** [Q.01 — Logs and Remote Syslog](../../Q-network-monitoring-and-troubleshooting/01-logs-and-remote-syslog/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
