<div align="center">

# Protecting the LAN

*Chapter H — Firewall & Network Security | Topic H.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — protecting LAN devices (forward chain), FastTrack

</div>

## 📝 Overview

H.02 protected the router. This topic writes the `forward` chain, which protects the devices behind it: it speeds up established traffic with FastTrack, drops invalid packets, allows only useful ICMP, and drops new connections from the WAN unless they were port-forwarded.

## 🎯 Why This Matters

NAT alone hides the LAN only by accident: it does not decide what is allowed. A proper forward chain makes the policy explicit, and it is what keeps port forwards (Chapter I) from opening more than intended.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.02 — Protecting the Router](../02-protecting-the-router/README.md) | Input chain done; same lab. |

## 📚 Theory

### The manual's first forward rules

```routeros
/ip/firewall/filter add chain=forward action=fasttrack-connection connection-state=established,related comment="FastTrack"
/ip/firewall/filter add chain=forward action=accept connection-state=established,related,untracked comment="Accept established, related, untracked"
/ip/firewall/filter add chain=forward action=drop connection-state=invalid log=yes log-prefix=invalid comment="Drop invalid"
/ip/firewall/filter add chain=forward action=jump jump-target=icmp protocol=icmp comment="Jump to ICMP filters"
```

| Parameter | What it does here |
| --- | --- |
| `action=fasttrack-connection` | Turns on FastTrack for the connection, so its later packets take a faster path through the router. |
| `connection-state=established,related` | Packets that belong or relate to a connection the router already knows. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `connection-state=established,related,untracked` | Packets of known connections, or packets excluded from connection tracking. |
| `action=drop` | Discards the packet without telling the sender. |
| `connection-state=invalid` | Packets that connection tracking cannot assign to any connection. |
| `log=yes` | Writes a log entry for every matching packet. |
| `log-prefix=invalid` | Text placed in front of those log entries, so they are easy to find. |
| `action=jump` | Continues in the chain named by `jump-target`. |
| `jump-target=icmp` | The chain where checking continues, here `icmp`. |
| `protocol=icmp` | Only ICMP packets, such as ping. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1a]]

FastTrack must be followed by an accept rule for the same states, because not all packets of a FastTracked connection take the fast path. Without the accept rule, those packets reach the remaining rules of the chain. [[2a]]

### An ICMP chain

`jump` sends ICMP to a user-defined chain called `icmp`, where only needed types are accepted: echo reply and request, unreachable messages, fragmentation required, time exceeded, and parameter problem. Everything else is dropped. [[1b]]

```routeros
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=0:0 comment="Echo reply"
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=3:0 comment="Net unreachable"
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=3:1 comment="Host unreachable"
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=3:4 comment="Fragmentation required"
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=8:0 comment="Echo request"
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=11:0 comment="Time exceeded"
/ip/firewall/filter add chain=icmp action=accept protocol=icmp icmp-options=12:0 comment="Parameter problem"
/ip/firewall/filter add chain=icmp action=drop comment="Drop all other types"
```

| Parameter | What it does here |
| --- | --- |
| `icmp-options=0:0` | ICMP type and code 0:0: echo reply, the answer to a ping. |
| `icmp-options=3:0` | ICMP type and code 3:0: network unreachable. |
| `icmp-options=3:1` | ICMP type and code 3:1: host unreachable. |
| `icmp-options=3:4` | ICMP type and code 3:4: fragmentation needed, which path MTU discovery depends on. |
| `icmp-options=8:0` | ICMP type and code 8:0: echo request, a ping. |
| `icmp-options=11:0` | ICMP type and code 11:0: time exceeded, which traceroute depends on. |
| `icmp-options=12:0` | ICMP type and code 12:0: parameter problem. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1b]]

The type numbers are the ICMP types from B.07: 0 echo reply, 3 unreachable, 8 echo request, 11 time exceeded. [[3]]

### Dropping unsolicited traffic from the WAN

One rule drops new connections from the WAN that were not destination-NATed, so only port forwards (Chapter I) can open a connection inward. It has to stand above the jump. Below it, the `icmp` chain would accept an echo request first, and a host on the WAN side could ping LAN devices:

```routeros
/ip/firewall/filter add chain=forward action=drop connection-state=new connection-nat-state=!dstnat in-interface-list=WAN comment="Drop new from WAN not DSTNATed" place-before=[find comment="Jump to ICMP filters"]
```

| Parameter | What it does here |
| --- | --- |
| `connection-state=new` | Packets that start a new connection. |
| `connection-nat-state=!dstnat` | Connections that no `dstnat` rule has translated. |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `place-before=[find comment="Jump to ICMP filters"]` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1a]]

The manual's advanced firewall guide uses the same rule with the comment `defconf: drop all from WAN not DSTNATed`. It protects LAN clients from direct access by someone on the WAN side who knows the LAN range. [[4]]

> [!NOTE]
> A router with factory settings already has this rule. It is in the default configuration script that MikroTik publishes. [[5]] Compare it with `/system/default-configuration/print` on your own router (A.05).

### How it connects

