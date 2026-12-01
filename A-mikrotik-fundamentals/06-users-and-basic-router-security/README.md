<div align="center">

# Users and Basic Router Security

*Chapter A — MikroTik Fundamentals | Topic A.06*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — RouterOS logins, IP services · [MTCSE › Module 2 Firewall](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) — best practices for management access · [MTCSE › Module 5 Securing the Router](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=3) — secure connections, default ports

</div>

## 📝 Overview

A router reset to defaults has one account, `admin`, and several management services. This topic creates a personal administrator account, retires `admin`, and switches off the management services and discovery features the lab does not need, following MikroTik's own hardening guide.

## 🎯 Why This Matters

`admin` is the user name every attacker tries first, and every open management service is one more way in. MikroTik's guide recommends changing the default user name, using strong passwords, keeping management off the internet, and disabling what you do not use. [[2a]] Doing this early means every later lab runs on a router you control.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.04 — RouterOS CLI Basics](../04-routeros-cli-basics/README.md) | `set`, `find`, safe mode. |
| [A.05 — Default Configuration and Reset](../05-default-configuration-and-reset/README.md) | The way back if you lock yourself out. |

## 📚 Theory

### Users and groups

The default configuration has one user, `admin`, in the `full` group. Each user belongs to exactly one group, and the group's policies decide what the user may do. [[1a]]

| Default group | Summary [[1b]] |
| --- | --- |
| `read` | Can view, but not change, the configuration. It still includes `reboot` and `sensitive`. |
| `write` | Can change the configuration, but not users and groups (`!policy`). |
| `full` | Everything, including `policy` (managing users). |

The three default groups cannot be deleted. A policy written with `!` in front is revoked. [[1b]]

### Passwords

