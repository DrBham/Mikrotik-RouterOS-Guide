<div align="center">

# Connecting to RouterOS Using WinBox

*Chapter A — MikroTik Fundamentals | Topic A.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Recorded-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Tested on:** hAP lite (RB941-2nD), RouterOS 7.20.7, WinBox 4.5 · **Evidence:** recorded (2026-11-23)

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — first access, WinBox and MAC-WinBox, SSH, RoMON, WebFig, mobile app

</div>

## 📝 Overview

Before a router can be configured, we need a way to reach it. This topic connects a laptop to a MikroTik hAP lite, logs in to the RouterOS command line over SSH, and then logs in again with WinBox.

After this topic you can:

- Connect a computer to the correct router port.
- Log in to the RouterOS CLI over SSH and run read-only commands.
- Find the router in WinBox and log in by MAC address or IP address.

## 🎯 Why This Matters

Every later topic starts with "log in to the router". If we cannot log in, we cannot configure anything. Knowing two ways in (MAC and IP) also matters for recovery: MikroTik documents MAC access for the first setup of a new router and for recovering a router whose IP settings are wrong or missing. [[3a]]

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.01 — Introduction to MikroTik](../01-introduction-to-mikrotik/README.md) | Explains what RouterOS, WinBox, and the CLI are. |

## 📚 Theory

### Which port to use

The official First Time Configuration guide says to connect the computer to any Ethernet port **except ether1**, and to connect the ISP cable to ether1. After powering on, wait about one minute for the router to boot. [[1a]]

On devices with a default configuration, ether1 is the WAN port with a DHCP client and firewall, while the other Ethernet ports are in the LAN bridge with the address `192.168.88.1/24`. [[5]] Plugging the laptop into ether1 would put it on the WAN side.

### Two ways WinBox can connect

| | IP connection | MAC connection |
| --- | --- | --- |
| How it works | WinBox connects to the router's `winbox` service on **TCP port 8291**. [[2a]] | MAC WinBox works at layer 2 using the router's MAC address, carried as UDP port 20561 inside Ethernet frames. [[3b]] |
| Needs an IP address on the router? | Yes | No |
| Reliability | Preferred | "A MAC session uses network broadcasts and is not 100% reliable." [[2a]] |
| Typical use | Normal daily management | First setup, or recovery when IP settings are wrong or missing. [[3a]] |

The WinBox manual recommends using an IP address whenever possible. [[2a]] The First Time Configuration guide recommends the MAC address when the IP address is unreachable or shows `0.0.0.0`. [[1b]]

### How WinBox finds the router

The WinBox **Neighbors** tab lists routers on the same layer 2 network; selecting one connects to it. [[2b]] This only works when the laptop and router share the same Ethernet segment, which is why the cable must go to a LAN port.

### Default login

Username `admin`. The password is empty, or it is the password printed on the device label, if the device has one. [[1b]]

### The RouterOS CLI

The CLI prompt shows the user, router identity, and current menu path, for example `[admin@MikroTik] >`. Commands are organised in a hierarchy such as `/ip/route/print`; `/` goes to the top level and `..` goes up one level. Pressing **Tab** completes a word and pressing it twice lists the options. **F1** shows help. [[4a]]

**Safe mode** (Ctrl+X or F4) undoes changes made in that session if the session ends abnormally. [[4b]] It is a useful habit before changing anything over a remote connection.

### Other ways in

SSH and WinBox are enough for this guide. The MTCNA outline lists more, and each one solves a different problem:

| Method | What it needs | When it helps |
| --- | --- | --- |
| WebFig | A web browser and an IP address in the router's subnet, by default `192.168.88.1`. [[9]] | No WinBox on the computer. |
| Mobile app | A phone connected to the router's Wi-Fi. [[10]] | First setup in the field. |
| Quick Set | WinBox or WebFig, on a router that still has its default configuration. [[11]] | A home setup on one page. It can overwrite settings made by hand, so do not use it later. [[11]] |
| MAC Telnet | A second RouterOS device on the same layer 2 segment. [[3c]] | The router has no usable IP address. The session is not encrypted. [[3d]] |
| RoMON | RoMON enabled on each router; device-mode must not be `home`. [[12]] | Reaching a router several hops away when its IP configuration or firewall is broken. [[12]] |
| Serial console | A serial port and a null-modem cable. [[13]] | Initial or recovery setup without any network. The hAP lite has no serial port. |

