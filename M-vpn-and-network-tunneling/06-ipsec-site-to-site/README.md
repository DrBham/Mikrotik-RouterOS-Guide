<div align="center">

# IPsec Site-to-Site

*Chapter M — VPN & Network Tunneling | Topic M.06*

![Level](https://img.shields.io/badge/Level-Advanced-7C3AED) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCUME › Module 5 IPsec](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=4) — IPsec peer, policy, proposal, installed SA · [MTCSE › Module 6 Secure Tunnels](https://i.mt.lv/cdn/training_pdf/mtcse_outline_2019181161836.pdf#page=3) — introduction to IPsec

</div>

## 📝 Overview

IPsec is the standard VPN that firewalls and routers from most vendors support. This topic connects two offices with IKEv2 and a pre-shared key, following the manual's example, and handles the two classic traps: NAT and FastTrack.

## 🎯 Why This Matters

When the other office uses a non-MikroTik firewall, IPsec is usually the common language. Its many parameters must match exactly on both sides, so a careful step-by-step build pays off.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) | Keys and matching parameters. |
| [H.01 — Firewall Concepts and Packet Flow](../../H-firewall-and-network-security/01-firewall-concepts-and-packet-flow/README.md) | NAT, FastTrack, packet flow. |
| [E.04 — NTP, Clock, and Identity](../../E-dhcp-and-network-services/04-ntp-clock-and-identity/README.md) | IPsec needs synchronised clocks. |

## 📚 Theory

### The building blocks

| Menu | Holds [[1a]] |
| --- | --- |
| `profile` | Phase 1 algorithms and timers |
| `proposal` | Phase 2 algorithms and lifetime |
| `peer` | Remote address, exchange mode, profile |
| `identity` | Authentication (pre-shared key, certificate) |
| `policy` | Which traffic is protected |

Phase 1 and phase 2 settings must match on both sides. [[1b]] The manual also says to keep clocks synchronised with NTP. [[1a]]

### What happens to a packet

| Protocol | Encrypts | Authenticates |
| --- | --- | --- |
| ESP | Yes | Yes, when an authentication algorithm is set [[1c]] |
| AH | No | Yes [[1d]] |

| Mode | What is protected | Used in |
| --- | --- | --- |
| Tunnel | The whole packet, inside a new IP packet [[1c]] | This lesson: two LANs |
| Transport | Only the content; the IP header stays readable [[1c]] | L2TP/IPsec [[4]] (M.04) |

A pre-shared key can be attacked offline, also with IKEv2. Use certificates where you can, or a long random key. [[1b]]

### The manual's Office 1 configuration

```routeros
/ip/ipsec/profile/add name=office2 hash-algorithm=sha256 enc-algorithm=aes-256 dh-group=ecp256
/ip/ipsec/proposal/add name=office2 auth-algorithms=sha256 enc-algorithms=aes-256-cbc pfs-group=ecp256
/ip/ipsec/peer/add name=office2 address=203.0.113.2/32 exchange-mode=ike2 profile=office2
/ip/ipsec/identity/add peer=office2 secret=Example-psk-1
/ip/ipsec/policy/add peer=office2 tunnel=yes src-address=10.1.202.0/24 dst-address=10.1.101.0/24 proposal=office2
```

| Parameter | What it does here |
| --- | --- |
| `name=office2` | Name of the phase 1 settings. |
| `hash-algorithm=sha256` | Hash used to protect phase 1. |
| `enc-algorithm=aes-256` | Cipher used in phase 1. |
| `dh-group=ecp256` | Diffie-Hellman group used to agree on keys. |
| `name=office2` | Name of the phase 2 settings. |
| `auth-algorithms=sha256` | Hash that protects the tunnelled packets. |
| `enc-algorithms=aes-256-cbc` | Cipher that encrypts the tunnelled packets. |
| `pfs-group=ecp256` | Group used for perfect forward secrecy, so each new key is independent of the old ones. |
| `name=office2` | Name of the peer. |
| `exchange-mode=ike2` | Uses the IKEv2 key exchange. |
| `dst-address=10.1.101.0/24` | The remote network behind the other router. |

