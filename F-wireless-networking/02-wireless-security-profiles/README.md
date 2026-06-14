<div align="center">

# Wireless Security Profiles

*Chapter F — Wireless Networking | Topic F.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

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

In the legacy package, encryption settings live in a security profile under `/interface/wireless/security-profiles`, and each wireless interface refers to one with `security-profile` (default `default`). [1] One profile can serve several interfaces.

### WPA2 personal

For WPA2 with a password, the profile uses `mode=dynamic-keys`, `authentication-types=wpa2-psk`, and the password in `wpa2-pre-shared-key`. [1][2] The official setup guide's example:

```routeros
/interface/wireless/security-profiles add name="myProfile" authentication-types=wpa2-psk mode=dynamic-keys wpa2-pre-shared-key="YOUR_STRONG_PASSWORD"
```

[2]

### What the legacy package does not have

WPA3 and fast roaming are only available in the newer `wifi` menu. [3] The hAP lite cannot run it (F.01), so WPA2 with a long random key is the best available option on this device.

### Other profile options

`authentication-types` accepts `wpa-psk`, `wpa2-psk`, `wpa-eap`, and `wpa2-eap`, and more than one can be selected. [1] `unicast-ciphers` and `group-ciphers` accept `tkip` and `aes-ccm`, and both default to `aes-ccm`. [1] Management frame protection is set with `management-protection`. [1] Its values are `disabled` (the default), `allowed` (use it if the other side supports it), and `required` (associate only with devices that support it). [1]

### How it connects

```text
F.02 who has the key ──► F.03 which devices are allowed ──► F.04 separate key for guests
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| RouterOS version | `TODO` |
| Starting state | F.01 Method A complete |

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

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/01-profiles.png`

### Step 2 — Create a WPA2 profile

```routeros
/interface/wireless/security-profiles add name=lab-wpa2 authentication-types=wpa2-psk mode=dynamic-keys wpa2-pre-shared-key="YOUR_STRONG_PASSWORD"
```

[2] Use at least 12 random characters, as for router passwords (A.06).

> [!CAUTION]
> **Privacy:** cover the key. See the [privacy checklist](../../TOPIC-TEMPLATE.md#screenshot--privacy-checklist).

`TODO` 📷 *Screenshot pending:* `images/cli/02-profile-add.png`

### Step 3 — Apply it to wlan1

```routeros
/interface/wireless/set wlan1 security-profile=lab-wpa2
```

[1] The phone disconnects and must enter the new key.

`TODO` 📷 *Screenshot pending:* `images/cli/03-apply.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Phone shows WPA2 | Yes | `TODO` |
| Wrong key | Rejected | `TODO` |
| Registration table | Phone listed after correct key | `TODO` |

## 🔄 Reset Before Method B

```routeros
/interface/wireless/set wlan1 security-profile=default
/interface/wireless/security-profiles/remove lab-wpa2
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — New profile

**Wireless → Security Profiles → +**: Name `lab-wpa2`, Mode `dynamic keys`, tick `WPA2 PSK`, enter the key.

`TODO` 📷 *Screenshot pending:* `images/gui/01-profile.png`

### Step 2 — Apply

**Wireless → wlan1 → Wireless** tab: Security Profile `lab-wpa2`.

`TODO` 📷 *Screenshot pending:* `images/gui/02-apply.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Phone says "authentication problem" | Wrong key or old saved network | Forget the network on the phone and reconnect. |
| Old devices cannot join | They do not support WPA2 | Replace them; do not weaken the AP. |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- WPA2 with a long random key is the strongest option on this device, because WPA3 is not available.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `security-profiles add … wpa2-psk dynamic-keys` | WPA2 personal [1][2] |
| `security-profile=` on the interface | Which profile applies [1] |
| WPA3 | Only in the `wifi` menu, not on hAP lite [3] |

## 💡 Key Takeaways

- WPA2 with a long random key is the strongest option on the hAP lite.
- Keep one profile per network so keys can be changed independently.

## 📖 References

1. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/)
2. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration)
3. [RouterOS Manual — 802.11 a/b/g/n](https://manual.mikrotik.com/docs/wireless/abgn/)

---

**Previous:** [F.01 — Wireless AP Basics](../01-wireless-ap-basics/README.md) · **Next:** [F.03 — Access List and Connect List](../03-access-list-and-connect-list/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
