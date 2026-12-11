<div align="center">

# Virtual AP Guest Network

*Chapter F — Wireless Networking | Topic F.04*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 5 Wireless](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=4) — client isolation · [MTCWE › Module 4 Wireless Advanced Settings](https://i.mt.lv/cdn/training_pdf/mtcwe_outline_2019181161836.pdf#page=1) — virtual AP

</div>

## 📝 Overview

One radio can broadcast more than one network. This topic creates a second SSID for guests on a virtual AP, gives it its own subnet and DHCP server, and stops guests from reaching the main LAN.

## 🎯 Why This Matters

Guests, smart TVs, and IoT devices should reach the internet without seeing your computers. A separate SSID with its own subnet is the simplest way to do that on a single router, and it previews the segmentation ideas of Chapter J.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [F.02 — Wireless Security Profiles](../02-wireless-security-profiles/README.md) | One profile per network. |
| [C.05 — LAN Bridge, IP, and DHCP Server](../../C-basic-internet-connectivity/05-lan-bridge-ip-and-dhcp-server/README.md) | Building a subnet with DHCP. |
| [B.11 — Static IP Configuration](../../B-network-fundamentals/11-static-ip-configuration/README.md) | A second subnet on the router. |

## 📚 Theory

### Virtual AP

A virtual wireless interface is created with `master-interface` set to a physical radio; it shares the radio but has its own SSID and settings. [[1]] The master must be in `ap-bridge`, `bridge`, `station`, or `wds-slave` mode. [[6]] The manual's Virtual AP example:

```routeros
/interface wireless add mode=ap-bridge master-interface=wlan1 ssid=guests security-profile=guests
```

| Parameter | What it does here |
| --- | --- |
| `mode=ap-bridge` | Runs the interface as an access point. |
| `ssid=guests` | The network name that devices see. |
| `security-profile=guests` | The security profile that holds the password. |

Full argument list: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[1]]

The guest network uses the same channel as the main one, because it is the same radio.

### Keeping guests apart

The guest interface gets its own address and DHCP server, outside the LAN bridge (B.11, C.05). It can reach the internet through the same NAT rule if the rule matches it. The default firewall does not separate the networks behind the router from each other. [[2a]] A rule in the `forward` chain has to drop the traffic from the guest interface to everything except the internet. Filter rules are checked top to bottom and the first match decides. [[2b]]

### Guests and other guests

The firewall rules do not separate the guest devices from each other. [[2a]] Two phones on the same SSID talk through the radio, not through the IP firewall. The access point can stop that with `default-forwarding=no` [[6]]:

```routeros
/interface/wireless/set wlan-guest default-forwarding=no
```

CLI reference: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless)

Phones still reach the router and the internet, but not each other.

### How it connects

```text
F.04 separate SSID + subnet ──► Chapter H forward-chain rules ──► Chapter J VLANs for wired guests
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| Device | MikroTik hAP lite (RB941-2nD) |
| Starting state | F.02 complete, ether1 uplink, default firewall and NAT |
| Guest subnet | `192.168.99.1/24` |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ❌ No | A CHR has no radio. |
| hAP lite | ✅ Yes | Follow the steps as written. |

**Topology**

```mermaid
flowchart LR
    UP["Home router"] ---|"ether1"| R["hAP lite"]
    R -.-|"wlan1, main SSID<br/>192.168.88.0/24"| PH["Phone"]
    R -.-|"virtual AP, guest SSID<br/>192.168.99.1/24"| G["Guest phone"]