Full argument list: [`/ip/ipsec/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/profile/#ip-ipsec-profile) · [`/ip/ipsec/proposal`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/proposal/#ip-ipsec-proposal) · [`/ip/ipsec/peer`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/peer/#ip-ipsec-peer) · [`/ip/ipsec/identity`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/identity/#ip-ipsec-identity) · [`/ip/ipsec/policy`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/policy/#ip-ipsec-policy) · Source: [[2a]]

Office 2 is the mirror image. [[2b]]

### NAT and FastTrack

IPsec policies match the original addresses, so traffic between the offices must not be masqueraded. The manual adds a `srcnat` `accept` rule above all other srcnat rules. [[2c]] The default masquerade rule already excludes IPsec with `ipsec-policy=out,none`. [[2c]] FastTrack bypasses IPsec policies, so tunnel traffic must be kept out of FastTrack. [[2d]]

### Firewall

Accept UDP 500 and 4500 (IKE) and ESP from the peer before the input drop rule. [[2e]]

### How it connects

```text
Builds on   M.01 VPN and Tunnel Concepts · H.01 Firewall Concepts and Packet Flow · E.04 NTP, Clock, and Identity
This topic  M.06 IPsec Site-to-Site
Leads to    N.01 WAN Failover
```

## 🧪 Lab Environment

```text
10.1.202.0/24 ─ [Office1] 203.0.113.1 ─── 203.0.113.2 [Office2] ─ 10.1.101.0/24
```

| Item | Value |
| --- | --- |
| Routers | Two CHRs in GNS3, H.02/H.03 firewall |
| Addresses | As in the manual (documentation ranges) |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as one of the two routers. The other one is always a CHR, and it needs a cable to the hAP lite. |

## 💻 Method A — CLI

### Before you start — addresses

Two empty CHRs have no addresses yet. `ether1` is the link between the routers, and `ether2` is the LAN.

Office 1:

```routeros
/ip/address/add address=203.0.113.1/24 interface=ether1
/ip/address/add address=10.1.202.1/24 interface=ether2
/ip/route/add dst-address=0.0.0.0/0 gateway=203.0.113.2
```

Office 2:

```routeros
/ip/address/add address=203.0.113.2/24 interface=ether1
/ip/address/add address=10.1.101.1/24 interface=ether2
/ip/route/add dst-address=0.0.0.0/0 gateway=203.0.113.1
```

| Parameter | What it does here |
| --- | --- |
| `interface` | The interface that gets the address. |
| `dst-address=0.0.0.0/0` | The network this route leads to; `0.0.0.0/0` is the default route. |
| `gateway` | The next hop, or the tunnel interface, that the packets go to. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/route`](https://manual.mikrotik.com/docs/cli-reference/ip/route/#ip-route)

In a real network, the default route points to the provider. It is needed here too: IPsec has no interface of its own, and the router compares a packet with the policies only at the end, after routing. [[3]] Connect a PC to `ether2` on each side, so that the LAN interfaces are running.

### Step 1 — Phase 1 and 2, peer, identity

The first four commands on Office 1, and the mirror on Office 2. [[2a]]

### Step 2 — Policy

The policy line on both sides. [[2a]]

### Step 3 — NAT bypass

Look at your masquerade rule first:

```routeros
/ip/firewall/nat/print where chain=srcnat
```

| What you see | What to do |
| --- | --- |
| A rule with `ipsec-policy=out,none` (default configuration) | Nothing. It leaves the tunnel traffic alone [[2c]] |
| A masquerade rule without it | Add the bypass rule before it [[2c]] |
| No rule (empty CHR) | Nothing. There is no NAT |

The bypass rule on Office 1. On Office 2, swap the two addresses:

```routeros
/ip/firewall/nat/add chain=srcnat action=accept src-address=10.1.202.0/24 dst-address=10.1.101.0/24 comment="IPsec: no NAT" place-before=[find action=masquerade]
```

| Parameter | What it does here |
| --- | --- |
| `chain=srcnat` | Holds the rules that rewrite the source of a connection, applied as packets leave. |
| `action=accept` | Leaves matching packets untranslated; no later NAT rule is checked. |
| `dst-address=10.1.101.0/24` | Packets whose destination address is in `10.1.101.0/24`. |
| `place-before=[find action=masquerade]` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat)