### How it connects

```text
A.01 What RouterOS is ──► A.02 How to log in ──► A.03 Lab internet access ──► A.04 CLI basics
                               │
                               └── MAC access is the recovery path when IP settings break (used again in A.05 reset)
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| RouterOS version | 7.20.7 (long-term), from `/system/resource/print` |
| WinBox version | 4.5 |
| Computer | Laptop, Windows 11 |
| Connection | Laptop Ethernet ↔ hAP lite **ether2** |
| Starting state | Factory default configuration (reset with the reset button) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Build the [virtual lab](../05-default-configuration-and-reset/README.md#a-virtual-lab-with-the-same-ports) first. WinBox lists the CHR under **Neighbors** like any other router. It has no reset button. |
| hAP lite | ✅ Yes | All steps were recorded on this router. |

![Lab topology](images/topology.svg)

### Internet access during this topic

This topic does not need the router to be online. If your laptop loses internet access when the cable is connected, open this guide on your phone for now. The next topic, [A.03 — Lab Internet Access](../03-lab-internet-access/README.md), gives the lab router an internet connection so that later topics can be followed on the laptop.

### Starting state: reset to defaults

If the router was configured before, return it to the factory default configuration with the reset button [[7a]]. On the hAP lite the button is the hole labelled **RES/WPS**, next to the power socket, and the front LEDs are labelled **PWR** and **ACT**:

![hAP lite front panel: RES/WPS button, ACT and PWR LEDs, laptop cable in port 2](images/reset-button.jpg)

*Illustration digitally enhanced from a photo of the lab router.*

1. Disconnect power, then press and hold the reset button.
2. Reconnect power while holding the button.
3. Release the button when the LED starts flashing. The reset page calls it the **USR** LED [[7a]]; the hAP lite manual says the green LED [[8]].
4. The device reboots with the default configuration.

The reset also removes the current password. [[7a]] Holding the button longer after the LED flashes starts other modes (CAPsMAN, Netinstall), so release it as soon as the LED starts flashing. [[7b]]

## 💻 Method A — CLI

In this method we reach the RouterOS command line directly over SSH, without WinBox. The console is available over serial, Telnet, SSH, or the WinBox terminal. [[4c]]

### Step 1 — Connect the cable

Connect the laptop to **ether2** (any port except ether1) and power on the router. Wait about one minute. [[1a]]

With the default configuration, the LAN bridge has the address `192.168.88.1/24` and runs a DHCP server, so the laptop should receive an address in `192.168.88.0/24` automatically. [[5]]

```powershell
ipconfig
```

Use plain `ipconfig`, not `ipconfig /all`, so the laptop's MAC addresses are not shown.

![ipconfig shows the Ethernet adapter with 192.168.88.254 and gateway 192.168.88.1](images/cli/01-laptop-ip-address.png)

### Step 2 — Log in over SSH

Open PowerShell on the laptop and run:

```powershell
ssh admin@192.168.88.1
```

Username `admin`; the password is empty, or the one printed on the device label. [[1b]]

The RouterOS SSH server is enabled by default and listens on TCP port 22. [[6]]

On the first connection, SSH shows the router's host key fingerprint and asks for confirmation; type `yes`. The fingerprint is covered here.

![First SSH connection: host key prompt, a timeout at the password prompt, and a second attempt](images/cli/02a-ssh-first-connect.png)

After login, RouterOS asks whether to show the license, then describes the default configuration. Press any key except `r` to keep it.

![RouterOS 7.20.7 welcome banner and default configuration summary](images/cli/02-ssh-login.png)

### Step 3 — Read router information

These commands only read information; they do not change the configuration.

```routeros
/system/resource/print
/system/identity/print
/ip/address/print
```

CLI reference: [`/system/resource`](https://manual.mikrotik.com/docs/cli-reference/system/resource/#system-resource) · [`/system/identity`](https://manual.mikrotik.com/docs/cli-reference/system/identity/#system-identity) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

| Command | What it shows |
| --- | --- |
| `/system/resource/print` | RouterOS version, board name, uptime, CPU, and memory. |
| `/system/identity/print` | The router's name, shown in the prompt. |
| `/ip/address/print` | IP addresses configured on each interface. |

Menu words can be separated by `/` or by a space [[4d]], so `system resource print` works the same as `/system/resource/print`.

![Output of resource, identity, and IP address print](images/cli/03-read-router-info.png)

### Step 4 — Practise CLI navigation

```routeros
/ip
address
print
..
/
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Press **Tab** twice after `/ip/` to list the submenus, and **F1** for help. [[4e]]

