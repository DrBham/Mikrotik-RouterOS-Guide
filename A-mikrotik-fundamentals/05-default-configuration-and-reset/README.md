<div align="center">

# Default Configuration and Reset

*Chapter A — MikroTik Fundamentals | Topic A.05*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — resetting a device, Netinstall, FlashFig

</div>

## 📝 Overview

A new MikroTik router already contains a configuration written by MikroTik. This topic shows what that configuration contains, how to read it, and the three ways to reset a router: back to the defaults, to an empty configuration, or with the reset button.

## 🎯 Why This Matters

Most tutorials, including Chapter C of this guide, start from a known state. If the router still has old settings, the same commands give different results. Being able to reset on purpose, and to recover access afterwards, is what makes it safe to experiment in a lab.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.02 — Connecting to RouterOS Using WinBox](../02-connecting-to-routeros-using-winbox/README.md) | MAC login is needed after an empty reset. |
| [A.04 — RouterOS CLI Basics](../04-routeros-cli-basics/README.md) | Reading `print` output. |

## 📚 Theory

### Default configuration types

MikroTik ships different default configurations depending on the device: CPE Router, LTE CPE AP router, AP Router, PTP Bridge, W60G Bridge, WISP Bridge, Switch, IP Only, and CAP. [[1a]]

For the AP Router type, ether1 is the WAN port with a DHCP client, the IP firewall, and NAT. The other Ethernet ports and the wireless interfaces are in a LAN bridge with `192.168.88.1/24`, a DHCP server, and DNS. [[1b]] The IP Only type only puts `192.168.88.1/24` on the first port. [[1c]]

The exact commands that build the default configuration can be printed on the router:

```routeros
/system/default-configuration/print
```

