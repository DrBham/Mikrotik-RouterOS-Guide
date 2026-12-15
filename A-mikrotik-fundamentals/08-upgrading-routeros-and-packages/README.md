<div align="center">

# Upgrading RouterOS and Packages

*Chapter A — MikroTik Fundamentals | Topic A.08*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — ways of upgrading, package types, changelog, RouterBOOT, device-mode

</div>

## 📝 Overview

RouterOS is updated regularly, and its features come in packages. This topic checks the installed version and packages, upgrades RouterOS from the internet, and upgrades the RouterBOOT firmware afterwards.

## 🎯 Why This Matters

Upgrading RouterOS is the first item in MikroTik's hardening guide. [[5]] The examples in this guide follow the current manual, so an old version can also explain why a command or menu looks different. On a small device like the hAP lite, it also matters which packages are installed, because each one uses flash storage.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.03 — Lab Internet Access](../03-lab-internet-access/README.md) | The router downloads the update itself. |
| [A.07 — Backup, Export, and Restore](../07-backup-export-and-restore/README.md) | Take a backup before upgrading. |

## 📚 Theory

### Release channels

RouterOS updates come from four channels: long-term, stable, testing, and development. Each channel offers only its latest version, so switching to a channel with an older release is also how you downgrade. [[1a]]

```routeros
/system/package/update/set channel=stable
```

