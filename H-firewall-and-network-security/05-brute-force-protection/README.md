<div align="center">

# Brute-Force Protection

*Chapter H — Firewall & Network Security | Topic H.05*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCSE › Module 3 OSI Layer Attacks](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) — SSH brute-force and port-scan detection and prevention · [MTCSE › Module 5 Securing the Router](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=3) — port knocking

</div>

## 📝 Overview

If SSH must be reachable from the WAN, password-guessing bots will find it. This topic implements MikroTik's staged address-list rules, which put a source on a one-day blacklist after too many new SSH connections in a short time.

## 🎯 Why This Matters

The best protection is not exposing SSH at all (A.06, M.03). When it must be exposed, rate-based blocking turns thousands of guesses per day into a few dozen.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [H.04 — Address Lists and RAW Rules](../04-address-lists-and-raw-rules/README.md) | `add-src-to-address-list` and timeouts. |
| [A.06 — Users and Basic Router Security](../../A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) | Strong passwords and keys. |

## 📚 Theory

### The staged lists

Each new SSH connection from the WAN moves its source one stage further [[1a]]:

| Connection | Source added to | Timeout |
| --- | --- | --- |
| 1st | `connection1` | 5 minutes |
| 2nd within 5 min | `connection2` | 15 minutes |
| 3rd within 15 min | `connection3` | 1 hour |
| 4th within 1 hour | `bruteforce_blacklist` (and dropped) | 1 day |

`add-src-to-address-list` does not stop the packet, so the counting rules are written in reverse order, followed by an accept for sources not on the blacklist and a drop. [[1a]] All rules sit before the default "drop all not coming from LAN" rule. [[1a]]

### What it does and does not stop

Each SSH connection allows up to 9 password attempts, so a fast attacker gets about 27 guesses before a one-day block. A source that waits more than 5 minutes between connections never moves past stage 1, which the manual estimates at about 2,600 guesses per day. [[1b]] Key-only login (`/ip/ssh/set password-authentication=no`) closes that gap. [[1c]]

### Exempt yourself

Successful logins also count, so you can block yourself. The manual adds a `secured` address list with an accept rule placed before the counting rules. [[1d]] The rules cover IPv4 only; IPv6 needs the same rules under `/ipv6/firewall/filter`. [[1e]]

### Port knocking

Port knocking keeps a port closed until a client connects to a secret sequence of ports. The firewall then accepts that client. [[2a]] It uses the same action as the staged lists [[2b]]:

| Knock | Condition | Result |
| --- | --- | --- |
| TCP port 888 | None | On list `888` for 30 seconds |
| TCP port 555 | Source is on list `888` | On list `555` for 30 seconds |
| TCP port 222 | Source is on list `555` | On list `secured` for 30 minutes |

It is an extra layer, not a login. Anyone who can watch the traffic can repeat the knocks. [[2a]]

### Port scans

The `psd` matcher finds a host that tries many ports. Each new port adds a weight, and the rule matches when the sum reaches a threshold. The four numbers are the threshold, the longest pause between packets, the weight of ports below 1024, and the weight of higher ports. [[3]] With `psd=21,3s,3,1`, seven low ports in a row are enough: 7 × 3 = 21.

### How it connects

```text
Builds on   H.04 Address Lists and RAW Rules · A.06 Users and Basic Router Security
This topic  H.05 Brute-Force Protection
Leads to    I.01 Port Forwarding with dst-nat
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | hAP lite with default configuration and firewall |
| Attacker | A device on the upstream (WAN) side |
| SSH | Allowed from the WAN for this lab only |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. Set Adapter 1 to **Bridged Adapter**. `ether1` is then part of your home network, and any device there can play the outside. |
| hAP lite | ✅ Yes | The attacker is any device in the network of `ether1`. |

**Topology**

```mermaid
flowchart LR
    A["Test attacker<br/>on the upstream network"] ---|"WAN, SSH"| R["hAP lite<br/>staged lists"]
    R ---|"LAN 192.168.88.0/24"| PC["Laptop<br/>exempt address"]
