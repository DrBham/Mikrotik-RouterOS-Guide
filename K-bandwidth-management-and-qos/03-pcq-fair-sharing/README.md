<div align="center">

# PCQ Fair Sharing

*Chapter K — Bandwidth Management & QoS | Topic K.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 7 QoS](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — queue types, one simple queue for the whole network (PCQ), PCQ rate and size · [MTCTCE › Module 3 Quality of Service](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — queue types: FIFO, SFQ, RED, PCQ

</div>

## 📝 Overview

Writing one simple queue per device does not scale. Per Connection Queue (PCQ) gives every device its own limit with a single queue. This topic sets a 10 Mbps download and 5 Mbps upload per device for the whole LAN.

## 🎯 Why This Matters

Cafés, boarding houses, and offices want "everyone gets the same share" without maintaining a list of addresses. PCQ does exactly that, and new devices are covered automatically.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [K.02 — Simple Queues](../02-simple-queues/README.md) | Simple queues and FastTrack. |

## 📚 Theory

### Queue types

A queue's `queue` setting chooses its algorithm, or queue type. Types include FIFO (`pfifo`, `bfifo`), `sfq`, `pcq`, `codel`, `fq-codel`, and `cake`. [[1a]] A simple queue has two types (upload and download); a queue tree has one. [[1b]]

| Type | How it treats the packets | Good for |
| --- | --- | --- |
| `pfifo`, `bfifo` | One line, first in, first out. When it is full, new packets are dropped. [[3]] | One device or one server |
| `red` | One line that drops packets at random before it is full [[4]] | Telling senders early to slow down |
| `sfq` | A line for each flow; the flows take turns [[5]] | Sharing fairly without a rate for each device |
| `pcq` | A line for each address or port, each with its own rate limit [[6a]] | The same limit or share for each device |
| `fq-codel` | A line for each flow; drops packets that wait too long [[7]] | A shared internet connection with little delay |
| `cake` | A line for each flow and each host, with its own shaper [[8]] | The same, with more settings |

The difference is easy to feel. While one transfer filled a 20 Mbps limit, a ping from another device took about 30 ms with a FIFO queue of 50 packets, and about 1 ms with PCQ, FQ-CoDel, or CAKE. [[1c]]

### PCQ

PCQ gives every device on a network its own speed limit with one queue. [[2a]] It splits traffic into sub-streams by a classifier and limits each sub-stream to `pcq-rate`. [[2a]]

| Direction | `pcq-classifier` | Why |
| --- | --- | --- |
| Download | `dst-address` | Downloads are addressed to the LAN device [[2b]] |
| Upload | `src-address` | Uploads come from the LAN device [[2b]] |

`pcq-limit` is the queue size in KiB, not a speed. [[2b]] RouterOS also ships default types `pcq-upload-default` and `pcq-download-default`. [[1d]]

### The manual's example

```routeros
/queue/type add name=PCQ_download kind=pcq pcq-rate=10M pcq-classifier=dst-address
/queue/type add name=PCQ_upload kind=pcq pcq-rate=5M pcq-classifier=src-address
/queue/simple add name=lan-pcq target=192.168.88.0/24 queue=PCQ_upload/PCQ_download
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name that queues refer to. |
| `name=lan-pcq` | Name of the queue. |
| `target=192.168.88.0/24` | The addresses that are limited; what they send counts as upload. |

Full argument list: [`/queue/type`](https://manual.mikrotik.com/docs/cli-reference/queue/type/#queue-type) · [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · Source: [[2b]]

FastTrack must be disabled first, as in K.02. [[2c]]

### Share the line instead of capping each device

With `pcq-rate=0`, a sub-stream has no limit of its own. All active devices share the `max-limit` of the queue, and a device that is alone gets all of it. The default types already work this way [[6b]]:

```routeros
/queue/simple/add name=lan target=192.168.88.0/24 max-limit=20M/100M queue=pcq-upload-default/pcq-download-default
```

| Parameter | What it does here |
| --- | --- |
| `name=lan` | Name of the queue. |

Full argument list: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple)

| | `pcq-rate=10M` | `pcq-rate=0` with `max-limit=100M` |
| --- | --- | --- |
| One active device | 10 Mbps | 100 Mbps |
| Four active devices | 10 Mbps each | About 25 Mbps each |

PCQ counts packets, not bytes, so a device that sends larger packets gets a larger part. [[6b]]

### How it connects

```text
Builds on   K.02 Simple Queues
This topic  K.03 PCQ Fair Sharing
Leads to    K.04 Queue Tree with Mangle
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite or a CHR, default configuration + A.03 |
| Clients | Laptop and a phone |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. The free license sends at most 1 Mbit/s on each interface [[9]], so use limits below that, for example 256k and 512k. Create the load with a second CHR and a bandwidth test (Q.06). |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>PCQ per device"]
    R -.-|"wlan1"| PH["Phone"]
```

## 💻 Method A — CLI

### Step 1 — Disable FastTrack

```routeros
/ip/firewall/filter disable [find action=fasttrack-connection]
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[2c]]

### Step 2 — Queue types

```routeros
/queue/type add name=PCQ_download kind=pcq pcq-rate=10M pcq-classifier=dst-address
/queue/type add name=PCQ_upload kind=pcq pcq-rate=5M pcq-classifier=src-address
```

CLI reference: [`/queue/type`](https://manual.mikrotik.com/docs/cli-reference/queue/type/#queue-type) · Source: [[2b]]

### Step 3 — One queue for the LAN

```routeros
/queue/simple add name=lan-pcq target=192.168.88.0/24 queue=PCQ_upload/PCQ_download
```

CLI reference: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · Source: [[2d]]

### Step 4 — Test with two devices

Run speed tests on both devices at the same time, then on one alone. Each is capped at about 10/5 Mbps in both cases, if your internet connection is fast enough for both. In the output, look at `pcq-queues`: it shows how many devices upload and download at the moment. [[2d]]

```routeros
/queue/simple print stats
```

CLI reference: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · Source: [[2d]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| One device | ~10 down / 5 up |
| Two devices together | Each ~10 / 5 |
| `pcq-queues` while both devices are busy | `2/2` or more |

## 🔄 Reset Before Method B

```routeros
/queue/simple remove lan-pcq
/queue/type remove [find name~"PCQ_"]
/ip/firewall/filter enable [find action=fasttrack-connection]
```

CLI reference: [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · [`/queue/type`](https://manual.mikrotik.com/docs/cli-reference/queue/type/#queue-type) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Queue types

**Queues → Queue Types → +**: Type Name `PCQ_download`, Kind `pcq`, Rate `10M`, Classifier `Dst. Address`. Repeat for upload with `Src. Address`, 5M.

### Step 2 — Simple queue

**Queues → Simple Queues → +**: Target `192.168.88.0/24`; Advanced tab: Queue Type upload `PCQ_upload`, download `PCQ_download`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Re-enable FastTrack when finished.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| All devices share 10 Mbps total | Classifier wrong (e.g. none) | Use `dst-address` / `src-address`. [[2b]] |
| No limit | FastTrack on | Disable it. [[2c]] |
| Upload and download swapped | Order in `queue=` | Upload type first. [[2d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Speed tests from a browser vary; repeat them and compare averages.

## 🔬 Evidence from My Other Labs

PCQ was measured with several devices behind one limit:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Branch PC, 128k per address, 512k in total | 104.1 / 103.4 kbps | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| Headquarters PC at the same time | 119.4 kbps download | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| Two PCs behind the branch router | `pcq-queues=2/2` | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `kind=pcq pcq-rate=` | Per-sub-stream limit [[2b]] |
| `pcq-classifier=dst-address` / `src-address` | Per device, down / up [[2b]] |
| `pcq-limit` | Queue size, not speed [[2b]] |
| `queue=UP/DOWN` | Simple queue types [[2d]] |

## 💡 Key Takeaways

- One PCQ queue replaces a queue per device.
- Classify downloads by destination and uploads by source.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why is the classifier `dst-address` for downloads?</b></summary>

A download is addressed to the LAN device, so its address separates one device from another. [[6a]]

</details>

<details>
<summary><b>2. PCQ runs on a router that also does NAT. Do all uploads look like one device?</b></summary>

No. PCQ classifies by the address of the device, even when the router translates it. [[6a]]

</details>

<details>
<summary><b>3. A guest starts a big download, and calls of other people begin to stutter. Which queue type caused it, `pfifo` or `fq-codel`?</b></summary>

`pfifo`. All packets wait in the same line behind the download. [[1c]]

</details>

<details>
<summary><b>4. You set `pcq-limit=10000` to allow 10 Mbps. What did you really change?</b></summary>

The size of the queue for each device, in KiB. The rate is `pcq-rate`. [[2b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Queue Types](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/): [[1a]] Kinds · [[1b]] top of the page · [[1c]] How the kinds differ under load · [[1d]] Default queue types
2. [RouterOS Manual — PCQ example](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/pcq-example/): [[2a]] top of the page · [[2b]] Step 1: add PCQ in Queue Types · [[2c]] Limit every device on a LAN · [[2d]] Simple Queues option
3. [RouterOS Manual — FIFO queue types](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/pfifo-bfifo/)
4. [RouterOS Manual — RED](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/red/)
5. [RouterOS Manual — SFQ](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/sfq/)
6. [RouterOS Manual — PCQ](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/pcq/): [[6a]] top of the page · [[6b]] Share a rate equally between devices
7. [RouterOS Manual — CoDel and FQ-CoDel](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/codel-fq-codel/)
8. [RouterOS Manual — CAKE](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/cake/)
9. [RouterOS Manual — CHR: Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/): [[9]] CHR License Levels

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/#kinds "Queue Types › Kinds"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/ "Queue Types › top of the page"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/#how-the-kinds-differ-under-load "Queue Types › How the kinds differ under load"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/#default-queue-types "Queue Types › Default queue types"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/pcq-example/ "PCQ example › top of the page"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/pcq-example/#step-1-add-pcq-in-queue-types "PCQ example › Step 1: add PCQ in Queue Types"
[2c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/pcq-example/#limit-every-device-on-a-lan "PCQ example › Limit every device on a LAN"
[2d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/pcq-example/#simple-queues-option "PCQ example › Simple Queues option"
[3]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/pfifo-bfifo/ "FIFO queue types › top of the page"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/red/ "RED › top of the page"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/sfq/ "SFQ › top of the page"
[6a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/pcq/ "PCQ › top of the page"
[6b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/pcq/#share-a-rate-equally-between-devices "PCQ › Share a rate equally between devices"
[7]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/codel-fq-codel/ "CoDel and FQ-CoDel › top of the page"
[8]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-types/cake/ "CAKE › top of the page"
[9]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels "CHR: Licensing › CHR License Levels"

---

**Previous:** [K.02 — Simple Queues](../02-simple-queues/README.md) · **Next:** [K.04 — Queue Tree with Mangle](../04-queue-tree-with-mangle/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
