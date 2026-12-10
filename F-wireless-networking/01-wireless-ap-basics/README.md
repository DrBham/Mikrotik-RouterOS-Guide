<div align="center">

# Wireless AP Basics

*Chapter F — Wireless Networking | Topic F.01*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 5 Wireless](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — 802.11 concepts, bands, channels, access point configuration · [MTCWE › Module 1 Wireless Standard](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) — 802.11 standards, channel width, frequencies · [MTCEWE › Module 3 Wireless Standards](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=2) — bands, channels, modulation, CSMA/CA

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

The hAP lite is a MIPS device, so it only supports the legacy `wireless` driver under `/interface/wireless`. [[1a]] Features such as WPA3 and fast roaming exist only in the newer `wifi` menu, which this device cannot use. [[2]]

### Modes

| `mode` | Meaning [[5]] |
| --- | --- |
| `station` | Client; joins an AP (default) |
| `ap-bridge` | Access point for many clients |
| `bridge` | Access point for a single client |
| `station-pseudobridge`, `station-bridge` | Clients that can be bridged (A.03) |

### Band, width, frequency

| Setting | Notes [[5]] |
| --- | --- |
| `band` | For 2.4 GHz: `2ghz-b`, `2ghz-b/g`, `2ghz-b/g/n`, `2ghz-onlyg`, `2ghz-onlyn` |
| `channel-width` | `20mhz` by default; 20/40 MHz options double the width |
| `frequency` | Channel centre frequency in MHz; ignored in station modes |
| `country` | Limits bands, frequencies, and transmit power to the local rules; default `etsi` |
| `frequency-mode` | `regulatory-domain` (default) applies the country rules |

The 2.4 GHz band has only three channels that do not overlap, and almost every access point uses it, so it is often crowded. [[1b]] They are channels 1, 6, and 11: 2412, 2437, and 2462 MHz. A 40 MHz channel takes the space of two of them, which leaves room for only one more network. So use `20mhz` unless you are far away from other networks.

Access points on the same channel share its airtime. [[1c]] Two access points on channel 1 therefore slow each other down, even when they belong to different owners.

### Chains and data rate

The hAP lite has two chains (antennas) and a maximum data rate of 300 Mbit/s. [[4]] That number needs both chains and a 40 MHz channel. With a 20 MHz channel, or with a phone that has one antenna, the rate is lower.

The data rate is also not the speed of a download. All clients share the airtime of the radio, and the Ethernet ports of this device run at 100 Mbps. [[4]]

### SSID

The default configuration names the network `MikroTik-` plus the last six digits of the radio's MAC address. [[6]] Change it: the default name tells everyone which brand of router you use and a part of its MAC address.

`hide-ssid=yes` removes the name from the beacons, but it does not improve security, because the SSID is still in other frames. [[5]]

### Clients

`/interface/wireless/registration-table` lists the connected clients on an AP, with signal strength and rates. [[3a]]

### Reading the signal

Signal strength is a negative number in dBm: closer to zero is stronger, so −50 dBm is better than −80 dBm. Walls, floors, and metal absorb the signal. [[1c]]

Look at both directions. A phone has less transmit power than the access point, so the access point can receive a weak signal from a phone that shows full bars. [[1c]] The registration table on the router shows the side the phone cannot see.

### How it connects

```text
F.01 radio ──► F.02 security ──► F.03 who may connect ──► F.04 guest network
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD), 2.4 GHz 802.11b/g/n [[4]] |
| Starting state | Default configuration (wlan1 as AP in the LAN bridge) |
| Client | Phone |
| Uplink | ether1 to the home router (wlan1 cannot be AP and A.03 station at once) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | A CHR has no radio. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Home router"] ---|"ether1"| R["hAP lite"]
    R -.-|"wlan1 AP, 2.4 GHz"| PH["Phone"]
    R ---|"ether2"| PC["Laptop<br/>WinBox"]
```

## 💻 Method A — CLI

### Step 1 — Read the current settings

```routeros
/interface/wireless/print detail
```

CLI reference: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[3b]]

### Step 2 — Survey the air

```routeros
/interface/wireless/scan wlan1 rounds=1
```

| Parameter | What it does here |
| --- | --- |
| `rounds=1` | Stops after one pass through the scan list. |

Full argument list: [`/interface/wireless/scan`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/scan/#interface-wireless-scan) · Source: [[3c]]

Note which frequencies nearby networks use. The scan briefly disconnects clients.

### Step 3 — Configure the AP

```routeros
/interface/wireless/set wlan1 mode=ap-bridge band=2ghz-b/g/n channel-width=20mhz frequency=2437 country=indonesia ssid=LAB-AP disabled=no
```

CLI reference: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[3d]]

Choose the least busy frequency from Step 2 and your own country (press Tab after `country=` for the list).

