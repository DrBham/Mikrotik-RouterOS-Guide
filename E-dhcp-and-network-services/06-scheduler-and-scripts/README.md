<div align="center">

# Scheduler and Scripts

*Chapter E — DHCP & Network Services | Topic E.06*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — e-mail and logging tools used by scripts

</div>

## 📝 Overview

RouterOS can run commands on its own: at a time, at an interval, or at boot. This topic writes a small script that makes a nightly backup and export (A.07) and schedules it.

## 🎯 Why This Matters

Backups that depend on remembering are backups that do not exist. A scheduled script also introduces RouterOS scripting, which later topics use for Netwatch and failover actions (Chapters N and Q).

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.07 — Backup, Export, and Restore](../../A-mikrotik-fundamentals/07-backup-export-and-restore/README.md) | What the script saves. |
| [E.04 — NTP, Clock, and Identity](../04-ntp-clock-and-identity/README.md) | The scheduler needs the right time. |

## 📚 Theory

### Scripts

A script is a list of RouterOS commands stored under `/system/script`. Commands are separated by `;` or a new line, braces `{}` hold the body, and `:local` and `:global` declare variables. [[1a]] `:log info "text"` writes to the log. [[1b]]

### Variables

`:local` creates a variable that exists only inside the braces where it was declared. [[1c]] `:global` creates one that other scripts and the terminal can use too. [[1d]] Use `:local` unless another script needs the value:

```routeros
:local name [/system/identity/get name]
:log info "backup on $name"
```

The square brackets run a command and return its result, and `$name` inside the quotes is replaced by the value. [[1e]]

### The scheduler

The scheduler runs a named script, or an inline command in `on-event`, at a start time and interval, at startup (`start-time=startup`), or on selected weekdays. [[2a]] An `interval` of `0s` runs the event once. [[2b]] A reboot resets the run count. [[2c]] Scheduled entries run with the permissions of the user who added them. [[2d]]

The manual's example: a script that saves a backup and an export, scheduled daily at 03:00. [[2e]]

```routeros
/system/script/add name=nightly-backup source={
    /system/backup/save name=nightly
    /export file=nightly
}
/system/scheduler/add name=nightly-backup start-time=03:00:00 interval=1d on-event=nightly-backup
```

| Parameter | What it does here |
| --- | --- |
| `file=nightly` | Writes the export to `nightly.rsc` instead of the terminal. |

