# Ping test between the two nodes

- **Date:** 2026-12-27
- **Tested by:** Amina
- **Network:** VMware host-only network (VMnet1), `192.168.56.0/24`

| Node | Host name | Adapter | IP address |
| --- | --- | --- | --- |
| Windows VM | `DESKTOP-MQJROCR` | `Ethernet1` | `192.168.56.10` |
| Ubuntu VM | `lab01-amina` | `ens37` | `192.168.56.20` |

## 1. Windows to Ubuntu

Run in PowerShell on the Windows VM:

```powershell
ping 192.168.56.20
```

Output:

```text
Pinging 192.168.56.20 with 32 bytes of data:
Reply from 192.168.56.20: bytes=32 time=2ms TTL=64
Reply from 192.168.56.20: bytes=32 time<1ms TTL=64
Reply from 192.168.56.20: bytes=32 time<1ms TTL=64
Reply from 192.168.56.20: bytes=32 time<1ms TTL=64

Ping statistics for 192.168.56.20:
    Packets: Sent = 4, Received = 4, Lost = 0 (0% loss),
Approximate round trip times in milli-seconds:
    Minimum = 0ms, Maximum = 2ms, Average = 0ms
```

![Ping from Windows to Ubuntu](ping-windows-to-ubuntu.png)

## 2. Ubuntu to Windows

Run in the terminal on the Ubuntu VM:

```bash
ping -c 4 192.168.56.10
```

Output:

```text
PING 192.168.56.10 (192.168.56.10) 56(84) bytes of data.
64 bytes from 192.168.56.10: icmp_seq=1 ttl=128 time=0.433 ms
64 bytes from 192.168.56.10: icmp_seq=2 ttl=128 time=0.448 ms
64 bytes from 192.168.56.10: icmp_seq=3 ttl=128 time=0.390 ms
64 bytes from 192.168.56.10: icmp_seq=4 ttl=128 time=0.670 ms

--- 192.168.56.10 ping statistics ---
4 packets transmitted, 4 received, 0% packet loss, time 3071ms
rtt min/avg/max/mdev = 0.390/0.485/0.670/0.108 ms
```

![Ping from Ubuntu to Windows](ping-ubuntu-to-windows.png)

## Result

Both nodes reach each other with 0% packet loss.

## Problem found during the test

The first ping from Ubuntu to Windows failed with `Destination Host Unreachable`.
The Windows VM still had an automatic address, `192.168.56.128`, so nothing
answered at `192.168.56.10`. After the static address was set on `Ethernet1`,
the ping worked in both directions.
