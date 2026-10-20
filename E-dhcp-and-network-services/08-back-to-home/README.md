<div align="center">

# Back To Home

*Chapter E — DHCP & Network Services | Topic E.08*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — Back to Home VPN principles

</div>

> [!IMPORTANT]
> Back To Home requires an ARM, ARM64, or TILE CPU and RouterOS 7.12 or later. [[1a]] The hAP lite (SMIPS) and CHR on x86 do not qualify, so this topic needs a different MikroTik device. Check `architecture-name` in `/system/resource/print` first.

## 📝 Overview

Back To Home turns a MikroTik router into a WireGuard VPN server that phones and computers can reach even when the router has no public address, through a MikroTik relay. This topic explains how it works, what it changes on the router, and how to give and revoke access.

## 🎯 Why This Matters

M.03 needed a reachable public address and a port forward. Many homes are behind CGN (B.06), where that is impossible. Back To Home solves exactly that case without manual WireGuard configuration.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [E.05 — IP Cloud and DDNS](../05-ip-cloud-and-ddns/README.md) | MikroTik cloud services. |
| [M.03 — WireGuard Road Warrior](../../M-vpn-and-network-tunneling/03-wireguard-road-warrior/README.md) | The manual alternative. |

## 📚 Theory

### How it works

The router becomes a WireGuard server. Without a public IP, or behind NAT, a MikroTik relay connects the client and the router. [[1a]] The manual states the connection is end-to-end encrypted and the relay cannot read the traffic. [[1a]] Relayed connections can be slower. [[1a]]

`/ip/cloud/print` shows the path in `vpn-relay-ipv4-status`: `reachable directly` or `reachable via relay`. [[1b]]

### What it is not

Traffic leaves to the internet from the home router, so websites see the home address. The manual describes it as simple home access, not an anonymity service. [[1a]]

### What enabling it changes

Enabling Back To Home adds a `back-to-home-vpn` WireGuard interface, the addresses `192.168.216.1/24` and `fc00:0:0:216::1/64`, and firewall rules. [[1c]] Revoking removes all of it and deletes all users. [[1d]]

### Users

Users are created under `/ip/cloud/back-to-home-user`. `allow-lan=no` is the default, so a user reaches the internet through home but not the home LAN unless allowed. [[1e]] An `expires` date can be set when the user is created and cannot be changed later. [[1e]] Shares can also be made from the phone app. [[1f]]

### Back To Home or your own WireGuard?

| Question | Back To Home | WireGuard (M.03) |
| --- | --- | --- |
| Works behind CGN | Yes, through a MikroTik relay [[1a]] | No, one side needs a reachable address |
| Keys and addresses | Created by the router [[1e]] | Created by you |
| Control over access | LAN yes or no per user [[1e]] | Any firewall rule you write |
| hAP lite (SMIPS) | Not supported [[1a]] | Works; WireGuard is not on the list of missing features [[2]] |

The manual gives the same advice: for finer control over VPN access, configure WireGuard yourself. [[1a]]

### The LAN list matters

For a user with `allow-lan=no`, a dynamic firewall rule drops traffic to the interfaces in the `LAN` list. The restriction relies on that list, so keep every local interface in it. [[1c]] A VLAN or guest network that is missing from the list stays reachable for these users.

### How it connects

```text
E.08 Back To Home (behind CGN) ──► M.03 manual WireGuard (with a public address)
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Router | An ARM/ARM64 MikroTik device, RouterOS ≥ 7.12 [[1a]] |
| Client | Laptop with the WireGuard app, on a different network (phone hotspot) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | Not on x86, see the note at the top. |
| hAP lite | ❌ No | Not on SMIPS. Read this lesson as theory and practise M.03 instead. |

**Topology**

```mermaid
flowchart LR
    R["ARM/ARM64 MikroTik<br/>Back To Home"] --- NET(("Internet"))
    NET --- RELAY["MikroTik relay"]
    NET --- PC["Laptop, WireGuard app<br/>on a phone hotspot"]
