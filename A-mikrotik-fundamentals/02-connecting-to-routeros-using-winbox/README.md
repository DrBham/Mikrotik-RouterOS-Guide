<div align="center">

# Connecting to RouterOS Using WinBox

*Chapter A — MikroTik Fundamentals | Topic A.02*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

Before a router can be configured, we need a way to reach it. This topic connects a laptop to a MikroTik hAP lite, logs in to the RouterOS command line over SSH, and then logs in again with WinBox.

After this topic you can:

- Connect a computer to the correct router port.
- Log in to the RouterOS CLI over SSH and run read-only commands.
- Find the router in WinBox and log in by MAC address or IP address.

## 🎯 Why This Matters

Every later topic starts with "log in to the router". If we cannot log in, we cannot configure anything. Knowing two ways in (MAC and IP) also matters for recovery: MikroTik documents MAC access for the first setup of a new router and for recovering a router whose IP settings are wrong or missing. [3]

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.01 — Introduction to MikroTik](../01-introduction-to-mikrotik/README.md) | Explains what RouterOS, WinBox, and the CLI are. |

## 📚 Theory

### Which port to use

The official First Time Configuration guide says to connect the computer to any Ethernet port **except ether1**, and to connect the ISP cable to ether1. After powering on, wait about one minute for the router to boot. [1]

On devices with a default configuration, ether1 is the WAN port with a DHCP client and firewall, while the other Ethernet ports are in the LAN bridge with the address `192.168.88.1/24`. [5] Plugging the laptop into ether1 would put it on the WAN side.

### Two ways WinBox can connect

| | IP connection | MAC connection |
| --- | --- | --- |
| How it works | WinBox connects to the router's `winbox` service on **TCP port 8291**. [2] | MAC WinBox works at layer 2 using the router's MAC address, carried as UDP port 20561 inside Ethernet frames. [3] |
| Needs an IP address on the router? | Yes | No |
| Reliability | Preferred | "A MAC session uses network broadcasts and is not 100% reliable." [2] |
| Typical use | Normal daily management | First setup, or recovery when IP settings are wrong or missing. [3] |

The WinBox manual recommends using an IP address whenever possible. [2] The First Time Configuration guide recommends the MAC address when the IP address is unreachable or shows `0.0.0.0`. [1]

### How WinBox finds the router

The WinBox **Neighbors** tab lists routers on the same layer 2 network; selecting one connects to it. [2] This only works when the laptop and router share the same Ethernet segment, which is why the cable must go to a LAN port.

### Default login

Username `admin`. The password is empty, or it is the password printed on the device label, if the device has one. [1]

### The RouterOS CLI

The CLI prompt shows the user, router identity, and current menu path, for example `[admin@MikroTik] >`. Commands are organised in a hierarchy such as `/ip/route/print`; `/` goes to the top level and `..` goes up one level. Pressing **Tab** completes a word and pressing it twice lists the options. **F1** shows help. [4]

**Safe mode** (Ctrl+X or F4) undoes changes made in that session if the session ends abnormally. [4] It is a useful habit before changing anything over a remote connection.

### How it connects

```text
A.01 What RouterOS is ──► A.02 How to log in ──► A.03 Lab internet access ──► A.04 CLI basics
                               │
                               └── MAC access is the recovery path when IP settings break (used again in A.05 reset)
```

## 📖 References

1. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration)
2. [RouterOS Manual — WinBox](https://manual.mikrotik.com/docs/management-tools/winbox/)
3. [RouterOS Manual — MAC server](https://manual.mikrotik.com/docs/management-tools/mac-server/)
4. [RouterOS Manual — Console](https://manual.mikrotik.com/docs/management-tools/console/)
5. [RouterOS Manual — Default configurations](https://manual.mikrotik.com/docs/getting-started/configuration-management/default-configurations/)
6. [RouterOS Manual — SSH](https://manual.mikrotik.com/docs/management-tools/ssh/)
7. [RouterOS Manual — RouterOS configuration reset](https://manual.mikrotik.com/docs/getting-started/configuration-management/routeros-configuration-reset/)

---

**Previous:** [A.01 — Introduction to MikroTik](../01-introduction-to-mikrotik/README.md) · **Next:** [A.03 — Lab Internet Access](../03-lab-internet-access/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
