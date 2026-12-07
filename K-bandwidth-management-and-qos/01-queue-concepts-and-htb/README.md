<div align="center">

# Queue Concepts and HTB

*Chapter K — Bandwidth Management & QoS | Topic K.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCTCE › Module 3 Quality of Service](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — HTB structure, dual limitation, priority, queue size · [MTCNA › Module 7 QoS](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — max-limit and limit-at

</div>

## 📝 Overview

Queues decide how much bandwidth each user or kind of traffic gets, and what happens when the link is full. This topic explains limit-at and max-limit, shaping versus scheduling, the queue tree and simple queue menus, and HTB, the algorithm under all of them.

## 🎯 Why This Matters

Without queues, one large download can make video calls unusable for everyone. With queues, the network still slows down under load, but fairly and predictably.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.01 — Firewall Concepts and Packet Flow](../../H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | Where queues sit in the packet flow; FastTrack. |

## 📚 Theory

### Two limits

| Term | Property | Meaning [[1a]] |
| --- | --- | --- |
| CIR | `limit-at` | Committed rate: what a queue is guaranteed |
| MIR | `max-limit` | Maximum rate: what it may get when the parent has spare bandwidth |

### Shaping and scheduling

Traffic above the limit can be handled in two ways. A **shaper** (or dropper) discards the packets. A **scheduler** keeps them in the queue and sends them later. [[1a]] A RouterOS queue does both: it delays packets while there is space in the queue, and drops them when the queue is full. [[1a]]

The size of the queue decides which of the two happens more often. In the manual's example, 1,610 packets meet a limit of 100 packets per step [[7a]]:

| Queue | Dropped | Delayed |
| --- | --- | --- |
| No queue, pure shaper [[7b]] | 22.4% | None |
| 10 packets, `default-small` [[7c]] | 19.9% | 5.0% |
| 50 packets, `default` [[7d]] | 11.8% | 24.8% |
| Endless queue, pure scheduler [[7e]] | None | 49.7% |

A dropped packet makes TCP slow down. A delayed packet makes a game or a call react late. A longer queue is therefore not automatically better.

### Where queues run

An interface queue only handles traffic leaving that interface, so the WAN interface's queue handles uploads. [[1b]] In the packet flow, queue trees and simple queues come at the end of postrouting. [[2]]

### HTB

RouterOS uses a modified Hierarchical Token Bucket (HTB) in simple queues and queue trees. [[3a]] Each queue has a bucket of tokens; sending a packet spends tokens, and tokens spent by a child are also charged to its parent, so children borrow from parents. [[3b]] Inner queues only distribute bandwidth; leaf queues hold the traffic. [[3c]]

Rules of thumb from the manual: a parent's `limit-at` should be at least the sum of its children's, and its `max-limit` at least each child's `max-limit`. [[3d]]

### Priority

Priority runs from 1 (highest) to 8 (lowest). It only applies to leaf queues that have a `max-limit`, and `limit-at` is given out regardless of priority. [[3e]]

### An example with numbers

Three clients want as much as they can get on a 10 Mbit/s link. Every queue has `max-limit=10M`:

| Queue | Case 1: `limit-at`, priority | Gets | Case 2: `limit-at`, priority | Gets |
| --- | --- | --- | --- | --- |
| Client A | 6M, 1 | 6 Mbit/s | 2M, 3 | 2 Mbit/s |
| Client B | 2M, 3 | 2 Mbit/s | 2M, 1 | 6 Mbit/s |
| Client C | 2M, 5 | 2 Mbit/s | 2M, 5 | 2 Mbit/s |

- **Case 1:** the guarantees add up to 10 Mbit/s, so nothing is left to share and priority has no effect. [[3f]]
- **Case 2:** the guarantees add up to 6 Mbit/s. The remaining 4 Mbit/s go to the client with the highest priority. [[3g]]

### FastTrack

Mangle rules do not see FastTracked packets, and the default configuration FastTracks established connections. [[3h]] Simple queues do not limit FastTracked traffic, [[4]] and queue trees with `parent=global` do not either. [[5a]] Queue trees attached to an interface do. [[5b]]

### How it connects

```text
K.01 HTB, CIR/MIR ──► K.02 simple queues ──► K.03 PCQ fair sharing ──► K.04 queue tree with mangle marks
```

## 🔍 How It Appears in RouterOS

```routeros
/queue/interface/print
/queue/type/print
/queue/simple/print
/queue/tree/print
```

CLI reference: [`/queue/interface`](https://manual.mikrotik.com/docs/cli-reference/queue/interface/#queue-interface) · [`/queue/type`](https://manual.mikrotik.com/docs/cli-reference/queue/type/#queue-type) · [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · [`/queue/tree`](https://manual.mikrotik.com/docs/cli-reference/queue/tree/#queue-tree) · Source: [[1b]][[6]]

`/queue/interface/print` shows the default queue of each interface.

## 🔬 Evidence from My Other Labs

Guaranteed and maximum rates were measured with two sites that share 512 kbps:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Only the branch sends (`limit-at` 128k, `max-limit` 512k) | 440.2 / 451.4 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| Both send at once, branch with `limit-at` 128k | 126.8 / 112.6 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| Both send at once, headquarters with `limit-at` 384k | 346.8 / 366.4 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `limit-at` / `max-limit` | Guaranteed / maximum rate [[1a]] |
| HTB | Parents lend tokens to children [[3b]] |
| Priority 1–8 | Leaf queues with max-limit only [[3e]] |
| FastTrack | Bypasses simple queues and `parent=global` trees [[4]][[5a]] |

## 💡 Key Takeaways

- Guarantee with `limit-at`, cap with `max-limit`.
- Decide on FastTrack before building queues.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You set a limit on the WAN interface queue. Which direction does it slow down?</b></summary>

Uploads. An interface queue handles only packets that leave through the interface, and downloads leave through the LAN side. [[1b]]

</details>

<details>
<summary><b>2. The children of a queue have guarantees of 12M and 2M, but the parent has `max-limit=10M`. What happens?</b></summary>

The guarantees are given out anyway, and the parent goes above its own limit. Keep the sum of the children at or below the parent. [[3d]]

</details>

<details>
<summary><b>3. You raise a queue from 10 to 50 packets. What gets better, and what gets worse?</b></summary>

Fewer packets are dropped, but more of them wait. [[7d]]

</details>

<details>
<summary><b>4. You give a parent queue `priority=1`. Does its traffic go first?</b></summary>

No. Priority has no meaning in an inner queue. Set it on the leaf queues. [[3e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Queues](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/): [[1a]] Rate limitation principles · [[1b]] Interface Queue
2. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[2]] Forward
3. [RouterOS Manual — HTB (Hierarchical Token Bucket)](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/): [[3a]] top of the page · [[3b]] Token bucket (red part of the diagram) · [[3c]] Queue structure · [[3d]] Dual limitation · [[3e]] Priority · [[3f]] Example 1: Usual case · [[3g]] Example 2: Usual case with max-limit · [[3h]] Bucket size in action
4. [RouterOS Manual — Simple Queue](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/): [[4]] Before you start: FastTrack
5. [RouterOS Manual — Queue Tree](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/): [[5a]] Packet marks and FastTrack · [[5b]] Limit an Internet connection
6. [RouterOS Manual — Queue Types](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/): [[6]] Default queue types
7. [RouterOS Manual — Queue size](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-size/): [[7a]] Example · [[7b]] 100% Shaper · [[7c]] Default-small queue type · [[7d]] Default queue type · [[7e]] 100% Scheduler

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/#rate-limitation-principles "Queues › Rate limitation principles"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/#interface-queue "Queues › Interface Queue"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#forward "Packet Flow in RouterOS › Forward"
[3a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/ "HTB (Hierarchical Token Bucket) › top of the page"
[3b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#token-bucket-red-part-of-the-diagram "HTB (Hierarchical Token Bucket) › Token bucket (red part of the diagram)"
[3c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#queue-structure "HTB (Hierarchical Token Bucket) › Queue structure"
[3d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#dual-limitation "HTB (Hierarchical Token Bucket) › Dual limitation"
[3e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#priority "HTB (Hierarchical Token Bucket) › Priority"
[3f]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#example-1-usual-case "HTB (Hierarchical Token Bucket) › Example 1: Usual case"
[3g]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#example-2-usual-case-with-max-limit "HTB (Hierarchical Token Bucket) › Example 2: Usual case with max-limit"
[3h]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/#bucket-size-in-action "HTB (Hierarchical Token Bucket) › Bucket size in action"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#before-you-start-fasttrack "Simple Queue › Before you start: FastTrack"
[5a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/#packet-marks-and-fasttrack "Queue Tree › Packet marks and FastTrack"
[5b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/#limit-an-internet-connection "Queue Tree › Limit an Internet connection"
[6]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/#default-queue-types "Queue Types › Default queue types"
[7a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-size/#example "Queue size › Example"
[7b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-size/#100-shaper "Queue size › 100% Shaper"
[7c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-size/#default-small-queue-type "Queue size › Default-small queue type"
[7d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-size/#default-queue-type "Queue size › Default queue type"
[7e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-size/#100-scheduler "Queue size › 100% Scheduler"

---

**Previous:** [J.04 — Inter-VLAN Routing and Isolation](../../J-vlan-and-network-segmentation/04-inter-vlan-routing-and-isolation/README.md) · **Next:** [K.02 — Simple Queues](../02-simple-queues/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
