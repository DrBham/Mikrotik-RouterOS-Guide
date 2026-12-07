<div align="center">

# DNS Concepts

*Chapter B — Network Fundamentals & IP Addressing | Topic B.08*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Theory-2563EB) ![Status](https://img.shields.io/badge/Status-Complete-16A34A)

[Overview](#-overview) · [Theory](#-theory) · [In RouterOS](#-how-it-appears-in-routeros) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Type:** theory · **Evidence:** cited sources; no lab steps

**Certification topics:** [MTCNA › Module 3 DHCP](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=3) — DNS · [MTCTCE › Module 4 DNS Client, Cache](https://i.mt.lv/cdn/training_pdf/mtctce_outline_2020154113204.pdf#page=3) — DNS client and cache

</div>

## 📝 Overview

People type names like `mikrotik.com`; IP needs addresses. The Domain Name System (DNS) turns one into the other. This topic covers the parts of DNS, the common record types, caching, and how a MikroTik router acts as a DNS resolver for its LAN.

## 🎯 Why This Matters

"I can ping 8.8.8.8 but not google.com" is a DNS problem, and you met that exact test in A.03. The default MikroTik configuration also makes the router a DNS server for the LAN, which is useful but dangerous if the WAN side can reach it.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [B.02 — OSI and TCP/IP Models](../02-osi-and-tcp-ip-models/README.md) | DNS is an application-layer protocol over UDP and TCP. |
| [B.07 — Gateway and Default Route](../07-gateway-and-default-route/README.md) | DNS servers are usually on another network. |

## 📚 Theory

### Three parts of DNS

RFC 1034 describes three major components [[1a]]:

| Component | What it is [[1a]] |
| --- | --- |
| Domain name space and resource records | A tree of names, with data attached to each name. |
| Name servers | Programs that hold parts of the tree. A server is authoritative for the parts (zones) it has complete information about. |
| Resolvers | Programs that query name servers on behalf of clients. |

Your laptop runs a resolver; the MikroTik router can be a caching name server for it.

### Names

A domain name is the list of labels from a node up to the root of the tree, for example `www` + `mikrotik` + `com`. Each label is at most 63 octets. [[1b]]

### Resource records

| Type | Value [[2a]] | Holds [[1c]] |
| --- | --- | --- |
| A | 1 | A host address (IPv4) |
| NS | 2 | The authoritative name server for a domain |
| CNAME | 5 | The canonical name of an alias |
| PTR | 12 | A pointer to another part of the name space (used for reverse lookups) |
| MX | 15 | A mail exchange for the domain |

### Caching and TTL

Every record carries a TTL in seconds that says how long a resolver may cache it before discarding it. [[1c]] Caching is why the second lookup of a name is instant, and also why a changed record can take time to be seen everywhere.

### Recursive and non-recursive

A server can answer a query fully on the client's behalf (recursive) or return referrals for the client to follow (non-recursive). Iterative service is required; recursion is optional. [[1d]]

### Transport

DNS messages use server port 53 over UDP and over TCP. [[2b]] In the original standard a UDP message holds at most 512 bytes; a longer answer is truncated and marked with a flag. [[2c]] The EDNS(0) extension lets the client announce that it accepts larger messages. [[5]] RouterOS uses `max-udp-packet-size=4096` by default. [[6]]

### How it connects

```text
B.08 DNS ──► B.09 DHCP hands out the DNS server address
         ──► C.03 static WAN needs DNS set by hand; C.02/C.04 receive it automatically
         ──► Chapter H drop DNS requests from the WAN
```

## 🔍 How It Appears in RouterOS

The router has its own caching DNS resolver, and the default configuration already works. [[3a]] Upstream servers come from static `servers` or from `dynamic-servers` learned, for example, by a DHCP client with `use-peer-dns=yes`; static servers are tried first. [[3b]][[4]]

```routeros
/ip/dns/print
/ip/dns/cache/print
:put [:resolve mikrotik.com]
```

CLI reference: [`/ip/dns`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns) · [`/ip/dns/cache`](https://manual.mikrotik.com/docs/cli-reference/ip/dns/cache/#ip-dns-cache) · Source: [[3c]]

`allow-remote-requests=yes` makes the router answer DNS queries on port 53 from other devices, which is what lets the LAN use `192.168.88.1` as its DNS server. [[3d]]

> [!WARNING]
> If you write your own firewall, drop DNS requests coming from the WAN, or the router becomes an open resolver for the internet. [[3d]] The default firewall already blocks them.

From the laptop:

```powershell
nslookup mikrotik.com 192.168.88.1
```

### Where is the DNS problem?

Three tests, from the router outwards, show which part fails:

| Test | It fails | It works |
| --- | --- | --- |
| `:put [:resolve mikrotik.com]` on the router | The router cannot reach its upstream servers | Upstream DNS is fine |
| `nslookup mikrotik.com 192.168.88.1` on the laptop | The router does not answer the LAN: check `allow-remote-requests` and the firewall [[3c]] | The router serves the LAN |
| `nslookup mikrotik.com` on the laptop | The laptop uses another DNS server: check what DHCP gave it | DNS works from end to end |

## 🔬 Evidence from My Other Labs

Name resolution through a RouterOS router, from my own labs:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| PC1 pings the name `isp.lab` | Resolved to `192.168.100.1`, 5 of 5 replies | [MTCNA LAB-06](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-06%20Routing%20Fundamental/README.md#-results) |
| Lookup of `google.com` without a real upstream server | `resolve failed`, as expected in a closed lab | [MTCNA LAB-02](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-02%20WAN%20%26%20DHCP%20Client/README.md#-results) |
| PC1 with DNS `8.8.8.8` behind a DNS redirect rule | The router answered and resolved `isp.lab` | [MTCNA LAB-10](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-10%20Advanced%20Firewall%20and%20Port%20Forwarding/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| Name space, name servers, resolvers | The three parts of DNS [[1a]] |
| A, NS, CNAME, PTR, MX | Common record types [[1c]][[2a]] |
| TTL | Seconds a record may be cached [[1c]] |
| Port 53 | UDP and TCP [[2b]] |
| `/ip/dns` | RouterOS caching resolver [[3a]] |
| `allow-remote-requests` | Serve the LAN; block from the WAN [[3d]] |

## 💡 Key Takeaways

- Ping by address works but by name fails: check DNS.
- The MikroTik caches answers for its LAN and learns upstream servers from DHCP or PPP.
- Never let the WAN side query the router's DNS.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. A website moved to a new address, but your laptop still opens the old one. Why?</b></summary>

The old record is still cached. Its TTL says how long it may be kept. [[1c]]

</details>

<details>
<summary><b>2. Which record turns `www.example.com` into an IPv4 address, and which one finds the mail server?</b></summary>

`A` holds the host address and `MX` names the mail exchange. [[1c]]

</details>

<details>
<summary><b>3. What does `allow-remote-requests=yes` change?</b></summary>

The router answers DNS queries on port 53, UDP and TCP, on all its addresses. [[3d]]

</details>

<details>
<summary><b>4. Why must DNS from the WAN be dropped?</b></summary>

Otherwise the router is an open resolver that anyone on the internet can use. [[3d]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RFC 1034 — Domain Names: Concepts and Facilities, §2.4, §3.1, §3.6](https://www.rfc-editor.org/rfc/rfc1034.html): [[1a]] §2.4 Elements of the DNS · [[1b]] §3.1 Name space specifications and terminology · [[1c]] §3.6 Resource Records · [[1d]] §4.3.1 Queries and responses
2. [RFC 1035 — Domain Names: Implementation and Specification, §3.2.2, §4.2](https://www.rfc-editor.org/rfc/rfc1035.html): [[2a]] §3.2.2 TYPE values · [[2b]] §4.2 Transport · [[2c]] §4.2.1 UDP usage
3. [RouterOS Manual — DNS](https://manual.mikrotik.com/docs/network-management/dns/): [[3a]] top of the page · [[3b]] Upstream servers · [[3c]] Check and troubleshoot · [[3d]] Use the router as the DNS server for your network
4. [RouterOS Manual — DHCP Client](https://manual.mikrotik.com/docs/network-management/dhcp/client/)
5. [RFC 6891 — Extension Mechanisms for DNS (EDNS(0))](https://www.rfc-editor.org/rfc/rfc6891.html): [[5]] §4.3 UDP Message Size
6. [RouterOS CLI Reference — ip/dns](https://manual.mikrotik.com/docs/cli-reference/ip/dns/): [[6]] ip/dns

[1a]: https://www.rfc-editor.org/rfc/rfc1034.html#section-2.4 "Domain Names: Concepts and Facilities, §2.4, §3.1, §3.6 › §2.4 Elements of the DNS"
[1b]: https://www.rfc-editor.org/rfc/rfc1034.html#section-3.1 "Domain Names: Concepts and Facilities, §2.4, §3.1, §3.6 › §3.1 Name space specifications and terminology"
[1c]: https://www.rfc-editor.org/rfc/rfc1034.html#section-3.6 "Domain Names: Concepts and Facilities, §2.4, §3.1, §3.6 › §3.6 Resource Records"
[1d]: https://www.rfc-editor.org/rfc/rfc1034.html#section-4.3.1 "Domain Names: Concepts and Facilities, §2.4, §3.1, §3.6 › §4.3.1 Queries and responses"
[2a]: https://www.rfc-editor.org/rfc/rfc1035.html#section-3.2.2 "Domain Names: Implementation and Specification, §3.2.2, §4.2 › §3.2.2 TYPE values"
[2b]: https://www.rfc-editor.org/rfc/rfc1035.html#section-4.2 "Domain Names: Implementation and Specification, §3.2.2, §4.2 › §4.2 Transport"
[2c]: https://www.rfc-editor.org/rfc/rfc1035.html#section-4.2.1 "Domain Names: Implementation and Specification, §3.2.2, §4.2 › §4.2.1 UDP usage"
[3a]: https://manual.mikrotik.com/docs/network-management/dns/ "DNS › top of the page"
[3b]: https://manual.mikrotik.com/docs/network-management/dns/#upstream-servers "DNS › Upstream servers"
[3c]: https://manual.mikrotik.com/docs/network-management/dns/#check-and-troubleshoot "DNS › Check and troubleshoot"
[3d]: https://manual.mikrotik.com/docs/network-management/dns/#use-the-router-as-the-dns-server-for-your-network "DNS › Use the router as the DNS server for your network"
[4]: https://manual.mikrotik.com/docs/network-management/dhcp/client/ "DHCP Client › top of the page"
[5]: https://www.rfc-editor.org/rfc/rfc6891.html#section-4.3 "Extension Mechanisms for DNS (EDNS(0)) › §4.3 UDP Message Size"
[6]: https://manual.mikrotik.com/docs/cli-reference/ip/dns/#ip-dns "ip/dns › ip/dns"

---

**Previous:** [B.07 — Gateway and Default Route](../07-gateway-and-default-route/README.md) · **Next:** [B.09 — DHCP Concepts](../09-dhcp-concepts/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
