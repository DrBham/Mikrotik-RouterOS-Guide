<div align="center">

# CAPsMAN (Legacy Wireless)

*Chapter F — Wireless Networking | Topic F.05*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCEWE › Module 9 CAPsMAN v2](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=4) — CAP discovery, provisioning, datapath

</div>

## 📝 Overview

With several access points, configuring each one by hand quickly becomes error-prone. CAPsMAN (Controlled Access Point system Manager) lets one MikroTik manage the radios of many others, called CAPs. This topic explains legacy CAPsMAN, which is the version for the hAP lite's `wireless` package.

## 🎯 Why This Matters

Offices, schools, and homes with more than one AP need the same SSID and password everywhere, and changes in one place. CAPsMAN provides that without buying a separate controller.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [F.01 — Wireless AP Basics](../01-wireless-ap-basics/README.md) | Radio settings. |
| [F.02 — Wireless Security Profiles](../02-wireless-security-profiles/README.md) | WPA2. |

## 📚 Theory

### Legacy and WiFi CAPsMAN

There are two CAPsMAN systems. Legacy CAPsMAN (`/caps-man`) manages devices running the `wireless` package; WiFi CAPsMAN manages devices with the `wifi-qcom` packages. A WiFi CAP can only join a WiFi CAPsMAN, and a legacy CAP only a legacy CAPsMAN. [[1a]] The hAP lite uses `wireless` (A.03, F.01), so it belongs to legacy CAPsMAN.

### Manager and CAPs

The manager holds the configuration and pushes it to the CAPs, which need only minimal configuration to find the manager. [[1b]][[2a]] The CAP handles the wireless encryption; data is forwarded to the manager, or locally at the CAP when local forwarding is on. [[2b]] Any RouterOS device with at least a level 4 license can be a CAP, and Nv2 and NStreme cannot be used. [[2c]]

### Local or manager forwarding

| | Local forwarding | Manager forwarding (default) |
| --- | --- | --- |
| Who forwards client traffic | The CAP, in its own bridge | The manager, in the bridge of the datapath |
| Traffic between CAP and manager | Only control traffic | All client traffic, not encrypted |
| VLANs on the switches between them | Needed for each SSID with a VLAN | Not needed |
| Load on the manager | Low | High |

The first three rows are from the manual. [[2b]] The last one follows from them: with manager forwarding, every download passes the manager's CPU. This lab uses local forwarding.

### Building blocks

| Menu | Holds [[1b]] |
| --- | --- |
| `/caps-man/manager` | Turn CAPsMAN on (`enabled`, default `no`) |
| `/caps-man/security` | WPA settings |
| `/caps-man/channel` | Band, width, and frequency |
| `/caps-man/datapath` | Where client traffic goes, and its VLAN |
| `/caps-man/configuration` | SSID and country; refers to the profiles above |
| `/caps-man/provisioning` | Which configuration a radio receives; the first matching rule wins |
| `/caps-man/interface` | Radios currently managed |

When no provisioning rule matches, CAPsMAN creates enabled interfaces without a configuration, and the radio can start as an access point without your settings. Keep one rule that matches every radio. [[2d]]

A second SSID on the same radio is a slave interface: add another configuration and name it in `slave-configurations` of the provisioning rule. [[2e]][[2d]]

### How it connects

```text
Builds on   F.01 Wireless AP Basics · F.02 Wireless Security Profiles
This topic  F.05 CAPsMAN (Legacy Wireless)
Leads to    G.01 Static Routes
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Manager | CHR or any RouterOS device on the LAN |
| CAP | hAP lite |
| Network | Both on the same LAN segment |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | Only as the manager. Install the `wireless` package first. |
| hAP lite | ✅ Yes | As the CAP. Without a CHR in the same LAN, let the hAP lite manage its own radio: do Steps 1 and 2 on it, and in Step 3 use `caps-man-addresses=127.0.0.1` instead of `discovery-interfaces`. The default firewall has a rule for this case. [[6]] |

**Topology**

```mermaid
flowchart LR
    M["CAPsMAN manager<br/>CHR or RouterOS device"] ---|"same LAN segment"| C["CAP: hAP lite"]
    C -.-|"radio managed by CAPsMAN"| PH["Wireless clients"]
