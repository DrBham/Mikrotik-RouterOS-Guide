<div align="center">

# Firewall Concepts and Packet Flow

*Chapter H — Firewall & Network Security | Topic H.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — connection states, chains, actions, Fast Path · [MTCSE › Module 2 Firewall](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) — packet flow, stateful firewall · [MTCTCE › Module 1 Packet Flow Diagram](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — packet flow diagram

</div>

## 📝 Overview

Before writing firewall rules, you need to know where a packet passes through the router and in what order RouterOS looks at it. This topic explains the filter chains, rule order, connection states, and the packet flow that ties firewall, NAT, mangle, and queues together.

## 🎯 Why This Matters

A rule in the wrong chain never matches, and a rule in the wrong position never runs. Most firewall mistakes are not wrong rules but rules in the wrong place, and the packet flow diagram explains why.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.10 — NAT Concepts](../../B-network-fundamentals/10-nat-concepts/README.md) | NAT and connection tracking. |
| [C.06 — NAT Masquerade](../../C-basic-internet-connectivity/06-nat-masquerade/README.md) | First filter rules. |

## 📚 Theory

### Three filter chains

| Chain | Sees [[1a]] |
| --- | --- |
| `input` | Packets addressed to the router itself |
| `forward` | Packets passing through the router |
| `output` | Packets the router itself sends |

A packet passing through the router never appears in `input` or `output`. [[1a]] Protecting the router is an `input` job; protecting the LAN is a `forward` job.

### Rule order

Rules are checked from top to bottom, and the first matching rule with `accept`, `drop`, or `reject` decides. [[1a]] A packet that matches no rule is accepted. [[1a]] The manual describes two styles: accept what you need and drop the rest (more secure), or drop only what you do not want. [[1a]]

### Connection states

Connection tracking groups packets into connections and gives each packet a state [[2a]]:

| State | Meaning [[2a]] |
| --- | --- |
| `new` | Starts a connection, or only one direction seen so far |
| `established` | Belongs to a connection seen in both directions |
| `related` | Not in the list, but related to one (e.g. an ICMP error, FTP data) |
| `invalid` | Belongs to no connection and cannot start one |
| `untracked` | Excluded from tracking by a RAW rule |

The default configuration starts both `input` and `forward` with "accept established, related, untracked" and "drop invalid", and the manual says to keep them first. [[2a]] Most packets are then accepted by the first rule, and only `new` connections reach the rules below.

### FastTrack

A `fasttrack-connection` rule sends established TCP and UDP connections through a fast path that skips the firewall, connection tracking, and queues. [[2b]] It speeds up a router but means those packets are not seen by later filter, mangle, or queue rules. [[2b]]

Fast Path is the shortcut itself: the packet skips the processing in the Linux kernel. [[3a]] On its own it works only when the router has no firewall rules, no connection tracking, and no simple queues. [[3b]] A home router needs them all. FastTrack combines Fast Path with connection tracking, so established connections can still take the shortcut. [[3c]]

When FastTrack is active, a dynamic rule with the comment `special dummy rule to show fasttrack counters` appears in the filter, mangle, and RAW tables. It does not process packets. Its counters show how much traffic takes the shortcut. [[2b]]

### Packet flow

For a packet passing through the router, RouterOS applies these stages in order [[3d]]:

```text
Prerouting:  RAW prerouting → connection tracking → mangle prerouting → NAT dstnat
Routing decision
Forward:     TTL decrement → mangle forward → filter forward
Postrouting: mangle postrouting → NAT srcnat → queue tree → simple queues
```

For a packet to the router, routing is followed by `mangle input` and `filter input`. [[3e]] Destination NAT happens before the routing decision and before the filter, so forward rules see the translated (inside) address. [[3d]]

A packet that the router sends itself, such as a DNS query, starts with the routing decision. It then passes RAW output, connection tracking, mangle output, NAT output, and filter output, and leaves through the same postrouting steps. [[3f]]

### How it connects

```text
H.01 chains + order ──► H.02 input rules ──► H.03 forward rules ──► H.04 RAW and address lists
                    └─► Chapter I dstnat runs before filter; Chapter K queues run after
```

## 🔍 How It Appears in RouterOS

```routeros
/ip/firewall/filter/print
/ip/firewall/filter/print stats
/ip/firewall/connection/print count-only
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/firewall/connection`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/connection/#ip-firewall-connection) · Source: [[1b]][[2c]]

On a default configuration, identify the established/related rule, the invalid drop, the FastTrack rule, and the "drop all not coming from LAN" rule.

## 🔬 Evidence from My Other Labs

Chains and FastTrack were checked on CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Filter counters after the test traffic | Drop rules counted 35 packets in `input` and 7 in `forward` | [MTCNA LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-04%20Firewall%20Fundamental/README.md#-results) |
| Connection list with a FastTrack rule | TCP connections carry the flags `SACFs` | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `input`, `forward`, `output` | To, through, from the router [[1a]] |
| First match decides; no match accepts | Rule order [[1a]] |
| new / established / related / invalid / untracked | Connection states [[2a]] |
| FastTrack | Skips firewall and queues for established flows [[2b]] |
| dstnat before filter, srcnat after | Packet flow [[3d]] |

## 💡 Key Takeaways

- Put "accept established, related" and "drop invalid" first.
- Protect the router in `input`, the LAN in `forward`.
- End with a drop rule, or everything not matched is accepted.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You want to stop LAN devices from opening Telnet connections to the internet. Which chain does the rule belong in?</b></summary>

`forward`, because the packets pass through the router. [[1a]]

</details>

<details>
<summary><b>2. A port forward sends WAN port 8080 to `192.168.88.50` port 80. Which destination does a `forward` rule see?</b></summary>

`192.168.88.50` port 80. Destination NAT runs before the filter. [[3d]]

</details>

<details>
<summary><b>3. A drop rule has a counter of zero, although the traffic exists. What is the usual reason?</b></summary>

A rule above it already accepted the packets, and the router does not check the remaining rules. [[1a]]

</details>

<details>
<summary><b>4. A simple queue does not slow down a running download. Which feature do you check first?</b></summary>

FastTrack. FastTracked packets bypass simple queues. [[2b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[1a]] Chains and rule order · [[1b]] Add rules to the default firewall
2. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[2a]] Connection states · [[2b]] FastTrack · [[2c]] View the connections
3. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[3a]] Fast Path · [[3b]] How Fast Path Works · [[3c]] FastTrack · [[3d]] Forward · [[3e]] Input · [[3f]] Output

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#chains-and-rule-order "Filter › Chains and rule order"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#add-rules-to-the-default-firewall "Filter › Add rules to the default firewall"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#connection-states "Connection tracking › Connection states"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#fasttrack "Connection tracking › FastTrack"
[2c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#view-the-connections "Connection tracking › View the connections"
[3a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#fast-path "Packet Flow in RouterOS › Fast Path"
[3b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#how-fast-path-works "Packet Flow in RouterOS › How Fast Path Works"
[3c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#fasttrack "Packet Flow in RouterOS › FastTrack"
[3d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#forward "Packet Flow in RouterOS › Forward"
[3e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#input "Packet Flow in RouterOS › Input"
[3f]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#output "Packet Flow in RouterOS › Output"

---

**Previous:** [G.02 — Policy Routing](../../G-routing-fundamentals/02-policy-routing/README.md) · **Next:** [H.02 — Protecting the Router](../02-protecting-the-router/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
