<div align="center">

# PPPoE Server, Profiles, and Secrets

*Chapter L — PPP & Hotspot | Topic L.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

C.04 was the customer side of PPPoE. This topic is the provider side: a PPPoE server with user accounts (secrets), profiles that assign addresses and speed limits, and the list of active sessions. It is the basis of many small ISPs and RT/RW networks.

## 🎯 Why This Matters

Per-user login, per-user speed, and the ability to disconnect a user are what a small network provider needs. RouterOS provides all three through PPP profiles and secrets.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [C.04 — WAN via PPPoE Client](../../C-basic-internet-connectivity/04-wan-pppoe-client/README.md) | PPPoE, MTU 1492. |
| [K.01 — Queue Concepts and HTB](../../K-bandwidth-management-and-qos/01-queue-concepts-and-htb/README.md) | Rate limits create queues. |

## 📚 Theory

### Profiles and secrets

| Object | Holds [1] |
| --- | --- |
| Profile (`/ppp/profile`) | Settings shared by many users: `local-address`, `remote-address`, `rate-limit`, `only-one`, `dns-server`, `address-list` |
| Secret (`/ppp/secret`) | One user: name, password, `service`, `profile`, optional fixed `remote-address` |
| Active (`/ppp/active`) | Users connected now |

`local-address` and `remote-address` in a profile can be an address or the name of an IP pool; a secret's address overrides the profile. [1] Settings are combined in the order: secret, then the secret's profile, then the server's default profile. [1]

### Rate limit and sessions

`rate-limit=5M/10M` is upload/download, and the router adds a dynamic simple queue for each connected user. [1] `only-one=yes` refuses a second session of the same user across all PPP servers. [1]

### The PPPoE server

The server runs on the client-facing interface, which must not have an IP address or a DHCP server, or devices could use the network without logging in. [2] The built-in PPP profiles set `change-tcp-mss=yes`, which avoids the 1492-byte MTU problem from C.04. [2]

```routeros
/ip/pool/add name=pppoe-pool ranges=10.0.0.10-10.0.0.100
/ppp/profile/add name=subscribers local-address=10.0.0.1 remote-address=pppoe-pool
/ppp/secret/add name=alice password=Example-pass-1 profile=subscribers service=pppoe
/interface/pppoe-server/server/add service-name=internet interface=ether3 default-profile=subscribers disabled=no
```

Source: [2]

### How it connects

```text
Builds on   C.04 WAN via PPPoE Client · K.01 Queue Concepts and HTB
This topic  L.01 PPPoE Server, Profiles, and Secrets
Leads to    M.04 L2TP over IPsec
```

## 📖 References

1. [RouterOS Manual — PPP AAA](https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/)
2. [RouterOS Manual — PPPoE](https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/)
3. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/)

---

**Previous:** [K.05 — Kid Control](../../K-bandwidth-management-and-qos/05-kid-control/README.md) · **Next:** [L.02 — HotSpot Setup](../02-hotspot-setup/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
