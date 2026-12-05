<div align="center">

# NTP, Clock, and Identity

*Chapter E — DHCP & Network Services | Topic E.04*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — router identity · [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — clock, NTP

</div>

## 📝 Overview

Two small settings make every later log, graph, and certificate readable: the router's name and its clock. This topic sets the identity, the time zone, and an NTP client, and turns the router into an NTP server for the LAN.

## 🎯 Why This Matters

Logs with the wrong time are useless when you compare them with another device. IPsec (Chapter M) needs synchronised clocks, and certificates check dates. The identity appears in the CLI prompt and in WinBox Neighbors, which prevents configuring the wrong router.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.03 — Lab Internet Access](../../A-mikrotik-fundamentals/03-lab-internet-access/README.md) | NTP needs to reach a time server. |

## 📚 Theory

### Identity

The default identity is `MikroTik`, up to 64 characters. It is shown in the prompt and in neighbour discovery, and used as the SNMP system name and the DHCP client host name. [[1a]]

### The clock and time zone

Time zone autodetection is on by default and uses the location of the router's public address through MikroTik's cloud service. [[2a]] At startup, the cloud can also set the time when NTP is disabled and `update-time` is enabled in `/ip/cloud`, but that time is only approximate. [[2b]][[3a]] A named time zone can be set manually; pressing Tab after `time-zone-name=` lists the names, which are case sensitive. [[2c]]

### NTP

RouterOS includes an NTP client and server; both are disabled by default. [[4a]] The client status goes from `stopped` to `waiting` to `synchronized`. [[4b]] Servers can be addresses or names, and servers learned from DHCP (`use-peer-ntp`) appear as dynamic entries. [[4b]] The NTP server can serve the router's own time to the LAN. [[4c]]

### Which time source wins

| Source | Accuracy | When it sets the clock |
| --- | --- | --- |
| NTP client | Precise, and kept precise [[2b]] | All the time, while a server answers |
| MikroTik cloud | Approximate [[2b]] | Once after a start, and only if the NTP client is disabled [[3b]] |
| Manual setting | As good as your watch | When you type it |

The second row has a trap: with the NTP client enabled, the router does not use the cloud time, even when no NTP server can be reached. [[3b]]

### How it connects

```text
E.04 correct time ──► Chapter Q logs and graphs ──► Chapter M IPsec ──► certificates
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration + A.03 internet |
| Time zone | `Asia/Jakarta` (change to yours) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["LAN clients<br/>NTP from the router"]
    UP --- NTP(("NTP servers"))
```

## 💻 Method A — CLI

### Step 1 — Set the identity

```routeros
/system/identity/set name=LAB-hAP-lite
/system/identity/print
```

