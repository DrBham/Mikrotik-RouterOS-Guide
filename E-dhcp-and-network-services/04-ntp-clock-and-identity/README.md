<div align="center">

# NTP, Clock, and Identity

*Chapter E — DHCP & Network Services | Topic E.04*

![Level](https://img.shields.io/badge/Level-Beginner-16A34A) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [References](#-references)

**Status:** theory; the lab comes next

</div>

## 📝 Overview

Two small settings make every later log, graph, and certificate readable: the router's name and its clock. This topic sets the identity, the time zone, and an NTP client, and turns the router into an NTP server for the LAN.

## 🎯 Why This Matters

Logs with the wrong time are useless when you compare them with another device. IPsec (Chapter M) needs synchronised clocks, and certificates check dates. The identity appears in the CLI prompt and in WinBox Neighbors, which prevents configuring the wrong router.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.03 — Lab Internet Access](../../A-mikrotik-fundamentals/03-lab-internet-access/README.md) | NTP needs to reach a time server. |

## 📚 Theory

### Identity

The default identity is `MikroTik`, up to 64 characters. It is shown in the prompt and in neighbour discovery, and used as the SNMP system name and the DHCP client host name. [1]

### The clock and time zone

Time zone autodetection is on by default and uses the location of the router's public address through MikroTik's cloud service. [2] At startup, the cloud can also set the time when NTP is disabled and `update-time` is enabled in `/ip/cloud`, but that time is only approximate. [2][3] A named time zone can be set manually; pressing Tab after `time-zone-name=` lists the names, which are case sensitive. [2]

### NTP

RouterOS includes an NTP client and server; both are disabled by default. [4] The client status goes from `stopped` to `waiting` to `synchronized`. [4] Servers can be addresses or names, and servers learned from DHCP (`use-peer-ntp`) appear as dynamic entries. [4] The NTP server can serve the router's own time to the LAN. [4]

### How it connects

```text
E.04 correct time ──► Chapter Q logs and graphs ──► Chapter M IPsec ──► certificates
```

## 📖 References

1. [RouterOS Manual — Identity](https://manual.mikrotik.com/docs/system-information-and-utilities/identity/)
2. [RouterOS Manual — Clock](https://manual.mikrotik.com/docs/system-information-and-utilities/clock/)
3. [RouterOS Manual — Cloud](https://manual.mikrotik.com/docs/network-management/cloud/)
4. [RouterOS Manual — NTP](https://manual.mikrotik.com/docs/system-information-and-utilities/ntp/)
5. [NTP Pool Project — pool.ntp.org: the internet cluster of ntp servers](https://www.ntppool.org/en/)
6. [NTP Pool Project — How do I use pool.ntp.org?](https://www.ntppool.org/en/use.html)

---

**Previous:** [E.03 — DNS Static Entries and Forwarding](../03-dns-static-entries-and-forwarding/README.md) · **Next:** [E.05 — IP Cloud and DDNS](../05-ip-cloud-and-ddns/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