![Pressing Tab twice after ip lists the submenus](images/cli/04-cli-navigation.png)

![Pressing Tab twice after ip address/ lists the commands of that menu](images/cli/04b-cli-tab-commands.png)

### Step 5 — Log out

Type `/quit`, or press Ctrl+D on an empty prompt. [[4f]]

![quit closes the session](images/cli/05-logout.png)

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Laptop IP address | An address in `192.168.88.0/24` [[5]] | `192.168.88.254/24`, gateway `192.168.88.1` |
| SSH login | Prompt similar to `[admin@MikroTik] >` [[4a]] | `[admin@MikroTik] >` |
| `/system/resource/print` | Board name and RouterOS version | `board-name: hAP lite`, `version: 7.20.7 (long-term)`, `architecture-name: smips` |
| `/ip/address/print` | `192.168.88.1/24` on the LAN bridge [[5]] | `192.168.88.1/24` on `bridge` (`defconf`) |

## 🔄 Reset Before Method B

Method A only read information, so the router is still in its starting state. **No reset is needed for this topic.** Later topics that change the configuration will reset here before Method B.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Download WinBox

Download WinBox from the official link `https://mt.lv/winbox`. On Windows it is a ZIP file containing `WinBox.exe`; no installation is needed. [[1c]]

![WinBox download page showing version 4.5 for Windows, macOS, and Linux](images/gui/01-download-winbox.png)

### Step 2 — Find the router in Neighbors

Keep the laptop connected to ether2. Open WinBox and select the **Neighbors** tab. The router should appear with its MAC address, IP address, identity, and RouterOS version. [[2b]]

![Neighbors tab listing the router at 192.168.88.1, identity MikroTik, RouterOS 7.20.7; MAC address covered](images/gui/02-neighbors-list.png)

### Step 3 — Log in by MAC address

1. Click the router's **MAC address**. [[1b]]
2. Login: `admin`. Password: empty, or the password from the device label. [[1b]]
3. Click **Connect**.

![WinBox connected by MAC address; the address in the title bar is covered](images/gui/03-login-mac.png)

On the first login to a router with the default configuration, WinBox shows a summary of it. Click **OK** to keep it; **Remove Configuration** would erase it.

![RouterOS default configuration summary window](images/gui/03b-default-config-popup.png)

### Step 4 — Log out and log in by IP address

Disconnect, then log in again using `192.168.88.1`. This is the connection type the WinBox manual recommends for daily use. [[2a]]

![WinBox connected to 192.168.88.1](images/gui/04-login-ip.png)

### Step 5 — Check router information

Open **System → Resources** to see the RouterOS version and board name. This shows the same information as `/system/resource/print` in Method A.

![System menu with Resources selected](images/gui/05a-system-menu-resources.png)

![Resources window: hAP lite, smips, RouterOS 7.20.7 (long-term)](images/gui/05-system-resources.png)

**System → Identity** shows the router name, the same value as `/system/identity/print`.

![System menu with Identity selected](images/gui/05b-system-menu-identity.png)

![Identity window showing MikroTik](images/gui/05c-identity.png)

### Step 6 — Open the CLI from WinBox

Click **New Terminal**. This is the same RouterOS console used in Method A, reached through WinBox. [[4c]]

![New Terminal window inside WinBox with the RouterOS 7.20.7 prompt](images/gui/06-new-terminal.png)

### Verify (WinBox)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Router appears in Neighbors | MAC address and identity listed [[2b]] | `192.168.88.1`, identity `MikroTik`, version 7.20.7 |
| MAC login | WinBox main window opens | Main window opened |
| IP login | WinBox main window opens | Main window opened |
| System → Resources | Same board name and version as Method A | `hAP lite`, `smips`, 7.20.7 (long-term) |

## 📊 Results

Recorded on 2026-11-23 on a hAP lite (RB941-2nD) with RouterOS 7.20.7 (long-term) and WinBox 4.5.

