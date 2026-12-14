<div align="center">

# Backup, Export, and Restore

*Chapter A — MikroTik Fundamentals | Topic A.07*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — backup and restore, backup versus export

</div>

## 📝 Overview

RouterOS can save its configuration in two forms: a binary **backup** and a text **export**. This topic makes both, copies them to the laptop, and restores them.

## 🎯 Why This Matters

`/undo` only covers the last 100 changes and is cleared on reboot. [[2a]] A backup or export taken before a risky change, a RouterOS upgrade, or a reset is what lets you return to a working router. Exports are also how configurations are shared, so it matters which one leaks passwords and which one does not.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.05 — Default Configuration and Reset](../05-default-configuration-and-reset/README.md) | Restoring after a reset. |
| [A.06 — Users and Basic Router Security](../06-users-and-basic-router-security/README.md) | Gives the router a configuration worth saving. |

## 📚 Theory

### Backup and export compared

| | Backup | Export |
| --- | --- | --- |
| Format | Binary file, `.backup` [[1a]] | RouterOS commands, `.rsc` text [[2b]] |
| Contents | The whole configuration [[1a]] | Only settings that differ from the defaults, unless `verbose` [[2b]] |
| Encryption | With `password`; `aes-sha256` by default [[1b]] | None; sensitive values are left out unless `show-sensitive` [[2b]] |
| Users | Included | Not included: user accounts and passwords are not exported [[2b]] |
| Where to restore | The same device; it contains the device's MAC addresses [[1a]] | The same router or another router [[2c]] |
| Partial | No | Yes, with `path=` or from inside a menu [[2b]] |

A backup without a password is stored unencrypted. [[1b]] A backup should be restored on the same RouterOS version. [[1c]]

### Export options

| Option | Effect [[2b]] |
| --- | --- |
| `file=name` | Write `name.rsc` instead of printing. |
| `verbose` | Include default values. |
| `terse` | One full command per line. |
| `show-sensitive` | Include passwords and keys. |
| `path=/ip/firewall,!/ip/firewall/nat` | Only these menus; `!` excludes one. |

### Import

`/import name.rsc` runs the commands in the file. It adds to the existing configuration and removes nothing, so an existing entry can make it fail. The import stops at the first failing line, and the lines before it stay applied. [[2c]] `verbose=yes dry-run` checks only the syntax: it changes nothing and does not find entries that already exist. [[2d]]

### Editing an export for another router

An export is plain text, so it can be edited before it is used elsewhere. Check these points first:

1. Remove or adapt the items that the target router already has, such as the default address. A duplicate entry stops the import. [[2c]]
2. Compare the interface names. A line for `wlan1` fails on a router without that interface.
3. Add the passwords and keys by hand, because a normal export leaves them out. [[2b]]
4. To replace the whole configuration, reset the router and run the file instead of the default configuration: [[2c]]

```routeros
/system/reset-configuration no-defaults=yes keep-users=yes run-after-reset=config.rsc
```

| Parameter | What it does here |
| --- | --- |
| `no-defaults=yes` | The router starts empty: the default configuration is not loaded after the reset. |
| `keep-users=yes` | Users and their passwords survive the reset. |
| `run-after-reset=config.rsc` | The script that runs after the reset instead of the default configuration. |

