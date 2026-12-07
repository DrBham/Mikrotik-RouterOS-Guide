<div align="center">

# Bandwidth Test

*Chapter Q — Network Monitoring & Troubleshooting | Topic Q.06*

![Level](https://img.shields.io/badge/Level-Intermediate-2563EB) ![Type](https://img.shields.io/badge/Type-Practice-7C3AED) ![Lab](https://img.shields.io/badge/Lab-Not%20recorded-F59E0B)

[Overview](#-overview) · [Theory](#-theory) · [Method A — CLI](#-method-a--cli) · [Method B — WinBox](#-method-b--winbox-gui) · [Quick Recap](#-quick-recap) · [Check Yourself](#-check-yourself) · [References](#-references)

**Status:** the steps come from the cited manual pages; not yet run in my own lab

**Certification topics:** [MTCNA › Module 9 Tools](https://cdn.mikrotik.com/web-assets/training/course_outlines/MTCNA_course_outline.pdf#page=6) — bandwidth test, Speedtest

</div>

## 📝 Overview

Bandwidth Test measures throughput between two MikroTik devices, such as across a wireless link or a VPN tunnel. This topic runs a test between the hAP lite and a CHR with a dedicated test user, then closes the server again.

## 🎯 Why This Matters

Speed tests on the internet measure the whole path. Bandwidth Test measures one link you control, which tells you whether a slow tunnel or wireless bridge is the bottleneck.

## 📋 Prerequisites

| Topic | Why it is needed |
| --- | --- |
| [A.06 — Users and Basic Router Security](../../A-mikrotik-fundamentals/06-users-and-basic-router-security/README.md) | A.06 disabled the bandwidth server. |
| [Q.02 — Resources, Profiler, and Graphing](../02-resources-profiler-and-graphing/README.md) | Watching CPU during the test. |

## 📚 Theory

### Client and server

One side runs the client (`/tool/bandwidth-test`); the other runs the server (`/tool/bandwidth-server`). [[1a]] The server uses TCP 2000 for control and UDP 2000–65535 for data. [[1b]] It requires authentication by default, and can be restricted with `allowed-addresses4` and `allowed-addresses6`. [[1c]]

### A dedicated user

The manual creates a user that can only run tests: [[1b]]

```routeros
/user/group/add name=btest policy=test,winbox
/user/add name=btest group=btest password=...
```

| Parameter | What it does here |
| --- | --- |
| `name=btest` | Name of the group. |
| `policy=test,winbox` | The only rights the group has: run bandwidth tests and log in with WinBox. |
| `name=btest` | The login name. |
| `group=btest` | The group whose rights the user gets. |
| `password=...` | The login password. |

Full argument list: [`/user/group`](https://manual.mikrotik.com/docs/cli-reference/user/group/#user-group) · [`/user`](https://manual.mikrotik.com/docs/cli-reference/user/#user)

### Device mode

Device mode must allow `bandwidth-test`; the `home` and `basic` modes turn it off. [[1b]]

On a hAP lite, run `/system/device-mode/update bandwidth-test=yes` and press the reset or mode button, or unplug the power, within 5 minutes. [[4]]

### Read the result

| Value | Meaning [[1d]] |
| --- | --- |
| `tx-…` | What the client sends |
| `rx-…` | What the client receives |
| `…-current` | The last second |
| `…-10-second-average` | The last 10 seconds |
| `…-total-average` | The whole test; use this one |
| `lost-packets` | UDP packets lost in the last second, not in total |
| `local-cpu-load`, `remote-cpu-load` | CPU load of the client and of the server |

TCP counts only the data, without headers. That is why a TCP result is a few percent below the speed of the link. [[1d]] The test uses 20 connections at the same time. One download uses one connection and is often slower. For a fair comparison, set `connection-count=1`. [[1e]]

### CPU limits

Creating and receiving test traffic costs CPU time. When `local-cpu-load` or `remote-cpu-load` is near 100 %, you have measured the router, not the link. [[1d]]

To find out how much a router can forward, do not run the test on it. Put it in the middle: [[1f]]

```text
client router ──── router under test ──── server router
```

The two routers at the ends must be faster than the one in the middle.

### What a free CHR can show

A CHR with the free license sends at most 1 Mbit/s on each interface. Received traffic is not limited. [[3]] For this lab that is useful: you know the right answer before you measure. A result near 1 Mbit/s shows that you use the tool correctly. For real speeds you need hardware.

### How it connects

```text
Builds on   A.06 Users and Basic Router Security · Q.02 Resources, Profiler, and Graphing
This topic  Q.06 Bandwidth Test
```

## 🧪 Lab Environment

| Item | Value |
| --- | --- |
| R1, client | CHR, `ether2` with `10.0.0.1/30` |
| R2, server | CHR, `ether2` with `10.0.0.2/30` |
| Path | A direct link between the two `ether2` ports; later through the M.02 tunnel |

**Where to run it**

| Platform | Works? | What to know |
| --- | --- | --- |
| CHR (virtual) | ✅ Yes | Two CHRs. A free license shows about 1 Mbit/s, see the theory section. Is `ether1` your management port? [Move all ports up by one](../../A-mikrotik-fundamentals/05-default-configuration-and-reset/README.md#labs-with-two-or-more-routers). |
| hAP lite | ⚠️ Partly | Only as one of the two routers. The other one is always a CHR, and it needs a cable to the hAP lite. Allow `bandwidth-test` in device mode first. |

**Topology**

```mermaid
flowchart LR
    R["R1<br/>bandwidth-test client"] ---|"ether2 to ether2<br/>10.0.0.0/30"| S["R2<br/>bandwidth-test server"]
    R -.-|"later: M.02 tunnel"| S
```

## 💻 Method A — CLI

### Step 1 — Server side (R2)

```routeros
/ip/address/add address=10.0.0.2/30 interface=ether2
/user/group/add name=btest policy=test,winbox
/user/add name=btest group=btest password="YOUR_TEST_PASSWORD"
/tool/bandwidth-server/set enabled=yes allowed-addresses4=10.0.0.0/30
```

| Parameter | What it does here |
| --- | --- |
| `interface=ether2` | The interface that gets the address. |
| `password="YOUR_TEST_PASSWORD"` | The login password. |
| `enabled=yes` | Lets the router answer bandwidth tests. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/user/group`](https://manual.mikrotik.com/docs/cli-reference/user/group/#user-group) · [`/user`](https://manual.mikrotik.com/docs/cli-reference/user/#user) · [`/tool/bandwidth-server`](https://manual.mikrotik.com/docs/cli-reference/tool/bandwidth-server/#tool-bandwidth-server) · Source: [[1b]]

### Step 2 — Run a test (R1)

```routeros
/ip/address/add address=10.0.0.1/30 interface=ether2
/ping 10.0.0.2 count=3
/tool/bandwidth-test address=10.0.0.2 user=btest password="YOUR_TEST_PASSWORD" protocol=tcp direction=both duration=10s
```

| Parameter | What it does here |
| --- | --- |
| `user=btest` | The user name on the test server. |
| `password="YOUR_TEST_PASSWORD"` | The password of that user. |

Full argument list: [`/ip/address`](https://manual.mikrotik.com/docs/cli-reference/ip/address/#ip-address) · [`/tool/ping`](https://manual.mikrotik.com/docs/cli-reference/tool/ping/#tool-ping) · [`/tool/bandwidth-test`](https://manual.mikrotik.com/docs/cli-reference/tool/bandwidth-test/#tool-bandwidth-test) · Source: [[1g]]

### Step 3 — Compare UDP and watch CPU

Open a second terminal with `/system/resource/monitor`. [[2]] Then let R2 send UDP, first below the limit and then above it:

```routeros
/tool/bandwidth-test address=10.0.0.2 user=btest password="YOUR_TEST_PASSWORD" protocol=udp direction=receive remote-tx-speed=500k duration=10s
/tool/bandwidth-test address=10.0.0.2 user=btest password="YOUR_TEST_PASSWORD" protocol=udp direction=receive remote-tx-speed=2M duration=10s
```

| Parameter | What it does here |
| --- | --- |
| `remote-tx-speed` | The highest rate that the server sends at. |

Full argument list: [`/tool/bandwidth-test`](https://manual.mikrotik.com/docs/cli-reference/tool/bandwidth-test/#tool-bandwidth-test)

TCP slows down when the path is full. UDP does not: the sender continues, and what does not fit is lost. [[1e]]

### Step 4 — Everything in one run with Speed Test

Speed Test uses the same server and user, but measures five things one after the other: ping, TCP download, TCP upload, UDP download, and UDP upload. [[5a]]

```routeros
/tool/speed-test address=10.0.0.2 user=btest password="YOUR_TEST_PASSWORD" test-duration=5s
```

| Parameter | What it does here |
| --- | --- |
| `user=btest` | The user name on the test server. |
| `password="YOUR_TEST_PASSWORD"` | The password of that user. |
| `test-duration=5s` | The length of each of the five parts of the test. |

Full argument list: [`/tool/speed-test`](https://manual.mikrotik.com/docs/cli-reference/tool/speed-test/#tool-speed-test)

Each part takes 5 seconds here. The default is 10. [[5a]] Download means from R2 to R1. The pings run before the other parts, on an empty link, so they do not show the delay under load. [[5b]]

### Verify (CLI)

| Check | Expected result |
| --- | --- |
| TCP in both directions | About 1 Mbit/s each way: the license limit |
| UDP at 500 kbit/s | About 500 kbit/s, no lost packets |
| UDP at 2 Mbit/s | About 1 Mbit/s arrives; `lost-packets` stays above zero |
| CPU during the tests | Low: the license is the limit, not the CPU |

## 🔄 Reset Before Method B

On R2:

```routeros
/tool/bandwidth-server/set enabled=no allowed-addresses4=""
/user/remove btest
/user/group/remove btest
```

| Parameter | What it does here |
| --- | --- |
| `enabled=no` | Stops the router from answering bandwidth tests. |

Full argument list: [`/tool/bandwidth-server`](https://manual.mikrotik.com/docs/cli-reference/tool/bandwidth-server/#tool-bandwidth-server) · [`/user`](https://manual.mikrotik.com/docs/cli-reference/user/#user) · [`/user/group`](https://manual.mikrotik.com/docs/cli-reference/user/group/#user-group)

## 🪟 Method B — WinBox (GUI)

### Step 1 — Server

On R2: **Tools → BTest Server**: Enabled, Authenticate; create the `btest` group and user in **System → Users**.

### Step 2 — Client

On R1: **Tools → Bandwidth Test**: Test To, Protocol, Direction, User, Password, **Start**.

### Verify (WinBox)

Same checks as [Verify (CLI)](#verify-cli).

## 🔧 Troubleshooting

| Symptom | Likely cause | Check / fix |
| --- | --- | --- |
| `can not connect` | The server is off (A.06), TCP port 2000 is blocked, or your address is not in `allowed-addresses4` | Step 1. [[1h]] |
| `authentication failed` | Wrong name or password, or the group lacks the policy `test` or `winbox` | Check the user on the server. [[1h]] |
| UDP with `direction=receive` shows 0 bps | The client is behind NAT or a firewall | Use TCP, or `direction=transmit`. [[1h]] |
| `not allowed by device-mode` | The device mode is `home` or `basic` [[1b]] | Allow `bandwidth-test`, see Device mode. |
| Result far below the link speed | CPU at 100% | Test between faster devices. [[1d]] |

## 🚧 Limitations

- The steps follow the cited manual pages. I have not run this lab yet, so an output or a menu name can differ on your version.
- Written for the hAP lite (RB941-2nD): an SMIPS device with 10/100 Ethernet ports and the legacy `wireless` package. Port names, menus, and speeds differ on other models.
- Generating traffic is CPU-heavy, so the hAP lite may measure its own CPU limit instead of the link.

## 🔬 Evidence from My Other Labs

The license limit was measured between two CHRs in another project:

| What was tested | Measured result | Recorded in |
| --- | --- | --- |
| TCP test between two free CHRs without any queue | 1,016.4 and 990.6 kbit/s | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |
| The same test with a simple queue of 256k and 512k | 211.0 and 465.9 kbit/s | [MTCNA LAB-09](https://github.com/DrBham/Mikrotik-HomeLabs-MTCNA/blob/main/LAB-09%20QoS%20and%20Bandwidth%20Management/README.md#-results) |

## ⚡ Quick Recap

| Item | Meaning |
| --- | --- |
| `/tool/bandwidth-test address= protocol= direction=` | Client [[1g]] |
| `/tool/bandwidth-server` + `allowed-addresses4` | Server, restricted [[1c]] |
| TCP 2000 + UDP 2000–65535 | Ports [[1b]] |
| `btest` user with `test` policy | Least privilege [[1b]] |

## 💡 Key Takeaways

- Measure one link at a time with Bandwidth Test.
- Turn the server off again after testing.

## ✅ Check Yourself

Answer first, then open the solution.

<details>
<summary><b>1. The test shows 900 Mbit/s, but one download reaches only 100 Mbit/s. Is the test wrong?</b></summary>

No. The test adds up 20 connections. `connection-count=1` is closer to one download. [[1e]]

</details>

<details>
<summary><b>2. `remote-cpu-load` is 100 %. What did you measure?</b></summary>

The server router, not the link. [[1d]]

</details>

<details>
<summary><b>3. How do you find out how much traffic a router can forward?</b></summary>

Test between two other routers, with this one in the middle. [[1f]]

</details>

<details>
<summary><b>4. The user `btest` has an address limit in `/user`. Can other hosts still start a test with this user?</b></summary>

Yes. That setting does not limit logins of the bandwidth test. Use `allowed-addresses4` on the server. [[1c]]

</details>

## 📖 References

Each citation number opens the exact section of the source.

1. [RouterOS Manual — Bandwidth Test](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/): [[1a]] top of the page · [[1b]] Prerequisites · [[1c]] Secure the server · [[1d]] Read the results · [[1e]] Measure the maximum throughput · [[1f]] Test a router's forwarding capacity · [[1g]] Test a link · [[1h]] Troubleshoot
2. [RouterOS Manual — Resource](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/): [[2]] Watch usage live
3. [RouterOS Manual — CHR: Licensing](https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/): [[3]] CHR License Levels
4. [RouterOS Manual — Device Mode](https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/): [[4]] Change device-mode
5. [RouterOS Manual — Speed Test](https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/speed-test/): [[5a]] Test phases · [[5b]] Read the results

[1a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/ "Bandwidth Test › top of the page"
[1b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#prerequisites "Bandwidth Test › Prerequisites"
[1c]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#secure-the-server "Bandwidth Test › Secure the server"
[1d]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#read-the-results "Bandwidth Test › Read the results"
[1e]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#measure-the-maximum-throughput "Bandwidth Test › Measure the maximum throughput"
[1f]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#test-a-routers-forwarding-capacity "Bandwidth Test › Test a router's forwarding capacity"
[1g]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#test-a-link "Bandwidth Test › Test a link"
[1h]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/bandwidth-test/#troubleshoot "Bandwidth Test › Troubleshoot"
[2]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/resource/#watch-usage-live "Resource › Watch usage live"
[3]: https://manual.mikrotik.com/docs/getting-started/routeros-licensing/chr/chr-licensing/#chr-license-levels "CHR: Licensing › CHR License Levels"
[4]: https://manual.mikrotik.com/docs/system-information-and-utilities/device-mode/#change-device-mode "Device Mode › Change device-mode"
[5a]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/speed-test/#test-phases "Speed Test › Test phases"
[5b]: https://manual.mikrotik.com/docs/diagnostics-monitoring-and-troubleshooting/speed-test/#read-the-results "Speed Test › Read the results"

---

**Previous:** [Q.05 — Packet Sniffer and Wireshark](../05-packet-sniffer-and-wireshark/README.md)

[Back to the RouterOS Field Manual index](../../README.md)
