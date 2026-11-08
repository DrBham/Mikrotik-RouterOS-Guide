<div align="center">

# Hairpin NAT

*Chapter I — Network Address Translation (NAT) | Topic I.02*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCTCE › Module 2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) — NAT chains and actions

</div>

## 📝 Overview

After I.01, the web server works from outside, but a LAN device that opens the router's public address fails. This topic explains why and fixes it with hairpin NAT, also called NAT loopback.

## 🎯 Why This Matters

People use the same address or DDNS name (E.05) at home and away. Without hairpin NAT, it works only away from home, which looks like a random fault.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [I.01 — Port Forwarding with dst-nat](../01-port-forwarding-with-dst-nat/README.md) | The forward to fix. |

## 📚 Theory

### Why it fails

A LAN client connects to the router's WAN address. The dstnat rule rewrites the destination to the server, which is on the same LAN. The server sees the client's LAN address as the source and replies directly, bypassing the router. The client expected the reply from the WAN address, so it drops it.

### The fix

A `srcnat` masquerade rule for traffic from the LAN to the server makes the router the source, so the server's reply goes back through the router, which reverses both translations. [[1a]] The manual's rule:

```routeros
/ip/firewall/nat add chain=srcnat action=masquerade protocol=tcp src-address=10.0.0.0/24 dst-address=10.0.0.3 out-interface-list=LAN comment="Hairpin NAT"
```

| Parameter | What it does here |
| --- | --- |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=masquerade` | Rewrites the source to the current address of the outgoing interface. |
| `protocol=tcp` | Only TCP packets. |
| `src-address=10.0.0.0/24` | Packets whose source address is in `10.0.0.0/24`. |
| `out-interface-list=LAN` | Packets about to leave through an interface in the `LAN` list. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · Source: [[1a]]

The dstnat rule must also match connections coming from the LAN: rules limited with `in-interface-list=WAN` do not; rules using `dst-address-type=local` without an interface list, or a fixed `dst-address`, do. [[1b]]

| Packet | Without hairpin NAT | With hairpin NAT |
| --- | --- | --- |
| Phone to WAN address | From `192.168.88.20` | From `192.168.88.20` |
| Router to laptop | From `192.168.88.20` | From `192.168.88.1` |
| Reply of the laptop | Directly to the phone, from `192.168.88.50` | To the router `192.168.88.1` |
| What the phone receives | A reply from `192.168.88.50`: discarded | A reply from the WAN address: accepted |

The steps follow the manual's example. [[1a]]

### Alternative: local DNS

A static DNS entry (E.03) that makes the name resolve to the server's LAN address inside the LAN avoids hairpin NAT entirely.

### How it connects

```text
I.01 forward ──► I.02 hairpin ──► E.03 split DNS as the alternative
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Starting state | I.01 rule in place, server `192.168.88.50:80` |
| Client | Second LAN device, e.g. a phone on Wi-Fi |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from I.01. The second LAN device is a virtual machine on `ether3`. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    C["Second LAN device"] ---|"to the WAN address"| R["hAP lite<br/>hairpin NAT"]
    R ---|"back into the LAN"| S["Web server<br/>192.168.88.50:80"]
```

## 💻 Method A — CLI

### Step 1 — Reproduce the problem

From the phone on the LAN, open `http://<WAN-address>:8080`: it fails. The dstnat rule matches only the `WAN` list, so the connection ends at the router, where nothing listens on port 8080.

### Step 2 — Let the dstnat rule match LAN traffic

```routeros
/ip/firewall/nat set [find comment="Lab web server"] !in-interface-list
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

A `!` before a parameter name in `set` unsets that parameter. [[2]] The rule still requires `dst-address-type=local`, so it only matches connections to the router's own addresses. [[1b]]

Try the page again. It still fails, now for the reason from the theory: the laptop answers the phone directly, and the phone discards the reply because it comes from the wrong address. [[1a]]

### Step 3 — Add the hairpin rule

```routeros
/ip/firewall/nat add chain=srcnat action=masquerade protocol=tcp src-address=192.168.88.0/24 dst-address=192.168.88.50 out-interface-list=LAN comment="Hairpin NAT"
```

| Parameter | What it does here |
| --- | --- |
| `src-address=192.168.88.0/24` | Packets whose source address is in `192.168.88.0/24`. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

This is the manual's rule with the lab addresses. [[1a]] The position does not matter: the default masquerade rule matches only traffic that leaves through the `WAN` list.

### Step 4 — Test again

The phone now loads the page. The laptop's web server log shows the router's address as the client.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| LAN client to WAN address | Works |
| Server log source | `192.168.88.1` (router) |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/nat/remove [find comment="Hairpin NAT"]
/ip/firewall/nat set [find comment="Lab web server"] in-interface-list=WAN
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Edit the dstnat rule

Clear **In. Interface List** on the "Lab web server" rule.

### Step 2 — Hairpin rule

**IP → Firewall → NAT → +**: Chain `srcnat`, Protocol `tcp`, Src. Address `192.168.88.0/24`, Dst. Address `192.168.88.50`, Out. Interface List `LAN`, Action `masquerade`.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Still fails from the LAN | dstnat still limited to WAN | Step 2. [[1a]] |
| Works, but server sees every LAN user as the router | Expected side effect of masquerade | Use split DNS (E.03) if the real source matters. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Hairpin NAT makes LAN traffic pass through the router, which adds load on a small device.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Hairpin NAT | srcnat masquerade from LAN to the server [[1a]] |
| dstnat must match LAN traffic | Not only `in-interface-list=WAN` [[1b]] |
| Alternative | Local DNS entry (E.03) |

## 💡 Key Takeaways

- A forward that works outside but not inside needs hairpin NAT or split DNS.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The port forward works from outside but not from the LAN. What does the server do wrong?</b></summary>

Nothing. It sees a client of its own network and answers directly, without the router. [[1a]]

</details>

<details>
<summary><b>2. You add only the hairpin rule and keep `in-interface-list=WAN` on the dstnat rule. Does it work?</b></summary>

No. Connections from the LAN never match the dstnat rule, so there is nothing to translate. [[1b]]

</details>

<details>
<summary><b>3. Which information does the server lose with hairpin NAT?</b></summary>

The real address of LAN clients. It sees the router's own address in the local network. [[1a]]

</details>

<details>
<summary><b>4. Which solution needs no NAT for LAN clients at all?</b></summary>

A static DNS entry that gives LAN clients the server's local address (E.03).

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[1a]] Hairpin NAT · [[1b]] Destination NAT
2. [RouterOS Manual — Scripting (Common commands)](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[2]] Common commands

[1a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#hairpin-nat "NAT › Hairpin NAT"
[1b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#destination-nat "NAT › Destination NAT"
[2]: https://manual.mikrotik.com/docs/developer-guides/scripting/#common-commands "Scripting (Common commands) › Common commands"

---

**Previous:** [I.01 — Port Forwarding with dst-nat](../01-port-forwarding-with-dst-nat/README.md) · **Next:** [I.03 — Redirect, Netmap, and NAT Helpers](../03-redirect-netmap-and-nat-helpers/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
