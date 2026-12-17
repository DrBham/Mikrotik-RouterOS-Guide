<div align="center">

# Port Forwarding with dst-nat

*Chapter I — Network Address Translation (NAT) | Topic I.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — destination NAT, the dst-nat action · [MTCTCE › Module 2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — NAT rule actions and conditions

</div>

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

A `dstnat` rule with `action=dst-nat` rewrites the destination address (and optionally port) of incoming connections. [[1a]] The manual's examples [[1b]]:

```routeros
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-address=172.16.16.1 dst-port=22 to-addresses=10.0.0.3 comment="SSH to the server"
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-address=172.16.16.1 dst-port=8080 to-addresses=10.0.0.3 to-ports=80 comment="Web server on port 8080"
```

When the WAN address changes (DHCP, PPPoE), match the WAN instead of a fixed address, using `in-interface-list=WAN` and `dst-address-type=local`. [[1b]]

```routeros
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-port=8443 in-interface-list=WAN dst-address-type=local to-addresses=10.0.0.3 to-ports=443 comment="Web server, any public address"
```

| Parameter | What it does here |
| --- | --- |
| `protocol=tcp` | Only TCP packets. |
| `dst-port=22` | Destination port 22 (SSH). |
| `dst-port=8080` | Destination port 8080 (the public port chosen for this lab). |
| `dst-port=8443` | Destination port 8443 (the public port chosen for this lab). |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1b]]

### One connection, step by step

The tester `192.168.1.20` opens port 8080 on the WAN address, here `192.168.1.50`:

| Packet | Source | Destination |
| --- | --- | --- |
| Tester to router | `192.168.1.20` | `192.168.1.50:8080` |
| Router to laptop, after dst-nat | `192.168.1.20` | `192.168.88.50:80` |
| Laptop to router | `192.168.88.50:80` | `192.168.1.20` |
| Router to tester, translation undone | `192.168.1.50:8080` | `192.168.1.20` |

Only the destination changes on the way in, and the router undoes it for the reply. [[1c]] The laptop sees the real address of the tester. It must send its reply through the router, so the router has to be its default gateway.

### Firewall

The default firewall accepts connections that were destination-NATed, so a port forward needs no extra filter rule on a default configuration. [[1b]] H.03's "drop new from WAN not DSTNATed" rule works the same way.

### What to expect in a test

- **Counters stay small.** A NAT rule matches only the first packet of a connection, so it counts connections, not traffic. [[1d]]
- **A changed rule seems to have no effect.** Connections that are already open keep their translation until they end. [[1d]] Close the browser tab or remove the connection before you test again.
- **The port no longer reaches the router.** If you forward port 22, SSH to the WAN address opens the server, not the router. [[1b]]

### Risk

The manual warns that a port forward opens the service to everyone on the internet. [[1b]] Restrict it with `src-address` or a source address list (H.04) when you can, and never forward management ports such as WinBox.

### Limits in the A.03 lab

The hAP lite's WAN is behind your home router's NAT, so a test from the real internet will not reach it. Test from the upstream network instead: a device there connects to the hAP lite's WAN address. If your ISP uses CGN (B.06), port forwarding from the internet does not work at all, because the provider's router does not know your rule. [[1e]]

### How it connects

```text
I.01 dst-nat ──► I.02 hairpin NAT (reach the forward from inside) ──► E.05 DDNS name for the WAN address
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | MikroTik hAP lite or a CHR, default configuration + A.03 or ether1 uplink |
| Server | Laptop `192.168.88.50` (static lease), running a web server on port 80 |
| Tester | A phone or PC on the upstream network |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. Set Adapter 1 to **Bridged Adapter**. `ether1` is then part of your home network, and any device there can play the outside. |
| hAP lite | ✅ Yes | Follow the steps as written. |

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

CLI reference: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address)

Use `ether1` if that is your WAN.

### Step 2 — Add the port forward

```routeros
/ip/firewall/nat add chain=dstnat action=dst-nat protocol=tcp dst-port=8080 in-interface-list=WAN dst-address-type=local to-addresses=192.168.88.50 to-ports=80 comment="Lab web server"
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1b]]

### Step 3 — Test from the upstream network

On the tester, open `http://<hAP-lite-WAN-address>:8080`. The laptop's directory listing appears.

### Step 4 — Restrict the source (optional)

```routeros
/ip/firewall/nat set [find comment="Lab web server"] src-address=<tester-address>
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1b]]

Only the tester can connect now.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Tester opens `:8080` | Web page from the laptop |
| Rule counters | Increase |
| Other device (after Step 4) | Blocked |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/nat/remove [find comment="Lab web server"]
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Add the rule

**IP → Firewall → NAT → +**. General: Chain `dstnat`, Protocol `tcp`, Dst. Port `8080`, In. Interface List `WAN`. Advanced: Dst. Address Type `local`. Action: `dst-nat`, To Addresses `192.168.88.50`, To Ports `80`.

### Step 2 — Test

Same as Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Works from upstream, not from the internet | Home router NAT in front, or ISP CGN (B.06) | Forward on the home router too, or use a VPN (Chapter M). |
| Works from outside, not from inside the LAN | Needs hairpin NAT | I.02. |
| Counter increases, page does not load | Laptop firewall blocks port 80 | Allow it in Windows Defender Firewall. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The WAN sits behind the home router's NAT, so the test comes from the upstream network, not the real internet.

## 🔬 Evidence from My Other Labs

Destination NAT was measured in two other labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| HTTP through the WAN address of the headquarters router | `200 OK`, NAT counter increased | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |
| ICMP forwarded to a PC with dst-nat | 15 of 18 replies; the first three were lost | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `chain=dstnat action=dst-nat to-addresses= to-ports=` | Port forward [[1b]] |
| `in-interface-list=WAN dst-address-type=local` | Works with a changing WAN address [[1b]] |
| Default firewall accepts dstnat traffic | No extra filter rule [[1b]] |
| Opens the service to everyone | Restrict the source [[1b]] |

## 💡 Key Takeaways

- Give the server a static lease before forwarding to it.
- Forward the minimum, restrict the source when possible.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The rule counter increases, but the page does not load. Name two places to look.</b></summary>

The firewall of the laptop, and its default gateway: the reply has to go back through the router, which undoes the translation. [[1c]]

</details>

<details>
<summary><b>2. You restrict the rule to one source address, but the other device still works. Why?</b></summary>

Its connection was already open. A changed NAT rule does not affect open connections. [[1d]]

</details>

<details>
<summary><b>3. Why is `in-interface-list=WAN dst-address-type=local` better than a fixed `dst-address` at home?</b></summary>

The WAN address can change. The rule matches any address of the router. [[1b]]

</details>

<details>
<summary><b>4. Does the default firewall need an extra filter rule for a port forward?</b></summary>

No. It accepts forwarded connections that are destination-NATed. [[1b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[1a]] Types of NAT and chains · [[1b]] Destination NAT · [[1c]] Hairpin NAT · [[1d]] top of the page · [[1e]] CGNAT (NAT444)

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#types-of-nat-and-chains "NAT › Types of NAT and chains"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#destination-nat "NAT › Destination NAT"
[1c]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#hairpin-nat "NAT › Hairpin NAT"
[1d]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/ "NAT › top of the page"
[1e]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#cgnat-nat444 "NAT › CGNAT (NAT444)"

---

**Previous:** [H.05 — Brute-Force Protection](../../H-firewall-and-network-security/05-brute-force-protection/README.md) · **Next:** [I.02 — Hairpin NAT](../02-hairpin-nat/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