MikroTik recommends passwords of at least 12 characters, mixing character classes and avoiding dictionary words. Inside quotes, `"`, `\`, and `$` must be escaped with a backslash. [[2b]] `/user/settings` can enforce a minimum length and number of character categories. [[1c]]

### Restricting where a user may log in from

A user's `address` property limits logins to the given network, for example `192.168.88.0/24`. [[1c]]

### Management services

RouterOS runs a set of management services, each on a default port. [[4a]]

| Service | Port [[4b]] |
| --- | --- |
| ftp | 21 |
| ssh | 22 |
| telnet | 23 |
| www (WebFig) | 80 |
| www-ssl | 443 |
| winbox | 8291 |
| api / api-ssl | 8728 / 8729 |

Services cannot be added, only enabled, disabled, or changed. [[4a]] MikroTik's guide disables telnet, ftp, www, and api, and shows how to limit a service to one network with `available-from`. [[2c]] Telnet sends everything unencrypted.

### Layer 2 access and discovery

MAC-Telnet and MAC-WinBox work without an IP address and are not blocked by the IP firewall. [[3a]] In the default configuration they are allowed only on the `LAN` interface list. [[3b]] The guide also shows how to stop Neighbor Discovery from announcing the router. [[2d]]

### Firewall from the WAN

The default firewall already blocks management access from the WAN side, and MikroTik advises against exposing management services to the internet at all; use a VPN such as WireGuard instead. [[2e]]

### How it connects

```text
A.06 own user + fewer services ──► Chapter H firewall builds the next layer of protection
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration with A.03 internet access |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. Without it, a CHR has no firewall at all, and its services listen on every port. [[2e]] |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
```

> [!WARNING]
> Do the steps in order. Never disable `admin` before you have logged in successfully with the new account. If you lock yourself out, use the reset button (A.05).

## 💻 Method A — CLI

### Step 1 — Look at users, groups, and services

```routeros
/user/print
/user/group/print
/ip/service/print
```

CLI reference: [`/user`](https://manual.mikrotik.com/docs/cli-reference/user/#user) · [`/user/group`](https://manual.mikrotik.com/docs/cli-reference/user/group/#user-group) · [`/ip/service`](https://manual.mikrotik.com/docs/cli-reference/ip/service/#ip-service)

### Step 2 — Create your own administrator

```routeros
/user/add name=netadmin group=full password="YOUR_STRONG_PASSWORD"
```

CLI reference: [`/user`](https://manual.mikrotik.com/docs/cli-reference/user/#user)

The password is mandatory. [[1d]] Use your own name instead of `netadmin` and a password that follows the rules above. [[2b]]

### Step 3 — Log in as the new user

Open a second PowerShell window and run `ssh netadmin@192.168.88.1`. Keep the first session open until this works.

### Step 4 — Disable `admin` and restrict your user

```routeros
/user/disable admin
/user/set netadmin address=192.168.88.0/24
/user/print
```

CLI reference: [`/user`](https://manual.mikrotik.com/docs/cli-reference/user/#user) · Source: [[2f]][[1d]]

`admin` now shows the `X` flag.

### Step 5 — Turn off unused services

```routeros
/ip/service/disable telnet,ftp,www,api
/ip/service/set winbox,ssh available-from=192.168.88.0/24
/ip/ssh/set strong-crypto=yes
/ip/service/print
```

| Parameter | What it does here |
| --- | --- |
| `strong-crypto=yes` | Allows only the stronger ciphers, HMAC algorithms, and key exchange sizes. |

Full argument list: [`/ip/service`](https://manual.mikrotik.com/docs/cli-reference/ip/service/#ip-service) · [`/ip/ssh`](https://manual.mikrotik.com/docs/cli-reference/ip/ssh/#ip-ssh) · Source: [[2c]][[4c]]

### Step 6 — Disable other unused features

```routeros
/tool/bandwidth-server/set enabled=no
/ip/proxy/set enabled=no
/ip/socks/set enabled=no
/ip/upnp/set enabled=no
```

| Parameter | What it does here |
| --- | --- |
| `enabled=no` | Stops the router from answering bandwidth tests. |
| `enabled=no` | Keeps the web proxy off. |
| `enabled=no` | Keeps the SOCKS proxy off. |
| `enabled=no` | Keeps UPnP off, so devices in the LAN cannot open ports by themselves. |

Full argument list: [`/tool/bandwidth-server`](https://manual.mikrotik.com/docs/cli-reference/tool/bandwidth-server/#tool-bandwidth-server) · [`/ip/proxy`](https://manual.mikrotik.com/docs/cli-reference/ip/proxy/#ip-proxy) · [`/ip/socks`](https://manual.mikrotik.com/docs/cli-reference/ip/socks/#ip-socks) · [`/ip/upnp`](https://manual.mikrotik.com/docs/cli-reference/ip/upnp/#ip-upnp) · Source: [[2g]]

MAC access stays allowed on `LAN` so the recovery path from A.02 keeps working. [[3c]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `ssh admin@192.168.88.1` | Login refused |
| `ssh netadmin@192.168.88.1` | Login works |
| `/ip/service/print` | telnet, ftp, www, api disabled |
| Internet from laptop | Still works |

## 🔄 Reset Before Method B

Reset to the default configuration with the reset button (A.05), log in as `admin`, and repeat A.03 if you need internet access while following Method B.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Create your own administrator

**System → Users → +**: Name `netadmin`, Group `full`, password twice. [[1d]]

### Step 2 — Log in as the new user

Open a second WinBox window and log in as `netadmin`.

### Step 3 — Disable `admin` and restrict your user

In **System → Users**, disable `admin`. Open `netadmin` and set **Allowed Address** to `192.168.88.0/24`. [[1d]]

### Step 4 — Turn off unused services

**IP → Services**: disable telnet, ftp, www, and api. Open winbox and ssh and set **Available From** to `192.168.88.0/24`. [[4c]][[2c]]

### Step 5 — Disable other unused features

**Tools → BTest Server**: disable. **IP → Proxy**, **IP → SOCKS**, **IP → UPnP**: make sure each is disabled. [[2g]]

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli), using WinBox logins and **IP → Services**.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Locked out after disabling `admin` | New user's password or address wrong | Reset button (A.05). |
| Login refused from the laptop | Laptop not in the user's `address` network [[1d]] | Check the laptop IP with `ipconfig`. |
| WinBox cannot connect by IP | `available-from` excludes the laptop [[2c]] | Use MAC WinBox from the LAN [[3b]] and fix the setting. |
| Password with `$` rejected or changed | Special characters not escaped [[2b]] | Escape `"`, `\`, `$` with `\`. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- This is a starting point, not a complete hardening: the firewall comes in Chapter H.

## 🔬 Evidence from My Other Labs

