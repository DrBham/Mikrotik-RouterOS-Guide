<div align="center">

# DHCPv6 Prefix Delegation

*Chapter P — IPv6 Networking | Topic P.03*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCIPv6E › Module 6 Interoperability](https://i.mt.lv/cdn/training_pdf/mtcipv6e_outline_2019181161836.pdf#page=4) — IPv6 pool, DHCPv6 prefix delegation client

</div>

## 📝 Overview

ISPs that offer IPv6 usually delegate a whole prefix to the customer router with DHCPv6. The router keeps it in a pool and carves `/64` subnets for its LANs, which clients then configure with SLAAC. This topic builds that chain, with a CHR playing the ISP.

## 🎯 Why This Matters

This is how real home and office IPv6 works. Without prefix delegation, the router has nothing to advertise to its LAN.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [P.02 — Neighbor Discovery and SLAAC](../02-neighbor-discovery-and-slaac/README.md) | Advertising a `/64`. |
| [B.09 — DHCP Concepts](../../B-network-fundamentals/09-dhcp-concepts/README.md) | DHCP in IPv4. |

## 📚 Theory

### Prefix delegation

DHCPv6 provides a mechanism to delegate IPv6 prefixes automatically. [[1]] With `request=prefix`, the RouterOS DHCPv6 client puts the delegated prefix into a pool named by `pool-name`. [[2a]][[3]] `pool-prefix-length` sets the size of the pieces taken from it; it must be equal to or longer than the received prefix. [[3]]

### Using the pool

An address with `from-pool` takes a subnet from the pool: `::1/64` becomes `<prefix>::1/64`. [[4]] With `advertise=yes`, LAN clients use it for SLAAC (P.02). [[4]]

### When the prefix changes

The pool lives as long as the delegated prefix and is extended with every renewal. [[2a]] The addresses made from it and the advertisements take over these lifetimes. When the prefix ends, the hosts stop using their old addresses by themselves. [[10]] That is why you should never type a delegated prefix into an address by hand: use `from-pool`.

### Default route

DHCPv6 itself does not provide a gateway; `add-default-route=yes` on the DHCPv6 client adds `::/0` towards the DHCPv6 server, and it is off by default. [[3]] The route can also come from the router advertisement of the ISP, but a RouterOS router that forwards IPv6 ignores advertisements by default. Set `accept-router-advertisements=yes` in `/ipv6/settings` if your ISP works this way. [[8]]

### The numbers in this lab

| Who | Prefix | What it holds |
| --- | --- | --- |
| ISP pool | `2001:db8::/60` | 4 customers with a `/62` each |
| One customer | A `/62`, for example `2001:db8::/62` | 4 LANs with a `/64` each |
| One LAN | A `/64`, for example `2001:db8:0:1::/64` | All devices of this LAN |

The pool of the ISP sets the size of a customer: `prefix-length=62`. [[6a]] The customer router sets the size of a LAN: `pool-prefix-length=64`. [[2b]] When the ISP router delegates a prefix, it also adds a route to it, so the answers find their way back. [[6b]]

### How it connects

```text
Builds on   P.02 Neighbor Discovery and SLAAC · B.09 DHCP Concepts
This topic  P.03 DHCPv6 Prefix Delegation
Leads to    P.04 IPv6 Firewall
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| ISP | CHR R1, `ether2` to the customer |
| Customer | hAP lite or a second CHR; WAN `ether1`, LAN `bridge` |
| Prefix | `2001:db8::/60` (documentation), one `/62` for each customer |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs: the ISP and the customer. |
| hAP lite | ⚠️ Partly | Only as the customer. The ISP is always a CHR, and it needs a cable to the hAP lite. |

**Topology**

```mermaid
flowchart LR
    ISP["ISP: CHR R1<br/>ether2, pool 2001:db8::/60"] ---|"DHCPv6-PD"| CE["Customer router<br/>ether1 (WAN)"]
    CE ---|"bridge, /64 from pool"| PC["Laptop<br/>SLAAC"]
```

A CHR has no `bridge` yet. Create it and add the port of the PC: `/interface/bridge/add name=bridge` and `/interface/bridge/port/add bridge=bridge interface=ether2`.

> [!IMPORTANT]
> The default configuration of a hAP lite drops forwarded packets with addresses from `2001:db8::/32`, because this range is only for documentation. [[9]] For this lab, disable that one entry on the customer router:
>
> `/ipv6/firewall/address-list/disable [find comment="defconf: documentation"]`
>
> An empty CHR has no such entry.

## 💻 Method A — CLI

### Step 1 — ISP side

On R1:

```routeros
/ipv6/pool/add name=customers prefix=2001:db8::/60 prefix-length=62
/ipv6/dhcp-server/add name=server1 interface=ether2 prefix-pool=customers lease-time=3m
```

A lease time of 3 minutes lets you watch the renewals, because the client renews after half of it. The default is 3 days. [[7]]

Give R1 a network that plays the internet, so that you can test later:

```routeros
/interface/bridge/add name=internet
/ipv6/address/add address=2001:db8:ffff::1/64 interface=internet advertise=no
```

| Parameter | What it does here |
| --- | --- |
| `prefix-pool=customers` | The pool that customer prefixes are taken from. |
| `lease-time=3m` | How long a delegated prefix is valid; three minutes keeps the lab quick to test. |

Full argument list: [`/ipv6/pool`](https://manual.mikrotik.com/docs/cli-reference/ipv6/pool/#ipv6-pool) · [`/ipv6/dhcp-server`](https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-server/#ipv6-dhcp-server) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge) · [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address)

### Step 2 — DHCPv6 client

On the customer router:

```routeros
/ipv6/dhcp-client/add interface=ether1 request=prefix pool-name=my-ipv6 pool-prefix-length=64 add-default-route=yes
/ipv6/dhcp-client/print
/ipv6/pool/print
/ipv6/route/print where dst-address=::/0
```

CLI reference: [`/ipv6/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-client/#ipv6-dhcp-client) · [`/ipv6/pool`](https://manual.mikrotik.com/docs/cli-reference/ipv6/pool/#ipv6-pool) · [`/ipv6/route`](https://manual.mikrotik.com/docs/cli-reference/ipv6/route/#ipv6-route)

The status is `bound`, the received prefix is a `/62`, and there is a dynamic pool `my-ipv6`. [[2b]] The default route points to R1.

### Step 3 — LAN address from the pool

```routeros
/ipv6/address/add address=::1/64 from-pool=my-ipv6 interface=bridge advertise=yes
/interface/bridge/add name=guest
/ipv6/address/add address=::1/64 from-pool=my-ipv6 interface=guest advertise=yes
/ipv6/address/print
```

CLI reference: [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge)

Each address takes its own `/64` from the pool. The prefix comes from the pool, and `::1` comes from the command. [[4]] The bridge `guest` stands for a second LAN and needs no port for this test.

### Step 4 — Check on R1 and the laptop

On R1:

```routeros
/ipv6/dhcp-server/binding/print
/ipv6/route/print
```

CLI reference: [`/ipv6/dhcp-server/binding`](https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-server/binding/#ipv6-dhcp-server-binding) · [`/ipv6/route`](https://manual.mikrotik.com/docs/cli-reference/ipv6/route/#ipv6-route)

The binding shows the delegated prefix. The route list has a dynamic route to it through the customer router. [[6a]]

On the laptop:

```powershell
ipconfig
ping 2001:db8:ffff::1
```

The laptop has a `2001:db8:…` address, and R1 answers. No NAT is involved: R1 sees the address of the laptop itself.

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| DHCPv6 client | `bound` [[3]] |
| Pool | Dynamic `my-ipv6` |
| LAN address | `2001:db8:…::1/64` |
| Laptop | Global address by SLAAC |
| Laptop pings `2001:db8:ffff::1` | Replies |

## 🔄 Reset Before Method B

```routeros
/ipv6/address/remove [find from-pool=my-ipv6]
/ipv6/dhcp-client/remove [find interface=ether1]
/interface/bridge/remove guest
```

CLI reference: [`/ipv6/address`](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address) · [`/ipv6/dhcp-client`](https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-client/#ipv6-dhcp-client) · [`/interface/bridge`](https://manual.mikrotik.com/docs/cli-reference/interface/bridge/#interface-bridge)

When you have finished both methods on a hAP lite, switch the firewall entry on again: `/ipv6/firewall/address-list/enable [find comment="defconf: documentation"]`.

## 🪟 Method B — WinBox (GUI)

### Step 1 — DHCPv6 client

**IPv6 → DHCP Client → +**: Interface `ether1`, Request `prefix`, Pool Name `my-ipv6`, Pool Prefix Length `64`, Add Default Route.

### Step 2 — Address from pool

**IPv6 → Addresses → +**: Address `::1/64`, From Pool `my-ipv6`, Interface `bridge`, Advertise.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| Client stays `searching...` | No DHCPv6 server, or WAN firewall drops UDP 546 | Allow DHCPv6 from `fe80::/10` (P.04). [[5]] |
| Pool empty | `request=address` instead of `prefix` | Use `prefix`. [[3]] |
| The router can ping `2001:db8:ffff::1`, the laptop cannot | The default IPv6 firewall drops documentation addresses | Disable the entry, see the note in Lab Environment. [[9]] |
| LAN has addresses, no internet | No IPv6 default route on the router | `add-default-route=yes` or ISP RA. [[3]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- The routers are CHRs in GNS3, so the lab has no real provider or physical links; results on hardware can differ.
- The ISP is simulated with documentation prefixes, not a real provider delegation.

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `request=prefix pool-name=` | Receive a delegated prefix [[3]] |
| `from-pool=` + `::1/64` | Make a LAN subnet [[4]] |
| `advertise=yes` | Clients use SLAAC [[4]] |
| `add-default-route` | Off by default [[3]] |

## 💡 Key Takeaways

- The ISP delegates a prefix; the router splits it into `/64` LANs.
- Global IPv6 addresses show your prefix. Hide them before you share an output.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The ISP delegates a `/60`. You set `pool-prefix-length=64`. How many LANs can the router number?</b></summary>

16. Each address with `from-pool` takes one `/64`. [[4]]

</details>

<details>
<summary><b>2. The client is `bound`, the laptop has a global address, but no website opens over IPv6. What is missing most often?</b></summary>

The default route on the router. `add-default-route` is off by default. [[3]]

</details>

<details>
<summary><b>3. Why does R1 know the way to the LAN of the customer?</b></summary>

The DHCPv6 server adds a dynamic route to every delegated prefix. [[6b]]

</details>

<details>
<summary><b>4. Why does the address use `::1/64` and not the full prefix?</b></summary>

The prefix belongs to the ISP and can change. The router fills it in from the pool. [[4]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 8415 — Dynamic Host Configuration Protocol for IPv6, §1](https://www.rfc-editor.org/rfc/rfc8415.html): [[1]] §6.3 DHCP for Prefix Delegation
2. [RouterOS Manual — DHCPv6 Client](https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-client/): [[2a]] top of the page · [[2b]] Simple DHCPv6 client
3. [RouterOS CLI Reference — ipv6/dhcp-client](https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-client/): [[3]] ipv6/dhcp-client
4. [RouterOS CLI Reference — ipv6/address](https://manual.mikrotik.com/docs/cli-reference/ipv6/address/): [[4]] ipv6/address
5. [RouterOS Manual — Filter](https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/): [[5]] Protect the router
6. [RouterOS Manual — DHCPv6 Server](https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-server/): [[6a]] Enabling IPv6 Prefix delegation · [[6b]] top of the page
7. [RouterOS CLI Reference — ipv6/dhcp-server](https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-server/): [[7]] ipv6/dhcp-server
8. [RouterOS Manual — IPv6 Addresses](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/): [[8]] SLAAC IPv6 Address
9. [MikroTik — default configuration script, router mode](https://manual.mikrotik.com/assets/167706790_RouterMode.txt): [[9]] defconf: documentation
10. [RouterOS Manual — IPv6 Neighbor Discovery](https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/): [[10]] Address taken from a pool

[1]: https://www.rfc-editor.org/rfc/rfc8415.html#section-6.3 "Dynamic Host Configuration Protocol for IPv6, §1 › §6.3 DHCP for Prefix Delegation"
[2a]: https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-client/ "DHCPv6 Client › top of the page"
[2b]: https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-client/#simple-dhcpv6-client "DHCPv6 Client › Simple DHCPv6 client"
[3]: https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-client/#ipv6-dhcp-client "ipv6/dhcp-client › ipv6/dhcp-client"
[4]: https://manual.mikrotik.com/docs/cli-reference/ipv6/address/#ipv6-address "ipv6/address › ipv6/address"
[5]: https://manual.mikrotik.com/docs/firewall-and-quality-of-service/firewall/filter/#protect-the-router-1 "Filter › Protect the router"
[6a]: https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-server/#enabling-ipv6-prefix-delegation "DHCPv6 Server › Enabling IPv6 Prefix delegation"
[6b]: https://manual.mikrotik.com/docs/network-management/dhcp/dhcpv6-server/ "DHCPv6 Server › top of the page"
[7]: https://manual.mikrotik.com/docs/cli-reference/ipv6/dhcp-server/#ipv6-dhcp-server "ipv6/dhcp-server › ipv6/dhcp-server"
[8]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-addresses/#slaac-ipv6-address "IPv6 Addresses › SLAAC IPv6 Address"
[9]: https://manual.mikrotik.com/assets/167706790_RouterMode.txt#:~:text=defconf%3A%20documentation "default configuration script, router mode › defconf: documentation"
[10]: https://manual.mikrotik.com/docs/getting-started/networking-fundamentals/ipv6-neighbor-discovery/#address-taken-from-a-pool "IPv6 Neighbor Discovery › Address taken from a pool"

---

**Previous:** [P.02 — Neighbor Discovery and SLAAC](../02-neighbor-discovery-and-slaac/README.md) · **Next:** [P.04 — IPv6 Firewall](../04-ipv6-firewall/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