CLI reference: [`/system/default-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/default-configuration/#system-default-configuration) · Source: [[1d]]

### What a reset does

`/system/reset-configuration` (or **System → Reset Configuration** in WinBox) resets the configuration, including users and the `admin` password, and saves a backup first. [[2a]] RouterOS asks for confirmation before it continues. [[3a]]

| Option | Effect |
| --- | --- |
| *(none)* | Reboot with the default configuration. [[2a]] |
| `no-defaults=yes` | Reboot with no configuration at all. [[3a]] |
| `skip-backup=yes` | Do not save `auto-before-reset.backup` first. [[3a]] |
| `keep-users=yes` | Keep the existing user accounts. [[3a]] |
| `run-after-reset=` | Run your own `.rsc` script after the reset. [[3a]] |

The manual's example for an empty router is:

```routeros
/system/reset-configuration no-defaults=yes skip-backup=yes
```

CLI reference: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration) · Source: [[3a]]

### The reset button

Without a login, use the reset button: disconnect power, hold the button, reconnect power, and release when the USR LED starts flashing. The device reboots with the default configuration. Holding the button longer starts other modes (backup RouterBOOT loader, CAPs mode, Netinstall). [[2b]]

### Safe mode does not protect a reset

Safe mode ignores commands that require a reboot, such as resetting the configuration. [[4]] A reset cannot be undone with Ctrl+X or `/undo`. The way back is the backup that RouterOS saves by itself: restoring `auto-before-reset.backup` brings the old configuration back, and the files on the router survive the reset. [[3a]] That is why `skip-backup=yes` belongs only in a lab.

### After an empty reset

With `no-defaults=yes` the router has no IP address on any port. You reach it again through a MAC connection in WinBox, which works without an IP address. [[5a]]

### When a reset is not enough: Netinstall and FlashFig

A reset only rebuilds the configuration. Two other tools work over the network from a computer on the same layer 2 segment:

| Tool | What it does | Use it when |
| --- | --- | --- |
| Netinstall | Starts the device from the network, formats its storage, and installs the packages you selected. [[7]] | The router no longer starts, cannot be reached, or RouterOS itself is damaged. [[7]] |
| FlashFig | Sends a configuration file to a new RouterBOARD in about three seconds. [[8]] | Many identical devices need the same first configuration. [[8]] |

Formatting removes everything on the router, so keep a backup and an export on the computer first (A.07).

### How it connects

```text
A.05 Reset to defaults ──► A.03 internet lab works again
A.05 Reset to empty    ──► Chapter C builds the gateway by hand
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Laptop | On ether2 |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | A CHR has no default configuration and no reset button. Practise the empty reset, then use the start file below. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
```

> [!WARNING]
> Both resets erase the A.03 internet setup. Save this page on your phone first. After the topic, reset to defaults and repeat A.03.

### A virtual lab with the same ports

A CHR is RouterOS in a virtual machine. With two network adapters it takes the place of the hAP lite, and your laptop stays the LAN client:

| Port | hAP lite | CHR in VirtualBox |
| --- | --- | --- |
| `ether1` | Cable to the home router | Adapter 1, **NAT**: the router gets an address and reaches the internet [[9a]] |
| `ether2` | Cable to the laptop | Adapter 2, **Host-only Adapter**: works like a cable between the CHR and the laptop [[9b]] |
| `ether3`, `ether4` | More devices | Adapters 3 and 4, **Internal Network**: for more virtual machines [[9c]] |
| `wlan1` | Wi-Fi | Not available |

1. Create a host-only network only for this lab, and turn its DHCP server off. The CHR gives out the addresses.
2. In Windows, leave the new network adapter on automatic addressing (DHCP).
3. Turn the adapter off in Windows when you have finished. Otherwise, Windows may send its own internet traffic through the CHR.

The manual describes the installation itself. [[10a]]

### The same starting point on a CHR

A new CHR has a DHCP client on `ether1` [[10b]], but no LAN, no NAT, and no firewall [[11]]. The file [`chr-start.rsc`](chr-start.rsc) gives it what the hAP lite has by default. The settings come from the script of MikroTik. [[12]] Copy the file to the router (A.07), then run:

```routeros
/system/reset-configuration no-defaults=yes keep-users=yes skip-backup=yes run-after-reset=chr-start.rsc
```

CLI reference: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration)

From now on, this command is the reset to defaults of your CHR. The file survives the reset, so you can use it before every lab. [[3a]] If a line of the file fails, the log shows `error while running run-after-reset script`. [[3b]]

### Labs with two or more routers

These labs use CHRs in GNS3, so one hAP lite is enough for the whole guide. The PCs can be VPCS, which support DHCP and ping. [[13]]

In my setup, `ether1` of every CHR belongs to a host-only network for WinBox, and the cables of a lab start at `ether2` ([MTCRE LAB-00](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-00%20GNS3%20and%20VirtualBox%20Setup/README.md) shows how to build it). If you do the same:

- Move all ports of a lab up by one. Read `ether1` as `ether2`, and `ether2` as `ether3`.
- For the start file, set `wan` to `ether2`, `lan` to `ether3` and `ether4`, and `mgmt` to `ether1`. Without the last one, the firewall blocks WinBox.

A lab may give `ether1` a fixed address. A new CHR has a DHCP client there, so remove it first: `/ip/dhcp-client/remove [find interface=ether1]`.

## 💻 Method A — CLI

### Step 1 — Read the default configuration script

```routeros
/system/default-configuration/print
```

CLI reference: [`/system/default-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/default-configuration/#system-default-configuration)

Look for the parts described in the theory: the bridge, the address `192.168.88.1/24`, the DHCP server, the DHCP client on ether1, and the NAT rule. [[1b]]

### Step 2 — Reset to the default configuration

```routeros
/system/reset-configuration
```

CLI reference: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration)

Answer `y`. [[3a]] The router reboots. Log in again by SSH at `192.168.88.1` after about a minute.

### Step 3 — Find the automatic backup

```routeros
/file/print
```

CLI reference: [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file)

The reset saved `auto-before-reset.backup`. [[3a]]

### Step 4 — Reset to an empty configuration

```routeros
/system/reset-configuration no-defaults=yes skip-backup=yes
```

CLI reference: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration) · Source: [[3a]]