```text
H.03 forward policy ──► Chapter I port forwards pass because they are dstnat ──► Chapter K FastTrack vs queues
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | H.02 complete |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from H.02. |
| hAP lite | ✅ Yes | Continue with the router from H.02. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"WAN list"| R["hAP lite<br/>forward chain"]
    R ---|"LAN list<br/>192.168.88.0/24"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — Forward rules

Turn on safe mode (Ctrl+X), then enter the four forward rules from the theory section. [[1a]]

### Step 2 — ICMP chain

Enter the eight `icmp` chain rules. [[1b]]

### Step 3 — WAN drop above the jump

Enter the "Drop new from WAN not DSTNATed" rule. Then check that it stands above "Jump to ICMP filters":

```routeros
/ip/firewall/filter/print where chain=forward
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

### Step 4 — Test and read counters

From the laptop: browse, `ping 8.8.8.8`, `tracert 8.8.8.8`. Then:

```routeros
/ip/firewall/filter/print stats where chain=forward or chain=icmp
/ip/firewall/connection/print where fasttrack
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/firewall/connection`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/connection/#ip-firewall-connection) · Source: [[1c]][[2a]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Browsing, ping, tracert | Work |
| FastTrack | Connections with the F flag [[2a]] |
| ICMP counters | "Echo request" counts. "Time exceeded" stays at 0: those packets are `related` and accepted before the jump [[1b]] |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find chain=forward]
/ip/firewall/filter/remove [find chain=icmp]
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Forward and ICMP rules

**IP → Firewall → Filter Rules → +** for each rule. For the jump rule, Action `jump`, Jump Target `icmp`. For ICMP rules, Protocol `icmp`, ICMP Options `type:code`. Drag the WAN drop above the jump rule.

### Step 2 — Counters

Add the Packets and Bytes columns; browse from the laptop and watch them.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Some websites hang | ICMP type 3:4 is dropped, so path MTU discovery fails | Check that the accept rule contains `related`, and keep "Fragmentation required". [[1b]] |
| Traceroute shows only stars | `related` is missing in the accept rule | Add it: the answers of the hops are `related` packets. [[2b]] |
| Queues stop limiting | FastTrack bypasses them [[2a]] | Chapter K. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- FastTracked connections bypass queues (Chapter K).

## 🔬 Evidence from My Other Labs

Forward filtering was tested in two other labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Branch PC pings an address it may not reach | 5 timeouts, 5 log entries from the default drop | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |
| Service forwarded with dst-nat behind the same firewall | `200 OK`, NAT counter increased | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |
| Connection list with a FastTrack rule | TCP connections carry the flags `SACFs` | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| FastTrack + accept established | Fast path, then accept the packets that do not take it [[1a]][[2a]] |
| `jump` to `icmp` chain | Allow only needed ICMP types [[1b]] |
| Drop new from WAN not dstnat | Only port forwards open inward; above the ICMP jump [[1a]] |

## 💡 Key Takeaways

- Do not drop all ICMP; parts of it keep the network working.
- Port forwards and the forward chain work together through `connection-nat-state`.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why does an accept rule for the same states follow the FastTrack rule?</b></summary>

Not all packets of a FastTracked connection take the fast path. The accept rule catches the rest. [[2a]]

</details>

<details>
<summary><b>2. Which traffic from the WAN can still open a connection to a LAN device?</b></summary>

Traffic that a dstnat rule forwarded. `connection-nat-state=!dstnat` leaves it out of the drop. [[1a]]

</details>

<details>
<summary><b>3. A traceroute works, but the "Time exceeded" counter stays at 0. Is the chain broken?</b></summary>

No. The answers are `related` to the traceroute, so the rule above the jump accepts them. [[1b]]

</details>

<details>
<summary><b>4. NAT already hides the LAN addresses. Why do you need the WAN drop?</b></summary>

NAT does not filter. Somebody on the WAN side who knows the LAN network could send packets to it directly. [[4]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[1a]] Protect the devices of the local network · [[1b]] Accept only the needed ICMP messages · [[1c]] Block a connection that is already open
2. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[2a]] FastTrack · [[2b]] Connection states
3. [RFC 792 — Internet Control Message Protocol](https://www.rfc-editor.org/rfc/rfc792.html): [[3]] Summary of Message Types
4. [RouterOS Manual — Building Advanced Firewall](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/building-advanced-firewall/): [[4]] Protect the clients
5. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[5]] defconf: drop all from WAN not DSTNATed

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-devices-of-the-local-network "Filter › Protect the devices of the local network"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#accept-only-the-needed-icmp-messages "Filter › Accept only the needed ICMP messages"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#block-a-connection-that-is-already-open "Filter › Block a connection that is already open"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#fasttrack "Connection tracking › FastTrack"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#connection-states "Connection tracking › Connection states"
[3]: https://www.rfc-editor.org/rfc/rfc792.html#page-20 "Internet Control Message Protocol › Summary of Message Types"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/building-advanced-firewall/#protect-the-clients "Building Advanced Firewall › Protect the clients"
[5]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20drop%20all%20from%20WAN%20not%20DSTNATed "default configuration script, router mode › defconf: drop all from WAN not DSTNATed"

---

**Previous:** [H.02 — Protecting the Router](../02-protecting-the-router/README.md) · **Next:** [H.04 — Address Lists and RAW Rules](../04-address-lists-and-raw-rules/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