| Test | Result |
| --- | --- |
| Laptop address on the LAN | `192.168.88.254/24`, gateway `192.168.88.1` |
| SSH login | Prompt `[admin@MikroTik] >` |
| `/system/resource/print` | `board-name: hAP lite`, `architecture-name: smips`, `version: 7.20.7 (long-term)` |
| `/ip/address/print` | `192.168.88.1/24` on `bridge` (`defconf`) |
| WinBox Neighbors | Router listed at `192.168.88.1`, identity `MikroTik`, version 7.20.7 |
| WinBox login by MAC and by IP | Main window opened both ways |

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Router does not appear in Neighbors | Cable in ether1, or not on the same layer 2 segment | Move the cable to ether2–ether4. [[1a]] |
| IP shows `0.0.0.0` or IP login fails | No usable IP on the router, or laptop in a different subnet | Log in with the MAC address. [[1b]] |
| MAC login drops or is unstable | MAC sessions use broadcasts and are not fully reliable [[2a]] | Use the MAC session only to set an IP address, then reconnect by IP. |
| Login rejected with empty password | Device has a password on its label | Use the password printed on the label. [[1b]] |
| SSH closes with `auth timeout` | **Lab note:** the password was not entered in time | Run `ssh admin@192.168.88.1` again and enter the password promptly. |

## 🚧 Limitations

- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Recorded with RouterOS 7.20.7 and WinBox 4.5. Other versions can show different window layouts.
- MAC login works only on the same layer 2 segment, so this method cannot reach a router behind another router.

## 🔬 Evidence from My Other Labs

The same router was used again on 2026-12-04 to test every access method in the MTCNA outline:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| WinBox by IP and by MAC | Both connected | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| WebFig and Quick Set | Login page and Home AP page shown | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| Mobile app | Connected, with a security update warning for RouterOS 7.20.7 | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| RoMON on the hAP lite | Refused: not allowed by device-mode | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| SSH after a reset | Failed on the old host key, worked after removing it from `known_hosts` | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Value |
| --- | --- |
| Laptop port | Any Ethernet port except ether1 [[1a]] |
| Default LAN address | `192.168.88.1/24` [[5]] |
| Default user | `admin`, password empty or from the label [[1b]] |
| WinBox over IP | TCP 8291 [[2a]] |
| SSH | TCP 22, enabled by default [[6]] |
| WinBox over MAC | Layer 2, UDP 20561 in Ethernet frames, for setup and recovery [[3b]] |
| CLI navigation | `/` top level, `..` up, Tab completes, F1 help [[4f]] |
| Safe mode | Ctrl+X or F4 [[4b]] |

## 💡 Key Takeaways

- Connect the laptop to a LAN port, not ether1.
- Prefer IP connections; keep MAC connections for first setup and recovery.
- The CLI and WinBox manage the same router; they are two views of one configuration.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The laptop is plugged into ether1 of a router with the default configuration. Why does it get no address?</b></summary>

ether1 is the WAN port: it has a DHCP client and a firewall. The DHCP server runs on the LAN bridge, which holds the other ports. [[5]]

</details>

<details>
<summary><b>2. The Neighbors list shows the router with IP address `0.0.0.0`. How do you log in?</b></summary>

Click the MAC address instead. MAC WinBox does not need IP settings on either side. [[3a]]

</details>

<details>
<summary><b>3. Why should a MAC session not be your daily way in?</b></summary>

It uses network broadcasts and is not fully reliable, so the manual recommends the IP address whenever possible. [[2a]]

</details>

<details>
<summary><b>4. What does F1 do in the console, and what does pressing Tab twice do?</b></summary>

