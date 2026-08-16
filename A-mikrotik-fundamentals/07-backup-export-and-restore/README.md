<div align="center">

# Backup, Export, and Restore

*Chapter A — MikroTik Fundamentals | Topic A.07*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

RouterOS can save its configuration in two forms: a binary **backup** and a text **export**. This topic makes both, copies them to the laptop, and restores them. It also produces the `configuration.rsc` files that practical topics in this guide publish.

## 🎯 Why This Matters

`/undo` only covers the last 100 changes and is cleared on reboot. [2] A backup or export taken before a risky change, a RouterOS upgrade, or a reset is what lets you return to a working router. Exports are also how configurations are shared, so it matters which one leaks passwords and which one does not.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.05 — Default Configuration and Reset](../05-default-configuration-and-reset/README.md) | Restoring after a reset. |
| [A.06 — Users and Basic Router Security](../06-users-and-basic-router-security/README.md) | Gives the router a configuration worth saving. |

## 📚 Theory

### Backup and export compared

| | Backup | Export |
| --- | --- | --- |
| Format | Binary file, `.backup` [1] | RouterOS commands, `.rsc` text [2] |
| Contents | The whole configuration [1] | Only settings that differ from the defaults, unless `verbose` [2] |
| Encryption | With `password`; `aes-sha256` by default [1] | None; sensitive values are left out unless `show-sensitive` [2] |
| Users | Included | Not included: user accounts and passwords are not exported [2] |
| Where to restore | The same device; it contains the device's MAC addresses [1] | The same router or another router [2] |
| Partial | No | Yes, with `path=` or from inside a menu [2] |

A backup without a password is stored unencrypted. [1] A backup should be restored on the same RouterOS version. [1]

### Export options

| Option | Effect [2] |
| --- | --- |
| `file=name` | Write `name.rsc` instead of printing. |
| `verbose` | Include default values. |
| `terse` | One full command per line. |
| `show-sensitive` | Include passwords and keys. |
| `path=/ip/firewall,!/ip/firewall/nat` | Only these menus; `!` excludes one. |

### Import

`/import name.rsc` runs the commands in the file. It adds to the existing configuration and removes nothing, so an existing entry can make it fail. `dry-run` checks a file without applying it. [2]

### Restore

`/system/backup/load name=… password=…` restores a backup and asks to reboot. The name is given without `.backup`. [1]

### How it connects

```text
A.07 export ──► configuration.rsc in every practical topic
A.07 backup ──► taken before A.08 upgrade and before any risky lab
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| RouterOS version | `TODO` |
| Starting state | A.06 configuration (own user, services limited) |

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

The first command prints the whole non-default configuration; the second only one menu. [2]

> [!CAUTION]
> **Privacy:** exports can contain SSIDs, MAC addresses in comments, and the router's serial number in the header. Cover them before publishing. See the [privacy checklist](../../TOPIC-TEMPLATE.md#screenshot--privacy-checklist).

`TODO` 📷 *Screenshot pending:* `images/cli/01-export.png`

### Step 2 — Save an export to a file

```routeros
/export file=lab-a07
/file/print
```

`lab-a07.rsc` appears in the file list. [2]

`TODO` 📷 *Screenshot pending:* `images/cli/02-export-file.png`

### Step 3 — Save an encrypted backup

```routeros
/system/backup/save name=lab-a07 password="YOUR_BACKUP_PASSWORD"
/file/print
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/03-backup-save.png`

### Step 4 — Copy the files to the laptop

From PowerShell on the laptop:

```powershell
scp netadmin@192.168.88.1:lab-a07.rsc .
scp netadmin@192.168.88.1:lab-a07.backup .
```

The RouterOS manual documents file transfer over SFTP, which uses the router's SSH service. [3][4] Since OpenSSH 9.0, the `scp` client uses the SFTP protocol by default. [5]

> [!NOTE]
> The RouterOS manual does not mention the legacy SCP protocol (`scp -O`), and the OpenSSH version on your laptop may be older than 9.0. If `scp` fails, use Method B Step 3 to download the files.

`TODO` 📷 *Screenshot pending:* `images/cli/04-copy-to-laptop.png`

### Step 5 — Change something, then restore the backup

```routeros
/interface/set ether3 comment="before restore"
/system/backup/load name=lab-a07 password="YOUR_BACKUP_PASSWORD"
```

Answer `y` to reboot. [1] After the reboot, `/interface/print` no longer shows the comment.

`TODO` 📷 *Screenshot pending:* `images/cli/05-backup-load.png`

### Step 6 — Test an import without applying it

```routeros
/import lab-a07.rsc dry-run
```

[2] On a router that already has this configuration, expect errors for entries that exist. That is the behaviour described above.

`TODO` 📷 *Screenshot pending:* `images/cli/06-import-dry-run.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| `/file/print` | `lab-a07.rsc` and `lab-a07.backup` | `TODO` |
| After backup load | Comment from Step 5 gone | `TODO` |
| Export file opened on laptop | Readable commands, no user passwords [2] | `TODO` |

