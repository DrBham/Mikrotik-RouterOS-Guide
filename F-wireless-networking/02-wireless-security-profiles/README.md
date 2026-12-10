<div align="center">

# Wireless Security Profiles

*Chapter F — Wireless Networking | Topic F.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 5 Wireless](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — WPA2-PSK, WPA3-PSK, management frames, WPS · [MTCWE › Module 6 Wireless Security](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=2) — encryption, EAP, management frame protection · [MTCEWE › Module 6 Wireless Security](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=3) — weaknesses of WEP and TKIP

</div>

## 📝 Overview

This topic secures the access point from F.01 with WPA2 and a strong pre-shared key, using a security profile, and explains which options the legacy wireless package offers.

## 🎯 Why This Matters

An open or weakly protected AP lets anyone join your LAN, which is behind the firewall. The security profile is the one setting that decides who can even start talking to the network.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [F.01 — Wireless AP Basics](../01-wireless-ap-basics/README.md) | A working AP. |

## 📚 Theory

### Security profiles

In the legacy package, encryption settings live in a security profile under `/interface/wireless/security-profiles`, and each wireless interface refers to one with `security-profile` (default `default`). [[1a]] One profile can serve several interfaces.

> [!WARNING]
> The profile named `default` uses no encryption. [[1a]] An access point without its own profile is an open network.

### WPA2 personal

For WPA2 with a password, the profile uses `mode=dynamic-keys`, `authentication-types=wpa2-psk`, and the password in `wpa2-pre-shared-key`. [[1b]][[2]] The official setup guide's example:

```routeros
/interface/wireless/security-profiles add name="myProfile" authentication-types=wpa2-psk mode=dynamic-keys wpa2-pre-shared-key="YOUR_STRONG_PASSWORD"
```

| Parameter | What it does here |
| --- | --- |
| `name="myProfile"` | Name that the wireless interface refers to. |

Full argument list: [`/interface/wireless/security-profiles`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles) · Source: [[2]]

### What the legacy package does not have

WPA3 and fast roaming are only available in the newer `wifi` menu. [[3]] The hAP lite cannot run it (F.01), so WPA2 with a long random key is the best available option on this device.

### WPS

WPS lets a client join without typing the key: someone presses a button on the router, and for two minutes the next client that asks is let in. [[1c]] The server is enabled by default on the hAP lite. [[1c]] Anyone who can touch the router can therefore join the network. Set `wps-mode=disabled` if you do not use it. [[1b]]

### Other profile options

`authentication-types` accepts `wpa-psk`, `wpa2-psk`, `wpa-eap`, and `wpa2-eap`, and more than one can be selected. [[1a]] `unicast-ciphers` and `group-ciphers` accept `tkip` and `aes-ccm`, and both default to `aes-ccm`. [[4]] Management frame protection stops an attacker from sending fake "disconnect" frames to your clients. MikroTik's method is proprietary, so it works between RouterOS devices, not with phones. [[1d]] It is set with `management-protection`. [[1d]] Its values are `disabled` (the default), `allowed` (use it if the other side supports it), and `required` (associate only with devices that support it). [[1d]]

### How it connects

```text
F.02 who has the key ──► F.03 which devices are allowed ──► F.04 separate key for guests
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | F.01 Method A complete |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | A CHR has no radio. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Home router"] ---|"ether1"| R["hAP lite"]
    R -.-|"wlan1 AP, WPA2-PSK"| PH["Phone"]
    R ---|"ether2"| PC["Laptop<br/>WinBox"]
```

## 💻 Method A — CLI

### Step 1 — Look at the profiles

```routeros
/interface/wireless/security-profiles/print
```

CLI reference: [`/interface/wireless/security-profiles`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles) · Source: [[1a]]

### Step 2 — Create a WPA2 profile

```routeros
/interface/wireless/security-profiles add name=lab-wpa2 authentication-types=wpa2-psk mode=dynamic-keys wpa2-pre-shared-key="YOUR_STRONG_PASSWORD"
```

| Parameter | What it does here |
| --- | --- |
| `name=lab-wpa2` | Name that the wireless interface refers to. |

Full argument list: [`/interface/wireless/security-profiles`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles) · Source: [[2]]

Use at least 12 random characters, as for router passwords (A.06).

### Step 3 — Apply it to wlan1

```routeros
/interface/wireless/set wlan1 security-profile=lab-wpa2 wps-mode=disabled
```

CLI reference: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[1b]]

