<div align="center">

# Simple Queues

*Chapter K — Bandwidth Management & QoS | Topic K.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 7 QoS](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — simple queue target, max-limit, limit-at, burst · [MTCTCE › Module 3 Quality of Service](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — simple queues, burst

</div>

## 📝 Overview

Simple queues limit traffic by address with a single rule. This topic limits one device, then shares a total among a parent and children, and limits by time of day.

## 🎯 Why This Matters

"Limit the TV to 25 Mbps" or "give the server at least 5 Mbps" are everyday requests. Simple queues answer them without mangle rules.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [K.01 — Queue Concepts and HTB](../01-queue-concepts-and-htb/README.md) | limit-at, max-limit, FastTrack. |
| [E.01 — DHCP Static Leases and Options](../../E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md) | A fixed address to limit. |

## 📚 Theory

### Target and direction

`target` is an address, network, or interface. "Upload" is traffic the target sends, and `max-limit=5M/25M` gives upload first, then download. [[1a]]

One queue for a network gives all its devices one shared limit. [[1b]] For a separate limit per device, use PCQ (K.03).

Do not choose a target that contains both ends of the traffic. The queue then counts everything as download, and the upload limit has no effect. [[1a]]

### Order

The router checks simple queues from the top of the list, and a packet is handled by the first queue that matches it. [[1a]] Specific queues must be above general ones, or added with `place-before`. [[1c]]

### FastTrack

The default configuration's FastTrack rule bypasses simple queues. The manual disables it before using them [[1d]]:

```routeros
/ip/firewall/filter disable [find action=fasttrack-connection]
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

### Parent and children

Children of a parent share the parent's `max-limit`; `limit-at` is only effective between queues with the same parent. [[1e]] The manual's example: [[1e]]

```routeros
/queue/simple add name=lan target=192.168.88.0/24 max-limit=20M/100M
/queue/simple add name=server parent=lan target=192.168.88.10/32 limit-at=5M/20M max-limit=20M/100M
/queue/simple add name=others parent=lan target=192.168.88.0/24 limit-at=15M/80M max-limit=20M/100M
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name of the queue. |

Full argument list: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple)

### Burst

Burst lets a queue go above `max-limit` for a short time, for example to open web pages faster. It is allowed while the average rate stays below a threshold. [[3a]]

| Property | Meaning [[3a]] |
| --- | --- |
| `burst-limit` | The highest rate during a burst |
| `burst-threshold` | Burst is allowed while the average rate is below this value |
| `burst-time` | The period over which the average is calculated. It is not the length of the burst |

The longest burst is `burst-threshold` × `burst-time` / `burst-limit`. [[3b]] With a threshold of 192k, a time of 16 seconds, and a limit of 512k, it is 192 × 16 / 512 = 6 seconds.

### Time

`time=8h-18h,mon,tue,wed,thu,fri` makes a queue active only during those hours. [[1f]]

### How it connects

```text
Builds on   K.01 Queue Concepts and HTB · E.01 DHCP Static Leases and Options
This topic  K.02 Simple Queues
Leads to    K.03 PCQ Fair Sharing · K.05 Kid Control
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, default configuration + A.03 |
| Client | Laptop `192.168.88.50` (static lease) |
| Test | A browser speed test |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. The free license sends at most 1 Mbit/s on each interface [[4]], so use limits below that, for example 256k and 512k. Create the load with a second CHR and a bandwidth test (Q.06). |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop 192.168.88.50<br/>simple queue"]
```

## 💻 Method A — CLI

### Step 1 — Disable FastTrack

```routeros
/ip/firewall/filter disable [find action=fasttrack-connection]
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1d]]

### Step 2 — Limit one device

```routeros
/queue/simple add name=laptop target=192.168.88.50/32 max-limit=5M/10M
```

| Parameter | What it does here |
| --- | --- |
| `name=laptop` | Name of the queue. |

Full argument list: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · Source: [[1g]]

Run a speed test: about 5 Mbps up, 10 Mbps down.

### Step 3 — Watch it

```routeros
/queue/simple print stats where name=laptop
```

CLI reference: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · Source: [[1h]]

### Step 4 — Parent and children

Replace the queue with the manual's structure. The laptop takes the place of the server [[1e]]:

```routeros
/queue/simple/remove [find name=laptop]
/queue/simple/add name=lan target=192.168.88.0/24 max-limit=20M/100M
/queue/simple/add name=server parent=lan target=192.168.88.50/32 limit-at=5M/20M max-limit=20M/100M
/queue/simple/add name=others parent=lan target=192.168.88.0/24 limit-at=15M/80M max-limit=20M/100M
```

CLI reference: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple)

Set the limit of `lan` a little below the speed you really measure. The queue has to build up in your router, not at the provider. [[2]] Then test the laptop while another device downloads.

### Step 5 — Time-based limit

Remove the queues of Step 4 first. The `lan` queue has the same target and stands above, so it would take all packets, and `work-hours` would never limit anything. [[1a]]

```routeros
/queue/simple/remove [find]
/queue/simple add name=work-hours target=192.168.88.0/24 max-limit=10M/50M time=8h-18h,mon,tue,wed,thu,fri
/queue/simple/print where name=work-hours
/system/clock/print
```

| Parameter | What it does here |
| --- | --- |
| `name=work-hours` | Name of the queue. |

Full argument list: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · [`/system/clock`](https://manual.mikrotik.com/docs/cli-reference/system/clock/#system-clock)

Outside the time range, the flag `I` stands in front of the name, and the queue limits nothing. The queue uses the clock of the router (E.04). [[1f]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Step 2 speed | ~5/10 Mbps |
| Step 4 under load | Server keeps ≥ 5/20 Mbps |

## 🔄 Reset Before Method B

```routeros
/queue/simple/remove [find]
/ip/firewall/filter enable [find action=fasttrack-connection]
```

CLI reference: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

## 🪟 Method B — WinBox (GUI)

### Step 1 — FastTrack

**IP → Firewall → Filter Rules**: disable the FastTrack rule.

### Step 2 — Queue

**Queues → Simple Queues → +**: Name `laptop`, Target `192.168.88.50/32`, Max Limit upload 5M, download 10M.

### Step 3 — Watch

Open the queue's **Traffic** tab during a speed test.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Re-enable FastTrack when finished.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No limit | FastTrack on | Disable it. [[1d]] |
| Wrong queue matches | Order | Specific above general. [[1c]] |
| Upload and download swapped | Order in `max-limit` | Upload first. [[1a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- FastTrack bypasses simple queues, so it is disabled for this lesson.

## 🔬 Evidence from My Other Labs

The same kinds of limits were measured on CHR with the bandwidth test:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| No queue | 1,016.4 / 990.6 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| `max-limit=256k/512k` | 211.0 / 465.9 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| Burst to 512k, threshold 192k, 16 s | Peak of about 480k, then 212.1 / 239.0 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `target=` + `max-limit=up/down` | Basic limit [[1g]] |
| First match from top | Order [[1a]] |
| `parent=` + `limit-at` | Shared total with guarantees [[1e]] |
| `time=` | Active hours [[1f]] |

## 💡 Key Takeaways

- Disable or exclude FastTrack before testing queues.
- Order simple queues from specific to general.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. `max-limit=5M/25M` on a TV. Which number limits the video stream?</b></summary>

`25M`. The second value is the download of the target. [[1a]]

</details>

<details>
<summary><b>2. The `lan` queue stands above the `server` queue. What limit does the server get?</b></summary>

The one of `lan`. The first matching queue gets the packet, and all following queues are skipped. [[1a]]

</details>

<details>
<summary><b>3. Two queues without a parent both have `limit-at`. Which one is guaranteed?</b></summary>

Neither. `limit-at` has an effect only between queues with the same parent. [[1e]]

</details>

<details>
<summary><b>4. A queue has threshold 1500k, burst time 16 s, and burst limit 4M. How long is the longest burst?</b></summary>

6 seconds: 1.5 × 16 / 4. [[3b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Simple Queue](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/): [[1a]] top of the page · [[1b]] Limit a network · [[1c]] Give one device a different limit · [[1d]] Before you start: FastTrack · [[1e]] Guarantee a rate for one device · [[1f]] Limit at certain hours · [[1g]] Limit one device · [[1h]] Limit upload and download together
2. [RouterOS Manual — CoDel and FQ-CoDel](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/codel-fq-codel/): [[2]] Limit an Internet connection with FQ-CoDel
3. [RouterOS Manual — Queue Burst](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-burst/): [[3a]] top of the page · [[3b]] Burst-time=16s
4. [RouterOS Manual — CHR: Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/): [[4]] CHR License Levels

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/ "Simple Queue › top of the page"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#limit-a-network "Simple Queue › Limit a network"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#give-one-device-a-different-limit "Simple Queue › Give one device a different limit"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#before-you-start-fasttrack "Simple Queue › Before you start: FastTrack"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#guarantee-a-rate-for-one-device "Simple Queue › Guarantee a rate for one device"
[1f]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#limit-at-certain-hours "Simple Queue › Limit at certain hours"
[1g]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#limit-one-device "Simple Queue › Limit one device"
[1h]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#limit-upload-and-download-together "Simple Queue › Limit upload and download together"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/codel-fq-codel/#limit-an-internet-connection-with-fq-codel "CoDel and FQ-CoDel › Limit an Internet connection with FQ-CoDel"
[3a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-burst/ "Queue Burst › top of the page"
[3b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-burst/#burst-time16s "Queue Burst › Burst-time=16s"
[4]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels "CHR: Licensing › CHR License Levels"

---

**Previous:** [K.01 — Queue Concepts and HTB](../01-queue-concepts-and-htb/README.md) · **Next:** [K.03 — PCQ Fair Sharing](../03-pcq-fair-sharing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
