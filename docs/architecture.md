# Architecture

Client: **Qonyrau Call Centre** (variant 4), 35 people: 30 operators,
3 shift supervisors, 1 trainer and 1 manager.

## Network diagram

```mermaid
flowchart TB
    internet(("Internet"))
    nat["VMware NAT network"]
    win["Windows VM: operator workstation<br/>192.168.56.10"]
    lin["Ubuntu VM: server<br/>192.168.56.20"]
    net["Host-only network VMnet1<br/>192.168.56.0/24"]
    copies["PLANNED: 30 operator PCs + 2 spare PCs<br/>copies of one standard image"]

    internet --- nat
    nat ---|adapter 1| win
    nat ---|adapter 1| lin
    win ---|adapter 2| net
    lin ---|adapter 2| net
    win -.->|planned: copy the image| copies
    copies -.->|planned: work files| lin
```

Solid lines work today. Dotted lines are planned.

## Machines

| Machine | Host name | System | Adapter | Address | Purpose |
| --- | --- | --- | --- | --- | --- |
| Windows VM | `DESKTOP-MQJROCR` | Windows 11 | `Ethernet1` | `192.168.56.10` | Operator workstation. The onboarding command starts here. |
| Ubuntu VM | `lab01-amina` | Ubuntu 26.04 LTS | `ens37` | `192.168.56.20` | Server. Keeps employee folders in `/srv/company`. |

Each VM has two network adapters:

- **Adapter 1 (NAT)** gives internet access for updates and Git.
- **Adapter 2 (host-only)** connects the two VMs to each other.

## Why this network

- **The nodes can always find each other.** Both use static addresses, so the
  scripts do not break after a restart.
- **The nodes are not open to the outside.** The host-only network exists only
  inside the host computer. NAT lets the VMs go out to the internet, but no
  ports are forwarded in.
- **The Windows firewall stays on.** One extra rule allows ping, and only from
  `192.168.56.0/24`.

The ping test in both directions is in [evidence/ping.md](../evidence/ping.md).

## How onboarding works

1. The administrator runs `scripts/onboard.ps1` on the Windows VM.
2. It creates the employee on Windows and the folder `C:\Company\<login>`.
3. It connects to `192.168.56.20` over SSH and runs `scripts/onboard.sh`.
4. That script creates the same employee on Ubuntu and the folder
   `/srv/company/<login>`. Only this employee can open the folder.

Both scripts check what already exists, so a second run creates no duplicates.

## How this meets the client's requirement

The client wants identical operator PCs and a broken place working again in
five minutes.

| Need | Our answer | Status |
| --- | --- | --- |
| All operator PCs are identical | Set up one Windows VM as the standard image and copy it | Planned |
| Proof that they are identical | Inventory of every machine in one CSV file | Today: our two nodes |
| Work files survive a broken PC | Keep them on the server, not on the operator PC | Today: folders exist. Planned: operators save work there |
| Hardware is ready for a replacement | Keep 2 spare PCs with the image installed | Planned |

## Known limits

- The five-minute replacement has not been measured yet.
- A copy of the image also copies the host name and the static address. Each
  copy must get its own before it joins the network.
- There is one server. If it fails, work files are not available until it is
  repaired, so it needs a backup.
