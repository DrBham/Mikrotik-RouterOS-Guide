<div align="center">

# Kid Control

*Chapter K — Bandwidth Management & QoS | Topic K.05*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

</div>

## 📝 Overview

Kid Control is RouterOS's parental control: a profile sets the hours when a person's devices may use the internet and how fast. This topic creates a profile, assigns a device, and pauses and resumes it.

## 🎯 Why This Matters

It is a common home request, and it shows in a friendly way how RouterOS combines firewall rules and queues (Chapters H and K) automatically.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [K.02 — Simple Queues](../02-simple-queues/README.md) | Rate limits become queues. |
| [E.04 — NTP, Clock, and Identity](../../E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) | Schedules depend on the clock. |

## 📚 Theory

### Profiles and devices

A profile (`/ip/kid-control`) sets the allowed hours for each day and a `rate-limit`. Devices (`/ip/kid-control/device`) are matched to a profile by MAC address; the router finds their IPv4 address through the ARP table. [[1a]]

| Setting | Meaning [[1b]] |
| --- | --- |
| `mon` … `sun` | Allowed hours that day; `mon=""` blocks the whole day |
| Days not set | Defaults: 7h–21h Mon–Thu, 7h–22h Fri, 6h–22h Sat, 6h–21h Sun |
| `rate-limit` | Per device, each direction, during allowed hours |
| `tur-mon` … `tur-sun` | Hours when the rate limit does not apply (not extra access) |

### How it is enforced

The router adds dynamic firewall rules (`jump to kid-control rules` in the forward chain) and, for rate limits, dynamic simple queues. Blocked devices get reject rules. [[1c]]

### Limitations

- **MAC address.** Many phones use a random address for each network. When the address changes, the profile no longer matches. [[1b]]
- **Clock.** The hours follow the clock of the router. A wrong time zone shifts them. [[1b]]
- **IPv4 only.** Kid Control works with the IPv4 address of the device. [[1b]] If your network also has IPv6 internet access, the device can use it outside the hours. Check that before you rely on it (P.04).
- **Clean up twice.** Removing a profile leaves its devices behind, so remove them too. [[1d]]

### The manual's example

```routeros
/ip/kid-control add name=Anna mon=16h-20h tue=16h-20h wed=16h-20h thu=16h-20h fri=16h-20h sat=9h-21h sun=9h-21h rate-limit=5M
/ip/kid-control/device add name=Tablet user=Anna mac-address=00:00:5E:00:53:63
```

| Parameter | What it does here |
| --- | --- |
| `wed=16h-20h` | Hours on Wednesday when internet access is allowed. |
| `fri=16h-20h` | Hours on Friday when internet access is allowed. |

