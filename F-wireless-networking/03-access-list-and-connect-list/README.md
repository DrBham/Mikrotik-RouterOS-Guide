<div align="center">

# Access List and Connect List

*Chapter F — Wireless Networking | Topic F.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 5 Wireless](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — access list, registration table · [MTCWE › Module 6 Wireless Security](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) — access list and connect list

</div>

## 📝 Overview

The access list decides which clients an AP accepts; the connect list decides which APs a station may join. This topic uses the access list to reject weak-signal clients and to block one device, and the connect list to pin the A.03 uplink to one AP.

## 🎯 Why This Matters

A client at the edge of coverage slows the whole AP down, and a station that roams to the wrong network breaks the uplink. Both lists give control beyond the shared password.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [F.02 — Wireless Security Profiles](../02-wireless-security-profiles/README.md) | A secured AP. |
| [A.03 — Lab Internet Access](../../A-mikrotik-fundamentals/03-lab-internet-access/README.md) | Station mode for the connect list. |

## 📚 Theory

### Default authentication

On an AP, `default-authentication` decides what happens to clients that match no access-list entry; on a station, it decides whether to connect to APs that match no connect-list entry. [[4]]

### Access list (AP side)

Entries are checked in order and the first match applies. [[1a]] An entry can match a MAC address, an interface, or a signal range, and allow or deny authentication and forwarding. [[1a]] Example from the manual:

```routeros
/interface/wireless/access-list add authentication=yes forwarding=yes interface=wlan2 signal-range=-55..0
```

| Parameter | What it does here |
| --- | --- |
| `interface=wlan2` | The wireless interface the rule applies to. |

Full argument list: [`/interface/wireless/access-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/access-list/#interface-wireless-access-list)

| A rule can match | A rule can set |
| --- | --- |
| MAC address of the client | Reject or accept (`authentication`) |
| Wireless interface | Traffic to other clients (`forwarding`) |
| Time and weekdays | Speed limit toward the client (`ap-tx-limit`) |
| Signal range | A private key for this client |
| | The VLAN of the client's traffic |

All of these are in the access list section of the manual. [[1a]] A change of the list disconnects all clients of the access point; they connect again under the new rules. [[1a]]

### Connect list (station side)

The connect list chooses which APs a station may join. [[1b]] The manual's commands to allow only one access point, with a documentation MAC address:

```routeros
/interface/wireless/set station-wlan default-authentication=no
/interface/wireless/connect-list/add interface=station-wlan connect=yes mac-address=00:00:5E:00:53:01
```

| Parameter | What it does here |
| --- | --- |
| `interface=station-wlan` | The station interface the rule applies to. |
| `mac-address=00:00:5E:00:53:01` | The rule matches only the access point with this MAC address. |

Full argument list: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · [`/interface/wireless/connect-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/connect-list/#interface-wireless-connect-list) · Source: [[1c]]

### MAC filtering is not security

A MAC address is easy to copy [[2]], and the wireless manual says that a list of MAC addresses does not replace encryption. [[1d]] Use the access list for signal and policy control, and WPA2 (F.02) for security.

### How it connects

```text
F.03 access list ──► Chapter L HotSpot IP bindings use the same "allow by MAC" idea, with the same caveat
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | F.02 Method A complete |
| Clients | Two phones (or a phone and a laptop) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | A CHR has no radio. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Home router"] ---|"ether1"| R["hAP lite<br/>access list"]
    R -.-|"wlan1 AP"| P1["Client 1"]
    R -.-|"wlan1 AP"| P2["Client 2"]
    R ---|"ether2"| PC["Laptop<br/>WinBox"]
```

## 💻 Method A — CLI

### Step 1 — Reject weak clients

```routeros
/interface/wireless/access-list add interface=wlan1 signal-range=-75..0 authentication=yes forwarding=yes comment="good signal"
/interface/wireless/set wlan1 default-authentication=no
```

| Parameter | What it does here |
| --- | --- |
| `interface=wlan1` | The wireless interface the rule applies to. |

Full argument list: [`/interface/wireless/access-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/access-list/#interface-wireless-access-list) · [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[1a]]

Walk away with a phone until its signal drops below −75 dBm and watch it disconnect.

### Step 2 — Block one device

```routeros
/interface/wireless/access-list add interface=wlan1 mac-address=00:00:5E:00:53:20 authentication=no place-before=[find comment="good signal"] comment="blocked device"
```

| Parameter | What it does here |
| --- | --- |
| `mac-address=00:00:5E:00:53:20` | The rule matches only the client with this MAC address. |

Full argument list: [`/interface/wireless/access-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/access-list/#interface-wireless-access-list)

`place-before` puts the new rule above the "good signal" rule, so it is checked first. [[3]] Do not use a plain number here: it works only after a `print` in the same session. [[5]] Use the second phone's MAC (the example is a documentation address). It can no longer join.

### Step 3 — Pin a station to one AP (optional)

On a router running the A.03 station uplink:

```routeros
/interface/wireless/connect-list/add interface=wlan1 connect=yes mac-address=00:00:5E:00:53:01
/interface/wireless/set wlan1 default-authentication=no
```

| Parameter | What it does here |
| --- | --- |
| `interface=wlan1` | The station interface the rule applies to. |

Full argument list: [`/interface/wireless/connect-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/connect-list/#interface-wireless-connect-list) · [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[1c]]

Use your upstream AP's MAC from the scan.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Weak phone | Disconnected below −75 dBm |
| Blocked phone | Cannot join |
| Station | Joins only the listed AP |

## 🔄 Reset Before Method B

```routeros
/interface/wireless/access-list/remove [find]
/interface/wireless/connect-list/remove [find]
/interface/wireless/set wlan1 default-authentication=yes
```

CLI reference: [`/interface/wireless/access-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/access-list/#interface-wireless-access-list) · [`/interface/wireless/connect-list`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/connect-list/#interface-wireless-connect-list) · [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Access list

**Wireless → Access List → +**: Interface `wlan1`, Signal Strength Range `-75..0`, Authentication and Forwarding ticked. Untick **Default Authenticate** on wlan1.

### Step 2 — Block a device

Add a rule with the MAC, Authentication unticked, and move it to the top.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No client can connect | `default-authentication=no` and no matching allow rule | Check rule order. [[1a]] |
| Blocked phone still connects | Phone uses a random (private) MAC | Disable MAC randomisation for that network on the phone. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- A MAC address can be copied, so the access list is not a security control on its own.

## 🔬 Evidence from My Other Labs

The access list was tested with two phones on my hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Unlisted phone with Default Authenticate off | Not connected | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| Listed phone | Lease `192.168.88.99` | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `access-list` | Which clients an AP accepts; first match wins [[1a]] |
| `connect-list` | Which APs a station joins [[1b]] |
| `default-authentication` | Fallback when nothing matches [[4]] |
| MAC filters | Easy to copy, not security [[2]] |

## 💡 Key Takeaways

- Use signal ranges to keep edge clients from slowing the AP.
- Rules are checked in order; put specific blocks first.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The list has one rule: `signal-range=-75..0 authentication=yes`. `default-authentication=yes` is still set. What happens to a phone at −85 dBm?</b></summary>

It connects. No rule matches, so the default of the interface applies. [[1a]]

</details>

<details>
<summary><b>2. You add a block rule and it has no effect. What do you check first?</b></summary>

Its position. Only the first matching rule is applied. [[1a]]

</details>

<details>
<summary><b>3. Which list belongs on a hAP lite that uses the home Wi-Fi as its uplink?</b></summary>

The connect list: it controls which access points a station may join. [[1b]]

</details>

<details>
<summary><b>4. A phone on your list is rejected. Which setting on the phone is a likely reason?</b></summary>

The random MAC address for each network. Turn it off for this network. [[1d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/): [[1a]] Access list · [[1b]] Connect list · [[1c]] Restrict station connections only to specific access points · [[1d]] Allow only listed devices
2. [RouterOS Manual — HotSpot (Captive portal)](https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/): [[2]] Log in devices by MAC address
3. [RouterOS Manual — Scripting](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[3]] Common commands
4. [RouterOS CLI Reference — interface/wireless](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/): [[4]] interface/wireless
5. [RouterOS Manual — Port knocking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/): [[5]] Add a blacklist

[1a]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#access-list "Wireless Interface › Access list"
[1b]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#connect-list "Wireless Interface › Connect list"
[1c]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#restrict-station-connections-only-to-specific-access-points "Wireless Interface › Restrict station connections only to specific access points"
[1d]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#allow-only-listed-devices "Wireless Interface › Allow only listed devices"
[2]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#log-in-devices-by-mac-address "HotSpot (Captive portal) › Log in devices by MAC address"
[3]: https://manual.mikrotik.com/docs/developer-guides/scripting/#common-commands "Scripting › Common commands"
[4]: https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless "interface/wireless › interface/wireless"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/user-guides/port-knocking/#add-a-blacklist "Port knocking › Add a blacklist"

---

**Previous:** [F.02 — Wireless Security Profiles](../02-wireless-security-profiles/README.md) · **Next:** [F.04 — Virtual AP Guest Network](../04-virtual-ap-guest-network/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
