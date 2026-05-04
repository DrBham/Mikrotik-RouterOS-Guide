<div align="center">

# Queue Tree with Mangle

*Chapter K — Bandwidth Management & QoS | Topic K.04*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

Queue trees select traffic by packet mark instead of address, so they can prioritise by type of traffic. This topic marks voice traffic with mangle and gives it priority on the upload link, following the manual's example.

## 🎯 Why This Matters

A video call breaks up when someone uploads a large file. Prioritising the call's packets on the upload link fixes that, and the same pattern works for games, VoIP, or remote desktop.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [K.01 — Queue Concepts and HTB](../01-queue-concepts-and-htb/README.md) | HTB and priority. |
| [H.01 — Firewall Concepts and Packet Flow](../../H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | Where mangle runs. |

## 📚 Theory

### Mangle marks

Mangle marks packets, connections, and routes; the marks exist only inside the router. [1] Marking the connection first and then its packets is cheaper than examining every packet. [1] `passthrough=no` stops processing further mangle rules for that packet. [1]

### Queue trees

A queue tree selects traffic by `packet-mark`; its `parent` is an interface, `global`, or another queue. [2] `no-mark` matches packets without a mark. [2] Queue trees have no order: each packet goes to the queue with its mark. [2]

### FastTrack and queue trees

FastTracked packets skip mangle and queues with `parent=global`; queues whose parent is an interface still limit them. [2] The manual restricts FastTrack to unmarked connections so marked traffic is queued: [2]

```routeros
/ip/firewall/filter set [find action=fasttrack-connection] connection-mark=no-mark
```

### The manual's voice example

```routeros
/ip/firewall/mangle add chain=forward dscp=46 connection-mark=no-mark action=mark-connection new-connection-mark=voice
/ip/firewall/mangle add chain=postrouting out-interface-list=WAN connection-mark=voice action=mark-packet new-packet-mark=voice passthrough=no
/queue/tree add name=upload parent=ether1 max-limit=20M
/queue/tree add name=upload-voice parent=upload packet-mark=voice priority=1 limit-at=2M max-limit=20M
/queue/tree add name=upload-other parent=upload packet-mark=no-mark priority=8 limit-at=18M max-limit=20M
```

Source: [2]

DSCP 46 is the value many VoIP phones put on voice packets; the manual's mangle page also shows a rule that sets it. [1]

### How it connects

```text
Builds on   K.01 Queue Concepts and HTB · H.01 Firewall Concepts and Packet Flow
This topic  K.04 Queue Tree with Mangle
Leads to    N.02 PCC Load Balancing
```

## 📖 References

1. [RouterOS Manual — Mangle](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/mangle/)
2. [RouterOS Manual — Queue Tree](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/queue-tree/)
3. [RouterOS Manual — HTB (Hierarchical Token Bucket)](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/htb-hierarchical-token-bucket/)
4. [RouterOS Manual — Scripting (Common commands)](https://manual.mikrotik.com/docs/developer-guides/scripting/)

---

**Previous:** [K.03 — PCQ Fair Sharing](../03-pcq-fair-sharing/README.md) · **Next:** [K.05 — Kid Control](../05-kid-control/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