```

## 💻 Method A — CLI

### Step 1 — Check support

```routeros
/system/resource/print
```

CLI reference: [`/system/resource`](https://manual.mikrotik.com/docs/cli-reference/system/resource/#system-resource)

`architecture-name` must be ARM, ARM64, or TILE. [[1a]]

### Step 2 — Enable

```routeros
/ip/cloud/set back-to-home-vpn=enabled
/ip/cloud/print
```

CLI reference: [`/ip/cloud`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/#ip-cloud) · Source: [[1e]]

Wait for `vpn-status: running`.

### Step 3 — Create a user and export its config

```routeros
/ip/cloud/back-to-home-user/add name=laptop allow-lan=yes
/ip/cloud/back-to-home-user/show-client-config [find name=laptop]
```

CLI reference: [`/ip/cloud/back-to-home-user`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/back-to-home-user/#ip-cloud-back-to-home-user-cloud-vpn) · [`/ip/cloud/back-to-home-user/show-client-config`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/back-to-home-user/show-client-config/#ip-cloud-back-to-home-user-cloud-vpn-show-client-config) · Source: [[1e]]

Import the configuration into the laptop's WireGuard app.

### Step 4 — Test from outside

Connect the laptop to a phone hotspot, activate the tunnel, and open the router's LAN address.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| `vpn-status` | `running` [[1e]] |
| Laptop on hotspot | Reaches the home LAN (`allow-lan=yes`) |

## 🔄 Reset Before Method B

```routeros
/ip/cloud/set back-to-home-vpn=revoked-and-disabled
```

CLI reference: [`/ip/cloud`](https://manual.mikrotik.com/docs/cli-reference/ip/cloud/#ip-cloud) · Source: [[1d]]

This removes the interface, addresses, rules, and all users.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Enable

**IP → Cloud**: Back To Home VPN `enabled`.

### Step 2 — Users

**IP → Cloud → Back To Home Users → +**: Name, Allow LAN.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli). The phone app (Android/iPhone) can also set up and share access; the first setup must be done from the router's LAN. [[1g]]

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Option missing or rejected | Unsupported CPU or RouterOS < 7.12 [[1a]] | Check Step 1. |
| Connected but LAN unreachable | `allow-lan=no` (default) [[1e]] | Create the user with `allow-lan=yes`. |
| Slow connection | Traffic goes through the relay [[1a]] | Expected without a public address. |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Back To Home needs an ARM, ARM64, or TILE CPU and RouterOS 7.12 or later; the hAP lite (SMIPS) and CHR on x86 cannot run it.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| ARM/ARM64/TILE, RouterOS ≥ 7.12 | Requirements [[1a]] |
| `back-to-home-vpn=enabled` | Turn on [[1e]] |
| `/ip/cloud/back-to-home-user/add` | Give access [[1e]] |
| `revoked-and-disabled` | Remove everything [[1d]] |

## 💡 Key Takeaways

- Back To Home is the easy VPN for routers without a public address, on supported hardware.
- Revoking deletes every user; plan before you turn it off.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Your provider uses CGN. Why does Back To Home still work?</b></summary>

The router keeps a connection open to a MikroTik relay, and the phone reaches the router through it. [[1a]]

</details>

<details>
<summary><b>2. Can MikroTik read the traffic that goes through the relay?</b></summary>

No. The connection is end-to-end encrypted, also through the relay. [[1a]]

</details>

<details>
<summary><b>3. A user was created without `allow-lan`. What can that user reach?</b></summary>

The internet through your router, but not the home LAN. [[1e]]

</details>

<details>
<summary><b>4. You revoke Back To Home and enable it again. Do the old phones still connect?</b></summary>

No. The router creates new keys and a new port, so every device must be set up again. [[1d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Back To Home](https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/): [[1a]] top of the page · [[1b]] Direct and relayed connections · [[1c]] What Back To Home adds to the router · [[1d]] Turn off Back To Home · [[1e]] Manage Back To Home in RouterOS · [[1f]] Share the tunnel with other people · [[1g]] Set up Back To Home with the app
2. [RouterOS Manual — Feature Support Based on Architecture](https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/): [[2]] Feature Support by Architecture

[1a]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/ "Back To Home › top of the page"
[1b]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/#direct-and-relayed-connections "Back To Home › Direct and relayed connections"
[1c]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/#what-back-to-home-adds-to-the-router "Back To Home › What Back To Home adds to the router"
[1d]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/#turn-off-back-to-home "Back To Home › Turn off Back To Home"
[1e]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/#manage-back-to-home-in-routeros "Back To Home › Manage Back To Home in RouterOS"
[1f]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/#share-the-tunnel-with-other-people "Back To Home › Share the tunnel with other people"
[1g]: https://manual.mikrotik.com/docs/network-management/cloud/back-to-home/#set-up-back-to-home-with-the-app "Back To Home › Set up Back To Home with the app"
[2]: https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/#feature-support-by-architecture "Feature Support Based on Architecture › Feature Support by Architecture"

---

**Previous:** [E.07 — DNS Adlist](../07-dns-adlist/README.md) · **Next:** [Chapter F — Wireless Networking](../../F-wireless-networking/01-wireless-ap-basics/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
