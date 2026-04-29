<div align="center">

# CAPsMAN (Legacy Wireless)

*Chapter F — Wireless Networking | Topic F.05*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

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

There are two CAPsMAN systems. Legacy CAPsMAN (`/caps-man`) manages devices running the `wireless` package; WiFi CAPsMAN manages devices with the `wifi-qcom` packages. A WiFi CAP can only join a WiFi CAPsMAN, and a legacy CAP only a legacy CAPsMAN. [1] The hAP lite uses `wireless` (A.03, F.01), so it belongs to legacy CAPsMAN.

### Manager and CAPs

The manager holds the configuration and pushes it to the CAPs, which need only minimal configuration to find the manager. [1][2] The CAP handles the wireless encryption; data is forwarded to the manager, or locally at the CAP when local forwarding is on. [2] Any RouterOS device with at least a level 4 license can be a CAP, and Nv2 and NStreme cannot be used. [2]

### Building blocks

| Menu | Holds [1] |
| --- | --- |
| `/caps-man/manager` | Turn CAPsMAN on (`enabled`, default `no`) |
| `/caps-man/security` | WPA settings |
| `/caps-man/channel` | Band, width, and frequency |
| `/caps-man/datapath` | Where client traffic goes, and its VLAN |
| `/caps-man/configuration` | SSID and country; refers to the profiles above |
| `/caps-man/provisioning` | Which configuration a radio receives; the first matching rule wins |
| `/caps-man/interface` | Radios currently managed |

When no provisioning rule matches, CAPsMAN creates enabled interfaces without a configuration, and the radio can start as an access point without your settings. Keep one rule that matches every radio. [2]

A second SSID on the same radio is a slave interface: add another configuration and name it in `slave-configurations` of the provisioning rule. [2][2]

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

[1][2] `enabled` (`yes` or `no`, default `no`) is the manager property that turns CAPsMAN on or off. [1]

### Step 2 — Security, configuration, provisioning

The profiles follow the manual's office guide, reduced to one SSID on 2.4 GHz [[5b]]:

```routeros
/caps-man/channel/add name=ch-2ghz band=2ghz-b/g/n control-channel-width=20mhz extension-channel=disabled
/caps-man/security/add name=wpa2psk authentication-types=wpa2-psk encryption=aes-ccm passphrase="YOUR_STRONG_PASSWORD"
/caps-man/datapath/add name=dp-lan local-forwarding=yes
/caps-man/configuration/add name=master-cfg ssid=LAB-CAPS country=indonesia channel=ch-2ghz security=wpa2psk datapath=dp-lan
/caps-man/provisioning/add action=create-dynamic-enabled master-configuration=master-cfg
```

`frequency` is left out, so CAPsMAN chooses the least occupied one. [[4]] The provisioning rule has no conditions, so it matches every radio. [2]

### Step 3 — Make the hAP lite a CAP

```routeros
/interface/wireless/cap/set enabled=yes interfaces=wlan1 discovery-interfaces=bridge
```

[2][3] CAP settings live in `/interface/wireless/cap`. `enabled` turns the CAP feature on, `interfaces` lists the wireless interfaces the manager controls, and `discovery-interfaces` lists the interfaces used to find the manager. [2][3]

> [!NOTE]
> The manual shows these properties and their print output, but no full `set` line for the manager or the CAP. The Step 1 and Step 3 commands are built from those documented properties and still need a lab check.

### Step 4 — Check on the manager

```routeros
/caps-man/interface/print
```

Source: [[5c]]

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

**CAPsMAN → Manager**: Enabled. Add Security, Configuration, and Provisioning entries.

### Step 2 — CAP

On the hAP lite: **Wireless → CAP**: Enabled, Interfaces `wlan1`, Discovery Interfaces `bridge`, as in Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| CAP never appears | Manager disabled, or wrong discovery interface | Check both sides. [1] |
| CAP joins but no SSID | No provisioning rule match | Add a rule. [1] |
| A newer AP cannot join | It runs `wifi`, not `wireless` [1] | Use WiFi CAPsMAN for it. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Legacy CAPsMAN manages only devices with the `wireless` package; WiFi CAPsMAN devices cannot join it.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Legacy vs WiFi CAPsMAN | Separate; match the package [1] |
| `/caps-man/manager` | Controller on/off [1] |
| configuration + provisioning | What each CAP radio gets [1] |
| CAP | Level 4 license or higher [2] |

## 💡 Key Takeaways

- Configure once on the manager, apply to every AP.
- The hAP lite can only join legacy CAPsMAN.

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — CAPsMAN](https://manual.mikrotik.com/docs/wireless/abgn/capsman/)
2. [RouterOS Manual — AP Controller (CAPsMAN)](https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/)
3. [MikroTik Help (archived version) — CAPsMAN, CAP configuration properties](https://help.mikrotik.com/docs/x/JgB-/)
4. [RouterOS CLI Reference — caps-man/channel](https://manual.mikrotik.com/docs/cli-reference/caps-man/channel/): [[4]] caps-man/channel
5. [RouterOS Manual — Wi-Fi for an office with CAPsMAN (wireless package)](https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/): [[5a]] Before you begin · [[5b]] Create the CAPsMAN profiles · [[5c]] Connect the access points

[4]: https://manual.mikrotik.com/docs/cli-reference/caps-man/channel/#caps-man-channel "caps-man/channel › caps-man/channel"
[5a]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/#before-you-begin "Wi-Fi for an office with CAPsMAN (wireless package) › Before you begin"
[5b]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/#create-the-capsman-profiles "Wi-Fi for an office with CAPsMAN (wireless package) › Create the CAPsMAN profiles"
[5c]: https://manual.mikrotik.com/docs/wireless/abgn/capsman/capsman-with-vlans/#connect-the-access-points "Wi-Fi for an office with CAPsMAN (wireless package) › Connect the access points"

---

**Previous:** [F.04 — Virtual AP Guest Network](../04-virtual-ap-guest-network/README.md) · **Next:** [Chapter G — Routing Fundamentals](../../G-routing-fundamentals/01-static-routes/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