Connections from before the rule keep their NAT. Remove them, or restart the router. [[2c]]

### Step 4 — Firewall

```routeros
/ip/firewall/filter add chain=input action=accept protocol=udp dst-port=500,4500 src-address=203.0.113.2 comment="accept IKE" place-before=[find comment="defconf: drop all not coming from LAN"]
/ip/firewall/filter add chain=input action=accept protocol=ipsec-esp src-address=203.0.113.2 comment="accept IPsec ESP" place-before=[find comment="defconf: drop all not coming from LAN"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=500,4500` | Destination port 500,4500 (IKE and IPsec NAT traversal). |
| `place-before=[find comment="defconf: drop all not coming…` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |
| `protocol=ipsec-esp` | Only ESP packets, the encrypted part of IPsec. |

Full argument list: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

Use the address of the other office on each side. [[2e]] With the firewall of H.02, search for `comment="Drop everything else"`. On an empty CHR nothing is dropped, so skip this step.

### Step 5 — Check

```routeros
/ip/ipsec/active-peers/print
/ip/ipsec/installed-sa/print
/ping 10.1.101.1 src-address=10.1.202.1
```

CLI reference: [`/ip/ipsec/active-peers`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/active-peers/#ip-ipsec-active-peers) · [`/ip/ipsec/installed-sa`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/installed-sa/#ip-ipsec-installed-sa) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · Source: [[2f]]

The peer shows `established`.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Active peer | `established` [[2f]] |
| Installed SAs | Two (one per direction) |
| LAN-to-LAN ping | Works |

## 🔄 Reset Before Method B

On Office 1. On Office 2, the name is `office1`.

```routeros
/ip/ipsec/policy/remove [find peer=office2]
/ip/ipsec/identity/remove [find peer=office2]
/ip/ipsec/peer/remove office2
/ip/ipsec/proposal/remove office2
/ip/ipsec/profile/remove office2
/ip/firewall/nat/remove [find comment="IPsec: no NAT"]
/ip/firewall/filter/remove [find comment~"^accept I"]
```

CLI reference: [`/ip/ipsec/policy`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/policy/#ip-ipsec-policy) · [`/ip/ipsec/identity`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/identity/#ip-ipsec-identity) · [`/ip/ipsec/peer`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/peer/#ip-ipsec-peer) · [`/ip/ipsec/proposal`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/proposal/#ip-ipsec-proposal) · [`/ip/ipsec/profile`](https://manual.mikrotik.com/docs/cli-reference/ip/ipsec/profile/#ip-ipsec-profile) · [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

Remove the policy and the identity first, because they use the peer.

## 🪟 Method B — WinBox (GUI)

### Step 1 — IPsec objects

**IP → IPsec**: Profiles, Proposals, Peers, Identities, Policies tabs, with the same values.

### Step 2 — NAT and firewall

**IP → Firewall → NAT**: accept rule at the top. **Filter Rules**: IKE and ESP.

### Step 3 — Status

**IP → IPsec → Active Peers** and **Installed SAs**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Peer never established | Phase 1 mismatch, wrong secret, IKE blocked | Compare profiles; firewall. [[1b]][[2f]] |
| Log: `AUTHENTICATION_FAILED` or `peer failed to authorize` | The pre-shared keys are different | Set the same `secret` on both sides. [[5a]] |
| Log: `no proposal chosen`; the peer is established, but `PH2-TOTAL` is empty | Phase 2 does not match | Compare the proposals: encryption, authentication, PFS group. [[5a]] |
| Log: `phase1 negotiation failed due to time up` | The IKE packets do not arrive | Check the peer address and UDP 500 and 4500 in the firewall. [[5b]] |
| Established, no traffic | Traffic masqueraded or FastTracked | NAT bypass; FastTrack exclusion. [[2c]] |
| The tunnel is up, but a ping from the router fails | The ping leaves with the public address and does not match the policy | Add `src-address=` with the LAN address of the router. [[2f]] |
| Drops after hours | Clock or lifetime problems | NTP (E.04). [[1a]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- Documentation addresses stand in for public addresses; replace them with your own.

## 🔬 Evidence from My Other Labs

A plain IKEv2 site-to-site tunnel is not recorded yet. Two parts of the lesson were measured elsewhere:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| IPsec around an IPIP tunnel | Peer `established` on both routers; Wireshark showed only ESP and IKE, no private address | [MTCRE LAB-07](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-07%20IPIP%20and%20EoIP%20Tunnels/README.md#-results) |
| NAT exemption between two sites | The counters of the exemption and of masquerade both rise, so site traffic keeps its addresses | [Small Office project](https://github.com/DrBham/Small-Office-Multi-Site-Network-Deployment#readme) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| profile / proposal | Phase 1 / phase 2 [[1a]] |
| peer + identity | Who and how to authenticate [[1a]] |
| policy `tunnel=yes` | Which subnets [[2a]] |
| srcnat accept above masquerade | NAT bypass [[2c]] |

## 💡 Key Takeaways

- Every phase 1 and phase 2 value must match on both ends.
- Keep tunnel traffic away from NAT and FastTrack.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The peer is established, but the LANs cannot reach each other. What do you check first?</b></summary>

NAT. If a rule changes the source address, the packets no longer match the policy. [[2c]]

</details>

<details>
<summary><b>2. You test with `/ping 10.1.101.1` on Office 1, and it fails. The PCs reach each other. Why?</b></summary>

The ping leaves from the public address, which the policy does not cover. Add `src-address=10.1.202.1`. [[2f]]

</details>

<details>
<summary><b>3. Which menu holds the phase 1 algorithms, and which one those of phase 2?</b></summary>

`profile` for phase 1, `proposal` for phase 2. [[1a]]

</details>

<details>
<summary><b>4. Does IPsec add an interface that you can use in a route?</b></summary>

No. IPsec has no logical interface. The policies decide which traffic is encrypted. [[3]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — IPsec](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/): [[1a]] The configuration menus · [[1b]] How IKE works · [[1c]] Encapsulating Security Payload (ESP) · [[1d]] Authentication Header (AH)
2. [RouterOS Manual — IPsec site-to-site](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/): [[2a]] Office 1 · [[2b]] Office 2 · [[2c]] Keep NAT away from the tunnel traffic · [[2d]] Keep FastTrack away from the tunnel traffic · [[2e]] Allow IPsec in the firewall · [[2f]] Check the tunnel
3. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[3]] IPsec policies
4. [RouterOS Manual — L2TP](https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/): [[4]] Protect the tunnel with IPsec
5. [RouterOS Manual — Troubleshooting IPsec](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/troubleshooting/): [[5a]] Messages in the log · [[5b]] "phase1 negotiation failed due to time up"

[1a]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#the-configuration-menus "IPsec › The configuration menus"
[1b]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#how-ike-works "IPsec › How IKE works"
[1c]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#encapsulating-security-payload-esp "IPsec › Encapsulating Security Payload (ESP)"
[1d]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/#authentication-header-ah "IPsec › Authentication Header (AH)"
[2a]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#office-1 "IPsec site-to-site › Office 1"
[2b]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#office-2 "IPsec site-to-site › Office 2"
[2c]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#keep-nat-away-from-the-tunnel-traffic "IPsec site-to-site › Keep NAT away from the tunnel traffic"
[2d]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#keep-fasttrack-away-from-the-tunnel-traffic "IPsec site-to-site › Keep FastTrack away from the tunnel traffic"
[2e]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#allow-ipsec-in-the-firewall "IPsec site-to-site › Allow IPsec in the firewall"
[2f]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/#check-the-tunnel "IPsec site-to-site › Check the tunnel"
[3]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#ipsec-policies "Packet Flow in RouterOS › IPsec policies"
[4]: https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/#protect-the-tunnel-with-ipsec "L2TP › Protect the tunnel with IPsec"
[5a]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/troubleshooting/#messages-in-the-log "Troubleshooting IPsec › Messages in the log"
[5b]: https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/troubleshooting/#phase1-negotiation-failed-due-to-time-up "Troubleshooting IPsec › 'phase1 negotiation failed due to time up'"

---

**Previous:** [M.05 — EoIP and GRE Tunnels](../05-eoip-and-gre-tunnels/README.md) · **Next:** [N.01 — WAN Failover](../../N-load-balancing-and-high-availability/01-wan-failover/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
