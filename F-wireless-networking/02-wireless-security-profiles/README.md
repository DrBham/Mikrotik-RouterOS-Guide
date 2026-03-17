<div align="center">

# Wireless Security Profiles

*Chapter F — Wireless Networking | Topic F.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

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

In the legacy package, encryption settings live in a security profile under `/interface/wireless/security-profiles`, and each wireless interface refers to one with `security-profile` (default `default`). [1] One profile can serve several interfaces.

### WPA2 personal

For WPA2 with a password, the profile uses `mode=dynamic-keys`, `authentication-types=wpa2-psk`, and the password in `wpa2-pre-shared-key`. [1][2] The official setup guide's example:

```routeros
/interface/wireless/security-profiles add name="myProfile" authentication-types=wpa2-psk mode=dynamic-keys wpa2-pre-shared-key="YOUR_STRONG_PASSWORD"
```

Source: [2]

### What the legacy package does not have

WPA3 and fast roaming are only available in the newer `wifi` menu. [3] The hAP lite cannot run it (F.01), so WPA2 with a long random key is the best available option on this device.

### Other profile options

`authentication-types` accepts `wpa-psk`, `wpa2-psk`, `wpa-eap`, and `wpa2-eap`, and more than one can be selected. [1] `unicast-ciphers` and `group-ciphers` accept `tkip` and `aes-ccm`, and both default to `aes-ccm`. [1] Management frame protection is set with `management-protection`. [1] Its values are `disabled` (the default), `allowed` (use it if the other side supports it), and `required` (associate only with devices that support it). [1]

### How it connects

```text
F.02 who has the key ──► F.03 which devices are allowed ──► F.04 separate key for guests
```

## 📖 References

1. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/)
2. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration)
3. [RouterOS Manual — 802.11 a/b/g/n](https://manual.mikrotik.com/docs/wireless/abgn/)

---

**Previous:** [F.01 — Wireless AP Basics](../01-wireless-ap-basics/README.md) · **Next:** [F.03 — Access List and Connect List](../03-access-list-and-connect-list/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