F1 shows help. Tab completes a word, and a second Tab lists the possible completions. [[4f]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration): [[1a]] Step 1: Physical Connection · [[1b]] Step 3: Find Your Router Using Neighbor Discovery · [[1c]] Step 2: Connect to the router
2. [RouterOS Manual — WinBox](https://manual.mikrotik.com/docs/management-tools/winbox/): [[2a]] Login section · [[2b]] Use the Neighbors tab to discover available routers
3. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/): [[3a]] top of the page · [[3b]] Transport · [[3c]] Connect with MAC Telnet · [[3d]] Security
4. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/): [[4a]] Command Prompt · [[4b]] Safe Mode · [[4c]] Login Options · [[4d]] Hierarchy · [[4e]] Built-in Help · [[4f]] List of Keys
5. [RouterOS Manual — Default configurations](https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/): [[5]] AP router
6. [RouterOS Manual — SSH](https://manual.mikrotik.com/docs/management-tools/ssh/): [[6]] SSH server
7. [RouterOS Manual — RouterOS configuration reset](https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/): [[7a]] Reset with the reset button · [[7b]] Other reset button functions
8. [MikroTik Hardware Manual — hAP lite](https://manual.mikrotik.com/hardware/hap-lite/): [[8]] Reset button
9. [RouterOS Manual — WebFig](https://manual.mikrotik.com/docs/management-tools/webfig/): [[9]] Connecting to a Router
10. [RouterOS Manual — MikroTik Mobile App](https://manual.mikrotik.com/docs/management-tools/mikrotik-mobile-app/): [[10]] Quick start
11. [RouterOS Manual — Quick Set](https://manual.mikrotik.com/docs/management-tools/quick-set/): [[11]] Summary
12. [RouterOS Manual — RoMON](https://manual.mikrotik.com/docs/management-tools/romon/)
13. [RouterOS Manual — Serial Console](https://manual.mikrotik.com/docs/management-tools/serial-console/)

[1a]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#step-1-physical-connection "First Time Configuration › Step 1: Physical Connection"
[1b]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#step-3-find-your-router-using-neighbor-discovery "First Time Configuration › Step 3: Find Your Router Using Neighbor Discovery"
[1c]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#step-2-connect-to-the-router "First Time Configuration › Step 2: Connect to the router"
[2a]: https://manual.mikrotik.com/docs/management-tools/winbox/#login-section "WinBox › Login section"
[2b]: https://manual.mikrotik.com/docs/management-tools/winbox/#:~:text=Use%20the%20Neighbors%20tab%20to%20discover%20available%20routers "WinBox › Use the Neighbors tab to discover available routers"
[3a]: https://manual.mikrotik.com/docs/management-tools/mac-server/ "MAC server › top of the page"
[3b]: https://manual.mikrotik.com/docs/management-tools/mac-server/#transport "MAC server › Transport"
[3c]: https://manual.mikrotik.com/docs/management-tools/mac-server/#connect-with-mac-telnet "MAC server › Connect with MAC Telnet"
[3d]: https://manual.mikrotik.com/docs/management-tools/mac-server/#security "MAC server › Security"
[4a]: https://manual.mikrotik.com/docs/management-tools/console/#command-prompt "Console › Command Prompt"
[4b]: https://manual.mikrotik.com/docs/management-tools/console/#safe-mode "Console › Safe Mode"
[4c]: https://manual.mikrotik.com/docs/management-tools/console/#login-options "Console › Login Options"
[4d]: https://manual.mikrotik.com/docs/management-tools/console/#hierarchy "Console › Hierarchy"
[4e]: https://manual.mikrotik.com/docs/management-tools/console/#built-in-help "Console › Built-in Help"
[4f]: https://manual.mikrotik.com/docs/management-tools/console/#list-of-keys "Console › List of Keys"
[5]: https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/#ap-router "Default configurations › AP router"
[6]: https://manual.mikrotik.com/docs/management-tools/ssh/#ssh-server "SSH › SSH server"
[7a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/#reset-with-the-reset-button "RouterOS configuration reset › Reset with the reset button"
[7b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/#other-reset-button-functions "RouterOS configuration reset › Other reset button functions"
[8]: https://manual.mikrotik.com/hardware/hap-lite/#reset-button "hAP lite › Reset button"
[9]: https://manual.mikrotik.com/docs/management-tools/webfig/#connecting-to-a-router "WebFig › Connecting to a Router"
[10]: https://manual.mikrotik.com/docs/management-tools/mikrotik-mobile-app/#quick-start "MikroTik Mobile App › Quick start"
[11]: https://manual.mikrotik.com/docs/management-tools/quick-set/#summary "Quick Set › Summary"
[12]: https://manual.mikrotik.com/docs/management-tools/romon/ "RoMON › top of the page"
[13]: https://manual.mikrotik.com/docs/management-tools/serial-console/ "Serial Console › top of the page"

---

**Previous:** [A.01 — Introduction to MikroTik](../01-introduction-to-mikrotik/README.md) · **Next:** [A.03 — Lab Internet Access](../03-lab-internet-access/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