I applied the same ideas on the CHR routers of my MTCNA lab:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Read-only user `noc` | Can log in and view; the terminal is refused with `not enough permissions` | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Management services after hardening | Only WinBox and SSH, from `192.168.56.0/24` | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/user/add name=… group=full password=…` | New administrator [[1d]] |
| `/user/disable admin` | Retire the default name [[2f]] |
| `/user/set … address=192.168.88.0/24` | Log in only from the LAN [[1d]] |
| `/ip/service/disable telnet,ftp,www,api` | Fewer open services [[2c]] |
| `available-from=` | Limit a service to a network [[2c]] |
| MAC-WinBox on `LAN` only | Default; keeps recovery possible [[3c]] |

## 💡 Key Takeaways

- Log in with the new account before disabling `admin`.
- Disable what you do not use and limit the rest to the LAN.
- Management from the internet belongs behind a VPN, not on an open port.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why create a new administrator before disabling `admin`?</b></summary>

If the new account does not work, `admin` is still the way in. The guide recommends another user name because `admin` is the known default. [[2f]]

</details>

<details>
<summary><b>2. Can a user in the `read` group cause harm?</b></summary>

Yes. The group still includes the `reboot` and `sensitive` policies, so the manual warns against giving it to untrusted users. [[1b]]

</details>

<details>
<summary><b>3. The IP firewall blocks everything from the WAN. Does it also stop MAC-WinBox on the LAN?</b></summary>

No. The MAC server takes the packets directly from the interface, so IP firewall rules do not stop them. [[3a]] Limit it with an interface list. [[3c]]

</details>

<details>
<summary><b>4. What does `available-from=192.168.88.0/24` change on a service?</b></summary>

The service answers only clients from that network. [[4c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — User](https://manual.mikrotik.com/docs/authentication-authorization-accounting/user/): [[1a]] top of the page · [[1b]] User groups · [[1c]] Change a password · [[1d]] Create a user
2. [RouterOS Manual — Securing your router](https://manual.mikrotik.com/docs/getting-started/securing-your-router/): [[2a]] top of the page · [[2b]] Access password · [[2c]] Management service ports · [[2d]] Neighbor Discovery · [[2e]] Securing access to the device · [[2f]] Access Username · [[2g]] Additional Services
3. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/): [[3a]] Transport · [[3b]] top of the page · [[3c]] Allow MAC access only on trusted interfaces
4. [RouterOS Manual — Services](https://manual.mikrotik.com/docs/system-information-and-utilities/services/): [[4a]] top of the page · [[4b]] Manage services in WinBox · [[4c]] Limit who can use a service

[1a]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/user/ "User › top of the page"
[1b]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/user/#user-groups "User › User groups"
[1c]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/user/#change-a-password "User › Change a password"
[1d]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/user/#create-a-user "User › Create a user"
[2a]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/ "Securing your router › top of the page"
[2b]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#access-password "Securing your router › Access password"
[2c]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#management-service-ports "Securing your router › Management service ports"
[2d]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#neighbor-discovery "Securing your router › Neighbor Discovery"
[2e]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#securing-access-to-the-device "Securing your router › Securing access to the device"
[2f]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#access-username "Securing your router › Access Username"
[2g]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#additional-services "Securing your router › Additional Services"
[3a]: https://manual.mikrotik.com/docs/management-tools/mac-server/#transport "MAC server › Transport"
[3b]: https://manual.mikrotik.com/docs/management-tools/mac-server/ "MAC server › top of the page"
[3c]: https://manual.mikrotik.com/docs/management-tools/mac-server/#allow-mac-access-only-on-trusted-interfaces "MAC server › Allow MAC access only on trusted interfaces"
[4a]: https://manual.mikrotik.com/docs/system-information-and-utilities/services/ "Services › top of the page"
[4b]: https://manual.mikrotik.com/docs/system-information-and-utilities/services/#manage-services-in-winbox "Services › Manage services in WinBox"
[4c]: https://manual.mikrotik.com/docs/system-information-and-utilities/services/#limit-who-can-use-a-service "Services › Limit who can use a service"

---

**Previous:** [A.05 — Default Configuration and Reset](../05-default-configuration-and-reset/README.md) · **Next:** [A.07 — Backup, Export, and Restore](../07-backup-export-and-restore/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
