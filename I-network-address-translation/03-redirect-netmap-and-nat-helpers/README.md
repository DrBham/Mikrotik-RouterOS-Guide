<div align="center">

# Redirect, Netmap, and NAT Helpers

*Chapter I — Network Address Translation (NAT) | Topic I.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

Besides masquerade and dst-nat, RouterOS has NAT actions for special jobs. This topic uses `redirect` to force every LAN device to use the router's DNS, explains `netmap` for 1:1 mapping of a whole subnet, and shows the NAT helpers that fix protocols which carry addresses inside their data.

## 🎯 Why This Matters

Devices with hard-coded DNS servers ignore DHCP and bypass the router's local names and filtering (E.03). Redirect brings them back. Netmap and helpers appear in office networks with public subnets, VoIP, and FTP.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [I.01 — Port Forwarding with dst-nat](../01-port-forwarding-with-dst-nat/README.md) | dstnat basics. |
| [E.03 — DNS Static Entries and Forwarding](../../E-dhcp-and-network-services/03-dns-static-entries-and-forwarding/README.md) | The local DNS to redirect to. |

## 📚 Theory

### Redirect

`action=redirect` is a dstnat that sends the packet to the router itself, on the port given in `to-ports`. [1] The manual's example forces LAN DNS to the router, together with `allow-remote-requests=yes` [1]:

```routeros
/ip/dns set allow-remote-requests=yes
/ip/firewall/nat add chain=dstnat action=redirect protocol=udp dst-port=53 in-interface-list=LAN to-ports=53 comment="DNS to the router"
```

The manual adds the same rule for TCP. [1]

### Netmap

`action=netmap` maps a whole public subnet to a local subnet one to one, in both directions, using a pair of rules. It must be placed before the masquerade rule. [1] The manual warns that it makes every port of the mapped hosts reachable from the internet. [1]

```routeros
/ip/firewall/nat add chain=dstnat action=netmap dst-address=172.16.16.8/29 in-interface-list=WAN to-addresses=10.0.0.8/29 comment="1:1 NAT, to the local addresses"
/ip/firewall/nat add chain=srcnat action=netmap src-address=10.0.0.8/29 out-interface-list=WAN to-addresses=172.16.16.8/29 comment="1:1 NAT, to the public addresses" place-before=[find comment="Masquerade the local network"]
```

[1]

### NAT helpers

Some protocols send addresses and ports inside their data, which plain NAT does not change. RouterOS includes helpers for FTP, TFTP, IRC, H.323, SIP, PPTP, and RTSP under `/ip/firewall/service-port`. [1] The SIP helper has options such as `sip-direct-media` (default on) and a one-hour `sip-timeout`. [1]

### How it connects

```text
I.03 redirect ──► E.03 local DNS for every device ──► Chapter K, L HotSpot also redirects DNS and HTTP
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite, `TODO` version, default configuration + A.03 |
| Laptop | DNS set manually to `8.8.8.8` to simulate a hard-coded device |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>DNS set to 8.8.8.8"]
    R ---|"DNS redirected to the router"| R
```

## 💻 Method A — CLI

### Step 1 — Show the bypass

Set the laptop's DNS to `8.8.8.8` manually. Run `nslookup nas.lan` (the E.03 entry, re-add it if needed): it fails, because the router is bypassed.

`TODO` 📷 *Screenshot pending:* `images/cli/01-bypass.png`

### Step 2 — Redirect DNS

```routeros
/ip/firewall/nat add chain=dstnat action=redirect protocol=udp dst-port=53 in-interface-list=LAN to-ports=53 comment="DNS to the router"
/ip/firewall/nat add chain=dstnat action=redirect protocol=tcp dst-port=53 in-interface-list=LAN to-ports=53 comment="DNS to the router"
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/02-redirect.png`

### Step 3 — Test

`nslookup nas.lan` now answers, even though the laptop still asks `8.8.8.8`.

`TODO` 📷 *Screenshot pending:* `images/cli/03-test.png`

### Step 4 — Look at the NAT helpers

```routeros
/ip/firewall/service-port print
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/04-service-ports.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| `nas.lan` with DNS `8.8.8.8` | Answered by the router | `TODO` |
| Redirect counters | Increase | `TODO` |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/nat/remove [find comment="DNS to the router"]
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Redirect rules

**IP → Firewall → NAT → +**: Chain `dstnat`, Protocol `udp`, Dst. Port `53`, In. Interface List `LAN`, Action `redirect`, To Ports `53`. Repeat for `tcp`.

`TODO` 📷 *Screenshot pending:* `images/gui/01-redirect.png`

### Step 2 — Service ports

**IP → Firewall → Service Ports**.

`TODO` 📷 *Screenshot pending:* `images/gui/02-service-ports.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). Set the laptop DNS back to automatic.

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Redirect works but names fail | `allow-remote-requests=no` | Enable it. [1] |
| Some apps still bypass | They use DNS over HTTPS, not port 53 | Redirect cannot catch encrypted DNS. |
| VoIP one-way audio | SIP helper behaviour | Check `/ip/firewall/service-port` sip settings. [1] |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- `redirect` catches only plain DNS; encrypted DNS (DoH, DoT) from a device is not redirected.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `action=redirect to-ports=` | Send to the router itself [1] |
| `action=netmap` | 1:1 mapping of a subnet [1] |
| `/ip/firewall/service-port` | NAT helpers for FTP, SIP, etc. [1] |

## 💡 Key Takeaways

- Redirect enforces the router's DNS for devices that ignore DHCP.
- Netmap exposes every port of the mapped hosts; filter it.

## 📖 References

1. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/)

---

**Previous:** [I.02 — Hairpin NAT](../02-hairpin-nat/README.md) · **Next:** [J.01 — VLAN Concepts](../../J-vlan-and-network-segmentation/01-vlan-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