Full argument list: [`/system/script`](https://manual.mikrotik.com/docs/cli-reference/system/script/#system-script) · [`/system/backup/save`](https://manual.mikrotik.com/docs/cli-reference/system/backup/save/#system-backup-save) · [`/system/scheduler`](https://manual.mikrotik.com/docs/cli-reference/system/scheduler/#system-scheduler)

> [!NOTE]
> For time-based firewall rules, the manual suggests the firewall `time` matcher instead of the scheduler. [[2f]]

### Send the result by e-mail

A backup on the router is lost with the router. The e-mail tool can send it away every night:

```routeros
/tool/e-mail/set server=smtp.example.com port=587 tls=starttls from=router@example.com user=router@example.com password=YOUR_MAIL_PASSWORD
/tool/e-mail/send to=admin@example.com subject="nightly export" file=nightly.rsc
```

| Parameter | What it does here |
| --- | --- |
| `server=smtp.example.com` | The mail server that accepts the messages. |
| `port=587` | Port of the mail server; the default is 25. |
| `user=router@example.com` | User name for the login on the mail server. |
| `to=admin@example.com` | The recipient. |
| `subject="nightly export"` | The subject line. |
| `file=nightly.rsc` | The file to attach. |

Full argument list: [`/tool/e-mail`](https://manual.mikrotik.com/docs/cli-reference/tool/e-mail/#tool-e-mail) · [`/tool/e-mail/send`](https://manual.mikrotik.com/docs/cli-reference/tool/e-mail/send/#tool-e-mail-send)

Port and `tls` belong together: 587 with `starttls`, 465 with `yes`. [[4a]] Always set `from`, because many servers refuse a message with an empty sender. [[4b]] An export hides passwords by default [[4c]]; a binary backup keeps them, and without a password it is not even encrypted [[5]]. Do not mail such a file.

> [!IMPORTANT]
> Neither e-mail nor the scheduler works in the device mode `home`. [[4d]][[2a]] Check it with `/system/device-mode/print`.

### How it connects

```text
E.06 scripts ──► Chapter N Netwatch up/down scripts ──► Chapter Q logging
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | E.04 done (NTP synchronised) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from E.04. |
| hAP lite | ✅ Yes | Allow the scheduler in device mode first. The note at the end of the theory section shows how. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>receives backup files"]
```

> [!WARNING]
> The hAP lite has 16 MB of flash. Nightly files overwrite the same names, so they do not accumulate; do not add dates to the file names on this device.

## 💻 Method A — CLI

### Step 1 — Create the script

```routeros
/system/script/add name=nightly-backup source={
    /system/backup/save name=nightly
    /export file=nightly
    :log info "nightly backup done"
}
```

CLI reference: [`/system/script`](https://manual.mikrotik.com/docs/cli-reference/system/script/#system-script) · [`/system/backup/save`](https://manual.mikrotik.com/docs/cli-reference/system/backup/save/#system-backup-save) · Source: [[1b]][[2e]]

The backup is saved without a password here; add `password=` for a real router (A.07).

### Step 2 — Run it once by hand

```routeros
/system/script/run nightly-backup
/file/print
/log/print where message~"nightly"
```

CLI reference: [`/system/script`](https://manual.mikrotik.com/docs/cli-reference/system/script/#system-script) · [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file) · [`/log`](https://manual.mikrotik.com/docs/cli-reference/log/#log) · Source: [[2e]]

### Step 3 — Schedule it

```routeros
/system/scheduler/add name=nightly-backup start-time=03:00:00 interval=1d on-event=nightly-backup
/system/scheduler/print detail
```

CLI reference: [`/system/scheduler`](https://manual.mikrotik.com/docs/cli-reference/system/scheduler/#system-scheduler) · Source: [[2e]]

### Step 4 — Test with a short interval

```routeros
/system/scheduler/set nightly-backup interval=2m start-time=startup
```

CLI reference: [`/system/scheduler`](https://manual.mikrotik.com/docs/cli-reference/system/scheduler/#system-scheduler)

Wait two minutes and check `run-count` and the log, then set it back to `start-time=03:00:00 interval=1d`.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Files | `nightly.backup`, `nightly.rsc` |
| Log | "nightly backup done" |
| Scheduler run-count | Increases |

## 🔄 Reset Before Method B

```routeros
/system/scheduler/remove nightly-backup
/system/script/remove nightly-backup
/file/remove [find name~"nightly"]
```

CLI reference: [`/system/scheduler`](https://manual.mikrotik.com/docs/cli-reference/system/scheduler/#system-scheduler) · [`/system/script`](https://manual.mikrotik.com/docs/cli-reference/system/script/#system-script) · [`/file`](https://manual.mikrotik.com/docs/cli-reference/file/#file)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Script

**System → Scripts → +**: Name `nightly-backup`, Source as in Method A. **Run Script** to test.

### Step 2 — Scheduler

**System → Scheduler → +**: Name `nightly-backup`, Start Time `03:00:00`, Interval `1d`, On Event `nightly-backup`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Script runs by hand, not from the scheduler | Scheduler user lacks permissions [[2d]] | Add it as a full-rights user. |
| Runs at the wrong time | Clock or time zone wrong | E.04. |
| Not available | Device mode `home` [[2a]] | Check device mode. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The hAP lite has 16 MB of flash, so the nightly files keep fixed names instead of dated ones.

## 🔬 Evidence from My Other Labs

Script and scheduler were used for a daily backup:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Files after the first run | `auto-backup.backup` (28.6 KiB) and `auto-export.rsc` (3,776 B) | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Scheduler entry | Daily at 02:00, next run shown for the next day | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Restore from the `.backup` file | Router fully recovered, including users | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/system/script/add name= source={…}` | Stored commands [[3]][[2e]] |
| `/system/script/run` | Run now [[2e]] |
| `/system/scheduler/add start-time= interval= on-event=` | Run later or repeatedly [[2e]] |
| `start-time=startup` | Run at boot [[2g]] |

## 💡 Key Takeaways

- Schedule backups instead of remembering them.
- Test a schedule with a short interval, then set the real one.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A script must run at 03:00 every night. Which two scheduler properties do you set?</b></summary>

`start-time=03:00:00` and `interval=1d`. [[2e]]

</details>

<details>
<summary><b>2. What happens with `interval=0s`?</b></summary>

The entry runs once and stays in the list with `run-count=1`. [[2b]]

</details>

<details>
<summary><b>3. The script works by hand, but the log shows `not enough permissions (9)` at night. Why?</b></summary>

The entry runs with its own policies, and one command needs a policy that the entry does not have. [[2d]]

</details>

<details>
<summary><b>4. Why does the script use fixed file names instead of the date?</b></summary>

The files overwrite the ones of the previous night, so they do not fill the flash. [[2e]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Scripting](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[1a]] Command-line · [[1b]] Global commands · [[1c]] Local scope · [[1d]] Global scope · [[1e]] Constant Escape Sequences
2. [RouterOS Manual — Scheduler](https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/): [[2a]] top of the page · [[2b]] Start time and interval · [[2c]] Reboots and the clock · [[2d]] Permissions · [[2e]] Run a script every day · [[2f]] Run on selected weekdays · [[2g]] Run a script at startup
3. [RouterOS CLI Reference — system/script](https://manual.mikrotik.com/docs/cli-reference/system/script/): [[3]] system/script
4. [RouterOS Manual — Email](https://manual.mikrotik.com/docs/system-information-and-utilities/e-mail/): [[4a]] Configure the SMTP server · [[4b]] Send a message · [[4c]] Email the configuration export every day · [[4d]] top of the page
5. [RouterOS Manual — Backup](https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/): [[5]] Save a backup

[1a]: https://manual.mikrotik.com/docs/developer-guides/scripting/#command-line "Scripting › Command-line"
[1b]: https://manual.mikrotik.com/docs/developer-guides/scripting/#global-commands "Scripting › Global commands"
[1c]: https://manual.mikrotik.com/docs/developer-guides/scripting/#local-scope "Scripting › Local scope"
[1d]: https://manual.mikrotik.com/docs/developer-guides/scripting/#global-scope "Scripting › Global scope"
[1e]: https://manual.mikrotik.com/docs/developer-guides/scripting/#constant-escape-sequences "Scripting › Constant Escape Sequences"
[2a]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/ "Scheduler › top of the page"
[2b]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/#start-time-and-interval "Scheduler › Start time and interval"
[2c]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/#reboots-and-the-clock "Scheduler › Reboots and the clock"
[2d]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/#permissions "Scheduler › Permissions"
[2e]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/#run-a-script-every-day "Scheduler › Run a script every day"
[2f]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/#run-on-selected-weekdays "Scheduler › Run on selected weekdays"
[2g]: https://manual.mikrotik.com/docs/system-information-and-utilities/scheduler/#run-a-script-at-startup "Scheduler › Run a script at startup"
[3]: https://manual.mikrotik.com/docs/cli-reference/system/script/#system-script "system/script › system/script"
[4a]: https://manual.mikrotik.com/docs/system-information-and-utilities/e-mail/#configure-the-smtp-server "Email › Configure the SMTP server"
[4b]: https://manual.mikrotik.com/docs/system-information-and-utilities/e-mail/#send-a-message "Email › Send a message"
[4c]: https://manual.mikrotik.com/docs/system-information-and-utilities/e-mail/#email-the-configuration-export-every-day "Email › Email the configuration export every day"
[4d]: https://manual.mikrotik.com/docs/system-information-and-utilities/e-mail/ "Email › top of the page"
[5]: https://manual.mikrotik.com/docs/getting-started/configuration-management/backup/#save-a-backup "Backup › Save a backup"

---

**Previous:** [E.05 — IP Cloud and DDNS](../05-ip-cloud-and-ddns/README.md) · **Next:** [E.07 — DNS Adlist](../07-dns-adlist/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