After the reboot, SSH to `192.168.88.1` no longer works because the router has no IP address.

### Step 5 — Reconnect by MAC and check

Open WinBox, connect to the router's MAC address from **Neighbors**, and open **New Terminal**. [[5a]]

```routeros
/ip/address/print
/interface/bridge/print
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge)

Both lists are empty.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| After default reset | `192.168.88.1/24` on the bridge [[1b]] |
| `/file/print` | `auto-before-reset.backup` [[3a]] |
| After empty reset | No addresses, no bridge |

## 🔄 Reset Before Method B

Use the reset button to return to the default configuration [[2b]], then log in again by IP.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Open Reset Configuration

Open **System → Reset Configuration**. [[2a]]

### Step 2 — Reset to the defaults

Leave every option unticked and click **Reset Configuration**. Confirm. The router reboots with the default configuration. [[2a]]

### Step 3 — Reset to an empty configuration

Open the window again, tick **No Default Configuration** and **Do Not Backup**, and reset. [[2a]][[3a]]

### Step 4 — Reconnect by MAC

Connect from **Neighbors** using the MAC address, then check **IP → Addresses** is empty. [[5a]]

### Step 5 — Return to the defaults

Reset again with every option unticked, or use the reset button, so the lab is ready for A.06. Then repeat A.03 for internet access.

### Verify (WinBox)

| Check | Expected result |
| --- | --- |
| After default reset | Address `192.168.88.1/24` in IP → Addresses [[1b]] |
| After empty reset | IP → Addresses is empty |
| After Step 5 | Default configuration back |

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Router not found after empty reset | Looking for an IP that no longer exists | Use the MAC address in Neighbors. [[5a]] |
| Neighbors list empty | Cable on ether1, or MAC session unreliable [[6]] | Use ether2; retry the MAC connection. |
| Router came up in CAPs or Netinstall mode | Reset button held too long [[2c]] | Repeat, releasing as soon as the USR LED flashes. |
| Internet stopped working | The reset removed the A.03 setup | Repeat A.03. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- A reset cannot be undone with Ctrl+X or `/undo`; take a backup (A.07) first.

## 🔬 Evidence from My Other Labs

Every kind of reset in this lesson was run on a hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Content of the default configuration | `192.168.88.1/24` on `bridge`, DHCP server, DHCP client on `ether1`, masquerade, 12 IPv4 and 24 IPv6 filter rules | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| Import of an edited export on a blank router | Router unreachable by MAC and by IP afterwards | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| Recovery with Netinstall | `routeros` and `wireless` 7.25.2 installed, then the default configuration was back | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/system/default-configuration/print` | Show the default script [[1d]] |
| `/system/reset-configuration` | Reset to defaults, after a backup [[2a]][[3a]] |
| `no-defaults=yes` | Empty configuration [[3a]] |
| `skip-backup=yes` | No `auto-before-reset.backup` [[3a]] |
| Reset button | Hold, power on, release when USR flashes [[2b]] |
| After empty reset | Log in by MAC [[5a]] |

## 💡 Key Takeaways

- The default configuration already makes a SOHO router a working gateway with ether1 as WAN.
- A reset cannot be undone with safe mode or `/undo`.
- After an empty reset, the MAC connection is the way back in.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. What is the difference between a default reset and `no-defaults=yes`?</b></summary>

A default reset removes your configuration and applies the default one. `no-defaults=yes` leaves the router without any configuration. [[3a]]

</details>

<details>
<summary><b>2. After an empty reset, why does the browser or SSH no longer reach `192.168.88.1`?</b></summary>

That address came from the default configuration. [[1b]] Without it the router has no IP address, so only a MAC connection works. [[5b]]

</details>

<details>
<summary><b>3. You reset the wrong router. Which file can save you?</b></summary>

`auto-before-reset.backup`, saved automatically before the reset unless `skip-backup=yes` was used. [[3a]]

</details>

<details>
<summary><b>4. The router does not start any more. Reset or Netinstall?</b></summary>

