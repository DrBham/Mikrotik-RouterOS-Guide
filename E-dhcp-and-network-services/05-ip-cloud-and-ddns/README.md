<div align="center">

# IP Cloud and DDNS

*Chapter E — DHCP & Network Services | Topic E.05*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — IP Cloud

</div>

## 📝 Overview

Home and small-office connections often get a public address that changes. MikroTik's IP Cloud service gives every router a fixed DNS name that always points to its current public address. This topic enables it, reads the result, and explains what it exposes.

## 🎯 Why This Matters

A VPN client (Chapter M) or a port forward (Chapter I) needs a stable name to connect to. IP Cloud provides one at no cost. It also reveals information about the router, so it should be enabled knowingly, not by accident.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.06 — Public and Private IP Addresses](../../B-network-fundamentals/06-public-and-private-ip-addresses/README.md) | Public addresses and CGN. |
| [B.08 — DNS Concepts](../../B-network-fundamentals/08-dns-concepts/README.md) | DNS names and TTL. |

## 📚 Theory

### How IP Cloud DDNS works

DDNS is off by default. When it is on, the name is the device's serial number in lower case followed by `.sn.mynetname.net`, with a 60-second TTL. [[1a]] The router sends encrypted requests to MikroTik's cloud server on UDP port 15252 and reports the public address it is seen from. [[1b]] Behind NAT, it updates every minute. [[1a]]

With `ddns-enabled=auto`, DDNS stays on only while the Back To Home feature is enabled. [[1c]]

### What it exposes

The name contains the device serial number. [[1a]] The name itself opens no access, because the default firewall blocks connections from the WAN. [[1c]] IP Cloud can also set the router's time and time zone. [[1d]][[2]]

### Behind CGN

If the ISP uses carrier-grade NAT (B.06), the public address the cloud sees belongs to the ISP, not to your router. The name then resolves, but inbound connections cannot reach you.

### Where it works

Cloud services work on MikroTik devices and on a CHR with a paid perpetual licence. They are not available in RouterOS for x86. [[1d]] A free CHR in GNS3 is therefore not enough for this lab.

To use the name inside your own network, `/ip/cloud/advanced/set use-local-address=yes` makes it resolve to the router's own address instead of the public one. [[1c]]

### How it connects

```text
E.05 DDNS name ──► Chapter M WireGuard endpoint ──► Chapter I port forwarding
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | Default configuration + A.03 internet |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | Cloud services need a paid license. [[4]] |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
    UP --- CLOUD(("MikroTik IP Cloud<br/>DDNS name"))
```

## 💻 Method A — CLI

### Step 1 — Check the current state

```routeros
/ip/cloud/print
```

CLI reference: [`/ip/cloud`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/#ip-cloud) · Source: [[1c]]

### Step 2 — Enable DDNS

```routeros
/ip/cloud/set ddns-enabled=yes
/ip/cloud/print
```

CLI reference: [`/ip/cloud`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/#ip-cloud) · Source: [[1c]]

Wait for `status: updated`.

### Step 3 — Resolve the name

```routeros
:put [:resolve [/ip/cloud/get dns-name]]
```

Compare with `public-address` in `/ip/cloud/print`. In the A.03 lab, both show your home connection's public address. [[1b]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `dns-name` | `<serial>.sn.mynetname.net` [[1a]] |
| `status` | `updated` |
| Resolved address | Equals `public-address` |

## 🔄 Reset Before Method B

```routeros
/ip/cloud/set ddns-enabled=auto
```

CLI reference: [`/ip/cloud`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/#ip-cloud)

`auto` is the off position: the property accepts only `auto` and `yes`. [[3]] The router asks the cloud to delete the name [[1c]], and it stops resolving within a few minutes. [[1a]] With `auto`, DDNS stays on while Back To Home is enabled. [[1c]]

## 🪟 Method B — WinBox (GUI)

### Step 1 — Enable DDNS

**IP → Cloud**: tick **DDNS Enabled**, **Apply**. Wait for Status `updated`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Disable DDNS afterwards unless you need it.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Status never updates | UDP 15252 blocked or no internet [[1b]] | Check internet; check upstream firewall. |
| Name resolves but nothing reachable | CGN, or the firewall blocks WAN access (by design) | See B.06 and Chapter H. |
| `force-update` does nothing | DDNS is off [[1a]] | Enable it first. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Behind the home router's NAT or carrier-grade NAT, the DDNS name resolves but inbound connections cannot reach the router.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/cloud/set ddns-enabled=yes` | Get a `.sn.mynetname.net` name [[1c]] |
| TTL 60 s, update each minute behind NAT | Follows address changes [[1a]] |
| Serial in the name | Privacy consideration [[1a]] |

## 💡 Key Takeaways

- IP Cloud gives a stable name for a changing address.
- The name reveals the serial number and public address; treat it as private.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The router is behind another router. Which address does the DDNS name point to?</b></summary>

The public address of the outer router, because the cloud uses the address it received the request from. [[1b]]

</details>

<details>
<summary><b>2. Does enabling DDNS open a port on the router?</b></summary>

No. It only publishes a name; the default firewall still drops connections from the internet. [[1c]]

</details>

<details>
<summary><b>3. Your public address changed five minutes ago. Why does the name already work?</b></summary>

Behind NAT the router sends an update every minute, and the TTL of the name is 60 seconds. [[1a]]

</details>

<details>
<summary><b>4. Why should you think before you publish the name in a screenshot?</b></summary>

It contains the serial number of the device. [[1a]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Cloud](https://manual.mikrotik.com/docs/network-management/cloud/): [[1a]] DDNS updates · [[1b]] How the router reaches the cloud · [[1c]] DDNS · [[1d]] Services
2. [RouterOS Manual — Clock](https://manual.mikrotik.com/docs/system-information-and-utilities/clock/): [[2]] Automatic time zone detection
3. [RouterOS CLI Reference — ip/cloud](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/): [[3]] ip/cloud
4. [RouterOS Manual — CHR: Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/): [[4]] CHR License Levels

[1a]: https://manual.mikrotik.com/docs/network-management/cloud/#ddns-updates "Cloud › DDNS updates"
[1b]: https://manual.mikrotik.com/docs/network-management/cloud/#how-the-router-reaches-the-cloud "Cloud › How the router reaches the cloud"
[1c]: https://manual.mikrotik.com/docs/network-management/cloud/#ddns "Cloud › DDNS"
[1d]: https://manual.mikrotik.com/docs/network-management/cloud/#services "Cloud › Services"
[2]: https://manual.mikrotik.com/docs/system-information-and-utilities/clock/#automatic-time-zone-detection "Clock › Automatic time zone detection"
[3]: https://manual.mikrotik.com/docs/cli-reference/ip/cloud/#ip-cloud "ip/cloud › ip/cloud"
[4]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels "CHR: Licensing › CHR License Levels"

---

**Previous:** [E.04 — NTP, Clock, and Identity](../04-ntp-clock-and-identity/README.md) · **Next:** [E.06 — Scheduler and Scripts](../06-scheduler-and-scripts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