```

## 💻 Method A — CLI

### Step 1 — Guest security profile

```routeros
/interface/wireless/security-profiles add name=guests authentication-types=wpa2-psk mode=dynamic-keys wpa2-pre-shared-key="GUEST_PASSWORD"
```

| Parameter | What it does here |
| --- | --- |
| `authentication-types=wpa2-psk` | Accepts WPA2 with a shared password only. |
| `mode=dynamic-keys` | Uses WPA-style keys, which the devices negotiate for each session. |
| `wpa2-pre-shared-key="GUEST_PASSWORD"` | The Wi-Fi password that guests type in. |

Full argument list: [`/interface/wireless/security-profiles`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles) · Source: [[3]]

### Step 2 — Virtual AP

```routeros
/interface/wireless add name=wlan-guest mode=ap-bridge master-interface=wlan1 ssid=LAB-Guest security-profile=guests disabled=no
```

| Parameter | What it does here |
| --- | --- |
| `ssid=LAB-Guest` | The network name that devices see. |

Full argument list: [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · Source: [[1]]

This is the manual's form with a `name` added. `disabled=no` is a general `add` parameter that sets whether the new item starts enabled. [[5]]

### Step 3 — Address and DHCP

```routeros
/ip/address/add address=192.168.99.1/24 interface=wlan-guest
/ip/pool/add name=pool-guest ranges=192.168.99.10-192.168.99.254
/ip/dhcp-server/network/add address=192.168.99.0/24 gateway=192.168.99.1 dns-server=192.168.99.1
/ip/dhcp-server/add address-pool=pool-guest interface=wlan-guest name=dhcp-guest
```

| Parameter | What it does here |
| --- | --- |
| `ranges=192.168.99.10-192.168.99.254` | First and last address the pool can hand out. |
| `gateway=192.168.99.1` | Default gateway sent to clients (DHCP option 3). |
| `dns-server=192.168.99.1` | DNS server sent to clients (DHCP option 6). |
| `address-pool=pool-guest` | The pool that clients get their addresses from. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · Source: [[4]]

### Step 4 — Block guests from the LAN

```routeros
/interface/list/add name=GUEST
/interface/list/member/add list=GUEST interface=wlan-guest
/ip/firewall/filter/add chain=forward action=drop connection-state=new in-interface-list=GUEST out-interface-list=!WAN comment="Guests reach only the internet" place-before=[find comment="defconf: fasttrack"]
/ip/firewall/filter/add chain=input action=accept protocol=udp dst-port=53 in-interface-list=GUEST comment="DNS for guests" place-before=[find comment="defconf: drop all not coming from LAN"]
/ip/firewall/filter/add chain=input action=accept protocol=tcp dst-port=53 in-interface-list=GUEST comment="DNS for guests" place-before=[find comment="defconf: drop all not coming from LAN"]
```

| Parameter | What it does here |
| --- | --- |
| `chain=forward` | Checks packets that pass through the router. |
| `action=drop` | Discards the packet without telling the sender. |
| `connection-state=new` | Packets that start a new connection. |
| `in-interface-list=GUEST` | Packets that arrive on an interface in the `GUEST` list. |
| `out-interface-list=!WAN` | Packets about to leave through an interface outside the `WAN` list. |
| `place-before` | Inserts the rule above the one that `find` selects, because the first matching rule decides. |
| `chain=input` | Checks packets addressed to the router itself. |
| `action=accept` | Lets the packet through; later rules in the chain are not checked. |
| `protocol=udp` | Only UDP packets. |
| `dst-port=53` | Destination port 53 (DNS). |
| `protocol=tcp` | Only TCP packets. |

Full argument list: [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter)

This is the manual's guest example with this lab's interface. [[2a]]

- The **forward** rule drops new connections from guests to everything that is not in the `WAN` list. The LAN can still open connections to guest devices, because the rule matches only new connections. [[2a]]
- The two **input** rules let guests use the router's DNS server. Without them, the default rule drops the queries, because `wlan-guest` is not in the `LAN` list. [[2a]] Leave it out of that list.
- The DHCP server needs no rule. [[2a]]

Also check that the masquerade rule does not limit `src-address` to `192.168.88.0/24` (C.06).

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| Phone on `LAB-Guest` | `192.168.99.x` |
| Guest browses | Works |
| Guest pings a LAN PC | Fails: the forward rule drops it |
| Guest pings `192.168.88.1` | Replies: ICMP to the router is accepted [[7a]] |
| Guest opens WinBox or WebFig on `192.168.88.1` | Fails: not in the `LAN` list [[7b]] |

## 🔄 Reset Before Method B

```routeros
/ip/firewall/filter/remove [find comment="Guests reach only the internet"]
/ip/firewall/filter/remove [find comment="DNS for guests"]
/interface/list/member/remove [find list=GUEST]
/interface/list/remove GUEST
/ip/dhcp-server/remove dhcp-guest
/ip/dhcp-server/network/remove [find address=192.168.99.0/24]
/ip/pool/remove pool-guest
/ip/address/remove [find interface=wlan-guest]
/interface/wireless/remove wlan-guest
/interface/wireless/security-profiles/remove guests
```

CLI reference: [`/ip/firewall/filter`](https://manual.mikrotik.com/docs/cli-reference/ip/firewall/filter/#ip-firewall-filter) · [`/interface/list/member`](https://manual.mikrotik.com/docs/cli-reference/interface/list/member/#interface-list-member) · [`/interface/list`](https://manual.mikrotik.com/docs/cli-reference/interface/list/#interface-list) · [`/ip/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/#ip-dhcp-server) · [`/ip/dhcp-server/network`](https://manual.mikrotik.com/docs/cli-reference/ip/dhcp-server/network/#ip-dhcp-server-network) · [`/ip/pool`](https://manual.mikrotik.com/docs/cli-reference/ip/pool/#ip-pool) · [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/interface/wireless`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless) · [`/interface/wireless/security-profiles`](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/security-profiles/#interface-wireless-security-profiles)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Virtual AP

**Wireless → + → Virtual**: Master Interface `wlan1`, Mode `ap bridge`, SSID `LAB-Guest`, Security Profile `guests`.

### Step 2 — Address and DHCP

**IP → Addresses → +** on `wlan-guest`, then **IP → DHCP Server → DHCP Setup** on `wlan-guest`.

