# Lesson Index and Roadmap

All 90 lessons with their level and type, the router they run on, and what was measured. The [main page](README.md) explains how to start.

| Column | Meaning |
| --- | --- |
| Type | *Theory* explains an idea and has no lab. *Practice* is mostly a lab. *Theory + Practice* has both. |
| Runs on | CHR is a virtual router, hAP lite a physical one. *Partly* means that some steps need the other one; the lesson says which. |
| Evidence | *Recorded*: the lesson was run from start to end, with screenshots. A number: values measured in my other labs, linked in the lesson. |

## Choose by goal

Do chapters A, B, and C first, or at least the lessons that a page lists as prerequisites.

| Goal | Lessons |
| --- | --- |
| Set up a home router that is safe | [A.02](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md) → [A.06](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) → [A.07](A-mikrotik-fundamentals/07-backup-export-and-restore/README.md) → [C.02](C-basic-internet-connectivity/02-wan-dhcp-client/README.md) → [C.05](C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) → [C.06](C-basic-internet-connectivity/06-nat-masquerade/README.md) → [H.02](H-firewall-and-network-security/02-protecting-the-router/README.md) → [H.03](H-firewall-and-network-security/03-protecting-the-lan/README.md) → [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) → [F.02](F-wireless-networking/02-wireless-security-profiles/README.md) |
| Understand why a device has no internet | [B.04](B-network-fundamentals/04-ipv4-addresses-and-subnet-masks/README.md) → [B.07](B-network-fundamentals/07-gateway-and-default-route/README.md) → [B.08](B-network-fundamentals/08-dns-concepts/README.md) → [C.07](C-basic-internet-connectivity/07-verify-and-troubleshoot-connectivity/README.md) → [E.03](E-dhcp-and-network-services/03-dns-static-entries-and-forwarding/README.md) |
| Give guests their own Wi-Fi | [F.04](F-wireless-networking/04-virtual-ap-guest-network/README.md) → [K.02](K-bandwidth-management-and-qos/02-simple-queues/README.md) → [J.04](J-vlan-and-network-segmentation/04-inter-vlan-routing-and-isolation/README.md) → [L.02](L-ppp-and-hotspot/02-hotspot-setup/README.md) |
| Reach a camera or a server from outside | [B.06](B-network-fundamentals/06-public-and-private-ip-addresses/README.md) → [I.01](I-network-address-translation/01-port-forwarding-with-dst-nat/README.md) → [I.02](I-network-address-translation/02-hairpin-nat/README.md) → [E.05](E-dhcp-and-network-services/05-ip-cloud-and-ddns/README.md) → [M.03](M-vpn-and-network-tunneling/03-wireguard-road-warrior/README.md) |
| Connect two offices | [M.01](M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md) → [M.02](M-vpn-and-network-tunneling/02-wireguard-site-to-site/README.md) → [G.01](G-routing-fundamentals/01-static-routes/README.md) → [M.06](M-vpn-and-network-tunneling/06-ipsec-site-to-site/README.md) |
| Use two internet connections | [G.02](G-routing-fundamentals/02-policy-routing/README.md) → [N.01](N-load-balancing-and-high-availability/01-wan-failover/README.md) → [N.02](N-load-balancing-and-high-availability/02-pcc-load-balancing/README.md) → [N.04](N-load-balancing-and-high-availability/04-netwatch/README.md) |
| Share a slow line fairly | [K.01](K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md) → [K.02](K-bandwidth-management-and-qos/02-simple-queues/README.md) → [K.03](K-bandwidth-management-and-qos/03-pcq-fair-sharing/README.md) → [K.04](K-bandwidth-management-and-qos/04-queue-tree-with-mangle/README.md) |
| Find out what makes the network slow | [D.01](D-interface-and-bridge/01-ethernet-interfaces-and-mtu/README.md) → [Q.02](Q-network-monitoring-and-troubleshooting/02-resources-profiler-and-graphing/README.md) → [Q.05](Q-network-monitoring-and-troubleshooting/05-packet-sniffer-and-wireshark/README.md) → [Q.06](Q-network-monitoring-and-troubleshooting/06-bandwidth-test/README.md) |
| Separate departments | [J.01](J-vlan-and-network-segmentation/01-vlan-concepts/README.md) → [J.02](J-vlan-and-network-segmentation/02-vlan-interfaces-on-a-router/README.md) → [J.03](J-vlan-and-network-segmentation/03-bridge-vlan-filtering/README.md) → [J.04](J-vlan-and-network-segmentation/04-inter-vlan-routing-and-isolation/README.md) |
| Prepare for a MikroTik certificate | [Certification map](CERTIFICATION-MAP.md) |

