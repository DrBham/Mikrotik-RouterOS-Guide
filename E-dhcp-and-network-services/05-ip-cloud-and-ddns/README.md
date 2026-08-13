<div align="center">

# IP Cloud and DDNS

*Chapter E — DHCP & Network Services | Topic E.05*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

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

DDNS is off by default. When it is on, the name is the device's serial number in lower case followed by `.sn.mynetname.net`, with a 60-second TTL. [1] The router sends encrypted requests to MikroTik's cloud server on UDP port 15252 and reports the public address it is seen from. [1] Behind NAT, it updates every minute. [1]

With `ddns-enabled=auto`, DDNS stays on only while the Back To Home feature is enabled. [1]

### What it exposes

The name contains the device serial number. [1] The name itself opens no access, because the default firewall blocks connections from the WAN. [1] IP Cloud can also set the router's time and time zone. [1][2]

> [!CAUTION]
> **Privacy:** the DDNS name reveals the serial number and resolves to your public address. Cover both in every screenshot. See the [privacy checklist](../../TOPIC-TEMPLATE.md#screenshot--privacy-checklist).

### Behind CGN

If the ISP uses carrier-grade NAT (B.06), the public address the cloud sees belongs to the ISP, not to your router. The name then resolves, but inbound connections cannot reach you.

### How it connects

```text
E.05 DDNS name ──► Chapter M WireGuard endpoint ──► Chapter I port forwarding
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| RouterOS version | `TODO` |
| Starting state | Default configuration + A.03 internet |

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

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/01-cloud-print.png`

### Step 2 — Enable DDNS

```routeros
/ip/cloud/set ddns-enabled=yes
/ip/cloud/print
```

[1] Wait for `status: updated`.

`TODO` 📷 *Screenshot pending:* `images/cli/02-ddns-enabled.png`

### Step 3 — Resolve the name

```routeros
:put [:resolve [/ip/cloud/get dns-name]]
```

Compare with `public-address` in `/ip/cloud/print`. In the A.03 lab, both show your home connection's public address. [1]

`TODO` 📷 *Screenshot pending:* `images/cli/03-resolve.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| `dns-name` | `<serial>.sn.mynetname.net` [1] | `TODO` (covered) |
| `status` | `updated` | `TODO` |
| Resolved address | Equals `public-address` | `TODO` (covered) |

## 🔄 Reset Before Method B

```routeros
/ip/cloud/set ddns-enabled=no
```

Turning DDNS off asks the cloud to delete the name. [1]

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Enable DDNS

**IP → Cloud**: tick **DDNS Enabled**, **Apply**. Wait for Status `updated`.

`TODO` 📷 *Screenshot pending:* `images/gui/01-cloud.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Disable DDNS afterwards unless you need it.

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Status never updates | UDP 15252 blocked or no internet [1] | Check internet; check upstream firewall. |
| Name resolves but nothing reachable | CGN, or the firewall blocks WAN access (by design) | See B.06 and Chapter H. |
| `force-update` does nothing | DDNS is off [1] | Enable it first. |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Behind the home router's NAT or carrier-grade NAT, the DDNS name resolves but inbound connections cannot reach the router.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/ip/cloud/set ddns-enabled=yes` | Get a `.sn.mynetname.net` name [1] |
| TTL 60 s, update each minute behind NAT | Follows address changes [1] |
| Serial in the name | Privacy consideration [1] |

## 💡 Key Takeaways

- IP Cloud gives a stable name for a changing address.
- The name reveals the serial number and public address; treat it as private.

## 📖 References

1. [RouterOS Manual — Cloud](https://manual.mikrotik.com/docs/network-management/cloud/)
2. [RouterOS Manual — Clock](https://manual.mikrotik.com/docs/system-information-and-utilities/clock/)

---

**Previous:** [E.04 — NTP, Clock, and Identity](../04-ntp-clock-and-identity/README.md) · **Next:** [E.06 — Scheduler and Scripts](../06-scheduler-and-scripts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