## 🔄 Reset Before Method B

Delete the two files so Method B starts clean:

```routeros
/file/remove [find name~"lab-a07"]
```

`TODO` 📷 *Screenshot pending:* `images/gui/00-files-removed.png`

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Make a backup

Open **Files** and click **Backup**. Enter the name `lab-a07` and a password. [1]

`TODO` 📷 *Screenshot pending:* `images/gui/01-backup.png`

### Step 2 — Make an export

Open **New Terminal** and run `/export file=lab-a07`. [2]

`TODO` 📷 *Screenshot pending:* `images/gui/02-export.png`

### Step 3 — Download both files

In **Files**, drag `lab-a07.backup` and `lab-a07.rsc` to a folder on the laptop.

`TODO` 📷 *Screenshot pending:* `images/gui/03-download.png`

### Step 4 — Restore the backup

Change the ether3 comment, then in **Files** select `lab-a07.backup`, click **Restore**, enter the password, and confirm the reboot. [1]

`TODO` 📷 *Screenshot pending:* `images/gui/04-restore.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Backup will not load on another router | Backups are meant for the same device [1] | Use an export instead. |
| Import stops with an error | An entry already exists; import only adds [2] | Run on a clean router, or edit the `.rsc`. |
| Exported Wi-Fi password missing | Sensitive values are hidden by default [2] | Expected. Use `show-sensitive` only for private files. |
| Users missing after import | Exports do not contain user accounts [2] | Recreate users, or restore a backup. |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- A binary backup is meant for the same device; use an export to move a configuration to another model.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/export`, `/export file=x` | Text configuration, non-default only [2] |
| `show-sensitive` | Include secrets; never publish [2] |
| `/system/backup/save name=x password=…` | Encrypted binary backup [1] |
| `/system/backup/load name=x` | Restore and reboot [1] |
| `/import x.rsc dry-run` | Check a script without applying it [2] |

## 💡 Key Takeaways

- Backups restore the same router; exports move configuration between routers.
- Export without `show-sensitive` before you share or publish a configuration.
- Take a backup before an upgrade, a reset, or a lab that could lock you out.

## 📖 References

1. [RouterOS Manual — Backup](https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/)
2. [RouterOS Manual — Configuration Management](https://manual.mikrotik.com/docs/getting-started/configuration-management/)
3. [RouterOS Manual — SSH, upload a key file over SFTP](https://manual.mikrotik.com/docs/management-tools/ssh/)
4. [RouterOS Manual — Fetch, download and upload files (SFTP)](https://manual.mikrotik.com/docs/system-information-and-utilities/fetch/)
5. [OpenSSH 9.0 release notes — scp uses SFTP by default](https://www.openssh.org/txt/release-9.0)

---

**Previous:** [A.06 — Users and Basic Router Security](../06-users-and-basic-router-security/README.md) · **Next:** [A.08 — Upgrading RouterOS and Packages](../08-upgrading-routeros-and-packages/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
