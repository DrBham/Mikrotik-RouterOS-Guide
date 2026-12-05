<div align="center">

# DHCP Static Leases and Options

*Chapter E — DHCP & Network Services | Topic E.01*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — lease management, DHCP server network configuration · [MTCTCE › Module 5 DHCP Client, Relay, Server](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — built-in and custom DHCP options

</div>

## 📝 Overview

C.05 gave every client a random address from the pool. This topic gives one device a fixed address through a static lease, limits a client's speed from the lease, and sends extra DHCP options.

## 🎯 Why This Matters

Printers, servers, cameras, and port-forwarding targets (Chapter I) need addresses that do not change. A static lease keeps the device on DHCP, so it still receives the right gateway and DNS, while its address stays the same. It is safer than typing a static address on the device, which the DHCP server would not know about.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | Leases and options. |
| [C.05 — LAN Bridge, IP, and DHCP Server](../../C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) | A running DHCP server. |

## 📚 Theory

### Dynamic and static leases

Dynamic leases disappear when they expire or are released; static leases stay. [[1a]] A client with a static lease always receives its address. The static address does not have to be inside the pool, and static addresses are not conflict-checked. [[1a]] Keep static addresses outside the pool, so that the server never offers the same address to another device. The default pool runs from `.10` to `.254` [[5a]], so this lab makes it smaller first.

### Lease time

The default lease time of a new server is 30 minutes. The server in the default configuration uses 10 minutes. [[5b]] Clients renew at 50% and rebind at 87.5% of the lease time. [[2]][[3]]

### Options

DHCP options (B.09) can be added beyond gateway and DNS. Where an option is defined decides which one wins: RADIUS first, then the lease, then the server, then the network entry. [[1b]] The server only sends an option the client asks for, unless the option has `force=yes`. [[1b]]

### Per-client rate limit

A static lease can carry a `rate-limit`, which limits that client's speed. [[1c]] (Chapter K covers queues in general.)

### A second DHCP server in the LAN

When someone plugs a home router into the LAN, its DHCP server answers too, and clients can get their address, gateway, and DNS from that device. [[1d]] The DHCP alert watches an interface and logs every reply from a server that is not on its list [[1e]]:

```routeros
/ip/dhcp-server/alert/add interface=bridge valid-server=00:00:5E:00:53:01 disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `interface=bridge` | The interface to watch for other DHCP servers. |

Full argument list: [`/ip/dhcp-server/alert`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/alert/#ip-dhcp-server-alert)

`valid-server` holds the MAC address of your own server. The alert only reports, it does not block. [[1d]] Do not use it on an interface where the router is a DHCP client, because the alert sends DHCPDISCOVER messages itself. [[1e]]

### How it connects

```text
E.01 fixed address ──► Chapter I port forwarding target ──► Chapter K per-device limits
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | Default configuration (or C.05) + A.03 internet |
| Client | Laptop on ether2, DHCP |
| Fixed address | `192.168.88.50` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Reset it to the [starting point](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#the-same-starting-point-on-a-chr) first. A VPCS asks for its address with the command `dhcp`. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or wlan1 (A.03)"| R["hAP lite"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>static lease 192.168.88.50"]
```

## 💻 Method A — CLI

### Step 1 — Find the laptop's lease

```routeros
/ip/dhcp-server/lease/print
```

CLI reference: [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease) · Source: [[1a]]

### Step 2 — Make it static and change the address

First shrink the pool to `.100` to `.254`. Then make the lease static, with the manual's commands and your laptop's MAC in place of the documentation MAC [[1f]]:

```routeros
/ip/pool/set default-dhcp ranges=192.168.88.100-192.168.88.254
/ip/dhcp-server/lease/make-static [find mac-address=00:00:5E:00:53:10]
/ip/dhcp-server/lease/set [find mac-address=00:00:5E:00:53:10] address=192.168.88.50
```

| Parameter | What it does here |
| --- | --- |
| `ranges=192.168.88.100-192.168.88.254` | First and last address the pool can hand out. |

Full argument list: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dhcp-server/lease/make-static`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/make-static/#ip-dhcp-server-lease-make-static) · [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease)

### Step 3 — Renew on the laptop

```powershell
ipconfig /release
ipconfig /renew
ipconfig
```

The laptop now has `192.168.88.50`.

### Step 4 — Limit the client's speed

```routeros
/ip/dhcp-server/lease/set [find address=192.168.88.50] rate-limit=10M/10M
```

CLI reference: [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease) · Source: [[1c]]

Run a speed test before and after.

> [!NOTE]
> The default FastTrack rule can bypass queues. If the limit does not apply, see Chapter K. [[4]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Lease | Static, `192.168.88.50` [[1f]] |
| Laptop address | `192.168.88.50` after renew |
| Speed | About 10 Mbps |

## 🔄 Reset Before Method B

```routeros
/ip/dhcp-server/lease/remove [find address=192.168.88.50]
/ip/pool/set default-dhcp ranges=192.168.88.10-192.168.88.254
```

| Parameter | What it does here |
| --- | --- |
| `ranges=192.168.88.10-192.168.88.254` | First and last address the pool can hand out. |

Full argument list: [`/ip/dhcp-server/lease`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/lease/#ip-dhcp-server-lease) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool)

Renew the laptop's address so it gets a dynamic lease again.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Make the lease static

**IP → DHCP Server → Leases**, select the laptop, **Make Static**.

### Step 2 — Change the address and rate limit

Open the lease: Address `192.168.88.50`, Rate Limit `10M/10M`.

### Step 3 — Renew and test

Same as Method A Step 3.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Laptop keeps the old address | Old lease not released | `ipconfig /release`, then `/renew`. |
| Two devices with one address | Static address inside the pool given to another device | Use addresses outside the pool; static addresses are not conflict-checked. [[1a]] |
| Rate limit has no effect | FastTrack bypass | See Chapter K. [[4]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Static addresses are not conflict-checked, so keep them outside any address used elsewhere.

## 🔬 Evidence from My Other Labs

Leases were checked on a CHR router with virtual PCs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 after `ip dhcp` | `192.168.10.100/24`, gateway and DNS `192.168.10.1` | [MTCNA LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-05%20DHCP%20Server%20%26%20LAN%20Client%20Management/README.md#-results) |
| Lease table on the router | Server `DHCP-LAN`, status `bound` | [MTCNA LAB-05](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-05%20DHCP%20Server%20%26%20LAN%20Client%20Management/README.md#-results) |
| Two clients behind one bridge | `192.168.10.100` and `192.168.10.99` | [MTCNA LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-07%20Bridging%20and%20ARP/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `lease/make-static` | Keep a lease permanently [[1f]] |
| `lease/set … address=` | Fixed address for that MAC [[1f]] |
| `rate-limit=` on a lease | Per-client speed limit [[1c]] |
| Option precedence | RADIUS, lease, server, network [[1b]] |

## 💡 Key Takeaways

- Use static leases, not manual addresses, for devices that need a fixed IP.
- Keep static addresses outside the dynamic pool.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A printer must always have the same address. Why is a static lease better than typing the address on the printer?</b></summary>

The printer keeps using DHCP and still receives the right gateway and DNS, and nothing changes on the device. [[1f]]

</details>

<details>
<summary><b>2. The lease time is 30 minutes. When does the client ask to renew it for the first time?</b></summary>

After 15 minutes, at 50% of the lease time. [[3]]

</details>

<details>
<summary><b>3. You set option 6 in the network entry and again on one lease. Which value does that client get?</b></summary>

The value on the lease. The order is RADIUS, lease, server, network. [[1b]]

</details>

<details>
<summary><b>4. Why does `rate-limit` fail on a dynamic lease?</b></summary>

Only static leases can have a rate limit, so make the lease static first. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[1a]] Leases · [[1b]] DHCP Options · [[1c]] Rate limiting · [[1d]] Detect a rogue DHCP server · [[1e]] Alerts · [[1f]] Give a device a fixed address
2. [RouterOS Manual — DHCP](https://manual.mikrotik.com/docs/network-management/dhcp/): [[2]] Leases and renewal
3. [RFC 2131 — Dynamic Host Configuration Protocol, §4.4.5](https://www.rfc-editor.org/rfc/rfc2131.html): [[3]] §4.4.5 Reacquisition and expiration
4. [RouterOS Manual — Simple Queue](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/): [[4]] Before you start: FastTrack
5. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[5a]] 192.168.88.10-192.168.88.254 · [[5b]] lease-time=10m

[1a]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#leases "DHCP Server › Leases"
[1b]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#dhcp-options "DHCP Server › DHCP Options"
[1c]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#rate-limiting "DHCP Server › Rate limiting"
[1d]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#detect-a-rogue-dhcp-server "DHCP Server › Detect a rogue DHCP server"
[1e]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#alerts "DHCP Server › Alerts"
[1f]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#give-a-device-a-fixed-address "DHCP Server › Give a device a fixed address"
[2]: https://manual.mikrotik.com/docs/network-management/dhcp/#leases-and-renewal "DHCP › Leases and renewal"
[3]: https://www.rfc-editor.org/rfc/rfc2131.html#section-4.4.5 "Dynamic Host Configuration Protocol, §4.4.5 › §4.4.5 Reacquisition and expiration"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/queues/simple-queue/#before-you-start-fasttrack "Simple Queue › Before you start: FastTrack"
[5a]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=192.168.88.10-192.168.88.254 "default configuration script, router mode › 192.168.88.10-192.168.88.254"
[5b]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=lease-time%3D10m "default configuration script, router mode › lease-time=10m"

---

**Previous:** [D.05 — Bonding](../../D-interface-and-bridge/05-bonding/README.md) · **Next:** [E.02 — DHCP Relay](../02-dhcp-relay/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
