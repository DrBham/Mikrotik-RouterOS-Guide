<div align="center">

# RouterOS CLI Basics

*Chapter A — MikroTik Fundamentals | Topic A.04*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — CLI principles, command history, Safe Mode

</div>

## 📝 Overview

A.02 opened the RouterOS console. This topic teaches how to move around in it, read configuration, change a setting safely, and undo a mistake. The same skills are then shown in WinBox.

After this topic you can:

- Navigate the menu hierarchy and use Tab completion and F1 help.
- Use `print`, `set`, `enable`, `disable`, `find`, and `comment`.
- Protect yourself with safe mode and undo a change.

## 🎯 Why This Matters

Every later topic gives CLI commands. Reading them is easier once you know how the menu tree works, and you will make fewer mistakes once you know how to target the right item. Safe mode and undo matter as soon as you configure a router over the network: a wrong firewall or address change can cut you off from it.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.02 — Connecting to RouterOS Using WinBox](../02-connecting-to-routeros-using-winbox/README.md) | You need a working CLI and WinBox login. |

## 📚 Theory

### The prompt and the menu tree

The prompt shows the user name, the router identity, and the current menu path, for example `[admin@MikroTik] /ip/route>`. [[1a]]

RouterOS commands are organised in a hierarchy of menus. Words in a path can be separated by a space or by `/`, so `/ip route print` and `/ip/route/print` mean the same. [[1b]] You can also enter a menu and run commands inside it:

| Input | Effect [[1b]] |
| --- | --- |
| `/ip/route` | Move into the `/ip/route` menu. |
| `..` | Move up one level. |
| `/` | Move to the top level. |
| `/command` | Run a command from the top level without leaving the current menu. |

### Help and completion

Tab completes a command or argument, and pressing Tab twice lists every possible completion. Abbreviations are accepted when they are unambiguous, so `pin 10.1 c 3 si 100` is read as `ping 10.0.0.1 count 3 size 100`. [[1c]] F1 shows context help for the current menu. [[1d]]

The Up arrow recalls earlier commands, and F3 or Ctrl+R searches the history. Commands that contain passwords are not kept in the history. [[1e]]

### General commands

Most menus share the same commands: `add`, `edit`, `find`, `move`, `print`, `remove`, `set`, `reset`, `export`, `get`, `enable`, `disable`, and `comment`. [[1f]] Once you know them in one menu, you know them everywhere.

### Item numbers, names, and `find`

`print` assigns numbers to the items it lists. These numbers are not constant: they belong to that print output. [[1g]] Several items can be changed at once, either by number or by name:

```routeros
/interface/vlan/set 0,1 mtu=1400
/interface/vlan/set vlan10,vlan20 mtu=1400
```

| Parameter | What it does here |
| --- | --- |
| `mtu=1400` | Largest IP packet the VLAN interface sends, here 1400 bytes. |

Full argument list: [`/interface/vlan`](https://manual.mikrotik.com/docs/cli-reference/interface/vlan/#interface-vlan)

Names are more stable than numbers, and the manual says not to use item numbers in scripts. Use `find` instead, which selects items by their properties. [[1g]]

### Flags

`print` output marks items with flag letters, explained at the top of the output. For example, `X` means disabled, `R` running, and `I` invalid. [[1b]]

### Safe mode

Ctrl+X (or F4) turns on safe mode, and the prompt shows `<SAFE>`. If the session ends abnormally, for example because a change cut your connection, RouterOS undoes the changes made in safe mode. Pressing Ctrl+X again keeps the changes; Ctrl+D, or `/quit` answered with `y`, undoes them. Safe mode remembers at most 100 changes and does not apply to commands that need a reboot, such as a reset or a backup restore. [[1h]]

### Undo and history

`/undo` and `/redo` step through recent configuration changes, and `/system/history/print` lists them. The history keeps the last 100 changes and is cleared on reboot. [[2]]

### How it connects

```text
A.02 Log in ──► A.04 Move around and change things safely ──► A.05 Reset ──► A.06 Users and security ──► every later topic
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration, internet access from [A.03](../03-lab-internet-access/README.md) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
```

## 💻 Method A — CLI

### Step 1 — Explore the menu tree

```routeros
/ip
address
print
..
/
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Then type `/ip/` and press Tab twice to list the submenus, and press F1 inside `/ip/address`. [[1i]]

### Step 2 — Read the interface list

```routeros
/interface/print
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface)

Read the flag legend at the top of the output and find `R` (running) on ether2, the port your laptop uses. [[1b]]

### Step 3 — Add a comment by name

```routeros
/interface/set ether3 comment="spare LAN port"
/interface/print
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface)

The comment appears above the item. We used the name `ether3`, not a number. [[1j]]

### Step 4 — Select an item with `find`

```routeros
/interface/print where comment="spare LAN port"
/interface/disable [find comment="spare LAN port"]
/interface/print
/interface/enable [find comment="spare LAN port"]
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface)

`find` picks the item by a property, so this works even if the item numbers change. [[1g]] After `disable`, the interface shows the `X` flag. [[1b]]

### Step 5 — Undo a change

```routeros
/system/history/print
/undo
/interface/print
```