CLI reference: [`/system/identity`](https://manual.mikrotik.com/docs/cli-reference/system/identity/#system-identity) · Source: [[1b]]

The prompt changes to the new name.

### Step 2 — Check and set the clock

```routeros
/system/clock/print
/system/clock/set time-zone-autodetect=no time-zone-name=Asia/Jakarta
```

| Parameter | What it does here |
| --- | --- |
| `time-zone-autodetect=no` | Turns off the time zone lookup by public IP address, so the zone set by hand stays. |

Full argument list: [`/system/clock`](https://manual.mikrotik.com/docs/cli-reference/system/clock/#system-clock) · Source: [[2c]]

Use Tab after `time-zone-name=` to find yours.

### Step 3 — Enable the NTP client

```routeros
/system/ntp/client/set enabled=yes servers=0.pool.ntp.org,1.pool.ntp.org
/system/ntp/client/print
```

CLI reference: [`/system/ntp/client`](https://manual.mikrotik.com/docs/cli-reference/system/ntp/client/#system-ntp-client) · Source: [[4b]]

Wait until `status: synchronized`.

`pool.ntp.org` is the NTP Pool project, a large virtual cluster of public time servers run by volunteers. [[5]] A lookup of `pool.ntp.org` usually returns servers in or close to your country, and the project's setup examples use the numbered names `0.pool.ntp.org` to `3.pool.ntp.org`. [[6]]

### Step 4 — Serve time to the LAN

```routeros
/system/ntp/server/set enabled=yes
```

CLI reference: [`/system/ntp/server`](https://manual.mikrotik.com/docs/cli-reference/system/ntp/server/#system-ntp-server) · Source: [[4c]]

On Windows, `w32tm /stripchart /computer:192.168.88.1 /samples:3` queries it.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Prompt | `[admin@LAB-hAP-lite]` [[1b]] |
| NTP client | `synchronized` [[4b]] |
| `/system/clock/print` | Correct local time |

## 🔄 Reset Before Method B

```routeros
/system/ntp/server/set enabled=no
/system/ntp/client/set enabled=no
/system/identity/set name=MikroTik
/system/clock/set time-zone-autodetect=yes
```

| Parameter | What it does here |
| --- | --- |
| `time-zone-autodetect=yes` | Turns the time zone lookup by public IP address back on. |

Full argument list: [`/system/ntp/server`](https://manual.mikrotik.com/docs/cli-reference/system/ntp/server/#system-ntp-server) · [`/system/ntp/client`](https://manual.mikrotik.com/docs/cli-reference/system/ntp/client/#system-ntp-client) · [`/system/identity`](https://manual.mikrotik.com/docs/cli-reference/system/identity/#system-identity) · [`/system/clock`](https://manual.mikrotik.com/docs/cli-reference/system/clock/#system-clock)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Identity

**System → Identity**.

### Step 2 — Clock

**System → Clock**: untick autodetect, choose the time zone.

### Step 3 — NTP client and server

**System → NTP Client**: enable, add a server. **System → NTP Server**: enable.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| NTP stays `waiting` | No DNS or no internet, or UDP 123 blocked upstream | Ping the server name. |
| Time off by hours | Wrong time zone | Set the name manually. [[2d]] |
| Log times behind after a reboot | The router starts from the last saved time [[2e]] | Enable the NTP client, which corrects the clock when a server answers. [[4b]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- After a power cut the clock starts from the last saved time, which can be up to a day old. [[2e]] The first log lines after a start can therefore have an old time, even with NTP.

## 🔬 Evidence from My Other Labs

NTP was used between several routers, with the ISP router as the server:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| NTP client on HQ and BRANCH | `synchronized` to `192.168.100.1`, stratum 6 | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |
| Time zone on all routers | `Asia/Makassar` | [MTCNA LAB-08](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-08%20RouterOS%20Management%20and%20Backup/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/system/identity/set name=` | Router name [[1b]] |
| `time-zone-name=` | Manual time zone [[2c]] |
| `/system/ntp/client/set enabled=yes servers=` | Sync time [[4b]] |
| `/system/ntp/server/set enabled=yes` | Serve time to the LAN [[4c]] |

## 💡 Key Takeaways

- Name every router; it prevents mistakes in multi-router labs.
- Enable NTP before you rely on logs or certificates.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The NTP client shows `waiting`. What does that mean?</b></summary>

No server is usable yet. Check internet access, DNS, and UDP port 123. [[4b]]

</details>

<details>
<summary><b>2. NTP is synchronised, but the log is one hour off. Is NTP broken?</b></summary>

No. NTP carries UTC; the time zone and daylight saving time are set in `/system/clock`. [[4a]]

</details>

<details>
<summary><b>3. Why should the NTP server not use the local clock as its source?</b></summary>

The router's clock drifts without an external source. [[4c]]

</details>

<details>
<summary><b>4. Where else does the identity appear besides the prompt?</b></summary>

In neighbour discovery, as the SNMP system name, and as the DHCP client host name. [[1a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Identity](https://manual.mikrotik.com/docs/system-information-and-utilities/identity/): [[1a]] top of the page · [[1b]] Set the identity
2. [RouterOS Manual — Clock](https://manual.mikrotik.com/docs/system-information-and-utilities/clock/): [[2a]] Automatic time zone detection · [[2b]] Set the time · [[2c]] Set the time zone · [[2d]] Check and troubleshoot · [[2e]] Clock at startup
3. [RouterOS Manual — Cloud](https://manual.mikrotik.com/docs/network-management/cloud/): [[3a]] Time update · [[3b]] Time update at startup
4. [RouterOS Manual — NTP](https://manual.mikrotik.com/docs/system-information-and-utilities/ntp/): [[4a]] top of the page · [[4b]] Synchronize the router's clock · [[4c]] Serve time to other devices
5. [NTP Pool Project — pool.ntp.org: the internet cluster of ntp servers](https://www.ntppool.org/en/)
6. [NTP Pool Project — How do I use pool.ntp.org?](https://www.ntppool.org/en/use.html): [[6]] How do I use pool.ntp.org?

[1a]: https://manual.mikrotik.com/docs/system-information-and-utilities/identity/ "Identity › top of the page"
[1b]: https://manual.mikrotik.com/docs/system-information-and-utilities/identity/#set-the-identity "Identity › Set the identity"
[2a]: https://manual.mikrotik.com/docs/system-information-and-utilities/clock/#automatic-time-zone-detection "Clock › Automatic time zone detection"
[2b]: https://manual.mikrotik.com/docs/system-information-and-utilities/clock/#set-the-time "Clock › Set the time"
[2c]: https://manual.mikrotik.com/docs/system-information-and-utilities/clock/#set-the-time-zone "Clock › Set the time zone"
[2d]: https://manual.mikrotik.com/docs/system-information-and-utilities/clock/#check-and-troubleshoot "Clock › Check and troubleshoot"
[2e]: https://manual.mikrotik.com/docs/system-information-and-utilities/clock/#clock-at-startup "Clock › Clock at startup"
[3a]: https://manual.mikrotik.com/docs/network-management/cloud/#time-update "Cloud › Time update"
[3b]: https://manual.mikrotik.com/docs/network-management/cloud/#time-update-at-startup "Cloud › Time update at startup"
[4a]: https://manual.mikrotik.com/docs/system-information-and-utilities/ntp/ "NTP › top of the page"
[4b]: https://manual.mikrotik.com/docs/system-information-and-utilities/ntp/#synchronize-the-routers-clock "NTP › Synchronize the router's clock"
[4c]: https://manual.mikrotik.com/docs/system-information-and-utilities/ntp/#serve-time-to-other-devices "NTP › Serve time to other devices"
[5]: https://www.ntppool.org/en/ "pool.ntp.org: the internet cluster of ntp servers › top of the page"
[6]: https://www.ntppool.org/en/use.html#use "How do I use pool.ntp.org? › How do I use pool.ntp.org?"

---

**Previous:** [E.03 — DNS Static Entries and Forwarding](../03-dns-static-entries-and-forwarding/README.md) · **Next:** [E.05 — IP Cloud and DDNS](../05-ip-cloud-and-ddns/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