```

> [!NOTE]
> The hAP lite has only a 2.4 GHz radio, so the channel profile uses `band=2ghz-b/g/n`. [[4]] The manager needs the `wireless` package for the `/caps-man` menu, even without a radio. [[5a]] Install it on the CHR first.

## 💻 Method A — CLI

### Step 1 — Manager

```routeros
/caps-man/manager set enabled=yes
```

CLI reference: [`/caps-man/manager`](https://manual.mikrotik.com/docs/cli-reference/caps-man/manager/#caps-man-manager) · Source: [[1b]][[2c]]

`enabled` (`yes` or `no`, default `no`) is the manager property that turns CAPsMAN on or off. [[1b]]

### Step 2 — Security, configuration, provisioning

The profiles follow the manual's office guide, reduced to one SSID on 2.4 GHz [[5b]]:

```routeros
/caps-man/channel/add name=ch-2ghz band=2ghz-b/g/n control-channel-width=20mhz extension-channel=disabled
/caps-man/security/add name=wpa2psk authentication-types=wpa2-psk encryption=aes-ccm passphrase="YOUR_STRONG_PASSWORD"
/caps-man/datapath/add name=dp-lan local-forwarding=yes
/caps-man/configuration/add name=master-cfg ssid=LAB-CAPS country=indonesia channel=ch-2ghz security=wpa2psk datapath=dp-lan
/caps-man/provisioning/add action=create-dynamic-enabled master-configuration=master-cfg
```

| Parameter | What it does here |
| --- | --- |
| `name` | Name that configuration profiles refer to. |
| `control-channel-width=20mhz` | Width of the main channel, here 20 MHz. |
| `extension-channel=disabled` | No second 20 MHz channel is added, so the width stays 20 MHz. |
| `name=wpa2psk` | Name of the security profile. |
| `authentication-types=wpa2-psk` | Accepts WPA2 with a shared password only. |
| `encryption=aes-ccm` | Uses the AES-CCM cipher. |
| `passphrase="YOUR_STRONG_PASSWORD"` | The WPA2 key that clients enter. |
| `local-forwarding=yes` | The access point forwards client traffic itself instead of sending it to the manager. |
| `name=master-cfg` | Name of the configuration profile. |
| `ssid=LAB-CAPS` | The network name the managed access points broadcast. |
| `country=indonesia` | Limits bands, frequencies, and transmit power to the rules of this country. |
| `action=create-dynamic-enabled` | Creates an enabled dynamic interface for every radio that matches. |
| `master-configuration=master-cfg` | The configuration profile given to that interface. |

Full argument list: [`/caps-man/channel`](https://manual.mikrotik.com/docs/cli-reference/caps-man/channel/#caps-man-channel) · [`/caps-man/security`](https://manual.mikrotik.com/docs/cli-reference/caps-man/security/#caps-man-security) · [`/caps-man/datapath`](https://manual.mikrotik.com/docs/cli-reference/caps-man/datapath/#caps-man-datapath) · [`/caps-man/configuration`](https://manual.mikrotik.com/docs/cli-reference/caps-man/configuration/#caps-man-configuration) · [`/caps-man/provisioning`](https://manual.mikrotik.com/docs/cli-reference/caps-man/provisioning/#caps-man-provisioning)

`frequency` is left out, so CAPsMAN chooses the least occupied one. [[4]] The provisioning rule has no conditions, so it matches every radio. [[2d]]

### Step 3 — Make the hAP lite a CAP

```routeros
/interface/wireless/cap/set enabled=yes interfaces=wlan1 discovery-interfaces=bridge bridge=bridge
```

CLI reference: [`/interface/wireless/cap`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/cap/#interface-wireless-cap) · Source: [[2f]]

CAP settings live in `/interface/wireless/cap`. `enabled` turns the CAP feature on, `interfaces` lists the wireless interfaces the manager controls, and `discovery-interfaces` lists the interfaces used to find the manager. [[2g]][[3]]

`bridge` is the bridge for local forwarding: the CAP adds the managed interface to it, so clients get their address from the LAN. [[2g]]

### Step 4 — Check on the manager

```routeros
/caps-man/interface/print
```

CLI reference: [`/caps-man/interface`](https://manual.mikrotik.com/docs/cli-reference/caps-man/interface/#caps-man-interface) · Source: [[5c]]

The hAP lite's radio appears and is bound (`B` flag).

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| CAP radio on manager | Listed, bound [[5c]] |
| Phone connects to the managed SSID | Yes |

## 🔄 Reset Before Method B

Disable the CAP on the hAP lite and remove the provisioning, configuration, and security entries on the manager; then `/caps-man/manager set enabled=no`. Reset the hAP lite (A.05) to get its local wireless settings back.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Manager

**CAPsMAN → Manager**: Enabled. Add Channel, Security, Datapath, Configuration, and Provisioning entries.

### Step 2 — CAP

On the hAP lite: **Wireless → CAP**: Enabled, Interfaces `wlan1`, Discovery Interfaces `bridge`, Bridge `bridge`, as in Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| CAP never appears | Manager disabled, or wrong discovery interface | Check both sides. [[1b]] |
| CAP joins but no SSID | No provisioning rule match | Add a rule. [[1b]] |
| A newer AP cannot join | It runs `wifi`, not `wireless` [[1a]] | Use WiFi CAPsMAN for it. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Legacy CAPsMAN manages only devices with the `wireless` package; WiFi CAPsMAN devices cannot join it.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Legacy vs WiFi CAPsMAN | Separate; match the package [[1a]] |
| `/caps-man/manager` | Controller on/off [[1b]] |
| configuration + provisioning | What each CAP radio gets [[1b]] |
| CAP | Level 4 license or higher [[2c]] |

## 💡 Key Takeaways

- Configure once on the manager, apply to every AP.
- The hAP lite can only join legacy CAPsMAN.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A CAP has several managers in its network. Which one does it choose?</b></summary>

The one that comes first in `caps-man-names`. With an empty list it accepts any, and it prefers Layer 2 to IP. [[2f]]

</details>

<details>
<summary><b>2. Can a hAP ax join the manager of this lab?</b></summary>

No. It runs a `wifi` package and connects only to WiFi CAPsMAN. [[1a]]

</details>

<details>
<summary><b>3. Clients see the SSID and connect, but get no address. Which setting do you check with local forwarding?</b></summary>

`bridge` in the CAP menu of the access point. [[2g]]

</details>

<details>
<summary><b>4. You changed the SSID in the configuration, but one CAP has a static interface. Will the provisioning rule change it?</b></summary>

No. A static master interface stays bound to its radio. Remove it first, then provision again. [[2d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — CAPsMAN](https://manual.mikrotik.com/docs/wireless/abgn/capsman/): [[1a]] top of the page · [[1b]] What runs where
2. [RouterOS Manual — AP Controller (CAPsMAN)](https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/): [[2a]] top of the page · [[2b]] Client traffic: local or manager forwarding · [[2c]] Requirements and limits · [[2d]] Provisioning · [[2e]] Configuration profiles · [[2f]] How a CAP connects to CAPsMAN · [[2g]] The CAP
3. [RouterOS CLI Reference — interface/wireless/cap](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/cap/): [[3]] interface/wireless/cap
4. [RouterOS CLI Reference — caps-man/channel](https://manual.mikrotik.com/docs/cli-reference/caps-man/channel/): [[4]] caps-man/channel
5. [RouterOS Manual — Wi-Fi for an office with CAPsMAN (wireless package)](https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/): [[5a]] Before you begin · [[5b]] Create the CAPsMAN profiles · [[5c]] Connect the access points
6. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[6]] defconf: accept to local loopback (for CAPsMAN)

[1a]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ "CAPsMAN › top of the page"
[1b]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/#what-runs-where "CAPsMAN › What runs where"
[2a]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/ "AP Controller (CAPsMAN) › top of the page"
[2b]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/#client-traffic-local-or-manager-forwarding "AP Controller (CAPsMAN) › Client traffic: local or manager forwarding"
[2c]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/#requirements-and-limits "AP Controller (CAPsMAN) › Requirements and limits"
[2d]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/#provisioning "AP Controller (CAPsMAN) › Provisioning"
[2e]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/#configuration-profiles "AP Controller (CAPsMAN) › Configuration profiles"
[2f]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/#how-a-cap-connects-to-capsman "AP Controller (CAPsMAN) › How a CAP connects to CAPsMAN"
[2g]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/#the-cap "AP Controller (CAPsMAN) › The CAP"
[3]: https://manual.mikrotik.com/docs/cli-reference/interface/wireless/cap/#interface-wireless-cap "interface/wireless/cap › interface/wireless/cap"
[4]: https://manual.mikrotik.com/docs/cli-reference/caps-man/channel/#caps-man-channel "caps-man/channel › caps-man/channel"
[5a]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/#before-you-begin "Wi-Fi for an office with CAPsMAN (wireless package) › Before you begin"
[5b]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/#create-the-capsman-profiles "Wi-Fi for an office with CAPsMAN (wireless package) › Create the CAPsMAN profiles"
[5c]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/#connect-the-access-points "Wi-Fi for an office with CAPsMAN (wireless package) › Connect the access points"
[6]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20accept%20to%20local%20loopback%20%28for%20CAPsMAN%29 "default configuration script, router mode › defconf: accept to local loopback (for CAPsMAN)"

---

**Previous:** [F.04 — Virtual AP Guest Network](../04-virtual-ap-guest-network/README.md) · **Next:** [Chapter G — Routing Fundamentals](../../G-routing-fundamentals/01-static-routes/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