Full argument list: [`/system/reset-configuration`](https://manual.mikrotik.com/docs/cli-reference/system/reset-configuration/#system-reset-configuration)

Keep a MAC connection or the reset button ready: a file that stops halfway can leave the router without an address.

### Before you share an export or a screenshot

A normal export leaves out passwords and keys. [[2b]] It can still show whose router it is. Check these items before you post a configuration or a picture of WinBox:

| Hide | Where it appears | Write instead |
| --- | --- | --- |
| Passwords, Wi-Fi keys, private keys | An export with `show-sensitive`, WinBox windows, QR codes | `YOUR_PASSWORD` |
| System ID, serial number | Header of an export, `/system/routerboard/print` | Leave it out |
| DDNS name | `/ip/cloud/print`; the name is the serial number of the router [[6]] | `example.com` |
| MAC addresses | Neighbors list, leases, wireless registration table | `00:00:5E:00:53:01`, from the documentation range [[7]] |
| Public IP addresses | WAN address, routes, address lists | `203.0.113.10`, from a documentation block [[8]] |
| Network and device names | SSIDs, host names in the lease list, comments | A neutral name |

### Restore

`/system/backup/load name=… password=…` restores a backup and asks to reboot. The name is given without `.backup`. [[1c]]

### How it connects

```text
A.07 backup ──► taken before A.08 upgrade and before any risky lab
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | A.06 configuration (own user, services limited) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from A.06. Do not restore its backup on the hAP lite: a backup belongs to the device it was made on. [[1a]] |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox, backup copies"]
```

## 💻 Method A — CLI

### Step 1 — Print an export

```routeros
/export
/ip/address/export
```

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

The first command prints the whole non-default configuration; the second only one menu. [[2b]]

### Step 2 — Save an export to a file

```routeros
/export file=lab-a07
/file/print
```

CLI reference: [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file)

`lab-a07.rsc` appears in the file list. [[2b]]

### Step 3 — Save an encrypted backup

```routeros
/system/backup/save name=lab-a07 password="YOUR_BACKUP_PASSWORD"
/file/print
```

CLI reference: [`/system/backup/save`](https://manual.mikrotik.com/docs/cli-reference/system/backup/save/#system-backup-save) · [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file) · Source: [[1b]]

### Step 4 — Copy the files to the laptop

From PowerShell on the laptop:

```powershell
scp netadmin@192.168.88.1:lab-a07.rsc .
scp netadmin@192.168.88.1:lab-a07.backup .
```

The RouterOS manual documents file transfer over SFTP, which uses the router's SSH service. [[3]][[4]] Since OpenSSH 9.0, the `scp` client uses the SFTP protocol by default. [[5]]

> [!NOTE]
> The RouterOS manual does not mention the legacy SCP protocol (`scp -O`), and the OpenSSH version on your laptop may be older than 9.0. If `scp` fails, use Method B Step 3 to download the files.

### Step 5 — Change something, then restore the backup

```routeros
/interface/set ether3 comment="before restore"
/system/backup/load name=lab-a07 password="YOUR_BACKUP_PASSWORD"
```

CLI reference: [`/interface`](https://manual.mikrotik.com/docs/cli-reference/interface/#interface) · [`/system/backup/load`](https://manual.mikrotik.com/docs/cli-reference/system/backup/load/#system-backup-load)

Answer `y` to reboot. [[1c]] After the reboot, `/interface/print` no longer shows the comment.

### Step 6 — Test an import without applying it

```routeros
/import lab-a07.rsc verbose=yes dry-run
```

CLI reference: [`/import`](https://manual.mikrotik.com/docs/cli-reference/import/#import)

RouterOS prints every line with its number and ends with `No syntax errors found in the import file`. `dry-run` works only together with `verbose=yes`. [[2d]] A clean result does not mean the import will succeed: an address that already exists still stops a real import.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `/file/print` | `lab-a07.rsc` and `lab-a07.backup` |
| After backup load | Comment from Step 5 gone |
| Export file opened on laptop | Readable commands, no user passwords [[2b]] |

## 🔄 Reset Before Method B

Delete the two files so Method B starts clean:

```routeros
/file/remove [find name~"lab-a07"]
```

CLI reference: [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Make a backup

Open **Files** and click **Backup**. Enter the name `lab-a07` and a password. [[1b]]

### Step 2 — Make an export

Open **New Terminal** and run `/export file=lab-a07`. [[2b]]

### Step 3 — Download both files

In **Files**, drag `lab-a07.backup` and `lab-a07.rsc` to a folder on the laptop.

### Step 4 — Restore the backup

Change the ether3 comment, then in **Files** select `lab-a07.backup`, click **Restore**, enter the password, and confirm the reboot. [[1c]]

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Backup will not load on another router | Backups are meant for the same device [[1a]] | Use an export instead. |
| Import stops with an error | An entry already exists; import only adds [[2c]] | Run on a clean router, or edit the `.rsc`. |
| Exported Wi-Fi password missing | Sensitive values are hidden by default [[2b]] | Expected. Use `show-sensitive` only for private files. |
| Users missing after import | Exports do not contain user accounts [[2b]] | Recreate users, or restore a backup. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- A binary backup is meant for the same device; use an export to move a configuration to another model.

## 🔬 Evidence from My Other Labs

Both restore methods were tested on real routers, and the difference was clear:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Backup script | `auto-backup.backup` (28.6 KiB) and `auto-export.rsc` (3,776 B) created | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Rebuild from the `.rsc` after a reset | Stopped at the DHCP client line; only part of the configuration was applied | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Restore from the `.backup` | Router fully recovered, including its users | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Edited export imported on a blank hAP lite | Router unreachable by MAC and by IP; recovered with Netinstall | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/export`, `/export file=x` | Text configuration, non-default only [[2b]] |
| `show-sensitive` | Include secrets; never publish [[2b]] |
| `/system/backup/save name=x password=…` | Encrypted binary backup [[1b]] |
| `/system/backup/load name=x` | Restore and reboot [[1c]] |
| `/import x.rsc verbose=yes dry-run` | Check the syntax of a script without applying it [[2d]] |

## 💡 Key Takeaways

- Backups restore the same router; exports move configuration between routers.
- Export without `show-sensitive` before you share or publish a configuration.
- Take a backup before an upgrade, a reset, or a lab that could lock you out.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. You want to move a configuration to a different model. Backup or export?</b></summary>

Export. A backup contains device-specific data such as MAC addresses and is meant for the same device. [[1a]]

</details>

<details>
<summary><b>2. Why does an exported configuration not contain the Wi-Fi password?</b></summary>

Sensitive values are left out unless `show-sensitive` is used. [[2b]]

</details>

<details>
<summary><b>3. A dry run reports no errors, yet the real import stops at line 5. Why?</b></summary>

The dry run checks syntax only. It does not see that an entry, for example an address, already exists. [[2d]]

</details>

<details>
<summary><b>4. Are the lines before the failing line undone?</b></summary>

No. They stay applied. [[2c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Backup](https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/): [[1a]] top of the page · [[1b]] Save a backup · [[1c]] Restore a backup
2. [RouterOS Manual — Configuration Management](https://manual.mikrotik.com/docs/getting-started/configuration-management/): [[2a]] Undo and redo changes · [[2b]] Export the configuration · [[2c]] Import a configuration · [[2d]] Check a file before you import it
3. [RouterOS Manual — SSH, upload a key file over SFTP](https://manual.mikrotik.com/docs/management-tools/ssh/): [[3]] Log in with an SSH key
4. [RouterOS Manual — Fetch, download and upload files (SFTP)](https://manual.mikrotik.com/docs/system-information-and-utilities/fetch/): [[4]] Download and upload files
5. [OpenSSH 9.0 release notes — scp uses SFTP by default](https://www.openssh.org/txt/release-9.0)
6. [RouterOS Manual — Cloud](https://manual.mikrotik.com/docs/network-management/cloud/): [[6]] DDNS updates
7. [RFC 9542 — IANA Considerations and IETF Protocol Usage for IEEE 802 Parameters](https://www.rfc-editor.org/rfc/rfc9542.html): [[7]] §2.1.4 48-Bit MAC Documentation Values
8. [RFC 5737 — IPv4 Address Blocks Reserved for Documentation](https://www.rfc-editor.org/rfc/rfc5737.html): [[8]] §3 Documentation Address Blocks

[1a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/ "Backup › top of the page"
[1b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/#save-a-backup "Backup › Save a backup"
[1c]: https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/#restore-a-backup "Backup › Restore a backup"
[2a]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#undo-and-redo-changes "Configuration Management › Undo and redo changes"
[2b]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#export-the-configuration "Configuration Management › Export the configuration"
[2c]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#import-a-configuration "Configuration Management › Import a configuration"
[2d]: https://manual.mikrotik.com/docs/getting-started/configuration-management/#check-a-file-before-you-import-it "Configuration Management › Check a file before you import it"
[3]: https://manual.mikrotik.com/docs/management-tools/ssh/#log-in-with-an-ssh-key "SSH, upload a key file over SFTP › Log in with an SSH key"
[4]: https://manual.mikrotik.com/docs/system-information-and-utilities/fetch/#download-and-upload-files "Fetch, download and upload files (SFTP) › Download and upload files"
[5]: https://www.openssh.org/txt/release-9.0 "scp uses SFTP by default › top of the page"
[6]: https://manual.mikrotik.com/docs/network-management/cloud/#ddns-updates "Cloud › DDNS updates"
[7]: https://www.rfc-editor.org/rfc/rfc9542.html#section-2.1.4 "IANA Considerations and IETF Protocol Usage for IEEE 802 Parameters › §2.1.4 48-Bit MAC Documentation Values"
[8]: https://www.rfc-editor.org/rfc/rfc5737.html#section-3 "IPv4 Address Blocks Reserved for Documentation › §3 Documentation Address Blocks"

---

**Previous:** [A.06 — Users and Basic Router Security](../06-users-and-basic-router-security/README.md) · **Next:** [A.08 — Upgrading RouterOS and Packages](../08-upgrading-routeros-and-packages/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
