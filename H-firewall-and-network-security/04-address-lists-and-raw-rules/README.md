<div align="center">

# Address Lists and RAW Rules

*Chapter H — Firewall & Network Security | Topic H.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — address lists, firewall logging · [MTCSE › Module 2 Firewall](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) — RAW table, SYN flood mitigation

</div>

## 📝 Overview

Address lists let one rule match many addresses, and rules can add addresses to a list automatically. RAW rules run before connection tracking, so they can drop unwanted traffic cheaply. This topic combines both: it catches hosts probing a port and blocks them for a day.

## 🎯 Why This Matters

Every internet-facing router is scanned constantly. Dropping known bad sources in RAW, before the router spends effort tracking their connections, is cheaper than dropping them in the filter.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.02 — Protecting the Router](../02-protecting-the-router/README.md) | Input chain and address lists. |
| [H.01 — Firewall Concepts and Packet Flow](../01-firewall-concepts-and-packet-flow/README.md) | RAW before connection tracking. |

## 📚 Theory

### Address lists

An address list is a named set of addresses or ranges under `/ip/firewall/address-list`. [[1a]] Static entries are saved in the configuration; entries with a `timeout` are dynamic, marked `D`, and are lost on reboot. [[1b]] The longest timeout is `35w3d13h13m56s`. [[1c]]

```routeros
/ip/firewall/address-list/add list=blocked address=203.0.113.0/24 comment="Abuse reports"
```

CLI reference: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · Source: [[1d]]

### Adding addresses from a rule

The action `add-src-to-address-list` puts the source of a matching packet into a list, with an optional `address-list-timeout`. [[1e]] The manual's example lists hosts that probe the Telnet port from the WAN, then drops everything from them [[1e]]:

```routeros
/ip/firewall/raw/add chain=prerouting action=add-src-to-address-list in-interface-list=WAN protocol=tcp dst-port=23 src-address-list=!trusted address-list=port-scanners address-list-timeout=1d comment="List hosts that probe the Telnet port"
/ip/firewall/raw/add chain=prerouting action=drop in-interface-list=WAN src-address-list=port-scanners comment="Drop listed hosts"
```

| Parameter | What it does here |
| --- | --- |
| `chain=prerouting` | Checks packets as they arrive, before connection tracking. |
| `action=add-src-to-address-list` | Adds the source address to the list named in `address-list`; the packet then continues with the next rule. |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `protocol=tcp` | Only TCP packets. |
| `dst-port=23` | Destination port 23 (Telnet). |
| `src-address-list=!trusted` | Packets whose source address is not in the `trusted` address list. |
| `action=drop` | Discards the packet without telling the sender. |
| `src-address-list=port-scanners` | Packets whose source address is in the `port-scanners` address list. |