```

> [!WARNING]
> Remove the rules and close SSH from the WAN again after the lab.

## 💻 Method A — CLI

### Step 1 — Exempt your management address

```routeros
/ip/firewall/address-list/add list=secured address=192.168.88.50 comment="Lab laptop"
```

CLI reference: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list)

The counting rules match only the WAN, so a LAN address is never counted. In real use, put the public address of your office here. [[1d]]

### Step 2 — The staged rules

```routeros
/ip/firewall/filter
add chain=input action=add-src-to-address-list protocol=tcp dst-port=22 connection-state=new in-interface-list=WAN src-address-list=connection3 address-list=bruteforce_blacklist address-list-timeout=1d comment="SSH brute force: blacklist" place-before=[find comment="defconf: drop all not coming from LAN"]
add chain=input action=add-src-to-address-list protocol=tcp dst-port=22 connection-state=new in-interface-list=WAN src-address-list=connection2 address-list=connection3 address-list-timeout=1h comment="SSH brute force: third connection" place-before=[find comment="defconf: drop all not coming from LAN"]
add chain=input action=add-src-to-address-list protocol=tcp dst-port=22 connection-state=new in-interface-list=WAN src-address-list=connection1 address-list=connection2 address-list-timeout=15m comment="SSH brute force: second connection" place-before=[find comment="defconf: drop all not coming from LAN"]
add chain=input action=add-src-to-address-list protocol=tcp dst-port=22 connection-state=new in-interface-list=WAN address-list=connection1 address-list-timeout=5m comment="SSH brute force: first connection" place-before=[find comment="defconf: drop all not coming from LAN"]
add chain=input action=accept protocol=tcp dst-port=22 in-interface-list=WAN src-address-list=!bruteforce_blacklist comment="SSH brute force: accept" place-before=[find comment="defconf: drop all not coming from LAN"]
add chain=input action=drop protocol=tcp dst-port=22 in-interface-list=WAN comment="SSH brute force: drop blacklisted" place-before=[find comment="defconf: drop all not coming from LAN"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=add-src-to-address-list` | Adds the source address to the list named in `address-list`; the packet then continues with the next rule. |
| `protocol=tcp` | Only TCP packets. |
| `dst-port=22` | Destination port 22 (SSH). |
| `connection-state=new` | Packets that start a new connection. |
| `in-interface-list=WAN` | Packets that arrive on an interface in the `WAN` list. |
| `src-address-list=connection3` | Packets whose source address is in the `connection3` address list. |
| `address-list-timeout=1d` | The address stays in the list for 1 day, then RouterOS removes it. |
| `src-address-list=connection2` | Packets whose source address is in the `connection2` address list. |
| `address-list-timeout=1h` | The address stays in the list for 1 hour, then RouterOS removes it. |
| `src-address-list=connection1` | Packets whose source address is in the `connection1` address list. |
| `address-list-timeout=15m` | The address stays in the list for 15 minutes, then RouterOS removes it. |
| `address-list-timeout=5m` | The address stays in the list for 5 minutes, then RouterOS removes it. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `src-address-list=!bruteforce_blacklist` | Packets whose source address is not in the `bruteforce_blacklist` address list. |
| `action=drop` | Discards the packet without telling the sender. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1a]]

### Step 3 — Exempt rule above the counters

```routeros
/ip/firewall/filter/add chain=input action=accept protocol=tcp dst-port=22 src-address-list=secured comment="SSH brute force: trusted" place-before=[find comment="SSH brute force: blacklist"]
```

| Parameter | What it does here |
| --- | --- |
| `src-address-list=secured` | Packets whose source address is in the `secured` address list. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · Source: [[1d]]

### Step 4 — Trigger it from the WAN side

From the attacker device, open four SSH connections in quick succession (cancel each at the password prompt). Then:

```routeros
/ip/firewall/address-list/print where list~"^connection|^bruteforce"
```

CLI reference: [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list) · Source: [[1f]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| After 4 quick connections | Source in `bruteforce_blacklist` [[1a]] |
| 5th attempt | Dropped |
| Laptop in the LAN | Never listed: the rules match only the `WAN` list |
| Attacker device, after you add its address to `secured` | Not listed any more |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find comment~"SSH brute force"]
/ip/firewall/address-list/remove [find list~"^connection|^bruteforce|^secured"]
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/firewall/address-list`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/address-list/#ip-firewall-address-list)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Rules

**IP → Firewall → Filter Rules → +** for each rule: Chain `input`, Protocol `tcp`, Dst. Port `22`, Connection State `new`, In. Interface List `WAN`, Src. Address List, Action `add src to address list`, Address List and Timeout. Order them as in Method A.

### Step 2 — Watch the lists

**IP → Firewall → Address Lists** while triggering from the WAN side.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| You were blacklisted | Successful logins count too [[1a]] | Remove your entry; use `secured`. [[1f]] |
| Nobody is ever listed | Rules below the default drop rule | `place-before` the drop rule. [[1a]] |
| IPv6 attacks continue | Rules are IPv4 only [[1e]] | Repeat under `/ipv6/firewall/filter`. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The staged lists slow down guessing; they do not replace strong passwords or keys (A.06).

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| connection1 → 2 → 3 → blacklist | 5 m, 15 m, 1 h, 1 d [[1a]] |
| Reverse rule order | Adding does not stop the packet [[1a]] |
| `secured` list | Never block yourself [[1d]] |
| `password-authentication=no` | Keys only [[1c]] |

## 💡 Key Takeaways

- Rate-based blocking slows attackers; key-only login stops password guessing.
- Better still, do not expose SSH to the internet at all.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why are the rules written from the last stage to the first?</b></summary>

Adding to a list does not stop the packet. In the other order, one connection would pass all stages at once. [[1a]]

</details>

<details>
<summary><b>2. An attacker opens one connection every 6 minutes. Do the rules stop it?</b></summary>

No. The first list forgets a source after 5 minutes, so it never reaches the second stage. That leaves up to 9 guesses each time. [[1b]]

</details>

<details>
<summary><b>3. You logged in correctly four times in a few minutes and are blocked. Why?</b></summary>

The rules count connections, not failed logins. [[1a]]

</details>

<details>
<summary><b>4. Which measures remove the risk instead of slowing the attacker down?</b></summary>

SSH only through a VPN, or keys with password logins turned off. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bruteforce prevention](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/): [[1a]] Block sources that open repeated SSH connections · [[1b]] How many guesses the rules allow · [[1c]] Reduce the exposure first · [[1d]] Exempt trusted addresses · [[1e]] IPv6 · [[1f]] Check and unblock
2. [RouterOS Manual — Port knocking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/): [[2a]] top of the page · [[2b]] Open access with a knock sequence
3. [RouterOS CLI Reference — ip/firewall/filter](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/): [[3]] ip/firewall/filter

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/#block-sources-that-open-repeated-ssh-connections "Bruteforce prevention › Block sources that open repeated SSH connections"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/#how-many-guesses-the-rules-allow "Bruteforce prevention › How many guesses the rules allow"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/#reduce-the-exposure-first "Bruteforce prevention › Reduce the exposure first"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/#exempt-trusted-addresses "Bruteforce prevention › Exempt trusted addresses"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/#ipv6 "Bruteforce prevention › IPv6"
[1f]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/bruteforce-prevention/#check-and-unblock "Bruteforce prevention › Check and unblock"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/ "Port knocking › top of the page"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/#open-access-with-a-knock-sequence "Port knocking › Open access with a knock sequence"
[3]: https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter "ip/firewall/filter › ip/firewall/filter"

---

**Previous:** [H.04 — Address Lists and RAW Rules](../04-address-lists-and-raw-rules/README.md) · **Next:** [Chapter I — Network Address Translation (NAT)](../../I-network-address-translation/01-port-forwarding-with-dst-nat/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
