<div align="center">

# Introduction to MikroTik

*Chapter A — MikroTik Fundamentals | Topic A.01*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [Quick Recap](#-quick-recap) · [Key Takeaways](#-key-takeaways) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) — MikroTik, RouterOS, SwitchOS, hardware categories · [MTCNA › Module 1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — license levels, sources of information

</div>

## 📝 Overview

Before learning how to configure a MikroTik router, it helps to understand what MikroTik is, what RouterOS does, and how we interact with it. These names often appear together, but they refer to different things.

This lesson separates the names, so that the lessons with commands are easier to follow.

| What you will learn | Why it matters |
| --- | --- |
| MikroTik, RouterOS, and RouterBOARD | Understand the difference between the company, software, and hardware. |
| Cloud Hosted Router (CHR) | Understand how RouterOS can be used in a virtual lab. |
| Management tools | Know how to access a router and why closing a management application does not stop the router. |

## 🎯 Why This Matters

Every later lesson uses the names MikroTik, RouterOS, RouterBOARD, CHR, and WinBox. Mixing them up leads to wrong assumptions, for example that closing WinBox stops the router, or that every feature works the same on a hAP lite and on a virtual CHR.

## 📋 Prerequisites

None. This is the first lesson of the guide.

## 📚 Theory

### 1. What is MikroTik?

MikroTik is a company that develops networking hardware and the RouterOS software that runs on it. According to its company page, product development takes place in the EU. [[1]]

The company, SIA Mikrotīkls, is based in Riga, Latvia. [[9]]

The name MikroTik is often used to refer to a router, but the company also develops switches, wireless devices, and the operating system used to manage network functions.

### 2. RouterOS and RouterBOARD

RouterOS is MikroTik's stand-alone operating system, based on the Linux kernel, and it powers MikroTik hardware devices. Its features include routing, firewall, bandwidth management, wireless access point, hotspot gateway, and VPN server functions. [[2]]

RouterOS is not MikroTik's only operating system. SwitchOS (SwOS) is a lightweight system built only for managing MikroTik switches, where it forwards Ethernet frames at layer 2. [[8]] Everything in this guide is about RouterOS.

RouterBOARD is the name of MikroTik's hardware line; it is not another name for the operating system. The RouterOS manual describes RouterBOARD devices as hardware with their own firmware, RouterBOOT, read from the `/system/routerboard` menu. [[10]] MikroTik product codes use RB as the short version of RouterBOARD. [[11]]

| Component | What it means |
| --- | --- |
| MikroTik | The company that develops networking products. |
| RouterBOARD | MikroTik network hardware. |
| RouterOS | The operating system that runs network services and processes traffic. |
| WinBox | A graphical application used to manage RouterOS. |

For comparison, a computer runs an operating system and applications allow us to interact with it. Similarly, a MikroTik router runs RouterOS, while WinBox provides a graphical way to configure it.

### 3. What is Cloud Hosted Router (CHR)?

Cloud Hosted Router (CHR) is a virtualized edition of RouterOS designed to run on x86_64 virtual environments. [[3]] It lets you practise RouterOS without a physical router.

The labs of this guide use both, a physical hAP lite and virtual routers:

| Physical lab | Virtual lab |
| --- | --- |
| MikroTik hAP lite (RB941-2nD) | MikroTik CHR |
| Physical Ethernet ports and built-in Wi-Fi radio | Virtual network interfaces; no built-in physical Wi-Fi radio |
| Resources limited by the device hardware | Resources depend on VM allocation and platform limits |
| Useful for hands-on cabling and wireless exercises | Useful for multi-router topologies in GNS3 |

Both environments run the same routing and firewall features, with limits that are worth knowing before a lab:

- A CHR with the free license sends at most 1 Mbit/s per interface; received traffic is not limited. [[12]] Speed tests on a free CHR therefore measure the license, not the network.
- The hAP lite has an SMIPS processor. [[4a]] On SMIPS, RouterOS has no BGP, MPLS, 802.1X (dot1x), User Manager, or ZeroTier, and HotSpot is a separate package. [[13a]]
- `architecture-name` in `/system/resource/print` shows which architecture a router has. [[13b]]

### 4. Management tools

RouterOS can be managed in several ways. [[5]]

| Tool | How it is used |
| --- | --- |
| WinBox | Graphical application for administering RouterOS. WinBox v4 runs natively on Windows, Linux, and macOS. [[7]] |
| WebFig | Browser-based management interface. |
| Console (CLI) | Text-based access over serial, Telnet, SSH, or the WinBox terminal. [[5]] |

SSH and WebFig require the relevant service to be enabled and reachable, along with valid authentication. Management services should not be exposed directly to the public internet. [[6]]

#### Does closing WinBox stop the router?

No. WinBox is a management application that runs on your computer; RouterOS runs on the router itself.

For example, if you configure a DHCP server on a hAP lite and then close WinBox, another laptop connected to the correct LAN can still receive an IP address, provided the DHCP service is working. Closing the management application does not stop that service.

Receiving an IP address is not the same as having internet access. Internet connectivity also depends on the upstream connection, routing, firewall policy, and, where needed, NAT and DNS.

### 5. License levels

Every RouterOS installation has a license, and `/system/license/print` shows its level. MikroTik hardware comes with a numbered level; the hAP lite has level 4. [[4a]]

| License | Where it is used | What it allows |
| --- | --- | --- |
| Level 3 | Wireless client (CPE) devices | Station use only: no access point mode on the older wireless package. [[14]] |
| Level 4 | hAP lite and other access points | Access point mode, up to 200 PPPoE tunnels and 200 active HotSpot users. [[14]] |
| CHR free | Virtual machines | All features, 1 Mbit/s sent per interface. [[12]] |
| CHR P1, P10, P-Unlimited | Virtual machines | 1 Gbit/s, 10 Gbit/s, or no limit. [[12]] |

### How it connects

```text
Builds on   nothing earlier
This topic  A.01 Introduction to MikroTik
Leads to    A.02 Connecting to RouterOS Using WinBox
```

## 🧪 Lab Environment

| Physical environment | Virtual environment |
| --- | --- |
| MikroTik hAP lite (RB941-2nD) | GNS3 and MikroTik CHR |
| Ethernet connection and WinBox | VirtualBox and virtual network interfaces |

This lesson is theory only, so there is nothing to configure. The header of every lab lesson says whether the lab was run, and on which version.

## 🔬 Evidence from My Other Labs

I checked these points on my own hAP lite and CHR routers:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| License level of the hAP lite | `nlevel: 4` | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| Hardware resources of the hAP lite | 650 MHz CPU, 32 MiB RAM, 16 MiB storage | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |
| WebFig, Quick Set, and the mobile app | All three connected to the same router | [MTCNA LAB-14](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-14%20Device%20Management%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Term | Meaning |
| --- | --- |
| MikroTik | The company. |
| RouterOS | The operating system on MikroTik devices. |
| RouterBOARD | MikroTik hardware. |
| CHR | RouterOS for virtual machines (x86_64). |
| WinBox / WebFig / Console | Ways to manage RouterOS, not RouterOS itself. |

## 💡 Key Takeaways

- MikroTik is the company; RouterOS is the network operating system.
- RouterBOARD is the hardware platform, while CHR is a virtual edition of RouterOS.
- WinBox, WebFig, and SSH provide ways to manage RouterOS; they are not the operating system itself.
- Closing a management application does not stop normal router operation.
- Physical and virtual labs are both useful, but their capabilities are not always identical.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. What is the difference between RouterOS and RouterBOARD?</b></summary>

RouterOS is the operating system. [[2]] RouterBOARD is MikroTik's hardware line, with its own firmware, RouterBOOT. [[10]]

</details>

<details>
<summary><b>2. You close WinBox after configuring a DHCP server. Does the server stop?</b></summary>

No. WinBox is only an application that administers the router [[7]]; the DHCP server runs in RouterOS on the router itself.

</details>

<details>
<summary><b>3. A download test through a free CHR never passes 1 Mbit/s. Is the lab broken?</b></summary>

No. The free license limits the traffic each interface sends to 1 Mbit/s. [[12]]

</details>

<details>
<summary><b>4. Why can a BGP lab not run on a hAP lite?</b></summary>

The hAP lite is an SMIPS device, and RouterOS does not support BGP on SMIPS. [[13a]] Use a CHR instead.

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [MikroTik — Company](https://mikrotik.com/aboutus/company)
2. [MikroTik — RouterOS](https://mikrotik.com/software)
3. [RouterOS Manual — CHR Installation](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/)
4. [MikroTik — hAP lite](https://mikrotik.com/product/RB941-2nD): [[4a]] Specification
5. [RouterOS Manual — Management Tools](https://manual.mikrotik.com/docs/management-tools/)
6. [RouterOS Manual — Securing Your Router](https://manual.mikrotik.com/docs/getting-started/securing-your-router/): [[6]] Securing access to the device
7. [RouterOS Manual — WinBox](https://manual.mikrotik.com/docs/management-tools/winbox/): [[7]] Summary
8. [RouterOS Manual — Introduction to SwitchOS (SwOS)](https://manual.mikrotik.com/docs/bridging-and-switching/swos/)
9. [MikroTik — About us, contact addresses](https://mikrotik.com/aboutus)
10. [RouterOS Manual — RouterBOARD](https://manual.mikrotik.com/docs/hardware/routerboard/)
11. [RouterOS Manual — Product Naming, "RouterBOARD (short version RB)"](https://manual.mikrotik.com/docs/hardware/product-naming/): [[11]] RouterBOARD naming
12. [RouterOS Manual — CHR: Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/): [[12]] CHR License Levels
13. [RouterOS Manual — Feature Support Based on Architecture](https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/): [[13a]] Feature Support by Architecture · [[13b]] Find the architecture of a router
14. [RouterOS Manual — MikroTik Hardware Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/mikrotik-hardware/): [[14]] RouterOS License Key Levels

[1]: https://mikrotik.com/aboutus/company "Company › top of the page"
[2]: https://mikrotik.com/software "RouterOS › top of the page"
[3]: https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/ "CHR Installation › top of the page"
[4a]: https://mikrotik.com/product/RB941-2nD#:~:text=QCA9533 "hAP lite › Specification"
[5]: https://manual.mikrotik.com/docs/management-tools/ "Management Tools › top of the page"
[6]: https://manual.mikrotik.com/docs/getting-started/securing-your-router/#securing-access-to-the-device "Securing Your Router › Securing access to the device"
[7]: https://manual.mikrotik.com/docs/management-tools/winbox/#summary "WinBox › Summary"
[8]: https://manual.mikrotik.com/docs/bridging-and-switching/swos/ "Introduction to SwitchOS (SwOS) › top of the page"
[9]: https://mikrotik.com/aboutus "About us, contact addresses › top of the page"
[10]: https://manual.mikrotik.com/docs/hardware/routerboard/ "RouterBOARD › top of the page"
[11]: https://manual.mikrotik.com/docs/hardware/product-naming/#routerboard-naming "Product Naming, 'RouterBOARD (short version RB)' › RouterBOARD naming"
[12]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels "CHR: Licensing › CHR License Levels"
[13a]: https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/#feature-support-by-architecture "Feature Support Based on Architecture › Feature Support by Architecture"
[13b]: https://manual.mikrotik.com/docs/getting-started/software-specifications/feature-support-based-on-architecture/#find-the-architecture-of-a-router "Feature Support Based on Architecture › Find the architecture of a router"
[14]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/mikrotik-hardware/#routeros-license-key-levels "MikroTik Hardware Licensing › RouterOS License Key Levels"

---

**Previous:** Start of the guide · **Next:** [A.02 — Connecting to RouterOS Using WinBox](../02-connecting-to-routeros-using-winbox/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