Full argument list: [`/ip/firewall/raw`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/raw/#ip-firewall-raw)

One packet is enough to list an address, and the source address of a packet can be forged. Keep the addresses you rely on in a `trusted` list: DNS servers, VPN peers, and the gateway of your provider. [[1e]]

### RAW

RAW has only the `prerouting` and `output` chains and runs before connection tracking. [[2a]] It can `drop` early or mark traffic `notrack` to skip tracking; untracked traffic cannot be NATed, and the filter must accept the `untracked` state (the default configuration already does). [[2b]]

### Floods and SYN attacks

A rule can also list addresses by rate. The manual's DDoS example counts new connections for each pair of source and destination, and lists a pair that opens more than 32 per second. [[3a]] Know its limits:

- A flood that fills your internet connection cannot be stopped on your router. Only the provider can filter it. [[3b]]
- An attack from many sources that each stay below the rate is not detected. [[3c]]

Against SYN floods on the router's own services, turn on SYN cookies. They are off by default. [[3d]]

```routeros
/ip/settings/set tcp-syncookies=yes
```

| Parameter | What it does here |
| --- | --- |
| `tcp-syncookies=yes` | Answers with SYN cookies when the queue of half-open connections is full. |

Full argument list: [`/ip/settings`](https://manual.mikrotik.com/docs/cli-reference/ip/settings/#ip-settings)

A RAW drop is stateless: it also drops the replies to connections that your own hosts open to a listed address. [[2c]]

### How it connects

```text
H.04 lists + RAW ──► Chapter I restrict port forwards to a source list ──► Chapter M allow VPN only from known peers
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | H.02 + H.03 complete |
| Test host | A device on the upstream (WAN) network |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from H.03. Set Adapter 1 to **Bridged Adapter**. `ether1` is then part of your home network, and any device there can play the outside. |
| hAP lite | ✅ Yes | The test host is any device in the network of `ether1`. |

**Topology**

```mermaid
flowchart LR
    T["Test host<br/>on the upstream network"] ---|"WAN"| R["hAP lite<br/>address lists, RAW"]
    R ---|"LAN 192.168.88.0/24"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — A trusted list

```routeros
/ip/firewall/address-list/add list=trusted address=192.168.1.1 comment="Upstream gateway and DNS"
```

CLI reference: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list)

Replace `192.168.1.1` with the gateway that `/ip/dhcp-client/print detail` shows. The detection rule skips sources in `trusted`. [[1e]] LAN devices need no entry, because both rules match only packets from the WAN.

### Step 2 — Detection and drop rules

Enter the two RAW rules from the theory section. [[1e]]

### Step 3 — Trigger it

From the WAN-side device:

```powershell
Test-NetConnection <router-WAN-address> -Port 23
ping <router-WAN-address>
```

The port test adds the device to `port-scanners`; after that even ping fails.

### Step 4 — Inspect the list

```routeros
/ip/firewall/address-list/print where list=port-scanners
/ip/firewall/raw/print stats
```

CLI reference: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · [`/ip/firewall/raw`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/raw/#ip-firewall-raw) · Source: [[1e]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| After port 23 probe | Source in `port-scanners`, `D` flag, ~1d timeout [[1e]] |
| Ping from that host | Dropped |
| LAN traffic | Unaffected |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/raw/remove [find]
/ip/firewall/address-list/remove [find list=port-scanners]
/ip/firewall/address-list/remove [find list=trusted]
```

CLI reference: [`/ip/firewall/raw`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/raw/#ip-firewall-raw) · [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Lists

**IP → Firewall → Address Lists → +**: `trusted`, the address of your upstream gateway.

### Step 2 — RAW rules

**IP → Firewall → Raw → +**: the two rules, with Action `add src to address list` and `drop`.

### Verify (WinBox)

Trigger from the WAN side and watch **Address Lists** fill.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| You blocked yourself, or the router lost its internet access | Your address or the upstream gateway is not in `trusted` | Remove it from the list; add it to `trusted`. [[1f]] |
| List empty after reboot | Dynamic entries are not saved [[1b]] | Expected. |
| NAT broken for some traffic | `notrack` used on NATed traffic [[2b]] | Do not notrack traffic that needs NAT. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Untracked traffic cannot be NATed, so RAW `notrack` rules must not cover traffic that needs NAT.

## 🔬 Evidence from My Other Labs

Address lists were used in two other labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC in a `BLOCKED` list with a timeout | Internet 5/5 lost, gateway 5/5 replies; the entry expired after 10 minutes | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |
| Address lists by role on a provider router | 8 entries in roles such as `SITE-HQ` and `SITE-BRANCH` | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/firewall/address-list` | Named address sets [[1a]] |
| `add-src-to-address-list` + timeout | Learn bad sources automatically [[1e]] |
| RAW `prerouting` | Drop before connection tracking [[2a]] |
| `notrack` | Skip tracking; no NAT [[2a]] |

## 💡 Key Takeaways

- Lists turn many rules into one.
- RAW is the cheapest place to drop traffic you never want.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why do the rules sit in RAW and not in the filter?</b></summary>

RAW runs before connection tracking, so the router creates no connection entry for the dropped packets. [[2c]]

</details>

<details>
<summary><b>2. Someone sends one packet to port 23 with the forged address of your DNS server. What happens?</b></summary>

The server is listed, and its answers are dropped for a day, unless its address is in `trusted`. [[1e]]

</details>

<details>
<summary><b>3. A listed scanner tries again after 20 hours. When does its entry expire now?</b></summary>

A full day after the new probe. Each match resets the timeout. [[1c]]

</details>

<details>
<summary><b>4. How do you keep learned entries after a reboot, and what is the price?</b></summary>

Use `address-list-timeout=none-static`. [[1b]] The list then grows until you remove entries yourself. [[1e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Address Lists](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/): [[1a]] top of the page · [[1b]] Static and dynamic entries · [[1c]] Timeouts · [[1d]] Block traffic from a list of addresses · [[1e]] Block hosts that probe a closed port · [[1f]] View, remove and export entries
2. [RouterOS Manual — RAW](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/raw/): [[2a]] top of the page · [[2b]] Exclude traffic from connection tracking · [[2c]] Drop unwanted traffic before connection tracking
3. [RouterOS Manual — DDoS protection](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/ddos-protection/): [[3a]] How the detection works · [[3b]] top of the page · [[3c]] Limits of the detection · [[3d]] Protect against SYN floods

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/ "Address Lists › top of the page"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/#static-and-dynamic-entries "Address Lists › Static and dynamic entries"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/#timeouts "Address Lists › Timeouts"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/#block-traffic-from-a-list-of-addresses "Address Lists › Block traffic from a list of addresses"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/#block-hosts-that-probe-a-closed-port "Address Lists › Block hosts that probe a closed port"
[1f]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/#view-remove-and-export-entries "Address Lists › View, remove and export entries"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/raw/ "RAW › top of the page"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/raw/#exclude-traffic-from-connection-tracking "RAW › Exclude traffic from connection tracking"
[2c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/raw/#drop-unwanted-traffic-before-connection-tracking "RAW › Drop unwanted traffic before connection tracking"
[3a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/ddos-protection/#how-the-detection-works "DDoS protection › How the detection works"
[3b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/ddos-protection/ "DDoS protection › top of the page"
[3c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/ddos-protection/#limits-of-the-detection "DDoS protection › Limits of the detection"
[3d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/ddos-protection/#protect-against-syn-floods "DDoS protection › Protect against SYN floods"

---

**Previous:** [H.03 — Protecting the LAN](../03-protecting-the-lan/README.md) · **Next:** [H.05 — Brute-Force Protection](../05-brute-force-protection/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
