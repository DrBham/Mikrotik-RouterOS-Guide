<div align="center">

# Protecting the Router

*Chapter H — Firewall & Network Security | Topic H.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — protecting the router (input chain) · [MTCSE › Module 2 Firewall](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) — best practices for management access, ICMP filtering

</div>

## 📝 Overview

Starting from the Chapter C router (empty configuration plus WAN, LAN, and NAT), this topic writes the `input` chain that protects the router itself, following the rules in MikroTik's firewall guide.

## 🎯 Why This Matters

The Chapter C build has no input filter at all, so every service on the router is reachable from the WAN. This topic closes that gap and shows why the order of five short rules matters.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.01 — Firewall Concepts and Packet Flow](../01-firewall-concepts-and-packet-flow/README.md) | Chains, order, states. |
| [C.06 — NAT Masquerade](../../C-basic-internet-connectivity/06-nat-masquerade/README.md) | The router being protected. |
| [A.04 — RouterOS CLI Basics](../../A-mikrotik-fundamentals/04-routeros-cli-basics/README.md) | Safe mode. |

## 📚 Theory

### The manual's input rules

MikroTik's firewall guide protects the router with an address list of management addresses and five `input` rules [[1a]]:

```routeros
/ip/firewall/address-list add list=allowed_to_router address=192.168.88.2-192.168.88.254
/ip/firewall/filter add chain=input action=accept connection-state=established,related,untracked comment="Accept established, related, untracked"
/ip/firewall/filter add chain=input action=drop connection-state=invalid comment="Drop invalid"
/ip/firewall/filter add chain=input action=accept src-address-list=allowed_to_router in-interface-list=LAN comment="Accept from the management addresses"
/ip/firewall/filter add chain=input action=accept protocol=icmp comment="Accept ICMP"
/ip/firewall/filter add chain=input action=drop comment="Drop everything else"
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `connection-state=established,related,untracked` | Packets of known connections, or packets excluded from connection tracking. |
| `action=drop` | Discards the packet without telling the sender. |
| `connection-state=invalid` | Packets that connection tracking cannot assign to any connection. |
| `src-address-list=allowed_to_router` | Packets whose source address is in the `allowed_to_router` address list. |
| `in-interface-list=LAN` | Packets that arrive on an interface in the `LAN` list. |
| `protocol=icmp` | Only ICMP packets, such as ping. |

Full argument list: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

| Rule | Why |
| --- | --- |
| Accept established/related/untracked | Replies to the router's own connections (DNS, NTP, updates) [[2]] |
| Drop invalid | Packets that belong to nothing [[2]] |
| Accept from management addresses on LAN | Your access to WinBox, SSH, DNS |
| Accept ICMP | Ping and the ICMP errors that make the network work [[1a]] |
| Drop everything else | Default deny |

### Lockout risk

The last rule drops everything not accepted above, including your own WinBox session if your address is not in the list or your interface is not in `LAN`. The manual warns about this and suggests safe mode. [[1a]]

### DNS from the WAN

The final drop also covers DNS from the WAN, so the separate rules from C.06 become redundant but harmless. [[3]]

### What these rules do not cover

**IPv6.** An IPv4 rule does not stop IPv6 traffic. [[1b]] The Chapter C build has no IPv6 rules. Turn IPv6 off until you build that firewall in P.04 [[5]]:

```routeros
/ipv6/settings/set disable-ipv6=yes
```

| Parameter | What it does here |
| --- | --- |
| `disable-ipv6=yes` | Turns IPv6 off for the whole router. |

Full argument list: [`/ipv6/settings`](https://manual.mikrotik.com/docs/cli-reference/ipv6/settings/#ipv6-settings)

**MAC WinBox and MAC Telnet.** They work on Layer 2, so IP firewall rules do not stop them. [[6]] Limit them to the `LAN` list, as in A.06.

**DHCP.** The last rule looks as if it would block new clients, which have no address yet. It does not: the DHCP server works without a firewall rule. [[1c]]

### How it connects

```text
Builds on   H.01 Firewall Concepts and Packet Flow · C.06 NAT Masquerade · A.04 RouterOS CLI Basics
This topic  H.02 Protecting the Router
Leads to    H.03 Protecting the LAN · H.04 Address Lists and RAW Rules · M.02 WireGuard Site-to-Site · P.04 IPv6 Firewall · Q.03 SNMP Monitoring
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Chapter C build (C.02 + C.05 + C.06), lists `WAN` and `LAN` |
| Laptop | ether2, `192.168.88.x` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Build chapter C on it first. Do not use the start file: it already has these rules. |
| hAP lite | ✅ Yes | Build chapter C on it first. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"WAN list"| R["hAP lite<br/>input chain"]
    R ---|"LAN list, ether2<br/>192.168.88.0/24"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — Turn on safe mode

Press Ctrl+X. [[4]]

### Step 2 — Add the address list and rules

Enter the six commands from the theory section, in order. [[1a]]

### Step 3 — Check the order and counters

