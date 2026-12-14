# Network Diagnostics and Protocol Analysis

Reference documentation for IPv4 VLSM subnetting, VLAN segmentation, Tier 1 connectivity troubleshooting, Wireshark packet inspection, and Python TCP/UDP socket testing.

## 1. IPv4 VLSM Subnetting Plan

Base Address Block: `192.168.10.0/24` (allocated largest-to-smallest by host requirement to reduce wasted addresses and isolate broadcast traffic):

| Segment | Required Hosts | Network / CIDR | Subnet Mask | Usable Host Range | Broadcast | Purpose |
|---|---|---|---|---|---|---|
| VLAN 10 (Workstations) | 100 | `192.168.10.0/25` | `255.255.255.128` | `192.168.10.1 - 192.168.10.126` | `192.168.10.127` | User desktops and laptops |
| VLAN 20 (Engineering) | 50 | `192.168.10.128/26` | `255.255.255.192` | `192.168.10.129 - 192.168.10.190` | `192.168.10.191` | Lab and engineering systems |
| VLAN 30 (Servers) | 25 | `192.168.10.192/27` | `255.255.255.224` | `192.168.10.193 - 192.168.10.222` | `192.168.10.223` | AD DS, DNS, DHCP, app servers |
| VLAN 99 (Management) | 10 | `192.168.10.224/28` | `255.255.255.240` | `192.168.10.225 - 192.168.10.238` | `192.168.10.239` | Switch/router SSH management |
| Point-to-Point Link | 2 | `192.168.10.240/30` | `255.255.255.252` | `192.168.10.241 - 192.168.10.242` | `192.168.10.243` | Router-to-router uplink |

## 2. VLAN Segmentation and Switch/Router Baseline

- **Access Ports**: Assign end-host switch ports explicitly (`switchport mode access`, `switchport access vlan <id>`) and disable unused ports.
- **802.1Q Trunking**: Configure switch-to-switch and switch-to-router uplinks with `switchport mode trunk` and restrict allowed VLANs (`switchport trunk allowed vlan 10,20,30,99`) with a non-default native VLAN.
- **Inter-VLAN Routing**: Configure router subinterfaces (`g0/0.10`, `g0/0.20`, `g0/0.30`, `g0/0.99`) with `encapsulation dot1Q <vlan-id>` and verify routing tables via `show ip route` and `show vlan brief`.
- **Management Hardening**: Enforce `service password-encryption`, `ip domain-name`, RSA key generation, and `transport input ssh` on VTY lines instead of Telnet.

## 3. Tier 1 Network Troubleshooting Runbook

Follow a bottom-up OSI check when diagnosing connectivity failures:

1. **Verify Interface and IP Configuration**
   - Windows: `ipconfig /all`
   - Linux/macOS: `ip a` (or `ifconfig`)
   - Confirm valid IP, subnet mask, default gateway, and DNS server (rule out APIPA `169.254.x.x`).

2. **Test Local Loopback and Default Gateway**
   - `ping 127.0.0.1` (local TCP/IP stack)
   - `ping <default-gateway-ip>` (local Layer 2 / switch link and ARP resolution)
   - Inspect ARP cache with `arp -a` or `ip neigh`.

3. **Test Remote IP Reachability and Path**
   - `ping 8.8.8.8` (isolates IP routing from DNS)
   - Windows: `tracert <target>` | Linux/macOS: `traceroute <target>` (identifies where packets drop along hops).

4. **Test DNS Resolution**
   - `nslookup corp.lab` or `dig corp.lab A`
   - Reverse lookup: `nslookup 192.168.10.10` or `dig -x 192.168.10.10`
   - Flush stale local cache if needed (`ipconfig /flushdns` on Windows).

5. **Verify Listening Ports and Active Connections**
   - Windows: `netstat -ano`
   - Linux: `ss -tulnp`

## 4. Wireshark Display Filters

| Protocol / Issue | Display Filter | What to Check |
|---|---|---|
| TCP 3-Way Handshake | `tcp.flags.syn == 1` | Confirm `SYN`, `SYN-ACK`, `ACK` sequence; watch for unanswered `SYN` retries |
| TCP Retransmissions / Resets | `tcp.analysis.retransmission or tcp.flags.reset == 1` | Identify packet loss, congestion, or blocked ports |
| DNS Lookups & Errors | `dns` / `dns.flags.rcode != 0` | Check query names, server responses, `NXDOMAIN` (`rcode == 3`), or `SERVFAIL` |
| HTTP Requests & Errors | `http.request or http.response.code >= 400` | Inspect status codes (`404`, `500`), Host headers, and request methods |
| ARP Resolution | `arp` | Verify MAC-to-IP mapping and check for unanswered ARP requests |
| ICMP Reachability | `icmp` | Distinguish echo replies from `Destination Unreachable` or `Time Exceeded` |

## 5. Python Socket Test Utilities

Local client/server utilities for verifying TCP (`SOCK_STREAM`) and UDP (`SOCK_DGRAM`) behavior on port `12000`:

- [`TCPServer.py`](TCPServer.py) / [`TCPClient.py`](TCPClient.py) - Connection-oriented echo test (observable TCP 3-way handshake and `FIN` teardown in Wireshark on loopback).
- [`UDPServer.py`](UDPServer.py) / [`UDPClient.py`](UDPClient.py) - Connectionless datagram echo test.

```bash
# Terminal 1
python3 TCPServer.py

# Terminal 2
python3 TCPClient.py
```