CLI reference: [`/system/package/update`](https://manual.mikrotik.com/docs/cli-reference/system/package/update/#system-package-update) · Source: [[1b]]

| Channel | What it contains [[1a]] |
| --- | --- |
| `long-term` | Released rarely, with only the most critical fixes and no new features inside one branch. |
| `stable` | Released every few months, with all tested new features and fixes. |
| `testing` | Released every few weeks after only basic internal testing; not for production. |
| `development` | Raw changes for enthusiasts who want to test new features. |

Read the changelog before you install. In WinBox, **Check For Updates** shows the changelog of the new version, or of the current one when the router is up to date. [[1c]]

### Packages

RouterOS software is distributed as `.npk` packages. `routeros` is the main package; extra packages add features such as `container`, `wifi-qcom`, `user-manager`, or `iot`. [[2a]] Packages can be enabled, disabled, or uninstalled, and the change is applied with `/system/package/apply-changes`. [[2b]]

The `wireless` package conflicts with `wifi-qcom` and `wifi-qcom-ac`. [[2a]] The hAP lite uses `wireless`: its product page lists an SMIPS CPU, 16 MB of flash, and `wireless` as the default wireless package. [[3]]

### Upgrade paths

| Method | How [[1d]] |
| --- | --- |
| Online | `/system/package/update/check-for-updates`, then `/system/package/update/install`. |
| Download only | `/system/package/update/download`, then reboot later. |
| Manual | Upload `routeros-*.npk` (and matching extras) to the root of Files, then `/system/reboot`. |

Uploaded package files are removed after the reboot. [[1e]][[2c]] The correct package architecture is shown by `/system/resource/print` as `architecture-name`. [[2d]]

### RouterBOOT firmware

On RouterBOARD devices, the bootloader (RouterBOOT) is upgraded separately after RouterOS, with `/system/routerboard/upgrade` followed by a reboot. [[1f]]

### Device-mode

Device-mode limits which features can be used, so that an attacker who gets in cannot turn the router into a tool against other networks. New home routers ship in `home` mode; older devices keep `advanced` after an upgrade. [[6a]]

```routeros
/system/device-mode/print
```

`home` mode turns off tools such as the bandwidth test, fetch, e-mail, and HotSpot. [[6b]] If a later lesson fails with a device-mode error, allow only the feature you need, for example:

```routeros
/system/device-mode/update hotspot=yes
```

| Parameter | What it does here |
| --- | --- |
| `hotspot=yes` | Allows the HotSpot feature, which some device modes block. |

Full argument list: [`/system/device-mode`](https://manual.mikrotik.com/docs/cli-reference/system/device-mode/#system-device-mode) · [`/system/device-mode/update`](https://manual.mikrotik.com/docs/cli-reference/system/device-mode/update/#system-device-mode-update)

The change becomes active only after you press the reset or mode button, or cut the power, within five minutes. [[6c]] That proves someone is standing next to the router.

### Version numbers

RouterOS version numbers are not decimals: the manual notes that the dot does not mean a decimal point. [[1a]] So 7.10 is newer than 7.9.

### How it connects

```text
A.07 backup ──► A.08 upgrade ──► every later topic runs on a current RouterOS
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | A.06/A.07 configuration with internet access |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | Continue with the CHR from A.07. A virtual machine has no RouterBOOT. Skip Step 5 and `/system/routerboard`. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
    UP --- NET(("MikroTik<br/>update server"))
```

> [!WARNING]
> Do not power off the router during an upgrade. Make a backup (A.07) first.

## 💻 Method A — CLI

### Step 1 — Record the current state

```routeros
/system/resource/print
/system/package/print
/system/routerboard/print
```

CLI reference: [`/system/resource`](https://manual.mikrotik.com/docs/cli-reference/system/resource/#system-resource) · [`/system/package`](https://manual.mikrotik.com/docs/cli-reference/system/package/#system-package) · [`/system/routerboard`](https://manual.mikrotik.com/docs/cli-reference/system/routerboard/#system-routerboard)

Note `version`, `architecture-name`, and the free storage, the installed packages, and the current and upgrade firmware versions.

### Step 2 — Back up

```routeros
/system/backup/save name=before-upgrade password="YOUR_BACKUP_PASSWORD"
```

| Parameter | What it does here |
| --- | --- |
| `password="YOUR_BACKUP_PASSWORD"` | Encrypts the backup file; without a password the file is saved unencrypted. |

Full argument list: [`/system/backup/save`](https://manual.mikrotik.com/docs/cli-reference/system/backup/save/#system-backup-save) · Source: [[4]]

### Step 3 — Check for updates

```routeros
/system/package/update/set channel=stable
/system/package/update/check-for-updates
```

CLI reference: [`/system/package/update`](https://manual.mikrotik.com/docs/cli-reference/system/package/update/#system-package-update) · [`/system/package/update/check-for-updates`](https://manual.mikrotik.com/docs/cli-reference/system/package/update/check-for-updates/#system-package-update-check-for-updates)

The status says either that a new version is available or that the system is up to date. [[1c]]

### Step 4 — Install

```routeros
/system/package/update/install
```

CLI reference: [`/system/package/update/install`](https://manual.mikrotik.com/docs/cli-reference/system/package/update/install/#system-package-update-install)

The router downloads the packages and reboots. [[1c]] Log in again after a few minutes.

### Step 5 — Upgrade RouterBOOT

```routeros
/system/routerboard/upgrade
/system/reboot
```

CLI reference: [`/system/routerboard/upgrade`](https://manual.mikrotik.com/docs/cli-reference/system/routerboard/upgrade/#system-routerboard-upgrade) · [`/system/reboot`](https://manual.mikrotik.com/docs/cli-reference/system/reboot/#system-reboot) · Source: [[1f]]

### Step 6 — Confirm

```routeros
/system/resource/print
/system/routerboard/print
/log/print where message~"install"
```

CLI reference: [`/system/resource`](https://manual.mikrotik.com/docs/cli-reference/system/resource/#system-resource) · [`/system/routerboard`](https://manual.mikrotik.com/docs/cli-reference/system/routerboard/#system-routerboard) · [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log)

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `version` | Newer than before (or "already up to date") [[1c]] |
| RouterBOOT | current-firmware equals upgrade-firmware |
| Configuration | Users, services, A.03 internet unchanged |

## 🔄 Reset Before Method B

An upgrade cannot be repeated on the same version. For Method B, either wait for the next release or downgrade first by switching the channel to `long-term` and installing, which the manual describes as the way to move to an older version. [[1b]] Otherwise follow Method B as a check-only walkthrough.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Check the current version

Open **System → Resources** and **System → Packages**.

### Step 2 — Check for updates

In **System → Packages**, click **Check For Updates**, choose the **stable** channel, and check. The manual describes this button as the way to upgrade from WinBox. [[5]]

### Step 3 — Download and install

Click **Download & Install**. The router reboots.

### Step 4 — Upgrade RouterBOOT

Open **System → RouterBOARD**, click **Upgrade**, then **System → Reboot**. [[1f]]

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli), using **System → Resources** and **System → RouterBOARD**.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Check for updates fails | No DNS or no internet | `:put [:resolve upgrade.mikrotik.com]` and ping, as the manual suggests. [[1g]] |
| Not enough space | Too many packages on 16 MB flash [[3]] | Remove unused packages with `/system/package/uninstall`. [[2b]] |
| Package uploaded but nothing happened | Router not rebooted, or wrong architecture | Reboot; check `architecture-name`. [[1d]][[2d]] |
| Wireless disappeared after upgrade | `wireless` package missing | Check `/system/package/print`; install `wireless`. [[2e]][[3]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- An upgrade needs internet access and a reboot, so plan a short outage.

## 🔬 Evidence from My Other Labs

The full upgrade path was recorded on a hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| RouterOS upgrade | 7.20.7 (long-term) → 7.25.2 (stable) | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| RouterBOOT upgrade | 7.20.7 → 7.25.2, active only after a second reboot | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| Device-mode of the hAP lite | `home`, with 15 features off | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/system/package/update/check-for-updates` | Look for a new version [[1b]] |
| `/system/package/update/install` | Download, install, reboot [[1b]] |
| `channel=stable` / `long-term` | Release channel [[1b]] |
| `/system/routerboard/upgrade` + reboot | Firmware after RouterOS [[1f]] |
| `/system/package/print` | Installed packages [[2b]] |
| `architecture-name` | Which `.npk` files fit [[2d]] |

## 💡 Key Takeaways

- Back up, upgrade RouterOS, then upgrade RouterBOOT.
- The hAP lite uses the `wireless` package and has little flash; keep extra packages to a minimum.
- 7.10 is newer than 7.9: RouterOS versions are not decimals.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Is RouterOS 7.10 older or newer than 7.9?</b></summary>

Newer. The dot separates sequences and is not a decimal point. [[1a]]

</details>

<details>
<summary><b>2. After upgrading RouterOS, what else should be upgraded on a RouterBOARD?</b></summary>

RouterBOOT, the firmware, with `/system/routerboard/upgrade` and a second reboot. [[1f]]

</details>

<details>
<summary><b>3. Which release channel fits a router that must not surprise you?</b></summary>

`long-term`: it is released rarely and includes only the most critical fixes. [[1a]]

</details>

<details>
<summary><b>4. HotSpot setup fails with a device-mode message. Is it a bug?</b></summary>

No. The `home` and `basic` modes do not allow HotSpot. [[6b]] Change device-mode and confirm it at the router. [[6c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Upgrade](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/): [[1a]] Version numbering · [[1b]] Check for Updates settings · [[1c]] Standard upgrade · [[1d]] Manual upgrade process · [[1e]] Using S/FTP · [[1f]] Manual upgrade · [[1g]] Troubleshooting
2. [RouterOS Manual — Packages](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/): [[2a]] Extra packages · [[2b]] Disable, uninstall and downgrade · [[2c]] Check the installation · [[2d]] Install a package from a file · [[2e]] Install a package from the router
3. [MikroTik — hAP lite (RB941-2nD)](https://mikrotik.com/product/RB941-2nD): [[3]] Specification
4. [RouterOS Manual — Backup](https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/): [[4]] Save a backup
5. [RouterOS Manual — Securing your router](https://manual.mikrotik.com/docs/getting-started/securing-your-router/): [[5]] RouterOS Version
6. [RouterOS Manual — Device Mode](https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/): [[6a]] top of the page · [[6b]] Available device-mode modes · [[6c]] Change device-mode

[1a]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#version-numbering "Upgrade › Version numbering"
[1b]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#check-for-updates-settings "Upgrade › Check for Updates settings"
[1c]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#standard-upgrade "Upgrade › Standard upgrade"
[1d]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#manual-upgrade-process "Upgrade › Manual upgrade process"
[1e]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#using-sftp "Upgrade › Using S/FTP"
[1f]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#manual-upgrade "Upgrade › Manual upgrade"
[1g]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/upgrade/#troubleshooting "Upgrade › Troubleshooting"
[2a]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/#extra-packages "Packages › Extra packages"
[2b]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/#disable-uninstall-and-downgrade "Packages › Disable, uninstall and downgrade"
[2c]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/#check-the-installation "Packages › Check the installation"
[2d]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/#install-a-package-from-a-file "Packages › Install a package from a file"
[2e]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/packages/#install-a-package-from-the-router "Packages › Install a package from the router"
[3]: https://mikrotik.com/product/RB941-2nD#:~:text=QCA9533 "hAP lite (RB941-2nD) › Specification"
[4]: https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/#save-a-backup "Backup › Save a backup"
[5]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#routeros-version "Securing your router › RouterOS Version"
[6a]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/ "Device Mode › top of the page"
[6b]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#available-device-mode-modes "Device Mode › Available device-mode modes"
[6c]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#change-device-mode "Device Mode › Change device-mode"

---

**Previous:** [A.07 — Backup, Export, and Restore](../07-backup-export-and-restore/README.md) · **Next:** [Chapter B — Network Fundamentals](../../B-network-fundamentals/01-what-is-a-computer-network/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
