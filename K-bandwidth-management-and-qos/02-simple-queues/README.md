<div align="center">

# Simple Queues

*Chapter K — Bandwidth Management & QoS | Topic K.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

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

`target` is an address, network, or interface. "Upload" is traffic the target sends, and `max-limit=5M/25M` gives upload first, then download. [1]

### Order

The router checks simple queues from the top of the list, and a packet is handled by the first queue that matches it. [1] Specific queues must be above general ones, or added with `place-before`. [1]

### FastTrack

The default configuration's FastTrack rule bypasses simple queues. The manual disables it before using them [1]:

```routeros
/ip/firewall/filter disable [find action=fasttrack-connection]
```

### Parent and children

Children of a parent share the parent's `max-limit`; `limit-at` is only effective between queues with the same parent. [1] The manual's example: [1]

```routeros
/queue/simple add name=lan target=192.168.88.0/24 max-limit=20M/100M
/queue/simple add name=server parent=lan target=192.168.88.10/32 limit-at=5M/20M max-limit=20M/100M
/queue/simple add name=others parent=lan target=192.168.88.0/24 limit-at=15M/80M max-limit=20M/100M
```

### Time

`time=8h-18h,mon,tue,wed,thu,fri` makes a queue active only during those hours. [1]

### How it connects

```text
Builds on   K.01 Queue Concepts and HTB · E.01 DHCP Static Leases and Options
This topic  K.02 Simple Queues
Leads to    K.03 PCQ Fair Sharing · K.05 Kid Control
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, `TODO` version, default configuration + A.03 |
| Client | Laptop `192.168.88.50` (static lease) |
| Test | A browser speed test |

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

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/01-fasttrack-off.png`

### Step 2 — Limit one device

```routeros
/queue/simple add name=laptop target=192.168.88.50/32 max-limit=5M/10M
```

[1] Run a speed test: about 5 Mbps up, 10 Mbps down.

`TODO` 📷 *Screenshot pending:* `images/cli/02-limit.png`

### Step 3 — Watch it

```routeros
/queue/simple print stats where name=laptop
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/03-stats.png`

### Step 4 — Parent and children

Replace the queue with the manual's parent/child structure, adapted: `server` = `192.168.88.50/32`. Test while another device downloads. [1]

`TODO` 📷 *Screenshot pending:* `images/cli/04-parent-child.png`

### Step 5 — Time-based limit

```routeros
/queue/simple add name=work-hours target=192.168.88.0/24 max-limit=10M/50M time=8h-18h,mon,tue,wed,thu,fri
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/05-time.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Step 2 speed | ~5/10 Mbps | `TODO` |
| Step 4 under load | Server keeps ≥ 5/20 Mbps | `TODO` |

## 🔄 Reset Before Method B

```routeros
/queue/simple/remove [find]
/ip/firewall/filter enable [find action=fasttrack-connection]
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — FastTrack

**IP → Firewall → Filter Rules**: disable the FastTrack rule.

### Step 2 — Queue

**Queues → Simple Queues → +**: Name `laptop`, Target `192.168.88.50/32`, Max Limit upload 5M, download 10M.

`TODO` 📷 *Screenshot pending:* `images/gui/02-queue.png`

### Step 3 — Watch

Open the queue's **Traffic** tab during a speed test.

`TODO` 📷 *Screenshot pending:* `images/gui/03-traffic.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Re-enable FastTrack when finished.

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No limit | FastTrack on | Disable it. [1] |
| Wrong queue matches | Order | Specific above general. [1] |
| Upload and download swapped | Order in `max-limit` | Upload first. [1] |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- FastTrack bypasses simple queues, so it is disabled for this lesson.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `target=` + `max-limit=up/down` | Basic limit [1] |
| First match from top | Order [1] |
| `parent=` + `limit-at` | Shared total with guarantees [1] |
| `time=` | Active hours [1] |

## 💡 Key Takeaways

- Disable or exclude FastTrack before testing queues.
- Order simple queues from specific to general.

## 📖 References

1. [RouterOS Manual — Simple Queue](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/)

---

**Previous:** [K.01 — Queue Concepts and HTB](../01-queue-concepts-and-htb/README.md) · **Next:** [K.03 — PCQ Fair Sharing](../03-pcq-fair-sharing/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