## A — MikroTik Fundamentals

Log in, use the command line, secure, back up, reset, and upgrade a router.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Introduction to MikroTik](A-mikrotik-fundamentals/01-introduction-to-mikrotik/README.md) | Beginner | Theory | — | 3 |
| 02 | [Connecting to RouterOS Using WinBox](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md) | Beginner | Practice | CHR · hAP lite | ✅ Recorded |
| 03 | [Lab Internet Access](A-mikrotik-fundamentals/03-lab-internet-access/README.md) | Beginner | Theory + Practice | CHR · hAP lite | 3 |
| 04 | [RouterOS CLI Basics](A-mikrotik-fundamentals/04-routeros-cli-basics/README.md) | Beginner | Practice | CHR · hAP lite | 2 |
| 05 | [Default Configuration and Reset](A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md) | Beginner | Theory + Practice | CHR (partly) · hAP lite | 3 |
| 06 | [Users and Basic Router Security](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) | Beginner | Practice | CHR · hAP lite | 2 |
| 07 | [Backup, Export, and Restore](A-mikrotik-fundamentals/07-backup-export-and-restore/README.md) | Beginner | Practice | CHR · hAP lite | 4 |
| 08 | [Upgrading RouterOS and Packages](A-mikrotik-fundamentals/08-upgrading-routeros-and-packages/README.md) | Beginner | Practice | CHR (partly) · hAP lite | 3 |

## B — Network Fundamentals & IP Addressing

Understand addresses, subnets, gateways, ARP, DNS, DHCP, and NAT.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [What Is a Computer Network](B-network-fundamentals/01-what-is-a-computer-network/README.md) | Beginner | Theory | — | 2 |
| 02 | [OSI and TCP/IP Models](B-network-fundamentals/02-osi-and-tcp-ip-models/README.md) | Beginner | Theory | — | 3 |
| 03 | [Ethernet, MAC Addresses, and ARP](B-network-fundamentals/03-ethernet-mac-and-arp/README.md) | Beginner | Theory | — | 4 |
| 04 | [IPv4 Addresses and Subnet Masks](B-network-fundamentals/04-ipv4-addresses-and-subnet-masks/README.md) | Beginner | Theory | — | 2 |
| 05 | [Subnetting and CIDR](B-network-fundamentals/05-subnetting-and-cidr/README.md) | Beginner | Theory | — | 3 |
| 06 | [Public and Private IP Addresses](B-network-fundamentals/06-public-and-private-ip-addresses/README.md) | Beginner | Theory | — | 2 |
| 07 | [Gateway and Default Route](B-network-fundamentals/07-gateway-and-default-route/README.md) | Beginner | Theory | — | 4 |
| 08 | [DNS Concepts](B-network-fundamentals/08-dns-concepts/README.md) | Beginner | Theory | — | 3 |
| 09 | [DHCP Concepts](B-network-fundamentals/09-dhcp-concepts/README.md) | Beginner | Theory | — | 3 |
| 10 | [NAT Concepts](B-network-fundamentals/10-nat-concepts/README.md) | Beginner | Theory | — | 3 |
| 11 | [Static IP Configuration](B-network-fundamentals/11-static-ip-configuration/README.md) | Beginner | Practice | CHR · hAP lite | 2 |

## C — Basic Internet Connectivity

