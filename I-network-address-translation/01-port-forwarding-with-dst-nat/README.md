<div align="center">

# Port Forwarding with dst-nat

*Chapter I — Network Address Translation (NAT) | Topic I.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

Source NAT (C.06) lets the LAN out. Destination NAT lets selected connections in: a connection to a port on the router's WAN address is rewritten to a server inside the LAN. This topic publishes a web server running on the laptop.

## 🎯 Why This Matters

Game servers, CCTV recorders, home NAS boxes, and remote desktops are often reached this way. It is also the most common way people open their network to the internet by mistake, so it is worth doing carefully.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.10 — NAT Concepts](../../B-network-fundamentals/10-nat-concepts/README.md) | dstnat and connection tracking. |
| [E.01 — DHCP Static Leases and Options](../../E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md) | The server needs a fixed address. |
| [H.03 — Protecting the LAN](../../H-firewall-and-network-security/03-protecting-the-lan/README.md) | The forward chain lets dstnat traffic in. |

## 📚 Theory

### dst-nat

A `dstnat` rule with `action=dst-nat` rewrites the destination address (and optionally port) of incoming connections. [1] The manual's examples [1]:

```routeros
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-address=172.16.16.1 dst-port=22 to-addresses=10.0.0.3 comment="SSH to the server"
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-address=172.16.16.1 dst-port=8080 to-addresses=10.0.0.3 to-ports=80 comment="Web server on port 8080"
```

When the WAN address changes (DHCP, PPPoE), match the WAN instead of a fixed address, using `in-interface-list=WAN` and `dst-address-type=local`. [1]

```routeros
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-port=8443 in-interface-list=WAN dst-address-type=local to-addresses=10.0.0.3 to-ports=443 comment="Web server, any public address"
```

[1]

### Firewall

The default firewall accepts connections that were destination-NATed, so a port forward needs no extra filter rule on a default configuration. [1] H.03's "drop new from WAN not DSTNATed" rule works the same way.

### Risk

The manual warns that a port forward opens the service to everyone on the internet. [1] Restrict it with `src-address` or a source address list (H.04) when you can, and never forward management ports such as WinBox.

### Limits in the A.03 lab

The hAP lite's WAN is behind your home router's NAT, so a test from the real internet will not reach it. Test from the upstream network instead: a device there connects to the hAP lite's WAN address. If your ISP uses CGN (B.06), real port forwarding from the internet is not possible at all.

### How it connects

```text
I.01 dst-nat ──► I.02 hairpin NAT (reach the forward from inside) ──► E.05 DDNS name for the WAN address
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | MikroTik hAP lite, `TODO` version, default configuration + A.03 or ether1 uplink |
| Server | Laptop `192.168.88.50` (static lease), running a web server on port 80 |
| Tester | A phone or PC on the upstream network |

**Topology**

```mermaid
flowchart LR
    T["Tester<br/>on the upstream network"] ---|"WAN address, port 80"| R["hAP lite<br/>dst-nat"]
    R ---|"LAN"| S["Laptop web server<br/>192.168.88.50:80"]
```

Start a simple web server on the laptop, for example with Python: `python -m http.server 80` in an empty folder.

## 💻 Method A — CLI

### Step 1 — Find the WAN address

```routeros
/ip/address/print where interface=wlan1
```

Use `ether1` if that is your WAN.

`TODO` 📷 *Screenshot pending:* `images/cli/01-wan-address.png`

### Step 2 — Add the port forward

```routeros
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-port=8080 in-interface-list=WAN dst-address-type=local to-addresses=192.168.88.50 to-ports=80 comment="Lab web server"
```

[1]

`TODO` 📷 *Screenshot pending:* `images/cli/02-dst-nat.png`

### Step 3 — Test from the upstream network

On the tester, open `http://<hAP-lite-WAN-address>:8080`. The laptop's directory listing appears.

`TODO` 📷 *Screenshot pending:* `images/cli/03-test.png`

### Step 4 — Restrict the source (optional)

```routeros
/ip/firewall/nat set [find comment="Lab web server"] src-address=<tester-address>
```

[1] Only the tester can connect now.

`TODO` 📷 *Screenshot pending:* `images/cli/04-restrict.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| Tester opens `:8080` | Web page from the laptop | `TODO` |
| Rule counters | Increase | `TODO` |
| Other device (after Step 4) | Blocked | `TODO` |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/nat/remove [find comment="Lab web server"]
```

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Add the rule

**IP → Firewall → NAT → +**. General: Chain `dstnat`, Protocol `tcp`, Dst. Port `8080`, In. Interface List `WAN`. Advanced: Dst. Address Type `local`. Action: `dst-nat`, To Addresses `192.168.88.50`, To Ports `80`.

`TODO` 📷 *Screenshot pending:* `images/gui/01-dst-nat.png`

### Step 2 — Test

Same as Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Works from upstream, not from the internet | Home router NAT in front, or ISP CGN (B.06) | Forward on the home router too, or use a VPN (Chapter M). |
| Works from outside, not from inside the LAN | Needs hairpin NAT | I.02. |
| Counter increases, page does not load | Laptop firewall blocks port 80 | Allow it in Windows Defender Firewall. |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The WAN sits behind the home router's NAT, so the test comes from the upstream network, not the real internet.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `chain=dstnat action=dst-nat to-addresses= to-ports=` | Port forward [1] |
| `in-interface-list=WAN dst-address-type=local` | Works with a changing WAN address [1] |
| Default firewall accepts dstnat traffic | No extra filter rule [1] |
| Opens the service to everyone | Restrict the source [1] |

## 💡 Key Takeaways

- Give the server a static lease before forwarding to it.
- Forward the minimum, restrict the source when possible.

## 📖 References

1. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/)

---

**Previous:** [H.05 — Brute-Force Protection](../../H-firewall-and-network-security/05-brute-force-protection/README.md) · **Next:** [I.02 — Hairpin NAT](../02-hairpin-nat/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