### Step 4 — Connect a phone and read the registration table

```routeros
/interface/wireless/registration-table/print
```

CLI reference: [`/interface/wireless/registration-table`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/registration-table/#interface-wireless-registration-table) · Source: [[3a]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Phone sees `LAB-AP` | Yes |
| Registration table | Phone listed with signal |
| Phone gets `192.168.88.x` | Yes (wlan1 is in the LAN bridge) |

## 🔄 Reset Before Method B

Reset to the default configuration (A.05) so the radio returns to its defaults.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Scan

**Wireless → wlan1 → Scan**.

### Step 2 — Wireless tab

Mode `ap bridge`, Band `2GHz-B/G/N`, Channel Width `20MHz`, Frequency, SSID, Country.

### Step 3 — Registration

**Wireless → Registration**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Frequency not accepted | Not allowed in the selected country [[3e]] | Pick another channel. |
| Slow, unstable Wi-Fi | Crowded channel or 40 MHz width | Scan; use 20 MHz on a quieter channel. [[1c]][[3c]] |
| Phone connects but gets no address | wlan1 not in the LAN bridge | Check bridge ports (D.02). |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The legacy `wireless` package has no WPA3 or fast roaming; those need the newer `wifi` package and hardware.

## 🔬 Evidence from My Other Labs

The same radio was measured on my hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Phone next to the router | −39 dBm, Tx 72.2 / Rx 65 Mbps | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| Phone one room away | −66 dBm, Tx 72.2 / Rx 39 Mbps | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| Phone two rooms away | −81 dBm, Tx 43.3 / Rx 6.5 Mbps | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| Frequency chosen after a scan | 2422 MHz, 5.7% usage | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `mode=ap-bridge` | Access point [[3d]] |
| `band`, `channel-width`, `frequency` | Radio settings [[3d]] |
| `country` | Legal channels and power [[3e]] |
| `registration-table` | Connected clients [[3a]] |
| `hide-ssid` | Not a security feature [[5]] |

## 💡 Key Takeaways

- Scan before choosing a channel; on 2.4 GHz prefer 20 MHz.
- Set the correct country so the radio follows local rules.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Which driver does the hAP lite use, and what do you give up with it?</b></summary>

The `wireless` package. It has no WPA3 and no fast roaming. [[2]]

</details>

<details>
<summary><b>2. Your neighbour uses channel 6. Which channels do you choose from?</b></summary>

1 and 11, the other two channels that do not overlap. [[1b]] Scan first and take the quieter one.

</details>

<details>
<summary><b>3. Why does the router refuse a frequency that works in another country?</b></summary>

`country` limits bands, frequencies, and power to the local rules. `/interface/wireless/info/allowed-channels` lists what is left. [[3e]]

</details>

<details>
<summary><b>4. Does a hidden SSID protect the network?</b></summary>

No. The name is still included in other frames. [[5]] Encryption protects the network.

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Wireless](https://manual.mikrotik.com/docs/wireless/): [[1a]] Which section is for my device? · [[1b]] Bands · [[1c]] Home and office access points
2. [RouterOS Manual — 802.11 a/b/g/n](https://manual.mikrotik.com/docs/wireless/abgn/)
3. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/): [[3a]] Registration table · [[3b]] General interface properties · [[3c]] Scan · [[3d]] Set up an access point · [[3e]] Info
4. [MikroTik — hAP lite (RB941-2nD)](https://mikrotik.com/product/RB941-2nD)
5. [RouterOS CLI Reference — interface/wireless](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/): [[5]] interface/wireless
6. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[6]] :set ssid

[1a]: https://manual.mikrotik.com/docs/wireless/#which-section-is-for-my-device "Wireless › Which section is for my device?"
[1b]: https://manual.mikrotik.com/docs/wireless/#bands "Wireless › Bands"
[1c]: https://manual.mikrotik.com/docs/wireless/#home-and-office-access-points "Wireless › Home and office access points"
[2]: https://manual.mikrotik.com/docs/wireless/abgn/ "802.11 a/b/g/n › top of the page"
[3a]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#registration-table "Wireless Interface › Registration table"
[3b]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#general-interface-properties "Wireless Interface › General interface properties"
[3c]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#scan "Wireless Interface › Scan"
[3d]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#set-up-an-access-point "Wireless Interface › Set up an access point"
[3e]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#info "Wireless Interface › Info"
[4]: https://mikrotik.com/product/RB941-2nD "hAP lite (RB941-2nD) › top of the page"
[5]: https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless "interface/wireless › interface/wireless"
[6]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=%3Aset%20ssid "default configuration script, router mode › :set ssid"

---

**Previous:** [E.08 — Back To Home](../../E-dhcp-and-network-services/08-back-to-home/README.md) · **Next:** [F.02 — Wireless Security Profiles](../02-wireless-security-profiles/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