### Step 3 — Firewall rule

1. **Interfaces → Interface List**: add the list `GUEST` with the member `wlan-guest`.
2. **IP → Firewall → Filter Rules → +**: Chain `forward`, In. Interface List `GUEST`, Out. Interface List `!WAN`, Connection State `new`, Action `drop`. Drag it above the FastTrack rule.
3. Add two `input` rules, protocol `udp` and `tcp`, Dst. Port `53`, In. Interface List `GUEST`, Action `accept`. Drag them above "drop all not coming from LAN".

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Guest gets no address | DHCP server not on `wlan-guest` | Check the server interface. |
| Guest has an address, but no page opens | DNS dropped by the input chain | Check the counters of the two DNS rules. [[2a]] |
| Guest cannot even ping `8.8.8.8` | NAT limited to the LAN subnet, or the uplink is not in the `WAN` list [[2a]] | Check the NAT rule and `/interface/list/member/print`. |
| Guest can still reach the LAN | Drop rule below an accept rule | Move it up; first match wins. [[2b]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- The guest network shares the one 2.4 GHz radio with the main network, so both share its airtime.

## 🔬 Evidence from My Other Labs

Client isolation was measured with two phones on my hAP lite:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| Phone 1 to phone 2 with isolation | 100% loss | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |
| Both phones to the router with isolation | 0% loss | [MTCNA LAB-13](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-13%20Wireless%20with%20hAP%20lite/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `master-interface=wlan1` | Virtual AP on the same radio [[1]] |
| Own subnet + DHCP | Guests separated at layer 3 |
| `forward` drop from `GUEST` to `!WAN` | Guests reach only the internet [[2a]] |
| `input` accept port 53 from `GUEST` | DNS for guests [[2a]] |

## 💡 Key Takeaways

- A virtual AP gives a second SSID without a second radio.
- Separation comes from the subnet plus a forward-chain drop rule.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. Why must `wlan-guest` not be in the `LAN` list?</b></summary>

The default input rule drops everything that is not from `LAN`. That rule keeps guests away from WinBox and WebFig. [[2a]]

</details>

<details>
<summary><b>2. Guests have an address and can ping `8.8.8.8`, but no page opens. Which rules do you check?</b></summary>

The two input rules for port 53. The guests use the router as their DNS server. [[2a]]

</details>

<details>
<summary><b>3. Can a PC in the LAN open a connection to a printer in the guest network?</b></summary>

Yes. The drop rule only matches new connections that come from the guest side. [[2a]]

</details>

<details>
<summary><b>4. Can the guest SSID use another channel than the main SSID?</b></summary>

No. The virtual AP shares the physical radio of its master interface. [[1]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Wireless Interface](https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/): [[1]] Virtual AP
2. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[2a]] Keep a guest network away from the local network · [[2b]] Chains and rule order
3. [RouterOS Manual — First Time Configuration](https://manual.mikrotik.com/docs/getting-started/first-time-configuration): [[3]] Setting up Wireless / WiFi
4. [RouterOS Manual — DHCP Server](https://manual.mikrotik.com/docs/network-management/dhcp/server/): [[4]] Manual configuration
5. [RouterOS Manual — Scripting](https://manual.mikrotik.com/docs/developer-guides/scripting/): [[5]] Common commands
6. [RouterOS CLI Reference — interface/wireless](https://manual.mikrotik.com/docs/cli-reference/interface/wireless/): [[6]] interface/wireless
7. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[7a]] defconf: accept ICMP · [[7b]] defconf: drop all not coming from LAN

[1]: https://manual.mikrotik.com/docs/wireless/abgn/wireless-interface/#virtual-ap "Wireless Interface › Virtual AP"
[2a]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#keep-a-guest-network-away-from-the-local-network "Filter › Keep a guest network away from the local network"
[2b]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#chains-and-rule-order "Filter › Chains and rule order"
[3]: https://manual.mikrotik.com/docs/getting-started/first-time-configuration#setting-up-wireless--wifi "First Time Configuration › Setting up Wireless / WiFi"
[4]: https://manual.mikrotik.com/docs/network-management/dhcp/server/#manual-configuration "DHCP Server › Manual configuration"
[5]: https://manual.mikrotik.com/docs/developer-guides/scripting/#common-commands "Scripting › Common commands"
[6]: https://manual.mikrotik.com/docs/cli-reference/interface/wireless/#interface-wireless "interface/wireless › interface/wireless"
[7a]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20accept%20ICMP "default configuration script, router mode › defconf: accept ICMP"
[7b]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20drop%20all%20not%20coming%20from%20LAN "default configuration script, router mode › defconf: drop all not coming from LAN"

---

**Previous:** [F.03 — Access List and Connect List](../03-access-list-and-connect-list/README.md) · **Next:** [F.05 — CAPsMAN (Legacy Wireless)](../05-capsman-legacy/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