Full argument list: [`/ip/kid-control`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/#ip-kid-control) · [`/ip/kid-control/device`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/device/#ip-kid-control-device) · Source: [[1b]]

### How it connects

```text
Builds on   K.02 Simple Queues · E.04 NTP, Clock, and Identity
This topic  K.05 Kid Control
Leads to    L.01 PPPoE Server, Profiles, and Secrets
```

### Read a mixed profile

This profile has a limit of 3 Mbps and uses all kinds of settings [[1e]]:

| Setting | Result on that day |
| --- | --- |
| `mon=""` | No access |
| `tur-tue="00:00-24h"` | Access from 7:00 to 21:00 (the default) without a rate limit |
| `tur-thu="11:00-22:00"` | Access from 7:00 to 21:00, limited until 11:00 only |
| `sat="18:30-22:00"` | Access from 18:30 to 22:00, limited |

A `tur-` range never opens the internet by itself. It only removes the limit inside the allowed hours.

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, A.03, NTP synchronised (E.04) |
| Client | Phone with MAC randomisation off for this network |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ⚠️ Partly | The rules work for a virtual machine, but there is no phone and no Wi-Fi. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite<br/>Kid Control, NTP synced"]
    R -.-|"wlan1"| PH["Phone<br/>MAC randomisation off"]
```

## 💻 Method A — CLI

### Step 1 — Profile

```routeros
/ip/kid-control add name=Lab mon=16h-20h tue=16h-20h wed=16h-20h thu=16h-20h fri=16h-20h sat=9h-21h sun=9h-21h rate-limit=5M
```

CLI reference: [`/ip/kid-control`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/#ip-kid-control) · Source: [[1b]]

Adjust today's hours so the phone is currently outside them, for the test.

### Step 2 — Device

```routeros
/ip/kid-control/device add name=Phone user=Lab mac-address=00:00:5E:00:53:63
/ip/kid-control/device/print
```

CLI reference: [`/ip/kid-control/device`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/device/#ip-kid-control-device) · Source: [[1b]]

Use the phone's real MAC.

### Step 3 — Observe blocking and limits

Outside the hours, the phone has no internet. Change today's hours to include now and test the 5 Mbps limit. Then:

```routeros
/ip/firewall/filter/print where dynamic
/queue/simple/print
/ip/kid-control/device/print stats
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · [`/ip/kid-control/device`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/device/#ip-kid-control-device) · Source: [[1c]]

### Step 4 — Pause and resume

```routeros
/ip/kid-control/pause Lab
/ip/kid-control/resume Lab
```

CLI reference: [`/ip/kid-control/pause`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/pause/#ip-kid-control-pause) · [`/ip/kid-control/resume`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/resume/#ip-kid-control-resume) · Source: [[1d]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Outside hours | No internet |
| Inside hours | ~5 Mbps |
| Paused | Blocked until resume [[1d]] |

## 🔄 Reset Before Method B

```routeros
/ip/kid-control/device/remove [find user=Lab]
/ip/kid-control/remove Lab
```

CLI reference: [`/ip/kid-control/device`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/device/#ip-kid-control-device) · [`/ip/kid-control`](https://manual.mikrotik.com/docs/cli-reference/ip/kid-control/#ip-kid-control) · Source: [[1d]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Profile and device

**IP → Kid Control → Kids → +** (hours, rate limit), **Devices → +** (MAC, user).

### Step 2 — Pause

Select the profile and use **Pause** / **Resume**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Device not affected | Random MAC on the phone [[1b]] | Turn off MAC randomisation for this network. |
| Wrong hours | Router clock or time zone [[1b]] | E.04. |
| Limit ignored | The time is inside a `tur-` range, or the phone has a new MAC address | Check the profile and the device list. FastTrack is not the reason: the rules of Kid Control come before the FastTrack rule. [[1c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Kid Control follows devices by MAC address, so MAC randomisation must be off on the controlled device.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/kid-control add name= mon= … rate-limit=` | Profile [[1b]] |
| `/ip/kid-control/device add user= mac-address=` | Device [[1b]] |
| `pause` / `resume` | Block now / restore [[1d]] |
| IPv4 only, MAC-based | Limits [[1b]] |

## 💡 Key Takeaways

- Kid Control is a friendly front end to firewall rules and queues.
- MAC randomisation and a wrong clock are the usual reasons it seems not to work.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. What is the difference between `mon=""` and not setting `mon` at all?</b></summary>

An empty value blocks the whole day. Without the setting, the default of 7:00 to 21:00 applies. [[1b]]

</details>

<details>
<summary><b>2. You set `tur-sun=0h-24h`. Is the phone online the whole Sunday?</b></summary>

No. The range removes only the rate limit. Access still follows `sun`. [[1b]]

</details>

<details>
<summary><b>3. Do you have to disable FastTrack for the rate limit?</b></summary>

No. The rules of Kid Control come before the FastTrack rule. [[1c]]

</details>

<details>
<summary><b>4. Dinner is ready, and the phone should go offline now. Which command do you use?</b></summary>

`/ip/kid-control/pause` with the name of the profile. `resume` returns to the schedule. [[1d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Kid Control](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/kid-control/): [[1a]] top of the page · [[1b]] Limit the devices of a child · [[1c]] How the router blocks and limits · [[1d]] Pause and resume · [[1e]] Hours without a rate limit

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/kid-control/ "Kid Control › top of the page"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/kid-control/#limit-the-devices-of-a-child "Kid Control › Limit the devices of a child"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/kid-control/#how-the-router-blocks-and-limits "Kid Control › How the router blocks and limits"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/kid-control/#pause-and-resume "Kid Control › Pause and resume"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/kid-control/#hours-without-a-rate-limit "Kid Control › Hours without a rate limit"

---

**Previous:** [K.04 — Queue Tree with Mangle](../04-queue-tree-with-mangle/README.md) · **Next:** [Chapter L — PPP & Hotspot](../../L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
