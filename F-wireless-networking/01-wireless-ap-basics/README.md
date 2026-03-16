<div align="center">

# Wireless AP Basics

*Chapter F — Wireless Networking | Topic F.01*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

A.03 used the hAP lite's radio as a client. This chapter uses it the usual way, as an access point (AP) for phones and laptops. This first topic covers the radio settings: mode, band, channel width, frequency, country, and SSID, and how to see connected clients.

## 🎯 Why This Matters

Most "slow Wi-Fi" complaints are radio problems: a crowded channel, the wrong width, or a country setting that limits power. These settings come before security and guest networks, because nothing above them works well if the radio is badly configured.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.03 — Lab Internet Access](../../A-mikrotik-fundamentals/03-lab-internet-access/README.md) | The legacy `wireless` package and station mode. |

## 📚 Theory

### Which driver

The hAP lite is a MIPS device, so it only supports the legacy `wireless` driver under `/interface/wireless`. [1] Features such as WPA3 and fast roaming exist only in the newer `wifi` menu, which this device cannot use. [2]

### Modes

| `mode` | Meaning [3] |
| --- | --- |
| `station` | Client; joins an AP (default) |
| `ap-bridge` | Access point for many clients |
| `bridge` | Access point for a single client |
| `station-pseudobridge`, `station-bridge` | Clients that can be bridged (A.03) |

### Band, width, frequency

| Setting | Notes [3] |
| --- | --- |
| `band` | For 2.4 GHz: `2ghz-b`, `2ghz-b/g`, `2ghz-b/g/n`, `2ghz-onlyg`, `2ghz-onlyn` |
| `channel-width` | `20mhz` by default; 20/40 MHz options double the width |
| `frequency` | Channel centre frequency in MHz; ignored in station modes |
| `country` | Limits bands, frequencies, and transmit power to the local rules; default `etsi` |
| `frequency-mode` | `regulatory-domain` (default) applies the country rules |

MikroTik's overview describes 2.4 GHz as crowded, with three non-overlapping frequencies. [1] On a busy band, a 20 MHz channel is usually the safer choice than 40 MHz.

### SSID

The SSID defaults to the router identity. `hide-ssid=yes` removes it from beacons, but the manual notes this does not improve security. [3]

### Clients

`/interface/wireless/registration-table` lists the connected clients on an AP, with signal strength and rates. [3]

### How it connects

```text
F.01 radio ──► F.02 security ──► F.03 who may connect ──► F.04 guest network
```

## 📖 References

1. [RouterOS Manual — Wireless](https://manual.mikrotik.com/docs/wireless/)
2. [RouterOS Manual — 802.11 a/b/g/n](https://manual.mikrotik.com/docs/wireless/abgn/)
3. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/)
4. [MikroTik — hAP lite (RB941-2nD)](https://mikrotik.com/product/RB941-2nD)

---

**Previous:** [E.08 — Back To Home](../../E-dhcp-and-network-services/08-back-to-home/README.md) · **Next:** [F.02 — Wireless Security Profiles](../02-wireless-security-profiles/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