Turn an empty router into an internet gateway, step by step.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Lab Topology and Planning](C-basic-internet-connectivity/01-lab-topology-and-planning/README.md) | Beginner | Theory | — | 2 |
| 02 | [WAN via DHCP Client](C-basic-internet-connectivity/02-wan-dhcp-client/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 03 | [WAN via Static IP, Route, and DNS](C-basic-internet-connectivity/03-wan-static-ip-route-and-dns/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 04 | [WAN via PPPoE Client](C-basic-internet-connectivity/04-wan-pppoe-client/README.md) | Beginner | Practice | CHR · hAP lite (partly) | 4 |
| 05 | [LAN Bridge, IP, and DHCP Server](C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 06 | [NAT Masquerade](C-basic-internet-connectivity/06-nat-masquerade/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 07 | [Verify and Troubleshoot Connectivity](C-basic-internet-connectivity/07-verify-and-troubleshoot-connectivity/README.md) | Beginner | Practice | CHR · hAP lite | 4 |

## D — Interface & Bridge

Work with ports, MTU, bridges, spanning tree, port mirroring, and bonding.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Ethernet Interfaces and MTU](D-interface-and-bridge/01-ethernet-interfaces-and-mtu/README.md) | Beginner | Practice | CHR (partly) · hAP lite | 3 |
| 02 | [Bridge Ports and Host Table](D-interface-and-bridge/02-bridge-ports-and-host-table/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 03 | [Spanning Tree Protocol](D-interface-and-bridge/03-spanning-tree-protocol/README.md) | Intermediate | Theory + Practice | CHR · hAP lite | — |
| 04 | [Port Mirroring with the Switch Chip](D-interface-and-bridge/04-port-mirroring-with-the-switch-chip/README.md) | Intermediate | Practice | hAP lite | 2 |
| 05 | [Bonding](D-interface-and-bridge/05-bonding/README.md) | Intermediate | Theory + Practice | CHR · hAP lite (partly) | — |

## E — DHCP & Network Services

Give fixed addresses, relay DHCP, run DNS, keep the time, and automate tasks.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [DHCP Static Leases and Options](E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 02 | [DHCP Relay](E-dhcp-and-network-services/02-dhcp-relay/README.md) | Intermediate | Theory + Practice | CHR · hAP lite (partly) | — |
| 03 | [DNS Static Entries and Forwarding](E-dhcp-and-network-services/03-dns-static-entries-and-forwarding/README.md) | Beginner | Practice | CHR · hAP lite | 3 |
| 04 | [NTP, Clock, and Identity](E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) | Beginner | Practice | CHR · hAP lite | 2 |
| 05 | [IP Cloud and DDNS](E-dhcp-and-network-services/05-ip-cloud-and-ddns/README.md) | Beginner | Practice | hAP lite | — |
| 06 | [Scheduler and Scripts](E-dhcp-and-network-services/06-scheduler-and-scripts/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 07 | [DNS Adlist](E-dhcp-and-network-services/07-dns-adlist/README.md) | Beginner | Practice | CHR · hAP lite (partly) | — |
| 08 | [Back To Home](E-dhcp-and-network-services/08-back-to-home/README.md) | Beginner | Theory + Practice | Neither, see the lesson | — |

## F — Wireless Networking

Build an access point, secure it, and add a guest network.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Wireless AP Basics](F-wireless-networking/01-wireless-ap-basics/README.md) | Beginner | Theory + Practice | hAP lite | 4 |
| 02 | [Wireless Security Profiles](F-wireless-networking/02-wireless-security-profiles/README.md) | Beginner | Practice | hAP lite | 3 |
| 03 | [Access List and Connect List](F-wireless-networking/03-access-list-and-connect-list/README.md) | Intermediate | Practice | hAP lite | 2 |
| 04 | [Virtual AP Guest Network](F-wireless-networking/04-virtual-ap-guest-network/README.md) | Intermediate | Practice | hAP lite | 2 |
| 05 | [CAPsMAN (Legacy Wireless)](F-wireless-networking/05-capsman-legacy/README.md) | Advanced | Theory + Practice | CHR (partly) · hAP lite | — |

## G — Routing Fundamentals

Send traffic to other networks, also by source.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Static Routes](G-routing-fundamentals/01-static-routes/README.md) | Intermediate | Theory + Practice | CHR | 5 |
| 02 | [Policy Routing](G-routing-fundamentals/02-policy-routing/README.md) | Intermediate | Theory + Practice | CHR · hAP lite (partly) | 4 |

## H — Firewall & Network Security

Read the packet flow and write rules that protect the router and the LAN.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Firewall Concepts and Packet Flow](H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | Intermediate | Theory | — | 2 |
| 02 | [Protecting the Router](H-firewall-and-network-security/02-protecting-the-router/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 03 | [Protecting the LAN](H-firewall-and-network-security/03-protecting-the-lan/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 04 | [Address Lists and RAW Rules](H-firewall-and-network-security/04-address-lists-and-raw-rules/README.md) | Intermediate | Practice | CHR · hAP lite | 2 |
| 05 | [Brute-Force Protection](H-firewall-and-network-security/05-brute-force-protection/README.md) | Intermediate | Practice | CHR · hAP lite | — |

## I — Network Address Translation (NAT)

Open a service to the internet and fix the problems that follow.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Port Forwarding with dst-nat](I-network-address-translation/01-port-forwarding-with-dst-nat/README.md) | Intermediate | Practice | CHR · hAP lite | 2 |
| 02 | [Hairpin NAT](I-network-address-translation/02-hairpin-nat/README.md) | Intermediate | Theory + Practice | CHR · hAP lite | — |
| 03 | [Redirect, Netmap, and NAT Helpers](I-network-address-translation/03-redirect-netmap-and-nat-helpers/README.md) | Intermediate | Theory + Practice | CHR · hAP lite | 1 |

## J — VLAN & Network Segmentation

Split one network into several and decide who may talk to whom.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [VLAN Concepts](J-vlan-and-network-segmentation/01-vlan-concepts/README.md) | Intermediate | Theory | — | 3 |
| 02 | [VLAN Interfaces on a Router](J-vlan-and-network-segmentation/02-vlan-interfaces-on-a-router/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | 3 |
| 03 | [Bridge VLAN Filtering](J-vlan-and-network-segmentation/03-bridge-vlan-filtering/README.md) | Intermediate | Practice | CHR · hAP lite | 4 |
| 04 | [Inter-VLAN Routing and Isolation](J-vlan-and-network-segmentation/04-inter-vlan-routing-and-isolation/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | 1 |

## K — Bandwidth Management & QoS

Set limits, share a line fairly, and put voice first.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Queue Concepts and HTB](K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md) | Intermediate | Theory | — | 3 |
| 02 | [Simple Queues](K-bandwidth-management-and-qos/02-simple-queues/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 03 | [PCQ Fair Sharing](K-bandwidth-management-and-qos/03-pcq-fair-sharing/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 04 | [Queue Tree with Mangle](K-bandwidth-management-and-qos/04-queue-tree-with-mangle/README.md) | Advanced | Practice | CHR · hAP lite | — |
| 05 | [Kid Control](K-bandwidth-management-and-qos/05-kid-control/README.md) | Beginner | Practice | CHR (partly) · hAP lite | — |

## L — PPP & HotSpot

Give users their own login, over PPPoE or on a portal page.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [PPPoE Server, Profiles, and Secrets](L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 02 | [HotSpot Setup](L-ppp-and-hotspot/02-hotspot-setup/README.md) | Intermediate | Practice | CHR (partly) · hAP lite | — |
| 03 | [HotSpot Users and Profiles](L-ppp-and-hotspot/03-hotspot-users-and-profiles/README.md) | Intermediate | Practice | CHR (partly) · hAP lite | — |

## M — VPN & Network Tunneling

Connect sites and phones over the internet with an encrypted tunnel.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [VPN and Tunnel Concepts](M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md) | Intermediate | Theory | — | 5 |
| 02 | [WireGuard Site-to-Site](M-vpn-and-network-tunneling/02-wireguard-site-to-site/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | — |
| 03 | [WireGuard Road Warrior](M-vpn-and-network-tunneling/03-wireguard-road-warrior/README.md) | Intermediate | Practice | CHR · hAP lite | 1 |
| 04 | [L2TP over IPsec](M-vpn-and-network-tunneling/04-l2tp-over-ipsec/README.md) | Intermediate | Practice | CHR · hAP lite | 4 |
| 05 | [EoIP and GRE Tunnels](M-vpn-and-network-tunneling/05-eoip-and-gre-tunnels/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | 4 |
| 06 | [IPsec Site-to-Site](M-vpn-and-network-tunneling/06-ipsec-site-to-site/README.md) | Advanced | Practice | CHR · hAP lite (partly) | 2 |

## N — Load Balancing & High Availability

Keep the internet running when a line or a router fails.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [WAN Failover](N-load-balancing-and-high-availability/01-wan-failover/README.md) | Intermediate | Theory + Practice | CHR · hAP lite (partly) | 5 |
| 02 | [PCC Load Balancing](N-load-balancing-and-high-availability/02-pcc-load-balancing/README.md) | Advanced | Theory + Practice | CHR · hAP lite (partly) | 2 |
| 03 | [VRRP Gateway Redundancy](N-load-balancing-and-high-availability/03-vrrp-gateway-redundancy/README.md) | Advanced | Theory + Practice | CHR | — |
| 04 | [Netwatch](N-load-balancing-and-high-availability/04-netwatch/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |

## O — Dynamic Routing

Let routers learn routes from each other with OSPF and BGP.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Dynamic Routing and OSPF Concepts](O-dynamic-routing/01-dynamic-routing-and-ospf-concepts/README.md) | Advanced | Theory | — | 4 |
| 02 | [Single-Area OSPF](O-dynamic-routing/02-single-area-ospf/README.md) | Advanced | Practice | CHR | 4 |
| 03 | [OSPF Areas and Default Route](O-dynamic-routing/03-ospf-areas-and-default-route/README.md) | Advanced | Practice | CHR | 4 |
| 04 | [BGP Basics](O-dynamic-routing/04-bgp-basics/README.md) | Advanced | Theory + Practice | CHR | — |

## P — IPv6 Networking

Address, configure, and protect an IPv6 network.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [IPv6 Addressing](P-ipv6-networking/01-ipv6-addressing/README.md) | Intermediate | Theory | — | — |
| 02 | [Neighbor Discovery and SLAAC](P-ipv6-networking/02-neighbor-discovery-and-slaac/README.md) | Intermediate | Theory + Practice | CHR · hAP lite | — |
| 03 | [DHCPv6 Prefix Delegation](P-ipv6-networking/03-dhcpv6-prefix-delegation/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | — |
| 04 | [IPv6 Firewall](P-ipv6-networking/04-ipv6-firewall/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | — |

## Q — Network Monitoring & Troubleshooting

Read logs, graphs, flows, and packets, and measure speed.

| # | Lesson | Level | Type | Runs on | Evidence |
| :-- | :--- | :--- | :--- | :--- | :---: |
| 01 | [Logs and Remote Syslog](Q-network-monitoring-and-troubleshooting/01-logs-and-remote-syslog/README.md) | Intermediate | Practice | CHR · hAP lite | 3 |
| 02 | [Resources, Profiler, and Graphing](Q-network-monitoring-and-troubleshooting/02-resources-profiler-and-graphing/README.md) | Intermediate | Practice | CHR · hAP lite | 4 |
| 03 | [SNMP Monitoring](Q-network-monitoring-and-troubleshooting/03-snmp-monitoring/README.md) | Intermediate | Practice | CHR · hAP lite | — |
| 04 | [Traffic Flow](Q-network-monitoring-and-troubleshooting/04-traffic-flow/README.md) | Intermediate | Practice | CHR · hAP lite | — |
| 05 | [Packet Sniffer and Wireshark](Q-network-monitoring-and-troubleshooting/05-packet-sniffer-and-wireshark/README.md) | Advanced | Practice | CHR · hAP lite | 3 |
| 06 | [Bandwidth Test](Q-network-monitoring-and-troubleshooting/06-bandwidth-test/README.md) | Intermediate | Practice | CHR · hAP lite (partly) | 2 |

## Planned topics

These topics are in the official outlines but not in the guide yet. The order is not fixed.

| Topic | Outline |
| --- | --- |
| Certificates on RouterOS, then SSTP with certificates | MTCSE modules 4 and 6 |
| Security on layer 2: DHCP snooping, bridge filter, neighbor discovery attacks | MTCSWE module 8, MTCSE module 3 |
| QinQ and MSTP labs | MTCSWE modules 3 and 4 |
| Point-to-point addressing | MTCRE module 2 |
| Route filters for OSPF and BGP | MTCRE module 4, MTCINE module 1 |
| RADIUS and User Manager | MTCUME module 7 |
| MPLS, LDP, VPLS, and VRF | MTCINE module 2 |
| IPv6 tunnels | MTCIPv6E modules 5 and 6 |
| Wireless tools: snooper, sniffer, signal quality | MTCWE modules 2 and 3 |
| Web proxy | MTCTCE module 6 |

Not planned, because the lab has no hardware for it: PoE output, SwOS and large switches, wireless mesh, and 60 GHz links.

---

[Back to the main page](README.md) · [Certification map](CERTIFICATION-MAP.md)
