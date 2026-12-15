<div align="center">

# Verify and Troubleshoot Connectivity

*Chapter C — Basic Internet Connectivity | Topic C.07*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — ping and MAC ping, traceroute, Torch, IP Scan

</div>

## 📝 Overview

The gateway from C.02–C.06 works. This topic teaches how to prove it, and how to find the fault when it does not, using three RouterOS tools: ping, traceroute, and torch. The practice part breaks the lab on purpose, one layer at a time, and finds each fault.

## 🎯 Why This Matters

"No internet" is the most common complaint in networking. A fixed order of tests turns it from guessing into a short checklist, and each test points at one layer from Chapter B.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.06 — NAT Masquerade](../06-nat-masquerade/README.md) | A complete gateway to test. |
| [B.07 — Gateway and Default Route](../../B-network-fundamentals/07-gateway-and-default-route/README.md) | TTL and unreachable messages. |

## 📚 Theory

### Ping

Ping sends ICMP echo requests and shows each reply with its sequence number, size, TTL, and time, then a summary of sent, received, loss, and round-trip times. [[1a]] The status column reports errors such as timeout, net unreachable, host unreachable, and TTL exceeded. [[1b]] Useful options: `count`, `size`, `do-not-fragment`, `src-address`, `interface`, and `arp-ping=yes` to test layer 2 reachability. [[1c]]

### Ping without IP

Many computers drop ping because their firewall is on, so a working host looks dead. A host on the same subnet must still answer ARP, and ARP ping uses that: [[1d]]

```routeros
/ping 192.168.88.20 arp-ping=yes interface=bridge count=2
```

`HOST` then shows the MAC address of the device that answered. A name such as `bridge` is required, because an ARP request belongs to one interface. [[1d]]

MAC ping goes one step further. It reaches another MikroTik that has no IP address at all, as long as both are on the same layer 2 segment: [[1e]]

```routeros
/ping 00:00:5E:00:53:01%ether1 count=2
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping)

The other router answers when its MAC ping server is on, which is the default. [[9]] The part after `%` is the interface. Without it, the request leaves through every interface, and replies can come back twice. [[1e]]

### Traceroute

Traceroute lists the routers on the path, with loss and round-trip times per hop. [[2a]] It sends probes with TTL 1, 2, 3, and so on; each router that drops a probe at TTL zero returns ICMP time exceeded. [[2b]] RouterOS uses ICMP probes by default and stops at 30 hops. [[2c]] The status column shows errors such as host or network unreachable, packet filtered, or fragmentation needed. [[2d]]

### Torch

Torch shows live traffic on one interface, grouped by addresses, protocol, and ports, with transmit and receive rates. [[3a]] It sees packets before the firewall, so traffic that the firewall drops still appears on the interface where it arrived. [[3b]]

### A test order that follows the layers

| # | Test | Layer | If it fails, look at |
| --- | --- | --- | --- |
| 1 | Laptop has `192.168.88.x` and gateway `.1` | Link + DHCP | Cable, bridge port, DHCP server (C.05) |
| 2 | Laptop pings `192.168.88.1` | Internet, local | Address, mask (B.04) |
| 3 | Router pings its WAN gateway | Internet, WAN | WAN address, link (C.02–C.04) |
| 4 | Router pings `8.8.8.8` | Routing | Default route (B.07) |
| 5 | Router pings `google.com` | DNS | Router DNS servers (B.08) |
| 6 | Laptop pings `8.8.8.8` | NAT | Masquerade and `WAN` list (C.06) |
| 7 | Laptop pings `google.com` | DNS for LAN | `allow-remote-requests`, DHCP DNS option (C.05) |

The first failing test names the broken layer.

### When every test passes but pages hang

Small pings pass, while large packets are lost: that is the sign of a link with a smaller MTU, such as PPPoE or a tunnel. [[1f]] Test the size instead of the reachability:

```routeros
/ping 8.8.8.8 size=1500 do-not-fragment count=2
/ping 8.8.8.8 size=1492 do-not-fragment count=2
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping)

Lower `size` until replies arrive. The largest size that gets replies is the path MTU. `size` counts the whole IP packet, so `size=1500` matches `ping -l 1472 -f` on Windows, which counts only the data. [[1f]]

### Find a device with IP Scan

When you do not know the address of a printer or a camera, let the router search for it: [[8a]]

```routeros
/tool/ip-scan address-range=192.168.88.0/24 duration=30s
```

| Parameter | What it does here |
| --- | --- |
| `address-range=192.168.88.0/24` | The addresses to ask, one after the other. |