The phone disconnects and must enter the new key.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Phone shows WPA2 | Yes |
| Wrong key | Rejected |
| Registration table | Phone listed after correct key |

## 🔄 Reset Before Method B

```routeros
/interface/wireless/set wlan1 security-profile=default
/interface/wireless/security-profiles/remove lab-wpa2
```

CLI reference: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · [`/interface/wireless/security-profiles`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles)

## 🪟 Method B — WinBox (GUI)

### Step 1 — New profile

**Wireless → Security Profiles → +**: Name `lab-wpa2`, Mode `dynamic keys`, tick `WPA2 PSK`, enter the key.

### Step 2 — Apply

**Wireless → wlan1 → Wireless** tab: Security Profile `lab-wpa2`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Phone says "authentication problem" | Wrong key or old saved network | Forget the network on the phone and reconnect. |
| Old devices cannot join | They do not support WPA2 | Replace them; do not weaken the AP. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- WPA2 with a long random key is the strongest option on this device, because WPA3 is not available.

## 🔬 Evidence from My Other Labs

These security settings were checked on my hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| WPA3 in the `wireless` package | Not available | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| Management protection set to `allowed` | Phones still connect | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| WPS on the router and on the phones | Available on the router; the phones have no WPS option | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `security-profiles add … wpa2-psk dynamic-keys` | WPA2 personal [[1a]][[2]] |
| `security-profile=` on the interface | Which profile applies [[1a]] |
| WPA3 | Only in the `wifi` menu, not on hAP lite [[3]] |

## 💡 Key Takeaways

- WPA2 with a long random key is the strongest option on the hAP lite.
- Keep one profile per network so keys can be changed independently.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You created a WPA2 profile, but phones still join without a key. What did you forget?</b></summary>

To set `security-profile` on the wireless interface. The `default` profile has no encryption. [[1a]]

</details>

<details>
<summary><b>2. Why is `mode=dynamic-keys` needed for WPA2?</b></summary>

The other modes are no encryption or WEP with static keys. WPA and WPA2 use dynamic keys. [[1a]]

</details>

<details>
<summary><b>3. Can you set `management-protection=required` on a home access point?</b></summary>

Only if all clients are RouterOS devices that support it. Phones could no longer connect. [[1d]]

</details>

<details>
<summary><b>4. The two chosen ciphers are `aes-ccm` and `tkip`. Which one do you remove?</b></summary>

`tkip`. The default is `aes-ccm` alone [[4]], and WPA2 uses it.

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/): [[1a]] Security profiles · [[1b]] Set up an access point · [[1c]] WPS server · [[1d]] Management frame protection
2. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration): [[2]] Setting up Wireless / WiFi
3. [RouterOS Manual — 802.11 a/b/g/n](https://manual.mikrotik.com/docs/wireless/abgn/)
4. [RouterOS CLI Reference — interface/wireless/security-profiles](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/): [[4]] interface/wireless/security-profiles

[1a]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#security-profiles "Wireless Interface › Security profiles"
[1b]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#set-up-an-access-point "Wireless Interface › Set up an access point"
[1c]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#wps-server "Wireless Interface › WPS server"
[1d]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#management-frame-protection "Wireless Interface › Management frame protection"
[2]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#setting-up-wireless--wifi "First Time Configuration › Setting up Wireless / WiFi"
[3]: https://manual.mikrotik.com/docs/wireless/abgn/ "802.11 a/b/g/n › top of the page"
[4]: https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles "interface/wireless/security-profiles › interface/wireless/security-profiles"

---

**Previous:** [F.01 — Wireless AP Basics](../01-wireless-ap-basics/README.md) · **Next:** [F.03 — Access List and Connect List](../03-access-list-and-connect-list/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
