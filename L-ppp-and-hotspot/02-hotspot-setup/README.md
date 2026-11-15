<div align="center">

# HotSpot Setup

*Chapter L — PPP & Hotspot | Topic L.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCUME › Module 6 HotSpot](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=5) — HotSpot setup, login methods, walled garden, IP binding

</div>

## 📝 Overview

A HotSpot is a captive portal: a device joins the network, but every web page it opens is replaced by a login page until the user signs in. This topic builds one on the guest Wi-Fi with the setup wizard.

## 🎯 Why This Matters

Cafés, hotels, schools, and voucher-based Wi-Fi all work this way. RouterOS includes it, together with per-user time, traffic, and speed limits (L.03).

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [F.04 — Virtual AP Guest Network](../../F-wireless-networking/04-virtual-ap-guest-network/README.md) | A separate guest interface. |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | Guests still get addresses by DHCP. |

## 📚 Theory

### What the HotSpot does

A device on a HotSpot interface gets an IP address and can resolve DNS names, but every HTTP web page it opens is replaced by the login page; other traffic is rejected until login. [[1a]] Users can be authenticated from a local list or RADIUS, and limited by time, traffic, and rate. [[1a]]

### What happens before login

| The device sends | The HotSpot does [[1b]] |
| --- | --- |
| A DNS request | Answers it |
| An HTTP request to a walled garden site | Lets it pass |
| Any other HTTP request | Shows the login page |
| Anything else, also a ping to the router | Rejects it |

The HotSpot adds its own dynamic rules and places them before your rules. [[1c]] That is why DNS and the login page work even when the interface is not in the `LAN` list. Your own rules for these packets belong in the chains `pre-hotspot` and `pre-hs-input`. [[1c]]

### Before you start

| Point | From the manual [[1d]] |
| --- | --- |
| IPv4 only | HotSpot works with IPv4. |
| One server per interface | Use a bridge to cover several ports. |
| Management interface | If HotSpot runs on the interface you manage the router from, you lose access until you log in. |
| Rate limits | Create simple queues, which do not limit FastTracked connections. |

### The setup wizard

`/ip/hotspot/setup` asks for the interface, the network address, masquerading, the address pool, a certificate, an SMTP server, DNS servers, a DNS name, and a first user. [[1e]] It creates a HotSpot profile, the server, a user, and a masquerade rule. [[1e]]

### HTTPS

The login page appears only for HTTP requests. A page of another site over HTTPS is rejected. [[1b]] Phones and laptops therefore test a new network themselves. A common method is an HTTP request to a known page of the vendor: any other answer than the expected one means that a portal is present. [[5]] Logging in over HTTPS needs a certificate valid for the HotSpot's DNS name and trusted by devices. [[1f]]

### Walled garden

The walled garden lists sites that can be opened without logging in, for example a payment page. [[1g]]

```routeros
/ip/hotspot/walled-garden add dst-host=example.com
```

| Parameter | What it does here |
| --- | --- |
| `dst-host=example.com` | The web host that guests may open without logging in; it must match the whole name. |

