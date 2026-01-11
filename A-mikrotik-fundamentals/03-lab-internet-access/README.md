<div align="center">

# Lab Internet Access

*Chapter A — MikroTik Fundamentals | Topic A.03*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory%20%2B%20Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Option 1 — Wired](#-option-1--wired-uplink-on-ether1) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

</div>

## 📝 Overview

When a laptop is connected to the MikroTik by cable, it may stop using its own Wi-Fi, so the reader loses access to this guide. This topic gives the lab router an internet connection, so the laptop can browse through the MikroTik while you practise every later topic.

There are two ways to do it, depending on what you have at home:

| Option | Uplink | Configuration needed |
| --- | --- | --- |
| [Option 1 — Wired](#-option-1--wired-uplink-on-ether1) | Cable from the home router or ISP modem to **ether1** | None (default configuration) |
| Option 2 — Wireless | MikroTik **wlan1** connects as a Wi-Fi client to home Wi-Fi or a phone hotspot | Yes |

Most learners do not have a free cable from their ISP modem, so **Option 2 is the main lab method** in this guide.

> [!TIP]
> While you are configuring this topic, the laptop may not have internet yet. Open this page on your phone, or save it before connecting the cable.

## 🎯 Why This Matters

Every later topic needs a working lab with internet access, so that we can test results such as "the LAN can reach the internet" and so the reader can keep the guide open. This topic is also the first time we change the router's configuration, using ideas that Chapter C explains in depth: WAN and LAN, DHCP client, and NAT.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.02 — Connecting to RouterOS Using WinBox](../02-connecting-to-routeros-using-winbox/README.md) | You must be able to log in by CLI and WinBox. |

## 📚 Theory

### WAN and LAN on the default configuration

On devices with a default configuration, the first Ethernet port (ether1) is the WAN port. It has a DHCP client, is protected by the IP firewall, and NAT is enabled. The other Ethernet ports and the wireless interfaces are in the LAN bridge, which has the address `192.168.88.1/24`, a DHCP server, and DNS. [2]

In other words, the default configuration already turns the router into an internet gateway, **as long as the internet arrives on ether1**. Option 1 uses exactly that. Option 2 moves the WAN role to the wireless interface.

### Which wireless driver the hAP lite uses

The hAP lite (RB941-2nD) has an SMIPS CPU and a 2.4 GHz 802.11b/g/n radio. [5] MIPS-based devices only support the legacy `wireless` driver, configured in the `/interface/wireless` menu. [3] That is why this topic uses `/interface/wireless`, not the newer `/interface/wifi` shown in some official examples.

### Station mode

The `mode` setting decides what the wireless interface does. `station` is the basic client mode: it finds and connects to an acceptable access point. [4] This is the same thing a phone or laptop does when it joins a Wi-Fi network.

The manual lists separate modes, `station-pseudobridge` and `station-bridge`, for when a station interface must be bridged. [4] We do not want that here: wlan1 becomes the WAN side, so we take it **out** of the LAN bridge and give it its own IP address by DHCP.

### Security profiles

The Wi-Fi password is not set on the interface itself but in a **security profile**. For WPA2 networks, the profile uses `mode=dynamic-keys`, `authentication-types=wpa2-psk`, and the network password in `wpa2-pre-shared-key`. [4][1] The interface then refers to the profile by name.

### DHCP client

A DHCP client asks the upstream network for an IP address. Its status shows progress: `searching...`, `requesting...`, and `bound` when it has a lease. [7] By default it also adds a default route through the received gateway (`add-default-route=yes`) and uses the received DNS servers (`use-peer-dns=yes`). [7][6]

### NAT

The laptop has a private address in `192.168.88.0/24`. The default configuration enables NAT on the WAN side so that LAN devices can reach the internet. [2] The official setup guide does this with a `masquerade` rule in the `srcnat` chain on the WAN interface, or on an interface list named `WAN`. [1] When wlan1 becomes the WAN, the NAT rule must also apply to wlan1.

### How it connects

```text
Option 2 traffic path

Laptop ── ether2 ─[ LAN bridge 192.168.88.1 ]─ hAP lite ─[ wlan1: DHCP client, NAT ]─ ))) Home Wi-Fi / phone hotspot ── Internet
            (DHCP server gives the laptop                     (upstream gives the MikroTik
             192.168.88.x)                                     its own address)
```

Chapter B explains the theory (IP addressing, gateway, DHCP, NAT), and Chapter C builds the same gateway from an empty configuration.

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Uplink (Option 2) | Home Wi-Fi or phone hotspot, 2.4 GHz |
| Laptop | Connected to **ether2** |
| Starting state | Factory default configuration ([reset steps](../02-connecting-to-routeros-using-winbox/README.md#starting-state-reset-to-defaults)) |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"Option 1: ether1 cable<br/>Option 2: wlan1 station, 2.4 GHz"| R["hAP lite<br/>default configuration"]
    R ---|"ether2<br/>192.168.88.0/24"| PC["Laptop<br/>WinBox"]
```

> [!IMPORTANT]
> The upstream network must **not** use `192.168.88.0/24`, the same subnet as the MikroTik LAN. Check the address your phone or laptop gets from it before you start. Chapter B explains why two networks on a router cannot share a subnet.

> [!IMPORTANT]
> The hAP lite radio is 2.4 GHz only. [5] A phone hotspot set to 5 GHz will not appear in the scan.

---

## 🔌 Option 1 — Wired uplink on ether1

Use this if you can run a cable from your home router or ISP modem.

1. Reset the router to the default configuration.
2. Connect the home router's LAN port to **ether1**, and the laptop to **ether2**. The official guide uses ether1 for the ISP connection. [1]
3. Wait for the DHCP client on ether1 to reach `bound`:

```routeros
/ip/dhcp-client/print
```

4. Test from the laptop:

```powershell
ping 8.8.8.8
```

No other configuration is needed because the default configuration already has a DHCP client, NAT, and firewall on ether1. [2]

---

## 📖 References

1. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration)
2. [RouterOS Manual — Default configurations](https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/)
3. [RouterOS Manual — Wireless](https://manual.mikrotik.com/docs/wireless/)
4. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/)
5. [MikroTik — hAP lite (RB941-2nD)](https://mikrotik.com/product/RB941-2nD)
6. [RouterOS Manual — DHCP Client](https://manual.mikrotik.com/docs/network-management/dhcp/client/)
7. [RouterOS CLI Reference — ip/dhcp-client](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-client/)
8. [RouterOS CLI Reference — interface/bridge/port](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/)
9. [RouterOS CLI Reference — ip/firewall/nat](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/)
10. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/)
11. [RouterOS Manual — RouterOS configuration reset](https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/)
12. [RouterOS Manual — Default configurations, AP Router configuration preview (RouterMode.txt)](https://manual.mikrotik.com/assets/167706790_RouterMode.txt)

---

**Previous:** [A.02 — Connecting to RouterOS Using WinBox](../02-connecting-to-routeros-using-winbox/README.md) · **Next:** [A.04 — RouterOS CLI Basics](../04-routeros-cli-basics/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
