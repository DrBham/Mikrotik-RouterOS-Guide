<div align="center">

# Address Lists and RAW Rules

*Chapter H — Firewall & Network Security | Topic H.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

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

An address list is a named set of addresses or ranges under `/ip/firewall/address-list`. [1] Static entries are saved in the configuration; entries with a `timeout` are dynamic, marked `D`, and are lost on reboot. [1] The longest timeout is `35w3d13h13m56s`. [1]

```routeros
/ip/firewall/address-list/add list=blocked address=203.0.113.0/24 comment="Abuse reports"
```

Source: [1]

### Adding addresses from a rule

The action `add-src-to-address-list` puts the source of a matching packet into a list, with an optional `address-list-timeout`. [1] The manual's example lists hosts that probe the Telnet port from the WAN, then drops everything from them [1]:

```routeros
/ip/firewall/raw/add chain=prerouting action=add-src-to-address-list in-interface-list=WAN protocol=tcp dst-port=23 src-address-list=!trusted address-list=port-scanners address-list-timeout=1d comment="List hosts that probe the Telnet port"
/ip/firewall/raw/add chain=prerouting action=drop in-interface-list=WAN src-address-list=port-scanners comment="Drop listed hosts"
```

### RAW

RAW has only the `prerouting` and `output` chains and runs before connection tracking. [2] It can `drop` early or mark traffic `notrack` to skip tracking; untracked traffic cannot be NATed, and the filter must accept the `untracked` state (the default configuration already does). [2]

### How it connects

```text
H.04 lists + RAW ──► Chapter I restrict port forwards to a source list ──► Chapter M allow VPN only from known peers
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | H.02 + H.03 complete |
| Test host | A device on the upstream (WAN) network |

**Topology**

```mermaid
flowchart LR
    T["Test host<br/>on the upstream network"] ---|"WAN"| R["hAP lite<br/>address lists, RAW"]
    R ---|"LAN 192.168.88.0/24"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — A trusted list

```routeros
/ip/firewall/address-list/add list=trusted address=192.168.88.0/24
```

Source: [1]

The detection rule skips sources in `trusted`.

### Step 2 — Detection and drop rules

Enter the two RAW rules from the theory section. [1]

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

Source: [1]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| After port 23 probe | Source in `port-scanners`, `D` flag, ~1d timeout [1] |
| Ping from that host | Dropped |
| LAN traffic | Unaffected |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/raw/remove [find]
/ip/firewall/address-list/remove [find list=port-scanners]
/ip/firewall/address-list/remove [find list=trusted]
```

## 🪟 Method B — WinBox (GUI)

### Step 1 — Lists

**IP → Firewall → Address Lists → +**: `trusted`, `192.168.88.0/24`.

### Step 2 — RAW rules

**IP → Firewall → Raw → +**: the two rules, with Action `add src to address list` and `drop`.

### Verify (WinBox)

Trigger from the WAN side and watch **Address Lists** fill.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| You blocked yourself | Your address not in `trusted` | Remove it from the list; add it to `trusted`. [1] |
| List empty after reboot | Dynamic entries are not saved [1] | Expected. |
| NAT broken for some traffic | `notrack` used on NATed traffic [2] | Do not notrack traffic that needs NAT. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Untracked traffic cannot be NATed, so RAW `notrack` rules must not cover traffic that needs NAT.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/firewall/address-list` | Named address sets [1] |
| `add-src-to-address-list` + timeout | Learn bad sources automatically [1] |
| RAW `prerouting` | Drop before connection tracking [2] |
| `notrack` | Skip tracking; no NAT [2] |

## 💡 Key Takeaways

- Lists turn many rules into one.
- RAW is the cheapest place to drop traffic you never want.

## 📖 References

1. [RouterOS Manual — Address Lists](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/address-lists/)
2. [RouterOS Manual — RAW](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/raw/)

---

**Previous:** [H.03 — Protecting the LAN](../03-protecting-the-lan/README.md) · **Next:** [H.05 — Brute-Force Protection](../05-brute-force-protection/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