Full argument list: [`/ip/hotspot/walled-garden`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/walled-garden/#ip-hotspot-walled-garden) · Source: [[1g]]

### How it connects

```text
Builds on   F.04 Virtual AP Guest Network · B.09 DHCP Concepts
This topic  L.02 HotSpot Setup
Leads to    L.03 HotSpot Users and Profiles
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite |
| HotSpot interface | `wlan-guest` from F.04 (with its address `192.168.99.1/24`) |
| Management | Laptop on ether2 (not on the HotSpot) |
| Client | Phone on `LAB-Guest` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | Without Wi-Fi: run HotSpot on `ether3`, with a virtual machine that has a browser as the guest. |
| hAP lite | ✅ Yes | Install the package and allow `hotspot` in device mode first, see Step 1. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream"] --- R["hAP lite<br/>HotSpot on wlan-guest"]
    R -.-|"LAB-Guest<br/>192.168.99.1/24"| PH["Phone"]
    R ---|"ether2, management"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — Check the requirements

```routeros
/system/package/print where name=hotspot
/system/device-mode/print
/ip/dhcp-server/print where interface=wlan-guest
```

- **Package.** On SMIPS devices such as the hAP lite, HotSpot is a separate package. [[2]] If it is missing, install it from the router. It needs internet access and reboots at the end [[3]]:

```routeros
/system/package/update/check-for-updates
/system/package/enable hotspot
/system/package/apply-changes
```

CLI reference: [`/system/package`](https://manual.mikrotik.com/docs/cli-reference/system/package/#system-package) · [`/system/device-mode`](https://manual.mikrotik.com/docs/cli-reference/system/device-mode/#system-device-mode) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · [`/system/package/update/check-for-updates`](https://manual.mikrotik.com/docs/cli-reference/system/package/update/check-for-updates/#system-package-update-check-for-updates) · [`/system/package/enable`](https://manual.mikrotik.com/docs/cli-reference/system/package/enable/#system-package-enable) · [`/system/package/apply-changes`](https://manual.mikrotik.com/docs/cli-reference/system/package/apply-changes/#system-package-apply-changes)

- **Device mode.** `hotspot` must be `yes`. [[1d]] The mode `home` does not allow it. [[4a]] Run `/system/device-mode/update hotspot=yes`, and confirm it within the shown time with the button or by cutting the power. [[4b]]
- **DHCP.** Keep the DHCP server of F.04. The wizard offers its pool. [[1e]]

### Step 2 — Run the wizard

```routeros
/ip/hotspot/setup
```

CLI reference: [`/ip/hotspot/setup`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/setup/#ip-hotspot-setup) · Source: [[1e]]

The wizard asks these questions:

| Question | Answer in this lab |
| --- | --- |
| `hotspot interface` | `wlan-guest` |
| `local address of network` | `192.168.99.1/24` (offered) |
| `masquerade network` | `yes` |
| `address pool of network` | The offered pool of F.04 |
| `select certificate` | `none` |
| `ip address of smtp server` | `0.0.0.0` |
| `dns servers` | A resolver outside this router, for example `1.1.1.1` |
| `dns name` | `hotspot.lan` |
| `name of local hotspot user` | `user1`, then a password |

The answer to `dns servers` is written to `/ip/dns`. Do not enter the address of this router, or it would ask itself. [[1e]]

### Step 3 — Inspect what was created

```routeros
/ip/hotspot print
/ip/hotspot/profile print
/ip/hotspot/user print
```

CLI reference: [`/ip/hotspot`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/#ip-hotspot) · [`/ip/hotspot/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/profile/#ip-hotspot-profile) · [`/ip/hotspot/user`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/#ip-hotspot-user) · Source: [[1e]]

### Step 4 — Log in from the phone

Join `LAB-Guest`, open any `http://` page (or wait for the phone's login prompt), and log in as `user1`. Then:

```routeros
/ip/hotspot/host print
/ip/hotspot/active print
```

CLI reference: [`/ip/hotspot/host`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/host/#ip-hotspot-host) · [`/ip/hotspot/active`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/active/#ip-hotspot-active) · Source: [[1h]]

### Step 5 — Walled garden

```routeros
/ip/hotspot/walled-garden add dst-host=example.com
```

CLI reference: [`/ip/hotspot/walled-garden`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/walled-garden/#ip-hotspot-walled-garden) · Source: [[1g]]

Log out and check that `http://example.com` opens without login.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Phone before login | Login page |
| After login | Internet works; listed in `/ip/hotspot/active` |
| example.com before login | Opens |

## 🔄 Reset Before Method B

```routeros
/ip/hotspot/remove [find]
/ip/hotspot/profile/remove [find name!=default]
/ip/hotspot/user/remove [find]
/ip/hotspot/walled-garden/remove [find]
/ip/firewall/nat/remove [find comment="masquerade hotspot network"]
```

CLI reference: [`/ip/hotspot`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/#ip-hotspot) · [`/ip/hotspot/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/profile/#ip-hotspot-profile) · [`/ip/hotspot/user`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/user/#ip-hotspot-user) · [`/ip/hotspot/walled-garden`](https://manual.mikrotik.com/docs/cli-reference/ip/hotspot/walled-garden/#ip-hotspot-walled-garden) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

The last command removes the NAT rule of the wizard. Keep the DHCP server and the pool, because they belong to F.04.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Wizard

**IP → Hotspot → Servers → Hotspot Setup**, same answers as Method A.

### Step 2 — Users and active sessions

**IP → Hotspot → Users**, **Active**, **Hosts**.

### Step 3 — Walled garden

**IP → Hotspot → Walled Garden → +**: Dst. Host `example.com`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Lost WinBox access | HotSpot on your management interface [[1d]] | Manage from ether2. |
| `/ip/hotspot` does not exist or cannot be enabled | The package is missing, or device mode blocks it | Step 1. |
| No login page appears | Browser opened an HTTPS page | Open an `http://` page. [[1b]] |
| Rate limit not applied | FastTrack [[1d]] | Chapter K. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The HotSpot cannot replace HTTPS pages; devices find the portal through their own HTTP check.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/hotspot/setup` | Wizard: profile, server, user, NAT [[1e]] |
| `/ip/hotspot/active` | Logged-in users [[1h]] |
| `/ip/hotspot/host` | All devices seen on the HotSpot [[1h]] |
| Walled garden | Sites allowed before login [[1g]] |

## 💡 Key Takeaways

- Never run the HotSpot on the interface you manage the router from.
- Before login, guests have DHCP and DNS only.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A phone joins the network and cannot ping the router before login. Is something broken?</b></summary>

No. Before login, everything except DNS, the walled garden, and the login page is rejected, also ping. [[1b]]

</details>

<details>
<summary><b>2. A laptop has a fixed address from another network. Can it still use the HotSpot?</b></summary>

Yes, if the server has an address pool. The router answers for the gateway that the laptop expects, and translates its address. [[1e]]

</details>

<details>
<summary><b>3. You want the login page on `ether3`, which is a port of `bridge`. Where do you run the HotSpot?</b></summary>

On the bridge interface, not on the bridge port. [[1d]]

</details>

<details>
<summary><b>4. A walled garden rule has `dst-host` and `path`. Does it open an HTTPS page of that site?</b></summary>

No. HTTPS requests are matched by the host name only, and a rule with `path` matches only HTTP. [[1g]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — HotSpot (Captive portal)](https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/): [[1a]] top of the page · [[1b]] What a device can do before login · [[1c]] Firewall rules that HotSpot adds · [[1d]] Before you start · [[1e]] Set up a HotSpot · [[1f]] Log in over HTTPS · [[1g]] Sites: walled garden · [[1h]] Hosts and sessions
2. [RouterOS Manual — Feature Support Based on Architecture](https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/): [[2]] Feature Support by Architecture
3. [RouterOS Manual — Packages](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/): [[3]] Install a package from the router
4. [RouterOS Manual — Device mode](https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/): [[4a]] Available device-mode modes · [[4b]] Change device-mode
5. [RFC 8952 — Captive Portal Architecture](https://www.rfc-editor.org/rfc/rfc8952.html): [[5]] §appendix.a ppendix A. Existing Captive Portal Detection Implementations

[1a]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/ "HotSpot (Captive portal) › top of the page"
[1b]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#what-a-device-can-do-before-login "HotSpot (Captive portal) › What a device can do before login"
[1c]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#firewall-rules-that-hotspot-adds "HotSpot (Captive portal) › Firewall rules that HotSpot adds"
[1d]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#before-you-start "HotSpot (Captive portal) › Before you start"
[1e]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#set-up-a-hotspot "HotSpot (Captive portal) › Set up a HotSpot"
[1f]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#log-in-over-https "HotSpot (Captive portal) › Log in over HTTPS"
[1g]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#sites-walled-garden "HotSpot (Captive portal) › Sites: walled garden"
[1h]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/hotspot-captive-portal/#hosts-and-sessions "HotSpot (Captive portal) › Hosts and sessions"
[2]: https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/#feature-support-by-architecture "Feature Support Based on Architecture › Feature Support by Architecture"
[3]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/#install-a-package-from-the-router "Packages › Install a package from the router"
[4a]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#available-device-mode-modes "Device mode › Available device-mode modes"
[4b]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#change-device-mode "Device mode › Change device-mode"
[5]: https://www.rfc-editor.org/rfc/rfc8952.html#section-appendix.a "Captive Portal Architecture › §appendix.a ppendix A. Existing Captive Portal Detection Implementations"

---

**Previous:** [L.01 — PPPoE Server, Profiles, and Secrets](../01-pppoe-server-profiles-and-secrets/README.md) · **Next:** [L.03 — HotSpot Users and Profiles](../03-hotspot-users-and-profiles/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
