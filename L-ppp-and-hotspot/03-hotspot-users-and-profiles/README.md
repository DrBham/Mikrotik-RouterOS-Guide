<div align="center">

# HotSpot Users and Profiles

*Chapter L — PPP & Hotspot | Topic L.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCUME › Module 6 HotSpot](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=5) — HotSpot users, limits, user profiles, host and active tables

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

A user profile holds settings shared by many users. The manual's example [[1a]]:

```routeros
/ip/hotspot/user/profile add name=guest rate-limit=512k/2M session-timeout=1h shared-users=1 address-list=hotspot-guests
```

| Parameter | What it does here |
| --- | --- |
| `name=guest` | Name of the profile that users refer to. |

Full argument list: [`/ip/hotspot/user/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/profile/#ip-hotspot-user-profile)

| Setting | Meaning [[1a]] |
| --- | --- |
| `rate-limit=512k/2M` | Upload, then download |
| `session-timeout=1h` | Session length |
| `shared-users=1` | Only one device at a time per account |
| `address-list=` | Logged-in addresses are added to this firewall list |

### Users and totals

Users can have their own limits, such as total time and total data: [[1b]]

```routeros
/ip/hotspot/user add name=daypass password=ChangeMe-3 limit-uptime=1d limit-bytes-total=2G
```

| Parameter | What it does here |
| --- | --- |
| `name=daypass` | The user name typed on the login page. |
| `password=ChangeMe-3` | The password for that user. |

Full argument list: [`/ip/hotspot/user`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/#ip-hotspot-user)

`/ip/hotspot/user/reset-counters daypass` resets the totals. [[1b]]

### Which limit does what?

| Limit | Counts | When it is reached |
| --- | --- | --- |
| `session-timeout` in the profile | One session | The user is logged out and can log in again [[1b]] |
| `limit-uptime` of the user | All sessions together | Logged out; a new login fails with `has reached uptime limit` [[1b]] |
| `limit-bytes-total` of the user | All sessions together | Logged out; a new login fails with `has reached traffic limit` [[1b]] |
| `shared-users` in the profile | Devices at the same time | One more device is refused with `no more sessions are allowed for user` [[1a]] |

### Login methods

The HotSpot profile's `login-by` decides how users log in; the default is `cookie,http-chap`. [[1c]] Other methods include `mac` (log in by MAC address) and `trial`. [[1d]] The manual warns that a MAC address is easy to copy, so MAC login is for devices that cannot show a login page. [[1e]]

| Method | How the user logs in [[1c]] | Watch out |
| --- | --- | --- |
| `http-chap` | Name and password on the login page | The page needs JavaScript |
| `http-pap` | Name and password on the login page | The password is sent as plain text |
| `https` | As `http-pap`, over HTTPS | Needs a certificate that the devices trust |
| `cookie` | Automatically, with a browser cookie | Only after an earlier login |
| `mac-cookie` | Automatically, by the MAC address after one login | Suits phones that come and go [[1f]] |
| `mac` | Automatically, if a user with the MAC address as its name exists | A MAC address is easy to copy [[1e]] |
| `trial` | A link on the login page, no account | Ends after `trial-uptime-limit` [[1d]] |

### IP bindings

An IP binding with `type=bypassed` lets one device use the network without logging in, for example a printer. [[1g]]

```routeros
/ip/hotspot/ip-binding add mac-address=00:00:5E:00:53:20 type=bypassed comment="office printer"
```

| Parameter | What it does here |
| --- | --- |
| `mac-address=00:00:5E:00:53:20` | The MAC address of the device the rule is for. |

Full argument list: [`/ip/hotspot/ip-binding`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/ip-binding/#ip-hotspot-ip-binding) · Source: [[1g]]

### How it connects

```text
Builds on   L.02 HotSpot Setup
This topic  L.03 HotSpot Users and Profiles
Leads to    M.01 VPN and Tunnel Concepts
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, L.02 complete |
| Clients | Two phones |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | Continue with the CHR from L.02. The guests are virtual machines. |
| hAP lite | ✅ Yes | Continue with the router from L.02. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream"] --- R["hAP lite<br/>HotSpot users and profiles"]
    R -.-|"LAB-Guest"| P1["Phone 1"]
    R -.-|"LAB-Guest"| P2["Phone 2"]
```

## 💻 Method A — CLI

### Step 1 — Guest profile

```routeros
/ip/hotspot/user/profile add name=guest rate-limit=512k/2M session-timeout=1h shared-users=1 address-list=hotspot-guests
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related src-address-list=hotspot-guests comment="HotSpot guests: no FastTrack" place-before=[find comment="defconf: fasttrack"]
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related dst-address-list=hotspot-guests comment="HotSpot guests: no FastTrack" place-before=[find comment="defconf: fasttrack"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `connection-state=established,related` | Packets that belong or relate to a connection the router already knows. |
| `src-address-list=hotspot-guests` | Packets whose source address is in the `hotspot-guests` address list. |
| `place-before=[find comment="defconf: fasttrack"]` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |
| `dst-address-list=hotspot-guests` | Packets whose destination is in the `hotspot-guests` address list. |

Full argument list: [`/ip/hotspot/user/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/profile/#ip-hotspot-user-profile) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

The rate limit of a user is a simple queue, and simple queues do not limit FastTracked connections. [[1h]] The two rules follow the manual's exclusion of a host [[2]], with the address list of the profile in place of one address.

### Step 2 — Users

```routeros
/ip/hotspot/user add name=guest1 password=ChangeMe-2 profile=guest
/ip/hotspot/user add name=daypass password=ChangeMe-3 limit-uptime=1d limit-bytes-total=2G
```

| Parameter | What it does here |
| --- | --- |
| `name=guest1` | The user name typed on the login page. |
| `password=ChangeMe-2` | The password for that user. |

Full argument list: [`/ip/hotspot/user`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/#ip-hotspot-user) · Source: [[1b]]

### Step 3 — Test shared-users

Log in as `guest1` on phone 1, then on phone 2. The second login fails because only one session is allowed. [[1a]]

### Step 4 — Bypass a device

```routeros
/ip/hotspot/ip-binding add mac-address=00:00:5E:00:53:20 type=bypassed comment="lab bypass"
```

CLI reference: [`/ip/hotspot/ip-binding`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/ip-binding/#ip-hotspot-ip-binding) · Source: [[1g]]

Use phone 2's MAC. It now reaches the internet without logging in.

### Step 5 — Trial login

```routeros
/ip/hotspot/profile set hsprof1 login-by=cookie,http-chap,trial trial-uptime-limit=30m trial-uptime-reset=1d
```

| Parameter | What it does here |
| --- | --- |
| `trial-uptime-reset=1d` | How long a device waits before it can use the trial again. |

Full argument list: [`/ip/hotspot/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/profile/#ip-hotspot-profile) · Source: [[1d]]

The login page now offers a free 30-minute trial.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| guest1 speed | ~512k up / 2M down |
| Second guest1 login | Refused |
| Bypassed phone | No login needed |
| Trial | 30 minutes |

## 🔄 Reset Before Method B

```routeros
/ip/hotspot/ip-binding/remove [find comment="lab bypass"]
/ip/hotspot/user/remove [find name=guest1]
/ip/hotspot/user/remove [find name=daypass]
/ip/hotspot/user/profile/remove guest
/ip/firewall/filter/remove [find comment="HotSpot guests: no FastTrack"]
/ip/hotspot/profile set hsprof1 login-by=cookie,http-chap
```

CLI reference: [`/ip/hotspot/ip-binding`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/ip-binding/#ip-hotspot-ip-binding) · [`/ip/hotspot/user`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/#ip-hotspot-user) · [`/ip/hotspot/user/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/profile/#ip-hotspot-user-profile) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/ip/hotspot/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/profile/#ip-hotspot-profile)

## 🪟 Method B — WinBox (GUI)

### Step 1 — User profile

**IP → Hotspot → User Profiles → +**: Name `guest`, Rate Limit `512k/2M`, Session Timeout `1h`, Shared Users `1`.

### Step 2 — Users

**IP → Hotspot → Users → +**: the two users with their limits.

### Step 3 — IP binding and trial

**IP → Hotspot → IP Bindings → +** (Type `bypassed`); **Server Profiles → hsprof1 → Login**: tick Trial.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| "no more sessions are allowed for user" | `shared-users` reached [[1a]] | Expected; raise it if needed. |
| Rate limit ignored | FastTrack takes the connections [[1h]] | Check the two rules of Step 1. |
| Phone keeps asking to log in | Randomised MAC changed | Disable MAC randomisation for that network. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- MAC-based login is easy to spoof, so use it only for devices that cannot show a login page.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| User profile | `rate-limit`, `session-timeout`, `shared-users` [[1a]] |
| `limit-uptime`, `limit-bytes-total` | Per-user totals [[1b]] |
| `login-by` | Login methods incl. `mac`, `trial` [[1c]] |
| IP binding `bypassed` | No login for a device [[1g]] |

## 💡 Key Takeaways

- Profiles set the rules, users carry the totals.
- MAC-based access is convenient but easy to spoof.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The hour of `guest1` is over. Can the guest log in again?</b></summary>

Yes. `session-timeout` limits one session only. [[1b]]

</details>

<details>
<summary><b>2. `daypass` has used its 2 GB. What do you do to let the guest in again?</b></summary>

Reset the counters with `/ip/hotspot/user/reset-counters daypass`. [[1b]]

</details>

<details>
<summary><b>3. A TV has no browser. Name two ways to get it online.</b></summary>

An IP binding with `type=bypassed` [[1g]], or a user with the MAC address of the TV and the login method `mac`. [[1e]]

</details>

<details>
<summary><b>4. An external page sends the password directly, and the login fails with "web browser did not send challenge response". What is missing?</b></summary>

The login method `http-pap`. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — HotSpot (Captive portal)](https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/): [[1a]] Limit the data rate and the session time · [[1b]] Limit the total time and traffic of a user · [[1c]] Select the login methods · [[1d]] Give trial access · [[1e]] Log in devices by MAC address · [[1f]] Remember devices with a MAC cookie · [[1g]] Devices: IP bindings · [[1h]] Before you start
2. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[2]] Exclude a host from FastTrack

[1a]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#limit-the-data-rate-and-the-session-time "HotSpot (Captive portal) › Limit the data rate and the session time"
[1b]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#limit-the-total-time-and-traffic-of-a-user "HotSpot (Captive portal) › Limit the total time and traffic of a user"
[1c]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#select-the-login-methods "HotSpot (Captive portal) › Select the login methods"
[1d]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#give-trial-access "HotSpot (Captive portal) › Give trial access"
[1e]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#log-in-devices-by-mac-address "HotSpot (Captive portal) › Log in devices by MAC address"
[1f]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#remember-devices-with-a-mac-cookie "HotSpot (Captive portal) › Remember devices with a MAC cookie"
[1g]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#devices-ip-bindings "HotSpot (Captive portal) › Devices: IP bindings"
[1h]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#before-you-start "HotSpot (Captive portal) › Before you start"
[2]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#exclude-a-host-from-fasttrack "Packet Flow in RouterOS › Exclude a host from FastTrack"

---

**Previous:** [L.02 — HotSpot Setup](../02-hotspot-setup/README.md) · **Next:** [M.01 — VPN and Tunnel Concepts](../../M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