Netinstall. It installs RouterOS again over the network and does not need a working system. [[7]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Default configurations](https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/): [[1a]] top of the page · [[1b]] AP router · [[1c]] IP only · [[1d]] Read the default configuration of your device
2. [RouterOS Manual — RouterOS configuration reset](https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/): [[2a]] Reset from RouterOS · [[2b]] Reset with the reset button · [[2c]] Other reset button functions
3. [RouterOS Manual — Configuration Management](https://manual.mikrotik.com/docs/getting-started/configuration-management/): [[3a]] Reset the configuration · [[3b]] Import a configuration
4. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/): [[4]] Safe Mode
5. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/): [[5a]] Connect with MAC Telnet · [[5b]] top of the page
6. [RouterOS Manual — WinBox](https://manual.mikrotik.com/docs/management-tools/winbox/): [[6]] Login section
7. [RouterOS Manual — Netinstall](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/netinstall/)
8. [RouterOS Manual — FlashFig](https://manual.mikrotik.com/docs/management-tools/flashfig/)
9. [VirtualBox User Guide — Networking](https://www.virtualbox.org/manual/topics/networkingdetails.html): [[9a]] Network Address Translation (NAT) · [[9b]] Host-Only Networking · [[9c]] Internal Networking
10. [RouterOS Manual — CHR: Installation](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/): [[10a]] Create the virtual machine · [[10b]] First login
11. [RouterOS Manual — Securing your router](https://manual.mikrotik.com/docs/getting-started/securing-your-router/): [[11]] Securing access to the device
12. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt)
13. [GNS3 Documentation — VPCS](https://docs.gns3.com/docs/emulators/vpcs)

[1a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/ "Default configurations › top of the page"
[1b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/#ap-router "Default configurations › AP router"
[1c]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/#ip-only "Default configurations › IP only"
[1d]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/#read-the-default-configuration-of-your-device "Default configurations › Read the default configuration of your device"
[2a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/#reset-from-routeros "RouterOS configuration reset › Reset from RouterOS"
[2b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/#reset-with-the-reset-button "RouterOS configuration reset › Reset with the reset button"
[2c]: https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/#other-reset-button-functions "RouterOS configuration reset › Other reset button functions"
[3a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#reset-the-configuration "Configuration Management › Reset the configuration"
[3b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#import-a-configuration "Configuration Management › Import a configuration"
[4]: https://manual.mikrotik.com/docs/management-tools/console/#safe-mode "Console › Safe Mode"
[5a]: https://manual.mikrotik.com/docs/management-tools/mac-server/#connect-with-mac-telnet "MAC server › Connect with MAC Telnet"
[5b]: https://manual.mikrotik.com/docs/management-tools/mac-server/ "MAC server › top of the page"
[6]: https://manual.mikrotik.com/docs/management-tools/winbox/#login-section "WinBox › Login section"
[7]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/netinstall/ "Netinstall › top of the page"
[8]: https://manual.mikrotik.com/docs/management-tools/flashfig/ "FlashFig › top of the page"
[9a]: https://www.virtualbox.org/manual/topics/networkingdetails.html#network_nat "Networking › Network Address Translation (NAT)"
[9b]: https://www.virtualbox.org/manual/topics/networkingdetails.html#network_hostonly "Networking › Host-Only Networking"
[9c]: https://www.virtualbox.org/manual/topics/networkingdetails.html#network_internal "Networking › Internal Networking"
[10a]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/#create-the-virtual-machine "CHR: Installation › Create the virtual machine"
[10b]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/#first-login "CHR: Installation › First login"
[11]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#securing-access-to-the-device "Securing your router › Securing access to the device"
[12]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt "default configuration script, router mode › top of the page"
[13]: https://docs.gns3.com/docs/emulators/vpcs "VPCS › top of the page"

---

**Previous:** [A.04 — RouterOS CLI Basics](../04-routeros-cli-basics/README.md) · **Next:** [A.06 — Users and Basic Router Security](../06-users-and-basic-router-security/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
