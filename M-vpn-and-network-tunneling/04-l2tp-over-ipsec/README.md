<div align="center">

# L2TP over IPsec

*Chapter M — VPN & Network Tunneling | Topic M.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Status](https://img.shields.io/badge/Status-Draft-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [References](#-references)

**Tested on:** not yet · **Evidence:** draft; the lab has not been run

</div>

> [!NOTE]
> **Draft.** Screenshots and lab results are not recorded yet. Every `TODO` must be replaced with real lab evidence before publishing.

## 📝 Overview

L2TP is a PPP-based tunnel that Windows, macOS, Android, and iOS support without extra apps. On its own it does not encrypt, so it is combined with IPsec. This topic builds an L2TP/IPsec server with PPP accounts from L.01 and a MikroTik client.

## 🎯 Why This Matters

When installing an app is not possible, L2TP/IPsec is often the VPN that works out of the box. It also reuses everything learned about PPP profiles and secrets.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [L.01 — PPPoE Server, Profiles, and Secrets](../../L-ppp-and-hotspot/01-pppoe-server-profiles-and-secrets/README.md) | PPP profiles and secrets. |
| [M.01 — VPN and Tunnel Concepts](../01-vpn-and-tunnel-concepts/README.md) | Encryption and MTU. |

## 📚 Theory

### Server and client

The manual's server: a pool, a PPP profile, a secret with `service=l2tp`, and the L2TP server enabled. [1]

```routeros
/ip/pool/add name=vpn-pool ranges=10.0.0.10-10.0.0.100
/ppp/profile/add name=vpn local-address=10.0.0.1 remote-address=vpn-pool
/ppp/secret/add name=alice password=Example-pass-1 profile=vpn service=l2tp
/interface/l2tp-server/server/set enabled=yes default-profile=vpn
```

A RouterOS client [1]:

```routeros
/interface/l2tp-client/add name=l2tp-office connect-to=203.0.113.1 user=alice password=Example-pass-1 disabled=no
```

### Adding IPsec

L2TP does not encrypt traffic, so the manual recommends IPsec on untrusted paths. [1] With `use-ipsec`, the server and client build the IPsec configuration themselves; both need the same `ipsec-secret`. [1] `use-ipsec=yes` accepts clients with or without IPsec; `required` refuses clients without it. [1]

```routeros
/interface/l2tp-server/server/set use-ipsec=required ipsec-secret=Example-ipsec-secret-1
/interface/l2tp-client/set l2tp-office use-ipsec=yes ipsec-secret=Example-ipsec-secret-1
```

[1]

### Firewall

The server's input chain must accept IKE (UDP 500 and 4500), ESP, and UDP 1701 when it comes through IPsec. [1]

### MTU

The default L2TP MTU is 1450. [1]

### How it connects

```text
Builds on   L.01 PPPoE Server, Profiles, and Secrets · M.01 VPN and Tunnel Concepts
This topic  M.04 L2TP over IPsec
Leads to    M.05 EoIP and GRE Tunnels
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Server | CHR or hAP lite, `TODO` version, H.02 firewall |
| Client | Second CHR (or Windows built-in VPN client) |
| Server address | Documentation address `203.0.113.1` in commands; replace with yours |

**Topology**

```mermaid
flowchart LR
    C["Client<br/>second CHR or Windows"] ---|"L2TP/IPsec"| S["Server<br/>CHR or hAP lite, 203.0.113.1"]
    S --- LAN["Server LAN"]
```

## 💻 Method A — CLI

### Step 1 — Server

Enter the four server commands. [1]

`TODO` 📷 *Screenshot pending:* `images/cli/01-server.png`

### Step 2 — Require IPsec

```routeros
/interface/l2tp-server/server/set use-ipsec=required ipsec-secret=Example-ipsec-secret-1
```

[1]

> [!CAUTION]
> **Privacy:** use your own secrets and cover them. See the [privacy checklist](../../TOPIC-TEMPLATE.md#screenshot--privacy-checklist).

`TODO` 📷 *Screenshot pending:* `images/cli/02-ipsec.png`

### Step 3 — Firewall

```routeros
/ip/firewall/filter add chain=input action=accept protocol=udp dst-port=500,4500 in-interface-list=WAN comment="accept IKE" place-before=0
/ip/firewall/filter add chain=input action=accept protocol=ipsec-esp in-interface-list=WAN comment="accept IPsec ESP" place-before=0
/ip/firewall/filter add chain=input action=accept protocol=udp dst-port=1701 ipsec-policy=in,ipsec in-interface-list=WAN comment="accept L2TP over IPsec" place-before=0
```

[1] The manual places them before the default drop rule; `place-before=0` puts them at the top of the list.

`TODO` 📷 *Screenshot pending:* `images/cli/03-firewall.png`

### Step 4 — Client and test

On the client router:

```routeros
/interface/l2tp-client/add name=l2tp-office connect-to=203.0.113.1 user=alice password=Example-pass-1 use-ipsec=yes ipsec-secret=Example-ipsec-secret-1 disabled=no
```

On the server:

```routeros
/ppp/active/print
/ip/ipsec/active-peers/print
```

[1][2]

`TODO` 📷 *Screenshot pending:* `images/cli/04-test.png`

### Verify (CLI)

| Check | Expected result | Actual result |
| --- | --- | --- |
| `/ppp/active` | alice connected | `TODO` |
| IPsec active peer | Present | `TODO` |
| Client without IPsec | Refused (`required`) [1] | `TODO` |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find comment~"IKE|ESP|L2TP"]
/interface/l2tp-server/server/set enabled=no use-ipsec=no
/ppp/secret/remove alice
/ppp/profile/remove vpn
/ip/pool/remove vpn-pool
```

On the client: `/interface/l2tp-client/remove l2tp-office`.

## 🪟 Method B — WinBox (GUI)

> [!NOTE]
> `TODO` confirm each menu name against WinBox v4 while taking the screenshots.

### Step 1 — Pool, profile, secret

As in L.01, with Service `l2tp`.

`TODO` 📷 *Screenshot pending:* `images/gui/01-ppp.png`

### Step 2 — L2TP server

**PPP → Interface → L2TP Server**: Enabled, Default Profile `vpn`, Use IPsec `required`, IPsec Secret.

`TODO` 📷 *Screenshot pending:* `images/gui/02-server.png`

### Step 3 — Firewall and client

Firewall rules as in Method A; on Windows: **Settings → VPN → Add**, type L2TP/IPsec with pre-shared key.

`TODO` 📷 *Screenshot pending:* `images/gui/03-client.png`

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 📊 Results

Not recorded yet. After the lab run, this section lists the measured results with the RouterOS version and the date. Until then, the expected results in the verification tables show what the lab should produce.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| No IPsec peer | UDP 500/4500 or ESP blocked | Firewall rules. [1] |
| IPsec up, L2TP fails | UDP 1701 rule missing | Third rule. [1] |
| Large transfers stall | MTU 1450 | MSS clamping. [1] |

## 🚧 Limitations

- **Draft:** the steps follow the cited manual pages but have not been run in this lab yet.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- L2TP without IPsec does not encrypt traffic; this lesson requires IPsec.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/interface/l2tp-server/server/set enabled=yes` | L2TP server [1] |
| `use-ipsec=required ipsec-secret=` | Encrypted only [1] |
| Accept UDP 500, 4500, ESP, 1701 | Firewall [1] |
| `/ppp/active`, `/ip/ipsec/active-peers` | Status [1][2] |

## 💡 Key Takeaways

- Never run L2TP without IPsec on the internet.
- L2TP users are ordinary PPP secrets.

## 📖 References

1. [RouterOS Manual — L2TP](https://manual.mikrotik.com/docs/virtual-private-networks/l2tp/)
2. [RouterOS Manual — IPsec site-to-site](https://manual.mikrotik.com/docs/virtual-private-networks/ipsec/site-to-site/)

---

**Previous:** [M.03 — WireGuard Road Warrior](../03-wireguard-road-warrior/README.md) · **Next:** [M.05 — EoIP and GRE Tunnels](../05-eoip-and-gre-tunnels/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
