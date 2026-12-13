# Certification Map

Which lesson belongs to which topic of the official MikroTik course outlines. Use it to prepare for a certification, or to find out what this guide does not cover.

The topics are summarised in my own words. The outline itself is always the PDF of MikroTik: every module name below opens the page of the PDF where it stands. [mikrotik.com/training/about](https://mikrotik.com/training/about) links to all of them.

> [!NOTE]
> This is an independent guide. It does not replace an official course, and it is not reviewed by MikroTik.

| Certification | Prerequisite | Outline | Modules with a lesson |
| --- | --- | --- | --- |
| [MTCNA](#mtcna) — Network Associate | TCP/IP and subnetting | [PDF](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf), last edited 2026-09-29 | 9 of 9 |
| [MTCRE](#mtcre) — Routing Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf), last edited 2015-07-10 | 4 of 4 |
| [MTCSE](#mtcse) — Security Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf), last edited 2019-03-22 | 4 of 6 |
| [MTCSWE](#mtcswe) — Switching Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf), last edited 2020-02-19 | 8 of 11 |
| [MTCTCE](#mtctce) — Traffic Control Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf), last edited 2011-05-10 | 5 of 6 |
| [MTCUME](#mtcume) — User Management Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf), last edited 2011-05-10 | 6 of 7 |
| [MTCWE](#mtcwe) — Wireless Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf), last edited 2011-03-16 | 6 of 8 |
| [MTCEWE](#mtcewe) — Enterprise Wireless Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf), last edited 2020-03-10 | 7 of 9 |
| [MTCINE](#mtcine) — Inter-networking Engineer | MTCNA and MTCRE | [PDF](https://i.mt.lv/cdn/training_pdf/mtcine_outline_2020154114220.pdf), last edited 2012-02-02 | 1 of 3 |
| [MTCIPv6E](#mtcipv6e) — IPv6 Engineer | MTCNA | [PDF](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf), last edited 2016-08-26 | 6 of 6 |

## MTCNA

The guide follows this outline topic by topic. The prerequisites of the course, TCP/IP and subnetting, are lessons [B.01](B-network-fundamentals/01-what-is-a-computer-network/README.md) to [B.06](B-network-fundamentals/06-public-and-private-ip-addresses/README.md).

| Module | Topic | Lessons |
| --- | --- | --- |
| [1 Introduction](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=2) | RouterOS, SwOS, and hardware categories | [A.01](A-mikrotik-fundamentals/01-introduction-to-mikrotik/README.md) |
|  | First login: WinBox, MAC-WinBox, WebFig, Quick Set, mobile app, RoMON | [A.02](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md) |
|  | Command line: SSH, console cable, terminal window | [A.02](A-mikrotik-fundamentals/02-connecting-to-routeros-using-winbox/README.md) · [A.04](A-mikrotik-fundamentals/04-routeros-cli-basics/README.md) |
|  | Default configuration | [A.03](A-mikrotik-fundamentals/03-lab-internet-access/README.md) · [A.05](A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md) |
|  | IP services | [A.06](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) |
|  | CLI navigation, command history, Safe Mode | [A.04](A-mikrotik-fundamentals/04-routeros-cli-basics/README.md) |
|  | Upgrades, packages, changelog, RouterBOOT | [A.08](A-mikrotik-fundamentals/08-upgrading-routeros-and-packages/README.md) |
|  | Device-mode | [A.08](A-mikrotik-fundamentals/08-upgrading-routeros-and-packages/README.md) |
|  | IPv6 defaults | [P.04](P-ipv6-networking/04-ipv6-firewall/README.md) |
|  | Router identity | [E.04](E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) |
|  | User accounts | [A.06](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) |
|  | Backup, export, and editing an export | [A.07](A-mikrotik-fundamentals/07-backup-export-and-restore/README.md) |
|  | Reset, Netinstall, FlashFig | [A.05](A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md) |
|  | License levels and sources of information | [A.01](A-mikrotik-fundamentals/01-introduction-to-mikrotik/README.md) |
| [2 Bridging](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) | Bridge concepts, ports, and address | [C.05](C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) · [D.02](D-interface-and-bridge/02-bridge-ports-and-host-table/README.md) |
|  | Wireless in a bridge, station bridge | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) |
| [3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) | DHCP client | [C.02](C-basic-internet-connectivity/02-wan-dhcp-client/README.md) |
|  | DHCP server, leases, and pool | [B.09](B-network-fundamentals/09-dhcp-concepts/README.md) · [C.05](C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) · [E.01](E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md) |
|  | ARP table and ARP modes | [B.03](B-network-fundamentals/03-ethernet-mac-and-arp/README.md) |
|  | DNS | [B.08](B-network-fundamentals/08-dns-concepts/README.md) · [C.03](C-basic-internet-connectivity/03-wan-static-ip-route-and-dns/README.md) · [E.03](E-dhcp-and-network-services/03-dns-static-entries-and-forwarding/README.md) · [E.07](E-dhcp-and-network-services/07-dns-adlist/README.md) |
| [4 Routing](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) | Administrative distance, longest prefix match, route flags | [B.07](B-network-fundamentals/07-gateway-and-default-route/README.md) · [G.01](G-routing-fundamentals/01-static-routes/README.md) |
|  | Single routing process | [G.01](G-routing-fundamentals/01-static-routes/README.md) |
|  | Static and default routes, ECMP | [B.11](B-network-fundamentals/11-static-ip-configuration/README.md) · [C.03](C-basic-internet-connectivity/03-wan-static-ip-route-and-dns/README.md) · [G.01](G-routing-fundamentals/01-static-routes/README.md) |
| [5 Wireless](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) | Bands, channels, data rates, country rules, wireless packages | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) |
|  | Access point and station | [A.03](A-mikrotik-fundamentals/03-lab-internet-access/README.md) · [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) |
|  | WPA2-PSK, WPA3-PSK, management frames, WPS | [F.02](F-wireless-networking/02-wireless-security-profiles/README.md) |
|  | Access list, client isolation, registration table | [F.03](F-wireless-networking/03-access-list-and-connect-list/README.md) · [F.04](F-wireless-networking/04-virtual-ap-guest-network/README.md) |
| [6 Firewall](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) | Connection tracking, chains, actions, Fast Path | [H.01](H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) |
|  | Protect the router (input) | [H.02](H-firewall-and-network-security/02-protecting-the-router/README.md) |
|  | Protect the LAN (forward), FastTrack | [H.03](H-firewall-and-network-security/03-protecting-the-lan/README.md) |
|  | Address lists, interface lists, firewall logging | [C.02](C-basic-internet-connectivity/02-wan-dhcp-client/README.md) · [H.04](H-firewall-and-network-security/04-address-lists-and-raw-rules/README.md) |
|  | Source NAT: masquerade and src-nat | [B.10](B-network-fundamentals/10-nat-concepts/README.md) · [C.06](C-basic-internet-connectivity/06-nat-masquerade/README.md) |
|  | Destination NAT: dst-nat and redirect | [I.01](I-network-address-translation/01-port-forwarding-with-dst-nat/README.md) · [I.03](I-network-address-translation/03-redirect-netmap-and-nat-helpers/README.md) |
| [7 QoS](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) | Simple queue: target, max-limit, limit-at, burst | [K.01](K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md) · [K.02](K-bandwidth-management-and-qos/02-simple-queues/README.md) |
|  | Queue types | [K.03](K-bandwidth-management-and-qos/03-pcq-fair-sharing/README.md) |
|  | One queue for the whole network (PCQ) | [K.03](K-bandwidth-management-and-qos/03-pcq-fair-sharing/README.md) |
| [8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) | PPP profiles, secrets, and active connections | [L.01](L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md) |
|  | PPPoE client | [C.04](C-basic-internet-connectivity/04-wan-pppoe-client/README.md) |
|  | IP Cloud | [E.05](E-dhcp-and-network-services/05-ip-cloud-and-ddns/README.md) |
|  | Secure access to remote networks | [M.01](M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md) · [M.03](M-vpn-and-network-tunneling/03-wireguard-road-warrior/README.md) |
|  | L2TP with Quick Set, Back To Home | [M.04](M-vpn-and-network-tunneling/04-l2tp-over-ipsec/README.md) · [E.08](E-dhcp-and-network-services/08-back-to-home/README.md) |
| [9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) | E-mail and Netwatch | [E.06](E-dhcp-and-network-services/06-scheduler-and-scripts/README.md) · [N.04](N-load-balancing-and-high-availability/04-netwatch/README.md) |
|  | Ping, MAC ping, traceroute, Torch, IP Scan | [C.07](C-basic-internet-connectivity/07-verify-and-troubleshoot-connectivity/README.md) |
|  | MAC server | [A.06](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) |
|  | Interface traffic monitor | [D.01](D-interface-and-bridge/01-ethernet-interfaces-and-mtu/README.md) |
|  | Profiler, resources, health, graphs | [Q.02](Q-network-monitoring-and-troubleshooting/02-resources-profiler-and-graphing/README.md) |
|  | Bandwidth test, Speed Test | [Q.06](Q-network-monitoring-and-troubleshooting/06-bandwidth-test/README.md) |
|  | SNMP and the MIB | [Q.03](Q-network-monitoring-and-troubleshooting/03-snmp-monitoring/README.md) |
|  | Packet sniffer | [Q.05](Q-network-monitoring-and-troubleshooting/05-packet-sniffer-and-wireshark/README.md) |
|  | Logging, history, supout.rif | [Q.01](Q-network-monitoring-and-troubleshooting/01-logs-and-remote-syslog/README.md) |
|  | Clock and NTP | [E.04](E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) |
|  | Comments and network diagrams | [C.01](C-basic-internet-connectivity/01-lab-topology-and-planning/README.md) |

## MTCRE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Static Routing](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) | [G.01](G-routing-fundamentals/01-static-routes/README.md) · [G.02](G-routing-fundamentals/02-policy-routing/README.md) · [N.01](N-load-balancing-and-high-availability/01-wan-failover/README.md) · [N.02](N-load-balancing-and-high-availability/02-pcc-load-balancing/README.md) | ✅ Covered | — |
| [2 Point to Point Addressing](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) | [G.01](G-routing-fundamentals/01-static-routes/README.md) | ⚠️ Partly | Only one example with point-to-point addresses |
| [3 VPN](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) | [M.01](M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md) · [M.02](M-vpn-and-network-tunneling/02-wireguard-site-to-site/README.md) · [M.04](M-vpn-and-network-tunneling/04-l2tp-over-ipsec/README.md) · [M.05](M-vpn-and-network-tunneling/05-eoip-and-gre-tunnels/README.md) · [C.04](C-basic-internet-connectivity/04-wan-pppoe-client/README.md) · [J.01](J-vlan-and-network-segmentation/01-vlan-concepts/README.md) · [J.02](J-vlan-and-network-segmentation/02-vlan-interfaces-on-a-router/README.md) · [J.03](J-vlan-and-network-segmentation/03-bridge-vlan-filtering/README.md) | ⚠️ Partly | Labs for IPIP, SSTP, PPTP, and QinQ |
| [4 OSPF](https://i.mt.lv/cdn/training_pdf/mtcre_outline_2019181161836.pdf#page=2) | [O.01](O-dynamic-routing/01-dynamic-routing-and-ospf-concepts/README.md) · [O.02](O-dynamic-routing/02-single-area-ospf/README.md) · [O.03](O-dynamic-routing/03-ospf-areas-and-default-route/README.md) | ⚠️ Partly | OSPF routing filters |

## MTCSE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Introduction](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) | — | ❌ Not yet | Overview of threats and attacks |
| [2 Firewall](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) | [A.06](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) · [H.01](H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) · [H.02](H-firewall-and-network-security/02-protecting-the-router/README.md) · [H.03](H-firewall-and-network-security/03-protecting-the-lan/README.md) · [H.04](H-firewall-and-network-security/04-address-lists-and-raw-rules/README.md) | ⚠️ Partly | Bridge filter |
| [3 OSI Layer Attacks](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) | [E.01](E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md) · [H.04](H-firewall-and-network-security/04-address-lists-and-raw-rules/README.md) · [H.05](H-firewall-and-network-security/05-brute-force-protection/README.md) | ⚠️ Partly | Neighbor discovery attacks, DHCP starvation, Smurf |
| [4 Cryptography](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=2) | — | ❌ Not yet | Certificates and public key infrastructure |
| [5 Securing the Router](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=3) | [A.06](A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) · [H.05](H-firewall-and-network-security/05-brute-force-protection/README.md) | ⚠️ Partly | Tunnels through SSH |
| [6 Secure Tunnels](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=3) | [M.04](M-vpn-and-network-tunneling/04-l2tp-over-ipsec/README.md) · [M.06](M-vpn-and-network-tunneling/06-ipsec-site-to-site/README.md) | ⚠️ Partly | SSTP with certificates |

## MTCSWE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Introduction](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) | [B.03](B-network-fundamentals/03-ethernet-mac-and-arp/README.md) · [D.02](D-interface-and-bridge/02-bridge-ports-and-host-table/README.md) · [D.04](D-interface-and-bridge/04-port-mirroring-with-the-switch-chip/README.md) | ⚠️ Partly | CRS models |
| [2 MTU](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) | [D.01](D-interface-and-bridge/01-ethernet-interfaces-and-mtu/README.md) | ✅ Covered | — |
| [3 VLAN](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) | [J.01](J-vlan-and-network-segmentation/01-vlan-concepts/README.md) · [J.02](J-vlan-and-network-segmentation/02-vlan-interfaces-on-a-router/README.md) · [J.03](J-vlan-and-network-segmentation/03-bridge-vlan-filtering/README.md) · [J.04](J-vlan-and-network-segmentation/04-inter-vlan-routing-and-isolation/README.md) | ⚠️ Partly | MAC-based and protocol-based VLANs, a QinQ lab |
| [4 Spanning Tree Protocol](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) | [D.03](D-interface-and-bridge/03-spanning-tree-protocol/README.md) | ⚠️ Partly | An MSTP lab |
| [5 Link Aggregation](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=2) | [D.05](D-interface-and-bridge/05-bonding/README.md) | ✅ Covered | — |
| [6 Port Isolation](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) | [J.04](J-vlan-and-network-segmentation/04-inter-vlan-routing-and-isolation/README.md) | ⚠️ Partly | Bridge horizon, isolation in the switch chip |
| [7 QoS](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) | — | ❌ Not yet | Quality of service on layer 2 |
| [8 Layer 2 Security](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) | [B.03](B-network-fundamentals/03-ethernet-mac-and-arp/README.md) · [D.02](D-interface-and-bridge/02-bridge-ports-and-host-table/README.md) · [D.03](D-interface-and-bridge/03-spanning-tree-protocol/README.md) | ⚠️ Partly | DHCP and IGMP snooping labs, storm control, switch access lists, 802.1X |
| [9 PoE](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) | — | ❌ Not yet | PoE output: the hAP lite has none |
| [10 Tools](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) | [D.04](D-interface-and-bridge/04-port-mirroring-with-the-switch-chip/README.md) | ✅ Covered | — |
| [11 SwOS](https://i.mt.lv/cdn/training_pdf/mtcswe_outline_202083141326.pdf#page=3) | — | ❌ Not yet | SwOS: needs a switch that runs it |

## MTCTCE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Packet Flow Diagram](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) | [H.01](H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | ✅ Covered | — |
| [2 Firewall Filter, NAT, Mangle](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=2) | [B.10](B-network-fundamentals/10-nat-concepts/README.md) · [H.01](H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) · [H.02](H-firewall-and-network-security/02-protecting-the-router/README.md) · [H.03](H-firewall-and-network-security/03-protecting-the-lan/README.md) · [H.04](H-firewall-and-network-security/04-address-lists-and-raw-rules/README.md) · [I.01](I-network-address-translation/01-port-forwarding-with-dst-nat/README.md) · [I.02](I-network-address-translation/02-hairpin-nat/README.md) · [I.03](I-network-address-translation/03-redirect-netmap-and-nat-helpers/README.md) · [K.04](K-bandwidth-management-and-qos/04-queue-tree-with-mangle/README.md) · [N.02](N-load-balancing-and-high-availability/02-pcc-load-balancing/README.md) | ⚠️ Partly | A list of all mangle actions |
| [3 Quality of Service](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) | [K.01](K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md) · [K.02](K-bandwidth-management-and-qos/02-simple-queues/README.md) · [K.03](K-bandwidth-management-and-qos/03-pcq-fair-sharing/README.md) · [K.04](K-bandwidth-management-and-qos/04-queue-tree-with-mangle/README.md) | ✅ Covered | — |
| [4 DNS Client, Cache](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) | [B.08](B-network-fundamentals/08-dns-concepts/README.md) · [E.03](E-dhcp-and-network-services/03-dns-static-entries-and-forwarding/README.md) · [E.07](E-dhcp-and-network-services/07-dns-adlist/README.md) | ✅ Covered | — |
| [5 DHCP Client, Relay, Server](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) | [B.09](B-network-fundamentals/09-dhcp-concepts/README.md) · [E.01](E-dhcp-and-network-services/01-dhcp-static-leases-and-options/README.md) · [E.02](E-dhcp-and-network-services/02-dhcp-relay/README.md) | ✅ Covered | — |
| [6 Web Proxy](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) | — | ❌ Not yet | Web proxy |

## MTCUME

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 PPP](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=2) | [L.01](L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md) | ✅ Covered | — |
| [2 PPTP, L2TP](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=2) | [M.01](M-vpn-and-network-tunneling/01-vpn-and-tunnel-concepts/README.md) · [M.04](M-vpn-and-network-tunneling/04-l2tp-over-ipsec/README.md) | ⚠️ Partly | PPTP, which is not secure and is left out on purpose |
| [3 PPPoE](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=3) | [C.04](C-basic-internet-connectivity/04-wan-pppoe-client/README.md) · [L.01](L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md) | ✅ Covered | — |
| [4 Bridging](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=3) | [M.05](M-vpn-and-network-tunneling/05-eoip-and-gre-tunnels/README.md) | ⚠️ Partly | VPLS, BCP, and multilink PPP |
| [5 IPsec](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=4) | [M.06](M-vpn-and-network-tunneling/06-ipsec-site-to-site/README.md) | ✅ Covered | — |
| [6 HotSpot](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=5) | [L.02](L-ppp-and-hotspot/02-hotspot-setup/README.md) · [L.03](L-ppp-and-hotspot/03-hotspot-users-and-profiles/README.md) | ⚠️ Partly | Own login pages |
| [7 RADIUS](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=6) | — | ❌ Not yet | RADIUS and User Manager |

## MTCWE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Wireless Standard](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) | ⚠️ Partly | Antenna types |
| [2 Wireless Tools](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) | ⚠️ Partly | Snooper, sniffer, spectral scan, alignment |
| [3 Wireless Troubleshooting](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) | [F.03](F-wireless-networking/03-access-list-and-connect-list/README.md) | ⚠️ Partly | CCQ and retries |
| [4 Wireless Advanced Settings](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) · [F.04](F-wireless-networking/04-virtual-ap-guest-network/README.md) | ⚠️ Partly | Hardware retries, noise immunity |
| [5 802.11n](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) | ✅ Covered | — |
| [6 Wireless Security](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) | [F.02](F-wireless-networking/02-wireless-security-profiles/README.md) · [F.03](F-wireless-networking/03-access-list-and-connect-list/README.md) | ⚠️ Partly | EAP with RADIUS |
| [7 WDS and MESH](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=2) | — | ❌ Not yet | WDS and mesh: they need two radios |
| [8 Wireless Bridging](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=2) | — | ❌ Not yet | Wireless bridges, Nstreme, Nv2 |

## MTCEWE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Wireless Introduction](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=2) | [A.01](A-mikrotik-fundamentals/01-introduction-to-mikrotik/README.md) | ⚠️ Partly | Wireless hardware |
| [2 RF Characteristics](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=2) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) | ⚠️ Partly | Radio theory, antennas, access point placement |
| [3 Wireless Standards](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=2) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) | ✅ Covered | — |
| [4 Regulatory Settings](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=2) | [F.01](F-wireless-networking/01-wireless-ap-basics/README.md) | ⚠️ Partly | DFS, antenna gain on a CAP |
| [5 Wireless Modes](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=3) | — | ❌ Not yet | Repeaters, 60 GHz |
| [6 Wireless Security](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=3) | [F.02](F-wireless-networking/02-wireless-security-profiles/README.md) · [F.03](F-wireless-networking/03-access-list-and-connect-list/README.md) | ✅ Covered | — |
| [7 Wireless Troubleshooting](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=3) | [F.03](F-wireless-networking/03-access-list-and-connect-list/README.md) | ⚠️ Partly | Snooper, sniffer, CCQ |
| [8 Wireless Surveys](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=3) | — | ❌ Not yet | Site surveys |
| [9 CAPsMAN v2](https://i.mt.lv/cdn/training_pdf/mtcewe_outline_202083141141.pdf#page=4) | [F.05](F-wireless-networking/05-capsman-legacy/README.md) | ⚠️ Partly | Certificates, DHCP option 138 |

## MTCINE

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 BGP](https://i.mt.lv/cdn/training_pdf/mtcine_outline_2020154114220.pdf#page=2) | [O.04](O-dynamic-routing/04-bgp-basics/README.md) | ⚠️ Partly | Route filters, confederations, larger topologies |
| [2 MPLS](https://i.mt.lv/cdn/training_pdf/mtcine_outline_2020154114220.pdf#page=2) | — | ❌ Not yet | MPLS, LDP, VPLS, VRF |
| [3 Traffic Engineering](https://i.mt.lv/cdn/training_pdf/mtcine_outline_2020154114220.pdf#page=2) | — | ❌ Not yet | Traffic engineering |

## MTCIPv6E

| Module | Lessons | State | Missing |
| --- | --- | --- | --- |
| [1 Introduction to IPv6](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=2) | [P.01](P-ipv6-networking/01-ipv6-addressing/README.md) | ✅ Covered | — |
| [2 IPv6 Protocol](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=2) | [P.01](P-ipv6-networking/01-ipv6-addressing/README.md) · [P.02](P-ipv6-networking/02-neighbor-discovery-and-slaac/README.md) · [P.03](P-ipv6-networking/03-dhcpv6-prefix-delegation/README.md) | ✅ Covered | — |
| [3 IPv6 Packet](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=2) | [P.01](P-ipv6-networking/01-ipv6-addressing/README.md) | ⚠️ Partly | Extension headers |
| [4 IPv6 Security](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=3) | [P.02](P-ipv6-networking/02-neighbor-discovery-and-slaac/README.md) · [P.04](P-ipv6-networking/04-ipv6-firewall/README.md) | ⚠️ Partly | IPsec over IPv6 |
| [5 Transition Mechanisms](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=3) | [P.01](P-ipv6-networking/01-ipv6-addressing/README.md) | ⚠️ Partly | Labs for the tunnels between IPv4 and IPv6 |
| [6 Interoperability](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=4) | [P.03](P-ipv6-networking/03-dhcpv6-prefix-delegation/README.md) · [Q.04](Q-network-monitoring-and-troubleshooting/04-traffic-flow/README.md) | ⚠️ Partly | Tunnels over IPv6 |

---

[Back to the RouterOS Field Manual index](README.md) · [Lesson index](ROADMAP.md)