Full argument list: [`/tool/ip-scan`](https://manual.mikrotik.com/docs/cli-reference/tool/ip-scan/#tool-ip-scan)

The list shows the address, the MAC address, the response time, and a name if the device has one. The router asks with ARP first, so a device that ignores ping appears too, only without a time. [[8b]]

You can also check whether an address is free before you use it: scan only this address. A device that is switched off does not answer either. [[8c]]

> [!NOTE]
> IP Scan does not exist on routers with the SMIPS architecture, and the hAP lite is one of them. [[8d]] Use it on a CHR. On the hAP lite, `/ip/arp/print` and `/ip/dhcp-server/lease/print` show the devices that the router already knows.

### How it connects

```text
Builds on   C.06 NAT Masquerade · B.07 Gateway and Default Route
This topic  C.07 Verify and Troubleshoot Connectivity
Leads to    D.01 Ethernet Interfaces and MTU · Q.04 Traffic Flow
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) or a CHR |
| Starting state | C.02 + C.05 + C.06 complete and working |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Continue with the CHR from C.06. IP Scan works only here. |
| hAP lite | ✅ Yes | Everything except IP Scan. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"WAN (C.02)"| R["hAP lite<br/>ping, traceroute, torch"]
    R ---|"bridge-lan<br/>192.168.88.0/24"| PC["Laptop"]
```

## 💻 Method A — CLI

### Step 1 — Baseline: all tests pass

Run the seven tests from the table. On the router:

```routeros
/ping 8.8.8.8 count=3
/ping google.com count=3
/tool/traceroute 8.8.8.8 count=1
```

CLI reference: [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · [`/tool/traceroute`](https://manual.mikrotik.com/docs/cli-reference/tool/traceroute/#tool-traceroute) · Source: [[1a]][[2a]]

### Step 2 — Watch traffic with torch

While the laptop pings `8.8.8.8` continuously (`ping -t 8.8.8.8`):

```routeros
/tool/torch bridge-lan
```

CLI reference: [`/tool/torch`](https://manual.mikrotik.com/docs/cli-reference/tool/torch/#tool-torch) · Source: [[3c]]

Stop with Ctrl+C. Then run it on the WAN interface and compare the source address: on the WAN side it is the router's address, because of NAT.

### Step 3 — Break DNS

```routeros
/ip/dns/set allow-remote-requests=no
```

CLI reference: [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns)

Re-run tests 5–7: 5 and 6 pass, 7 fails. Restore with `allow-remote-requests=yes`. [[4]]

### Step 4 — Break NAT

```routeros
/ip/firewall/nat/disable [find comment="Masquerade the local network"]
/ip/firewall/connection/remove [find]
```

CLI reference: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/ip/firewall/connection`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/connection/#ip-firewall-connection)

Tests 1–5 pass, 6 fails. Torch on the WAN now shows the laptop's private source address leaving the router. Re-enable the rule. [[5]][[6]]

### Step 5 — Break the default route

For a DHCP WAN:

```routeros
/ip/dhcp-client/set [find] add-default-route=no
```

| Parameter | What it does here |
| --- | --- |
| `add-default-route=no` | Keeps the client's address but does not install a default route. |

Full argument list: [`/ip/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/#ip-dhcp-client)

Test 3 passes, test 4 fails with no reply or network unreachable. Set it back to `yes`. [[7]]

### Verify (CLI)

| Fault | First failing test |
| --- | --- |
| DNS off for LAN | 7 |
| NAT disabled | 6 |
| No default route | 4 |
| All restored | None |

## 🔄 Reset Before Method B

Make sure every fault from Method A is reverted and all seven tests pass again.

## 🪟 Method B — WinBox (GUI)

### Step 1 — Ping and traceroute

**Tools → Ping**: `8.8.8.8`, then `google.com`. **Tools → Traceroute**: `8.8.8.8`.

### Step 2 — Torch

**Tools → Torch**: Interface `bridge-lan`, **Start**, while the laptop pings.

### Step 3 — Break and fix NAT

In **IP → Firewall → NAT**, disable the masquerade rule; in **Connections**, remove all. Test from the laptop, then enable the rule again.

### Verify (WinBox)

Same table as [Verify (CLI)](#verify-cli), for the faults you reproduced.

## 🔧 Troubleshooting

This topic is the troubleshooting guide for Chapter C. Real problems met while doing the labs are added here.

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Ping shows `timeout` everywhere | Link or address problem | Tests 1–3 first. [[1b]] |
| Traceroute stops at hop 1 with "packet filtered" | Firewall on the first router | Check its filter rules. [[2d]] |
| Torch shows traffic in but nothing out | Firewall drop or no route | Torch sees packets before the firewall. [[3b]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The faults are introduced one at a time; real outages can combine several of them.

## 🔬 Evidence from My Other Labs

Break-fix practice with the same tools is part of two other projects:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 to an address without a route | `Destination network unreachable` | [MTCNA LAB-03](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-03%20NAT%20%26%20Internet%20Access/README.md#-results) |
| Six faults with Netwatch, Torch, and the packet sniffer | Each fault found and repaired; see the break-fix section | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| IP Scan on the LAN of a CHR | Found the router itself and PC1, with the MAC address of PC1 | [MTCNA LAB-12](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-12%20Network%20Tools%20and%20Troubleshooting/README.md) |
| Five fault scenarios in a multi-site office | Documented with symptom, test, and fix | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Tool | Shows |
| --- | --- |
| `/ping x count=3` | Reachability, loss, RTT, error status [[1a]] |
| `/tool/traceroute x` | Each hop on the path [[2a]] |
| `/tool/torch iface` | Live flows on one interface [[3c]] |
| Seven tests | Local, gateway, route, DNS, NAT, LAN DNS |

## 💡 Key Takeaways

- Test in layer order; the first failure names the fault.
- Router online but LAN offline points to NAT or LAN DNS.
- Torch shows traffic even when the firewall drops it.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Tests 1 to 4 pass and test 5 fails. Which layer is broken?</b></summary>

DNS on the router: it reaches IP addresses but cannot resolve names.

</details>

<details>
<summary><b>2. Torch shows packets arriving on the LAN, but nothing leaves on the WAN. What are the two likely causes?</b></summary>

A firewall drop or a missing route. Torch counts packets before the firewall, so dropped traffic still appears. [[3b]]

</details>

<details>
<summary><b>3. Traceroute shows only timeouts after the first hop. Where do you look?</b></summary>

At the last hop that answered: its route to the destination, its next link, and the route back to you. [[2e]]

</details>

<details>
<summary><b>4. Why does the ping reply from the internet have a lower TTL than the reply from the router?</b></summary>

Every router on the path lowers the TTL. [[2b]] A reply from the neighbour has not passed any router.

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Ping](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/): [[1a]] Check that a host is reachable · [[1b]] Read the status column · [[1c]] Ping from a specific address, interface or VRF · [[1d]] Find a host that does not answer ping · [[1e]] Ping a MAC address · [[1f]] Find the path MTU
2. [RouterOS Manual — Traceroute](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/): [[2a]] Trace the path to a host · [[2b]] top of the page · [[2c]] Probes · [[2d]] A router rejects the traffic · [[2e]] Hops stop answering
3. [RouterOS Manual — Torch](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/torch/): [[3a]] top of the page · [[3b]] See traffic that the firewall drops · [[3c]] See what passes an interface
4. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[4]] Use the router as the DNS server for your network
5. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[5]] Masquerade
6. [RouterOS Manual — Connection tracking](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/): [[6]] Remove connections
7. [RouterOS Manual — DHCP Client](https://manual.mikrotik.com/docs/network-management/dhcp/client/): [[7]] Routes from the lease
8. [RouterOS Manual — IP Scan](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ip-scan/): [[8a]] Find the devices on your LAN · [[8b]] Technical details · [[8c]] Check that an address is free · [[8d]] top of the page
9. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/): [[9]] MAC ping

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#check-that-a-host-is-reachable "Ping › Check that a host is reachable"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#read-the-status-column "Ping › Read the status column"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#ping-from-a-specific-address-interface-or-vrf "Ping › Ping from a specific address, interface or VRF"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#find-a-host-that-does-not-answer-ping "Ping › Find a host that does not answer ping"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#ping-a-mac-address "Ping › Ping a MAC address"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ping/#find-the-path-mtu "Ping › Find the path MTU"
[2a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/#trace-the-path-to-a-host "Traceroute › Trace the path to a host"
[2b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/ "Traceroute › top of the page"
[2c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/#probes "Traceroute › Probes"
[2d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/#a-router-rejects-the-traffic "Traceroute › A router rejects the traffic"
[2e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/traceroute/#hops-stop-answering "Traceroute › Hops stop answering"
[3a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/torch/ "Torch › top of the page"
[3b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/torch/#see-traffic-that-the-firewall-drops "Torch › See traffic that the firewall drops"
[3c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/torch/#see-what-passes-an-interface "Torch › See what passes an interface"
[4]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#masquerade "NAT › Masquerade"
[6]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/connection-tracking/#remove-connections "Connection tracking › Remove connections"
[7]: https://manual.mikrotik.com/docs/network-management/dhcp/client/#routes-from-the-lease "DHCP Client › Routes from the lease"
[8a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ip-scan/#find-the-devices-on-your-lan "IP Scan › Find the devices on your LAN"
[8b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ip-scan/#technical-details "IP Scan › Technical details"
[8c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ip-scan/#check-that-an-address-is-free "IP Scan › Check that an address is free"
[8d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/ip-scan/ "IP Scan › top of the page"
[9]: https://manual.mikrotik.com/docs/management-tools/mac-server/#mac-ping "MAC server › MAC ping"

---

**Previous:** [C.06 — NAT Masquerade](../06-nat-masquerade/README.md) · **Next:** [D.01 — Ethernet Interfaces and MTU](../../D-interface-and-bridge/01-ethernet-interfaces-and-mtu/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
