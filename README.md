<div align="center">

# RouterOS Field Manual

**Step-by-step MikroTik RouterOS lessons, from the first login to VPN and dynamic routing. Every lab is shown twice: in the CLI and in WinBox.**

![RouterOS](https://img.shields.io/badge/MikroTik-RouterOS%20v7-293239?style=flat-square&logo=mikrotik&logoColor=white)
![Lessons](https://img.shields.io/badge/Lessons-90-2563EB?style=flat-square)
![License](https://img.shields.io/badge/License-CC%20BY%204.0-64748B?style=flat-square)

[Start here](#-start-here) · [Lab](#-lab-environment) · [Lessons](#-lessons) · [Lesson index](ROADMAP.md) · [Sources](#-sources-and-evidence)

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
| A MikroTik router with RouterOS v7, **or** a virtual one | Every lab. See [Lab environment](#-lab-environment). |
| A computer with [WinBox](https://mikrotik.com/download/winbox) | Management. The commands for the computer are written for PowerShell on Windows. |
| [Wireshark](https://www.wireshark.org/) | The lessons that capture packets: [D.04](D-interface-and-bridge/04-port-mirroring-with-the-switch-chip/README.md), [Q.01](Q-network-monitoring-and-troubleshooting/01-logs-and-remote-syslog/README.md), [Q.03](Q-network-monitoring-and-troubleshooting/03-snmp-monitoring/README.md), [Q.04](Q-network-monitoring-and-troubleshooting/04-traffic-flow/README.md), [Q.05](Q-network-monitoring-and-troubleshooting/05-packet-sniffer-and-wireshark/README.md) |

**First steps**

1. Read [A.01 Introduction to MikroTik](A-mikrotik-fundamentals/01-introduction-to-mikrotik/README.md).
2. Get a router: take a real one, or build a virtual one.
3. Log in with [A.02 Connecting to RouterOS Using WinBox](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md). You are done when you see a prompt such as `[admin@MikroTik] >` and the router appears in the Neighbors list of WinBox.
4. Give the router internet access with [A.03 Lab Internet Access](A-mikrotik-fundamentals/03-lab-internet-access/README.md). You are done when `ping google.com` on your computer gets replies through the router.

After that, finish chapters A, B, and C in order. From chapter D on, choose what you need: every lesson lists its prerequisites, and the [lesson index](ROADMAP.md#choose-by-goal) suggests a path for common goals.

**How to follow a lesson**

1. Read **Theory** and **Why This Matters**.
2. Do **Method A — CLI** and compare with the **Verify (CLI)** table.
3. Reset the router as described in **Reset Before Method B**. If you skip this, the second method creates every entry twice.
4. Do **Method B — WinBox** and compare with **Verify (WinBox)**.
5. If a check fails, look at **Troubleshooting**.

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

The labs use two kinds of routers:

| Router | Use it for | Good to know |
| --- | --- | --- |
| **CHR** (Cloud Hosted Router), RouterOS as a virtual machine | Labs with two or more routers | Free. The free license sends at most 1 Mbit/s on each interface. [License levels](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels) |
| **hAP lite** (RB941-2nD), a small physical router | Wi-Fi, the reset button, the switch chip, and other things that need hardware | 32 MB of RAM and 2.4 GHz Wi-Fi only. [Specifications](https://manual.mikrotik.com/hardware/hap-lite#specifications) |

## 🧭 Lessons

90 lessons in 17 chapters. 18 explain theory only, 72 have a lab.

| Chapter | Lessons | You learn to |
| :--- | :---: | :--- |
| [A — MikroTik Fundamentals](ROADMAP.md#a--mikrotik-fundamentals) | 8 | Log in, use the command line, secure, back up, reset, and upgrade a router |
| [B — Network Fundamentals & IP Addressing](ROADMAP.md#b--network-fundamentals--ip-addressing) | 11 | Understand addresses, subnets, gateways, ARP, DNS, DHCP, and NAT |
| [C — Basic Internet Connectivity](ROADMAP.md#c--basic-internet-connectivity) | 7 | Turn an empty router into an internet gateway, step by step |
| [D — Interface & Bridge](ROADMAP.md#d--interface--bridge) | 5 | Work with ports, MTU, bridges, spanning tree, port mirroring, and bonding |
| [E — DHCP & Network Services](ROADMAP.md#e--dhcp--network-services) | 8 | Give fixed addresses, relay DHCP, run DNS, keep the time, and automate tasks |
| [F — Wireless Networking](ROADMAP.md#f--wireless-networking) | 5 | Build an access point, secure it, and add a guest network |
| [G — Routing Fundamentals](ROADMAP.md#g--routing-fundamentals) | 2 | Send traffic to other networks, also by source |
| [H — Firewall & Network Security](ROADMAP.md#h--firewall--network-security) | 5 | Read the packet flow and write rules that protect the router and the LAN |
| [I — Network Address Translation (NAT)](ROADMAP.md#i--network-address-translation-nat) | 3 | Open a service to the internet and fix the problems that follow |
| [J — VLAN & Network Segmentation](ROADMAP.md#j--vlan--network-segmentation) | 4 | Split one network into several and decide who may talk to whom |
| [K — Bandwidth Management & QoS](ROADMAP.md#k--bandwidth-management--qos) | 5 | Set limits, share a line fairly, and put voice first |
| [L — PPP & HotSpot](ROADMAP.md#l--ppp--hotspot) | 3 | Give users their own login, over PPPoE or on a portal page |
| [M — VPN & Network Tunneling](ROADMAP.md#m--vpn--network-tunneling) | 6 | Connect sites and phones over the internet with an encrypted tunnel |
| [N — Load Balancing & High Availability](ROADMAP.md#n--load-balancing--high-availability) | 4 | Keep the internet running when a line or a router fails |
| [O — Dynamic Routing](ROADMAP.md#o--dynamic-routing) | 4 | Let routers learn routes from each other with OSPF and BGP |
| [P — IPv6 Networking](ROADMAP.md#p--ipv6-networking) | 4 | Address, configure, and protect an IPv6 network |
| [Q — Network Monitoring & Troubleshooting](ROADMAP.md#q--network-monitoring--troubleshooting) | 6 | Read logs, graphs, flows, and packets, and measure speed |

Chapters A, B, and C are for beginners. Most lessons after that are intermediate, and chapter O is the most advanced. The [lesson index](ROADMAP.md) lists every lesson with its level and type.

## 📐 Lesson format

Every lesson is one `README.md` with the same sections in the same order:

| Section | Content |
| --- | --- |
| Header | Level, type, and what was tested |
| Overview, Why This Matters, Prerequisites | What you will do and why |
| Theory | The idea, with a source for each statement and a map of how it connects to other lessons |
| Lab Environment | Starting state and topology |
| Method A — CLI | Commands, the meaning of each parameter, and a table to check the result |
| Reset Before Method B | How to return to the starting state |
| Method B — WinBox (GUI) | The same configuration with the mouse |
| Troubleshooting, Limitations | What can go wrong and what the lab cannot show |
| Quick Recap, Key Takeaways | A summary in one table and the main points |
| References | The sources, down to the section |

Theory lessons have a section **How It Appears in RouterOS** instead of a lab, with commands that only read.

## 📚 Sources and evidence

**You can check every statement.** A number such as `[2b]` in the text is a link. It opens the exact section of the source, not the first page of a website. The sources are the official [RouterOS manual](https://manual.mikrotik.com/), the [RFCs](https://www.rfc-editor.org/) for the protocols, and the documentation of the tools.

## 📁 Repository Structure

```text
Mikrotik-RouterOS-Guide/
├── README.md               this page
├── ROADMAP.md              index of all lessons, paths by goal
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

- **Read the header of a lesson.** It says whether I have run the lab or whether the steps only follow the manual.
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

## 🛠️ Corrections

Did you find a wrong command, a claim that its source does not support, or a link that opens the wrong section? Please open an issue with the lesson code (for example `H.03`), the RouterOS version, and the source.

## 📄 License

The lessons and images are licensed under [Creative Commons Attribution 4.0 International](LICENSE) (CC BY 4.0). You may share and adapt them if you give credit.

---

<div align="center">

<sub>An independent learning project by DrBham. Not affiliated with MikroTik and not official training material. MikroTik, RouterOS, and WinBox are trademarks of MikroTik.</sub>

</div>
