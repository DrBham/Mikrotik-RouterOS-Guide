<div align="center">

# HotSpot Users and Profiles

*Chapter L — PPP & Hotspot | Topic L.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

A HotSpot becomes useful once users have limits: speed, time, data, and how many devices may share an account. This topic creates a guest profile, a day-pass user, a device that bypasses the login, and a trial login.

## 🎯 Why This Matters

Voucher Wi-Fi is exactly this: accounts with a time or data limit and a speed profile. The same features let a printer or TV work on a HotSpot network without a browser.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [L.02 — HotSpot Setup](../02-hotspot-setup/README.md) | A working HotSpot. |

## 📚 Theory

### User profiles

A user profile holds settings shared by many users. The manual's example [1]:

```routeros
/ip/hotspot/user/profile add name=guest rate-limit=512k/2M session-timeout=1h shared-users=1 address-list=hotspot-guests
```

| Setting | Meaning [1] |
| --- | --- |
| `rate-limit=512k/2M` | Upload, then download |
| `session-timeout=1h` | Session length |
| `shared-users=1` | Only one device at a time per account |
| `address-list=` | Logged-in addresses are added to this firewall list |

### Users and totals

Users can have their own limits, such as total time and total data: [1]

```routeros
/ip/hotspot/user add name=daypass password=ChangeMe-3 limit-uptime=1d limit-bytes-total=2G
```

`/ip/hotspot/user/reset-counters daypass` resets the totals. [1]

### Login methods

The HotSpot profile's `login-by` decides how users log in; the default is `cookie,http-chap`. [1] Other methods include `mac` (log in by MAC address) and `trial`. [1] The manual warns that a MAC address is easy to copy, so MAC login is for devices that cannot show a login page. [1]

### IP bindings

An IP binding with `type=bypassed` lets one device use the network without logging in, for example a printer. [1]

```routeros
/ip/hotspot/ip-binding add mac-address=00:00:5E:00:53:20 type=bypassed comment="office printer"
```

Source: [1]

### How it connects

```text
Builds on   L.02 HotSpot Setup
This topic  L.03 HotSpot Users and Profiles
Leads to    M.01 VPN and Tunnel Concepts
```

## 📖 References

1. [RouterOS Manual — HotSpot (Captive portal)](https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/)

---

**Previous:** [L.02 — HotSpot Setup](../02-hotspot-setup/README.md) · **Next:** [M.01 — VPN and Tunnel Concepts](../../M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