CLI reference: [`/system/history`](https://manual.mikrotik.com/docs/cli-reference/system/history/#system-history) · [`/undo`](https://manual.mikrotik.com/docs/cli-reference/undo/#undo) · [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface)

`/undo` reverts the most recent change. [[2]] Run it until the comment from Step 3 is gone.

### Step 6 — Practise safe mode

1. Press Ctrl+X. The prompt shows `<SAFE>`. [[1h]]
2. Run `/interface/set ether3 comment="safe mode test"`.
3. Press Ctrl+D to leave and undo, then log in again. [[1h]]
4. Run `/interface/print`: the comment is gone.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Tab twice after `/ip/` | List of `/ip` submenus [[1i]] |
| ether3 after `disable` | `X` flag [[1b]] |
| After `/undo` | Comment removed [[2]] |
| After Ctrl+D in safe mode | Change undone [[1h]] |

## 🔄 Reset Before Method B

Method A undid its own changes, so the router is back where it started. Check with `/interface/print` that ether3 has no comment and is enabled. No reset is needed.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Find the same menus

Open **Interfaces** and **IP → Addresses**. These windows show the same lists as `/interface/print` and `/ip/address/print`.

### Step 2 — Add a comment

Select **ether3** and use the comment button (or open the item and fill in **Comment**). Enter `spare LAN port`.

### Step 3 — Disable and enable

Select ether3 and use the disable and enable buttons. Watch the item change state in the list.

### Step 4 — Undo

Use WinBox's undo button, then check that the comment is gone. The change history is the same one `/system/history/print` shows. [[2]]

### Step 5 — Safe mode

Click **Safe Mode**, change the comment again, and then disconnect without leaving safe mode. Log in again and check that the change was undone.

### Verify (WinBox)

| Check | Expected result |
| --- | --- |
| Comment shown in Interfaces | `spare LAN port` above ether3 |
| Disabled interface | Shown as disabled |
| Undo | Comment removed |
| Safe mode disconnect | Change undone |

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| `bad command name` | Wrong menu level or typo | Press Tab to complete, or `/` to return to the top level. [[1b]] |
| A command changed the wrong item | Item numbers changed since the last `print` | Use names or `find` instead of numbers. [[1g]] |
| `/undo` does nothing after a reboot | History is cleared on reboot [[2]] | Use a backup or export (A.07). |
| Safe mode did not undo a reset | Safe mode ignores commands that need a reboot [[1h]] | Use the reset button procedure (A.05). |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Safe mode keeps at most 100 changes and does not cover commands that need a reboot, such as a reset or a backup restore.

## 🔬 Evidence from My Other Labs

The same console skills were tested on a hAP lite and on CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Tab, double Tab, F1, `..`, and `/` | All worked as described | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| The `?` key for help | Did not work in RouterOS 7; F1 is the help key | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/`, `..`, `/ip/route` | Top level, up one level, enter a menu [[1b]] |
| Tab, Tab Tab, F1 | Complete, list completions, help [[1d]] |
| `print`, `set`, `add`, `remove`, `enable`, `disable`, `comment` | General commands in every menu [[1f]] |
| `[find comment="x"]` | Select items by property; safer than numbers [[1g]] |
| Flags `X`, `R`, `I` | Disabled, running, invalid [[1b]] |
| Ctrl+X / F4 | Safe mode [[1h]] |
| `/undo`, `/redo`, `/system/history/print` | Last 100 changes until reboot [[2]] |

## 💡 Key Takeaways

- The same general commands work in every menu, and both space and `/` separate menu levels.
- Item numbers belong to one `print` output; use names or `find` for anything that matters.
- Turn on safe mode before a change that could cut your connection.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You are in `/ip/address`. How do you print the interface list without leaving the menu?</b></summary>

Start the command with `/`, for example `/interface/print`. A path that begins with `/` runs from the top level and the current menu does not change. [[1b]]

</details>

<details>
<summary><b>2. Why is `disable 2` risky in a script?</b></summary>

Item numbers belong to one `print` output and are not constant. Select the item by name or with `find`. [[1g]]

</details>

<details>
<summary><b>3. A firewall change cuts your SSH session while safe mode is on. What happens?</b></summary>

RouterOS undoes the changes made in safe mode, because the session ended abnormally. [[1h]]

</details>

<details>
<summary><b>4. Why does `/undo` not help after a reboot?</b></summary>

The change history is cleared when the router reboots. [[2]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/): [[1a]] Command Prompt · [[1b]] Hierarchy · [[1c]] Quick Typing · [[1d]] List of Keys · [[1e]] Console Search · [[1f]] General Commands · [[1g]] Item Numbers · [[1h]] Safe Mode · [[1i]] Built-in Help · [[1j]] Item Names
2. [RouterOS Manual — Configuration Management](https://manual.mikrotik.com/docs/getting-started/configuration-management/): [[2]] Undo and redo changes

[1a]: https://manual.mikrotik.com/docs/management-tools/console/#command-prompt "Console › Command Prompt"
[1b]: https://manual.mikrotik.com/docs/management-tools/console/#hierarchy "Console › Hierarchy"
[1c]: https://manual.mikrotik.com/docs/management-tools/console/#quick-typing "Console › Quick Typing"
[1d]: https://manual.mikrotik.com/docs/management-tools/console/#list-of-keys "Console › List of Keys"
[1e]: https://manual.mikrotik.com/docs/management-tools/console/#console-search "Console › Console Search"
[1f]: https://manual.mikrotik.com/docs/management-tools/console/#general-commands "Console › General Commands"
[1g]: https://manual.mikrotik.com/docs/management-tools/console/#item-numbers "Console › Item Numbers"
[1h]: https://manual.mikrotik.com/docs/management-tools/console/#safe-mode "Console › Safe Mode"
[1i]: https://manual.mikrotik.com/docs/management-tools/console/#built-in-help "Console › Built-in Help"
[1j]: https://manual.mikrotik.com/docs/management-tools/console/#item-names "Console › Item Names"
[2]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#undo-and-redo-changes "Configuration Management › Undo and redo changes"

---

**Previous:** [A.03 — Lab Internet Access](../03-lab-internet-access/README.md) · **Next:** [A.05 — Default Configuration and Reset](../05-default-configuration-and-reset/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