```routeros
/ip/firewall/filter/print stats
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1d]]

The established rule should count most packets.

### Step 4 — Leave safe mode

If WinBox and SSH still work, press Ctrl+X again to keep the changes. [[4]]

### Step 5 — Test from the WAN side

From a device on the upstream network, try to reach the router's WAN address on port 8291 (WinBox) or 22 (SSH). Both should fail, while ping succeeds.

```powershell
Test-NetConnection <router-WAN-address> -Port 8291
```

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| WinBox from LAN | Works |
| WinBox/SSH from WAN | Fails |
| Ping router from WAN | Works (ICMP accepted) |
| LAN internet | Still works (forward chain untouched) |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find chain=input]
/ip/firewall/address-list/remove [find list=allowed_to_router]
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list)

> [!WARNING]
> The router has no input filter now. Unplug the WAN until the rules of Method B are in place.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Safe mode

Click **Safe Mode** in WinBox.

### Step 2 — Address list

**IP → Firewall → Address Lists → +**: Name `allowed_to_router`, Address `192.168.88.2-192.168.88.254`.

### Step 3 — Filter rules

**IP → Firewall → Filter Rules → +** five times, matching the CLI rules. Check the order in the list.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Click **Safe Mode** again to keep the changes.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| WinBox disconnects after the last rule | Your address or interface not allowed | Safe mode undoes it; fix the list or `LAN` membership. [[1a]] |
| Router cannot resolve names or update | Established rule missing or below the drop | Order matters. [[1e]] |
| No rule counts anything | Rules in `forward` instead of `input` | H.01. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Testing from the WAN uses a device on the upstream network, not the real internet.

## 🔬 Evidence from My Other Labs

The same input policy was tested on a CHR router:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Ping from the provider side to the WAN address | 3/3 lost, logged with `DROP-IN input: in:ether3` | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |
| WinBox session through the management rule | Stayed connected | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |
| Drop counter of the input chain | 35 packets | [MTCNA LAB-04](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-04%20Firewall%20Fundamental/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Established/related first, invalid drop second | Standard start [[1f]][[2]] |
| Address list for management | Who may reach the router [[1a]] |
| Accept ICMP | Keep ping and errors working [[1a]] |
| Final drop | Default deny for `input` [[1a]] |
| Safe mode | Undo if you lock yourself out [[4]] |

## 💡 Key Takeaways

- Always work in safe mode when changing input rules.
- The router should answer management only from the LAN.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You add the final drop rule first, before the others. What happens to your WinBox session?</b></summary>

It is cut, because no rule above accepts its packets. With safe mode on, the router undoes the change when the session ends. [[4]]

</details>

<details>
<summary><b>2. Why does the management rule check the interface list and not only the address list?</b></summary>

A packet from the internet can claim to have a LAN address. The interface check rejects it. [[1a]]

</details>

<details>
<summary><b>3. The router can ping `1.1.1.1`, but it cannot resolve names. Which rule is missing?</b></summary>

The first one. DNS answers come back as `established` packets [[2]], and without that rule the final drop removes them. The ping works because ICMP has its own accept rule.

</details>

<details>
<summary><b>4. Do these rules protect the laptop in the LAN?</b></summary>

No. Packets to the laptop pass through the router, so they are a job for the `forward` chain. [[1e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[1a]] Protect the router · [[1b]] Add rules to the default firewall · [[1c]] Keep a guest network away from the local network · [[1d]] Allow access to a service of the router from the internet · [[1e]] Chains and rule order · [[1f]] Build an IPv4 firewall
2. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[2]] Connection states
3. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[3]] Use the router as the DNS server for your network
4. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/): [[4]] Safe Mode
5. [RouterOS CLI Reference — ipv6/settings](https://manual.mikrotik.com/docs/cli-reference/ipv6/settings/): [[5]] ipv6/settings
6. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/): [[6]] Transport

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-router "Filter › Protect the router"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#add-rules-to-the-default-firewall "Filter › Add rules to the default firewall"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#keep-a-guest-network-away-from-the-local-network "Filter › Keep a guest network away from the local network"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#allow-access-to-a-service-of-the-router-from-the-internet "Filter › Allow access to a service of the router from the internet"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#chains-and-rule-order "Filter › Chains and rule order"
[1f]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#build-an-ipv4-firewall "Filter › Build an IPv4 firewall"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#connection-states "Connection tracking › Connection states"
[3]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"
[4]: https://manual.mikrotik.com/docs/management-tools/console/#safe-mode "Console › Safe Mode"
[5]: https://manual.mikrotik.com/docs/cli-reference/ipv6/settings/#ipv6-settings "ipv6/settings › ipv6/settings"
[6]: https://manual.mikrotik.com/docs/management-tools/mac-server/#transport "MAC server › Transport"

---

**Previous:** [H.01 — Firewall Concepts and Packet Flow](../01-firewall-concepts-and-packet-flow/README.md) · **Next:** [H.03 — Protecting the LAN](../03-protecting-the-lan/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
