<div align="center">

# CAPsMAN (Legacy Wireless)

*Chapter F — Wireless Networking | Topic F.05*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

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
| `/caps-man/configuration` | SSID, channel, security for radios |
| `/caps-man/provisioning` | Which configuration a CAP radio receives; matched by name, then radio MAC |
| `/caps-man/interface` | Radios currently managed |

If no provisioning rule matches, the implicit action is `create-enabled`. [1]

The AP Controller page's example, without its second (slave) SSID:

```routeros
/caps-man/security add name="wpa2psk" authentication-types=wpa2-psk encryption=aes-ccm
/caps-man/configuration add name=master-cfg ssid=master security=wpa2psk security.passphrase=12345678 channel.frequency=5180 channel.width=20 channel.band=5ghz-a
/caps-man/provisioning add action=create-dynamic-enabled master-configuration=master-cfg
```

Source: [2]

The manual's version also adds `slave-configurations=slave-cfg` to the provisioning rule for a second SSID. [2]

### How it connects

```text
Builds on   F.01 Wireless AP Basics · F.02 Wireless Security Profiles
This topic  F.05 CAPsMAN (Legacy Wireless)
Leads to    G.01 Static Routes
```

## 📖 References

1. [RouterOS Manual — CAPsMAN](https://manual.mikrotik.com/docs/wireless/abgn/capsman/)
2. [RouterOS Manual — AP Controller (CAPsMAN)](https://manual.mikrotik.com/docs/wireless/abgn/capsman/ap-controller-capsman/)
3. [MikroTik Help (archived version) — CAPsMAN, CAP configuration properties](https://help.mikrotik.com/docs/x/JgB-/)

---

**Previous:** [F.04 — Virtual AP Guest Network](../04-virtual-ap-guest-network/README.md) · **Next:** [Chapter G — Routing Fundamentals](../../G-routing-fundamentals/01-static-routes/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
