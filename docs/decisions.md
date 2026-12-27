## Decision 1: Network between the VMs

- Date: 2026-12-27
- Considered: Host-only networking, bridged networking and NAT alone.
- Chose: Use VMware VMnet1 as the host-only network for 192.168.56.0/24 and a separate NAT adapter for internet access.
- Why: The host-only network keeps SSH traffic between the VMs off the office LAN. NAT gives both VMs internet access for updates. When Windows received `192.168.56.128` automatically, the [ping test](../evidence/ping.md) failed at the expected address. Assigning `192.168.56.10` to `Ethernet1` restored connectivity.
- Cost: We must configure two adapters per VM and maintain the static addresses.

## Decision 2: Restoring an operator desk after a failure

- Date: 2026-12-27
- Considered: Rebuild the failed PC, restore a Windows image on demand or keep two computers ready with the same image.
- Chose: Keep working files on the Ubuntu server and prepare two spare PCs from the standard Windows image.
- Why: A fresh image cannot recover files left on a failed disk. The Ubuntu script already creates a private folder for each employee under `/srv/company`. If the hardware fails, the operator can switch to a spare without waiting for a repair. We plan to store work in the server folders so the files follow the operator.
- Cost: Two spares cost 2 * 268,990 = 537,980 KZT. Both need updates whenever the image changes. Each clone also needs a unique host name and IP address. Cloning and timing the five-minute recovery are planned for Milestone 3.

## Decision 3: One command for both accounts

- Date: 2026-12-27
- Considered: Run each script separately or have PowerShell call Bash over SSH.
- Chose: Pass the same login, full name and group from `onboard.ps1` to `onboard.sh` over SSH and check the exit code.
- Why: Entering the details once avoids spelling differences between accounts. If Ubuntu is offline, the administrator can rerun the command after reconnecting. In the [two-run test](../evidence/onboarding.md), both machines reused the existing account and folder on the second run.
- Cost: The administrator must configure SSH keys and may need to enter a sudo password. A connection failure can leave only the Windows account ready until the retry.

## Decision 4: Why we enter the password manually

- Date: 2026-12-27
- Considered: Store a default password in the script, pass it on the command line or prompt for it at account creation.
- Chose: Read the Windows password with `Read-Host -AsSecureString` only for a new account. Leave Ubuntu password login locked until an administrator sets a password with `passwd`.
- Why: A shared password in a public repository would expose every new account. Typing a password into a command can also leave it in shell history.
- Cost: An administrator must be present for the first run and set the Ubuntu password separately if needed.

## Decision 5: Hardware for 35 employees

- Date: 2026-12-27
- Considered: Two operator PC configurations, two Lenovo desktops, two Dell servers and two Logitech headsets in the [hardware standard](hardware-standard.md).
- Chose: Buy 32 WW-KZ 197712 PCs, 30 Logitech H390 headsets, five Lenovo ThinkCentre Neo 50s Gen 6 PCs and one Dell PowerEdge T350.
- Why: We plan to use one Windows image for all 30 operator PCs and both spares. Inventory can compare CPU, RAM and total disk capacity against the same reference. The [current inventory](../evidence/inventory.csv) covers one Windows workstation and one Ubuntu server. We will compare a second Windows workstation with the reference before the defence.
- Cost: The order totals 13,840,396.50 KZT including both spares. Choosing 16 GB over 8 GB adds 1,568,000 KZT across the 32 operator PCs.
