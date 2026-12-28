<div align="center">

# RouterOS Field Manual

**Step-by-step MikroTik RouterOS lessons, from the first login to VPN and dynamic routing. Every lab is shown twice: in the CLI and in WinBox.**

![RouterOS](https://img.shields.io/badge/MikroTik-RouterOS%20v7-293239?style=flat-square&logo=mikrotik&logoColor=white)
![Lessons](https://img.shields.io/badge/Lessons-90-2563EB?style=flat-square)
![Measured values](https://img.shields.io/badge/Measured%20values-203-0D9488?style=flat-square)
![License](https://img.shields.io/badge/License-CC%20BY%204.0-64748B?style=flat-square)

[Start here](#-start-here) · [Lab](#-lab-environment) · [Lessons](#-lessons) · [Lesson index](ROADMAP.md) · [Certification map](CERTIFICATION-MAP.md) · [Sources](#-sources-and-evidence)

</div>

| In the CLI | The same in WinBox |
| :---: | :---: |
| <img src="A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/images/cli/03-read-router-info.png" alt="Terminal output of system resource print, system identity print and ip address print on a hAP lite" width="380"> | <img src="A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/images/gui/05-system-resources.png" alt="WinBox Resources window of the same hAP lite" width="380"> |

*The same hAP lite, read in two ways. Both pictures are from lesson [A.02](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md).*

## 📝 Overview

A router decides where the traffic of a network goes. MikroTik routers do this with an operating system called RouterOS, which can do far more than a home router and asks for more knowledge in return.

This guide teaches RouterOS one topic at a time. Each lesson explains the idea first, with a link to the exact place in the official manual or the internet standard (RFC) where it comes from. Then you build it twice, first with commands and then with the mouse, and check the result against a table.

It is written for networking students, candidates for the MTCNA certificate, IT support staff, and junior network engineers. If you already know the topic, go straight to the **Quick Recap** table near the end of a lesson.

## 🚀 Start here

**What you need**

| Item | What it is for |
| --- | --- |
| A MikroTik router with RouterOS v7, **or** a virtual one | Every lab. One physical router is enough, and most labs need none. See [Lab environment](#-lab-environment). |
| A computer with [WinBox](https://mikrotik.com/download/winbox) | Management. The commands for the computer are written for PowerShell on Windows. |
| [Wireshark](https://www.wireshark.org/) | The lessons that capture packets: [D.04](D-interface-and-bridge/04-port-mirroring-with-the-switch-chip/README.md), [Q.01](Q-network-monitoring-and-troubleshooting/01-logs-and-remote-syslog/README.md), [Q.03](Q-network-monitoring-and-troubleshooting/03-snmp-monitoring/README.md), [Q.04](Q-network-monitoring-and-troubleshooting/04-traffic-flow/README.md), [Q.05](Q-network-monitoring-and-troubleshooting/05-packet-sniffer-and-wireshark/README.md) |

**First steps**

1. Read [A.01 Introduction to MikroTik](A-mikrotik-fundamentals/01-introduction-to-mikrotik/README.md).
2. Get a router: take a real one, or build a virtual one with the [virtual lab](A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#a-virtual-lab-with-the-same-ports) section of A.05.
3. Log in with [A.02 Connecting to RouterOS Using WinBox](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md). You are done when you see a prompt such as `[admin@MikroTik] >` and the router appears in the Neighbors list of WinBox.
4. Give the router internet access with [A.03 Lab Internet Access](A-mikrotik-fundamentals/03-lab-internet-access/README.md). You are done when `ping google.com` on your computer gets replies through the router.

After that, finish chapters A, B, and C in order. From chapter D on, choose what you need: every lesson lists its prerequisites, and the [lesson index](ROADMAP.md#choose-by-goal) suggests a path for common goals.

**How to follow a lesson**

1. Read **Theory** and **Why This Matters**.
2. Do **Method A — CLI** and compare with the **Verify (CLI)** table.
3. Reset the router as described in **Reset Before Method B**. If you skip this, the second method creates every entry twice.
4. Do **Method B — WinBox** and compare with **Verify (WinBox)**.
5. If a check fails, look at **Troubleshooting**. At the end, answer the questions in **Check Yourself**.

> [!WARNING]
> Several lessons reset the router or change its firewall. Use a lab router, not the one that your home or office depends on, and make a backup first ([A.07](A-mikrotik-fundamentals/07-backup-export-and-restore/README.md)).

## 🧪 Lab Environment

```mermaid
flowchart LR
    NET((Internet)) --- UP["Home router or<br/>phone hotspot"]
    UP --- HAP["hAP lite<br/>one physical router"]
    HAP -- "192.168.88.0/24" --- PC["Computer<br/>WinBox, SSH, Wireshark"]
    PC -. "VirtualBox or GNS3" .- CHR["CHR<br/>one or more virtual routers"]
```

The labs use two kinds of routers, and each lesson has a table, **Where to run it**, that says which one works and what to change:

| Router | Use it for | Good to know |
| --- | --- | --- |
| **CHR** (Cloud Hosted Router), RouterOS as a virtual machine | Almost everything, and every lab with two or more routers | Free. The free license sends at most 1 Mbit/s on each interface. [License levels](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels) |
| **hAP lite** (RB941-2nD), a small physical router | Wi-Fi, the reset button, the switch chip, and other things that need hardware | 32 MB of RAM and 2.4 GHz Wi-Fi only. [Specifications](https://manual.mikrotik.com/hardware/hap-lite#specifications) |

No lab needs two physical routers. The file [`chr-start.rsc`](A-mikrotik-fundamentals/05-default-configuration-and-reset/chr-start.rsc) gives a CHR the same starting point as a hAP lite, so the same steps work on both. [A.05](A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md) explains how to use it.

If you have never built a virtual lab, MikroTik describes the [installation of a CHR](https://manual.mikrotik.com/docs/getting-started/installation-and-upgrade/install/chr-installation/), and I wrote down my own setup with [GNS3 and VirtualBox](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-00%20GNS3%20and%20VirtualBox%20Setup/README.md).

## 🧭 Lessons

90 lessons in 17 chapters. 18 explain theory only, 72 have a lab. The last two columns count the labs that run on each router, fully or in part.

| Chapter | Lessons | You learn to | CHR | hAP lite |
| :--- | :---: | :--- | :---: | :---: |
| [A — MikroTik Fundamentals](ROADMAP.md#a--mikrotik-fundamentals) | 8 | Log in, use the command line, secure, back up, reset, and upgrade a router | 7 of 7 | 7 of 7 |
| [B — Network Fundamentals & IP Addressing](ROADMAP.md#b--network-fundamentals--ip-addressing) | 11 | Understand addresses, subnets, gateways, ARP, DNS, DHCP, and NAT | 1 of 1 | 1 of 1 |
| [C — Basic Internet Connectivity](ROADMAP.md#c--basic-internet-connectivity) | 7 | Turn an empty router into an internet gateway, step by step | 6 of 6 | 6 of 6 |
| [D — Interface & Bridge](ROADMAP.md#d--interface--bridge) | 5 | Work with ports, MTU, bridges, spanning tree, port mirroring, and bonding | 4 of 5 | 5 of 5 |
| [E — DHCP & Network Services](ROADMAP.md#e--dhcp--network-services) | 8 | Give fixed addresses, relay DHCP, run DNS, keep the time, and automate tasks | 6 of 8 | 7 of 8 |
| [F — Wireless Networking](ROADMAP.md#f--wireless-networking) | 5 | Build an access point, secure it, and add a guest network | 1 of 5 | 5 of 5 |
| [G — Routing Fundamentals](ROADMAP.md#g--routing-fundamentals) | 2 | Send traffic to other networks, also by source | 2 of 2 | 1 of 2 |
| [H — Firewall & Network Security](ROADMAP.md#h--firewall--network-security) | 5 | Read the packet flow and write rules that protect the router and the LAN | 4 of 4 | 4 of 4 |
| [I — Network Address Translation (NAT)](ROADMAP.md#i--network-address-translation-nat) | 3 | Open a service to the internet and fix the problems that follow | 3 of 3 | 3 of 3 |
| [J — VLAN & Network Segmentation](ROADMAP.md#j--vlan--network-segmentation) | 4 | Split one network into several and decide who may talk to whom | 3 of 3 | 3 of 3 |
| [K — Bandwidth Management & QoS](ROADMAP.md#k--bandwidth-management--qos) | 5 | Set limits, share a line fairly, and put voice first | 4 of 4 | 4 of 4 |
| [L — PPP & HotSpot](ROADMAP.md#l--ppp--hotspot) | 3 | Give users their own login, over PPPoE or on a portal page | 3 of 3 | 3 of 3 |
| [M — VPN & Network Tunneling](ROADMAP.md#m--vpn--network-tunneling) | 6 | Connect sites and phones over the internet with an encrypted tunnel | 5 of 5 | 5 of 5 |
| [N — Load Balancing & High Availability](ROADMAP.md#n--load-balancing--high-availability) | 4 | Keep the internet running when a line or a router fails | 4 of 4 | 3 of 4 |
| [O — Dynamic Routing](ROADMAP.md#o--dynamic-routing) | 4 | Let routers learn routes from each other with OSPF and BGP | 3 of 3 | 0 of 3 |
| [P — IPv6 Networking](ROADMAP.md#p--ipv6-networking) | 4 | Address, configure, and protect an IPv6 network | 3 of 3 | 3 of 3 |
| [Q — Network Monitoring & Troubleshooting](ROADMAP.md#q--network-monitoring--troubleshooting) | 6 | Read logs, graphs, flows, and packets, and measure speed | 6 of 6 | 6 of 6 |

Chapters A, B, and C are for beginners. Most lessons after that are intermediate, and chapter O is the most advanced. The [lesson index](ROADMAP.md) lists every lesson with its level and type, and the router it runs on.

**Preparing for a certificate?** The [certification map](CERTIFICATION-MAP.md) connects the outlines of all ten MikroTik certifications to the lessons, MTCNA topic by topic, and names what is missing.

## 📐 Lesson format

Every lesson is one `README.md` with the same sections in the same order:

| Section | Content |
| --- | --- |
| Header | Level, type, what was tested, and the certification topics it belongs to |
| Overview, Why This Matters, Prerequisites | What you will do and why |
| Theory | The idea, with a source for each statement and a map of how it connects to other lessons |
| Lab Environment | Starting state, topology, and which router can run the lab |
| Method A — CLI | Commands, the meaning of each parameter, and a table to check the result |
| Reset Before Method B | How to return to the starting state |
| Method B — WinBox (GUI) | The same configuration with the mouse |
| Troubleshooting, Limitations | What can go wrong and what the lab cannot show |
| Quick Recap, Key Takeaways, Check Yourself | A summary in one table, the main points, and four questions with answers |
| References | The sources, down to the section |

Theory lessons have a section **How It Appears in RouterOS** instead of a lab, with commands that only read.

## 📚 Sources and evidence

**You can check every statement.** A number such as `[2b]` in the text is a link. It opens the exact section of the source, not the first page of a website. The sources are the official [RouterOS manual](https://manual.mikrotik.com/) (version 7.26), the [RFCs](https://www.rfc-editor.org/) for the protocols, and the documentation of the tools.

**Theory and measurements are kept apart.** The guide marks what was tested and what was not:

| Mark | Meaning | Lessons |
| --- | --- | :---: |
| `Lab: Recorded` in the header | The lesson was run from start to end, with screenshots | 1 |
| Section **Evidence from My Other Labs** | 203 values that I measured on real or virtual routers in other projects, each with a link to the lab page | 68 |
| `Lab: Not recorded` in the header | The steps follow the manual, and I have not run them in this form | 71 |

## 📁 Repository Structure

```text
Mikrotik-RouterOS-Guide/
├── README.md               this page
├── ROADMAP.md              index of all lessons, paths by goal, planned topics
├── CERTIFICATION-MAP.md    outline topics of ten certifications and their lessons
├── LICENSE
├── A-mikrotik-fundamentals/
│   ├── 01-introduction-to-mikrotik/
│   │   └── README.md       one lesson
│   ├── 02-connecting-to-routeros-using-winbox/
│   │   ├── README.md
│   │   └── images/         screenshots: cli/ and gui/
│   └── ...
├── B-network-fundamentals/
└── ...                     chapters C to Q
```

## 🚧 Limitations

- **Most labs are not recorded yet.** 1 of 72 labs was run in this repository. The others follow the manual, and an output or a menu name can differ on your version.
- **One physical router.** The hAP lite has 10/100 Ethernet ports, one 2.4 GHz radio, and the older `wireless` package. Lessons about newer Wi-Fi drivers, PoE output, and large switches are not part of this guide.
- **Simulated providers.** In the labs about routing, VPN, and failover, the provider is another virtual router.
- **For learning, not for production.** The configurations are small on purpose. Read every command before you use it in a real network.

## 🔤 Glossary

| Term | Meaning |
| --- | --- |
| **RouterOS** | MikroTik's operating system for routers and switches |
| **CHR** | Cloud Hosted Router: RouterOS as a virtual machine |
| **hAP lite** | A small MikroTik home router with Wi-Fi, model RB941-2nD |
| **GNS3** | Software that connects virtual routers and computers to a network on one computer |
| **WinBox** | MikroTik's program for configuring a router with the mouse |
| **CLI** | Command-line interface: the terminal of RouterOS |
| **LAN / WAN** | The local network / the link to the provider or the internet |
| **DHCP** | Gives a device its address, gateway, and DNS server automatically |
| **DNS** | Turns a name such as `google.com` into an address |
| **NAT** | Rewrites addresses on the way through the router, so that a LAN can share one public address |
| **VLAN** | A separate virtual network on the same cables and switches |
| **VPN** | An encrypted tunnel that connects networks or devices over the internet |
| **MTCNA** | MikroTik Certified Network Associate, the first MikroTik certificate |
| **RFC** | A document that defines an internet protocol |

## 🔗 Related projects

The measured values in the lessons come from the first three projects.

| Project | What it is |
| --- | --- |
| [MikroTik MTCNA Home Labs](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA) | 14 labs that build a small two-site office network |
| [MikroTik MTCRE Home Labs](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE) | Routing labs with RouterOS 7, from static routes to OSPF with several areas |
| [Small Office Multi-Site Network Deployment](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment) | A complete network for a fictional company with two sites, built and tested in GNS3 |
| [NetWatch NOC](https://github.com/DrBham/NetWatch-NOC-Network-Monitoring-System) | A monitoring lab with MikroTik and Zabbix, in progress |
| [Cisco CCNA Home Labs](https://github.com/DrBham/Cisco-HomeLabs-CCNA) | The same networking ideas on Cisco devices, in progress |

## 🛠️ Corrections

Did you find a wrong command, a claim that its source does not support, or a link that opens the wrong section? Please open an issue with the lesson code (for example `H.03`), the RouterOS version, and the source.

## 📄 License

The lessons and images are licensed under [Creative Commons Attribution 4.0 International](LICENSE) (CC BY 4.0). You may share and adapt them if you give credit.

---

<div align="center">

<sub>An independent learning project by DrBham. Not affiliated with MikroTik and not official training material. MikroTik, RouterOS, and WinBox are trademarks of MikroTik.</sub>

</div>
