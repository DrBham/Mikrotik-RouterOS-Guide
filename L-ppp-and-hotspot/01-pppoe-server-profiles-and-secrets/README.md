<div align="center">

# PPPoE Server, Profiles, and Secrets

*Chapter L — PPP & Hotspot | Topic L.01*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 8 Tunnels](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=5) — PPP profile, secrets, active connections · [MTCUME › Module 1 PPP](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=2) — PPP profile, PPP secret, IP pool · [MTCUME › Module 3 PPPoE](https://i.mt.lv/cdn/training_pdf/mtcume_outline_2019181161836.pdf#page=3) — PPPoE server configuration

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

| Object | Holds [[1a]] |
| --- | --- |
| Profile (`/ppp/profile`) | Settings shared by many users: `local-address`, `remote-address`, `rate-limit`, `only-one`, `dns-server`, `address-list` |
| Secret (`/ppp/secret`) | One user: name, password, `service`, `profile`, optional fixed `remote-address` |
| Active (`/ppp/active`) | Users connected now |

`local-address` and `remote-address` in a profile can be an address or the name of an IP pool; a secret's address overrides the profile. [[1b]] Settings are combined in the order: secret, then the secret's profile, then the server's default profile. [[1b]]

### Rate limit and sessions

`rate-limit=5M/10M` is upload/download, and the router adds a dynamic simple queue for each connected user. [[1c]] `only-one=yes` refuses a second session of the same user across all PPP servers. [[1d]]

### More settings for one user or many

| Setting | Where | What it does |
| --- | --- | --- |
| `remote-address=10.0.0.5` | Secret | Always the same address for this user [[1e]] |
| `routes="192.168.50.0/24 10.0.0.5 1"` | Secret | Adds a route to the network behind the user while the user is connected [[1e]] |
| `limit-bytes-in`, `limit-bytes-out` | Secret | Disconnects the user after this much upload or download in one session [[1f]] |
| `caller-id` | Secret | Accepts the user only from one address. For PPPoE this is a MAC address in capital letters. [[1g]] |
| `address-list` | Profile | Puts the address of each connected user in a firewall address list [[1h]] |
| `incoming-filter` | Profile | Sends the packets of the user to your own firewall chain [[1i]] |

With many routers, the users can live on a RADIUS server. The router asks it about every user that has no secret of its own. [[1j]]

### The PPPoE server

The server runs on the client-facing interface, which must not have an IP address or a DHCP server, or devices could use the network without logging in. [[2a]] The built-in PPP profiles set `change-tcp-mss=yes`, which avoids the 1492-byte MTU problem from C.04. [[2b]]

```routeros
/ip/pool/add name=pppoe-pool ranges=10.0.0.10-10.0.0.100
/ppp/profile/add name=subscribers local-address=10.0.0.1 remote-address=pppoe-pool
/ppp/secret/add name=alice password=Example-pass-1 profile=subscribers service=pppoe
/interface/pppoe-server/server/add service-name=internet interface=ether3 default-profile=subscribers disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `name=pppoe-pool` | Name of the address pool. |
| `ranges=10.0.0.10-10.0.0.100` | First and last address the pool can hand out. |
| `name=subscribers` | Name of the profile that users refer to. |
| `name=alice` | The user name the client logs in with. |
| `password=Example-pass-1` | The password for that user name. |
| `service-name=internet` | The service name the server answers to; clients may also leave it empty. |
| `interface=ether3` | The interface where the subscribers are connected. |
| `default-profile=subscribers` | The PPP profile used for sessions on this server. |

Full argument list: [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile) · [`/ppp/secret`](https://manual.mikrotik.com/docs/cli-reference/ppp/secret/#ppp-secret) · [`/interface/pppoe-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-server/server/#interface-pppoe-server-server) · Source: [[2a]]

### How it connects

```text
Builds on   C.04 WAN via PPPoE Client · K.01 Queue Concepts and HTB
This topic  L.01 PPPoE Server, Profiles, and Secrets
Leads to    M.04 L2TP over IPsec
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Server | MikroTik hAP lite or a CHR, internet via ether1 or A.03 |
| Client port | ether3, removed from the LAN bridge, no IP |
| Client | Windows laptop (PPPoE dial-up) or a second MikroTik |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | A second CHR is the client. |
| hAP lite | ✅ Yes | The Windows laptop is the client. |

**Topology**

```mermaid
flowchart LR
    UP["Upstream network<br/>home router or phone hotspot"]
    UP ---|"ether1 or A.03"| R["hAP lite<br/>PPPoE server"]
    R ---|"ether3, no IP"| C["Client<br/>Windows PPPoE or MikroTik"]
```

## 💻 Method A — CLI

### Step 1 — Free ether3

```routeros
/interface/bridge/port/remove [find interface=ether3]
```

CLI reference: [`/interface/bridge/port`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/port/#interface-bridge-port)

### Step 2 — Pool, profile, secret, server

Enter the four commands from the theory section. [[2a]]

### Step 3 — Speed and single session

```routeros
/ppp/profile/set subscribers rate-limit=5M/10M only-one=yes dns-server=1.1.1.1
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related src-address=10.0.0.0/24 comment="Subscribers: no FastTrack" place-before=[find comment="defconf: fasttrack"]
/ip/firewall/filter/add chain=forward action=accept connection-state=established,related dst-address=10.0.0.0/24 comment="Subscribers: no FastTrack" place-before=[find comment="defconf: fasttrack"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `connection-state=established,related` | Packets that belong or relate to a connection the router already knows. |
| `src-address=10.0.0.0/24` | Packets whose source address is in `10.0.0.0/24`. |
| `place-before=[find comment="defconf: fasttrack"]` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |
| `dst-address=10.0.0.0/24` | Packets whose destination address is in `10.0.0.0/24`. |

Full argument list: [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

The limit works with a simple queue, and simple queues do not limit FastTracked connections. [[1c]] The two rules accept the packets of the subscribers before the FastTrack rule sees them. [[4]] A changed limit applies when the user connects again. [[1c]]

`dns-server` is sent to the client during the login. [[1k]] Do not enter `10.0.0.1` here: with the default firewall, a subscriber can only ping the router, so its DNS server would not answer. [[1i]]

### Step 4 — NAT and firewall for subscribers

```routeros
/ip/firewall/nat/print where action=masquerade
/ip/firewall/filter/add chain=forward action=drop connection-state=new src-address=10.0.0.0/24 out-interface-list=LAN comment="Subscribers: not into the LAN" place-before=[find comment="defconf: fasttrack"]
```

| Parameter | What it does here |
| --- | --- |
| `action=drop` | Discards the packet without telling the sender. |
| `connection-state=new` | Packets that start a new connection. |
| `out-interface-list=LAN` | Packets about to leave through an interface in the `LAN` list. |

Full argument list: [`/ip/firewall/nat`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/nat/#ip-firewall-nat) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

- **NAT:** nothing to add. The default rule translates everything that leaves through the `WAN` list, also the packets of the subscribers. [[3]] Without the default configuration, create the list and the rule first (C.06).
- **Firewall:** with the default rules, a connected user can reach all devices of the LAN. [[1i]] The drop rule follows the manual's example for a guest network. [[5]]

### Step 5 — Connect a client

On Windows: **Settings → Network & internet → Dial-up → Set up a new connection → Connect to the Internet → Broadband (PPPoE)**, user `alice`. Then on the router:

```routeros
/ppp/active/print
/queue/simple/print
```

CLI reference: [`/ppp/active`](https://manual.mikrotik.com/docs/cli-reference/ppp/active/#ppp-active) · [`/queue/simple`](https://manual.mikrotik.com/docs/cli-reference/queue/simple/#queue-simple) · Source: [[1c]]

The session and its dynamic queue appear.

### Step 6 — Disconnect the user

```routeros
/ppp/active/remove [find name=alice]
```

CLI reference: [`/ppp/active`](https://manual.mikrotik.com/docs/cli-reference/ppp/active/#ppp-active) · Source: [[1l]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Client address | From `10.0.0.10–100` |
| Speed | ~5/10 Mbps |
| Second login as alice | Refused (`only-one`) [[1d]] |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find comment~"^Subscribers"]
/interface/pppoe-server/server/remove [find]
/ppp/secret/remove alice
/ppp/profile/remove subscribers
/ip/pool/remove pppoe-pool
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/pppoe-server/server`](https://manual.mikrotik.com/docs/cli-reference/interface/pppoe-server/server/#interface-pppoe-server-server) · [`/ppp/secret`](https://manual.mikrotik.com/docs/cli-reference/ppp/secret/#ppp-secret) · [`/ppp/profile`](https://manual.mikrotik.com/docs/cli-reference/ppp/profile/#ppp-profile) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Pool and profile

**IP → Pool → +**; **PPP → Profiles → +**: Local Address `10.0.0.1`, Remote Address `pppoe-pool`, DNS Server `1.1.1.1`; Limits tab: Rate Limit `5M/10M`, Only One `yes`.

### Step 2 — Secret

**PPP → Secrets → +**: Name, Password, Service `pppoe`, Profile `subscribers`.

### Step 3 — Server

**PPP → PPPoE Servers → +**: Service Name `internet`, Interface `ether3`, Default Profile `subscribers`. Then add the three filter rules of Method A under **IP → Firewall → Filter Rules** and drag them above the FastTrack rule.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli), using **PPP → Active Connections**.

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Client cannot find the server | Wrong interface, or ether3 still in the bridge | Step 1. |
| Users bypass login | ether3 has an IP or DHCP | Remove them. [[2a]] |
| Some websites hang | MTU 1492 | Use a profile with `change-tcp-mss=yes`. [[2b]] |
| The speed is not limited | FastTrack takes the connections, or the user was connected before the change | Check the two rules of Step 3, then connect again. [[1c]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The client is a laptop or a second MikroTik on one port, not a real access network with many subscribers.

## 🔬 Evidence from My Other Labs

The same server setup ran on CHR, with a second CHR as the client:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Login with the right service name | Connected; the client got `10.10.10.20` from the pool and a default route | [MTCNA LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-11%20PPPoE%20and%20Tunnels/README.md) |
| Client asks for a service name that does not exist | Status `connecting...`, no session, no default route | [MTCNA LAB-11](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-11%20PPPoE%20and%20Tunnels/README.md) |
| Largest packet on the PPPoE link | 1492 bytes pass, 1493 bytes fail | [MTCRE LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCRE/blob/main/LAB-09%20SSTP%20and%20PPPoE%20Links/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Profile | Shared settings, pools, `rate-limit` [[1c]] |
| Secret | One user account [[1k]] |
| `/ppp/active` | Who is connected; remove to disconnect [[1l]] |
| Server interface | No IP, no DHCP [[2a]] |

## 💡 Key Takeaways

- Profiles hold policy, secrets hold users.
- Each connected user gets a dynamic queue from `rate-limit`.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The profile has a pool, and Alice's secret has `remote-address=10.0.0.5`. Which address does she get?</b></summary>

`10.0.0.5`. The secret has the highest priority. [[1b]]

</details>

<details>
<summary><b>2. Why must `ether3` have no IP address and no DHCP server?</b></summary>

A device could then use the network without a login. [[2a]]

</details>

<details>
<summary><b>3. Ping works on the subscriber's laptop, but some web pages never finish loading. What do you check first?</b></summary>

The MTU. A PPPoE link carries 1492 bytes, so larger packets do not pass. `change-tcp-mss=yes` in the profile helps TCP. [[2b]]

</details>

<details>
<summary><b>4. A profile has the value `default` in one of its fields. Where does the real value come from?</b></summary>

From the default profile of the PPPoE server. [[1b]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — PPP AAA](https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/): [[1a]] top of the page · [[1b]] How the settings are combined · [[1c]] Limit the speed · [[1d]] Allow one session for each user · [[1e]] Give a user a fixed address and a route · [[1f]] Limit the traffic of a session · [[1g]] Restrict where a user connects from · [[1h]] Put the addresses of users in an address list · [[1i]] Filter the traffic of users · [[1j]] Authenticate users with RADIUS · [[1k]] Create a profile and a user · [[1l]] See and disconnect users
2. [RouterOS Manual — PPPoE](https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/): [[2a]] Run a PPPoE server · [[2b]] Send full-size packets
3. [RouterOS Manual — NAT](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/): [[3]] Masquerade
4. [RouterOS Manual — Packet Flow in RouterOS](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/): [[4]] Exclude a host from FastTrack
5. [RouterOS Manual — Firewall Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[5]] Keep a guest network away from the local network

[1a]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/ "PPP AAA › top of the page"
[1b]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#how-the-settings-are-combined "PPP AAA › How the settings are combined"
[1c]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#limit-the-speed "PPP AAA › Limit the speed"
[1d]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#allow-one-session-for-each-user "PPP AAA › Allow one session for each user"
[1e]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#give-a-user-a-fixed-address-and-a-route "PPP AAA › Give a user a fixed address and a route"
[1f]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#limit-the-traffic-of-a-session "PPP AAA › Limit the traffic of a session"
[1g]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#restrict-where-a-user-connects-from "PPP AAA › Restrict where a user connects from"
[1h]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#put-the-addresses-of-users-in-an-address-list "PPP AAA › Put the addresses of users in an address list"
[1i]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#filter-the-traffic-of-users "PPP AAA › Filter the traffic of users"
[1j]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#authenticate-users-with-radius "PPP AAA › Authenticate users with RADIUS"
[1k]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#create-a-profile-and-a-user "PPP AAA › Create a profile and a user"
[1l]: https://manual.mikrotik.com/docs/authentication-authorization-accounting/ppp-aaa/#see-and-disconnect-users "PPP AAA › See and disconnect users"
[2a]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#run-a-pppoe-server "PPPoE › Run a PPPoE server"
[2b]: https://manual.mikrotik.com/docs/virtual-private-networks/pppoe/#send-full-size-packets "PPPoE › Send full-size packets"
[3]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/nat/#masquerade "NAT › Masquerade"
[4]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/packet-flow-in-routeros/#exclude-a-host-from-fasttrack "Packet Flow in RouterOS › Exclude a host from FastTrack"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#keep-a-guest-network-away-from-the-local-network "Firewall Filter › Keep a guest network away from the local network"

---

**Previous:** [K.05 — Kid Control](../../K-bandwidth-management-and-qos/05-kid-control/README.md) · **Next:** [L.02 — HotSpot Setup](../02-hotspot-setup/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
