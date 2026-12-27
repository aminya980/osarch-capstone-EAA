# Qonyrau Call Centre

# Team:
EAA: Eva, Amina, Adiyana 

## Client

Variant 4, Qonyrau Call Centre. Staff configure each operator PC by hand, so a hardware failure can cost an operator a full shift. The centre needs 30 identical workstations, a way to restore service within five minutes and an inventory that shows whether each machine matches the standard.

## Who does what

| Member | Tasks | Files |
| --- | --- | --- |
| Amina | Connect the VMs, verify ping in both directions, configure SSH and create Ubuntu accounts. | `docs/architecture.md`, `evidence/ping.md`, `scripts/onboard.sh` |
| Eva | Create Windows accounts, call the Ubuntu script and collect both inventory records. | `scripts/onboard.ps1`, `scripts/inventory.ps1`, `scripts/inventory.sh`, `evidence/inventory.csv` |
| Adiyana | Set up the folders, compare equipment prices and record decisions and progress. | `.gitattributes`, `README.md`, `BUILD-LOG.md`, `docs/hardware-standard.md`, `docs/decisions.md` |

## Repository structure

- `docs/` contains the network design, decisions and hardware budget.
- `scripts/` contains the PowerShell and Bash scripts for onboarding and inventory.
- `runbooks/` is reserved for recovery procedures.
- `evidence/` holds ping results, screenshots and the inventory CSV.

## How to run

On the Windows VM, open PowerShell as administrator. The project paths are `C:\capstone` on Windows and `~/capstone` on Ubuntu. Set up SSH key access before running the commands. Both PowerShell scripts use SSH to reach `aminam@192.168.56.20` from Windows at `192.168.56.10`.

### Create an operator on both VMs

```powershell
powershell -ExecutionPolicy Bypass -File C:\capstone\scripts\onboard.ps1 -Login test-user1 -FullName "Test User" -Group operators
```

Enter a temporary Windows password when creating the account. Enter the Ubuntu administrator's password if sudo prompts for it. The scripts create `C:\Company\test-user1` and `/srv/company/test-user1`.

For the [two-run test](evidence/onboarding.md), the team used `-Login test-user2` twice. The second run reused the existing accounts, group memberships and folders.

### Collect the inventory

```powershell
powershell -ExecutionPolicy Bypass -File C:\capstone\scripts\inventory.ps1
```

Each successful run replaces [the inventory CSV](evidence/inventory.csv) with a header, one Windows row and one Ubuntu row. If the Ubuntu script fails or returns no data, PowerShell stops before writing the file.

## Why two shells

Windows includes PowerShell for managing local accounts, groups and folder permissions. On Ubuntu, Bash runs `useradd`, `usermod` and `install` to create users, assign groups and set folder ownership. PowerShell passes the employee details to Bash over SSH so the administrator enters them once.

## AI use

We used AI to identify the causes of errors while running commands, format Markdown files for readability and create images for architecture.md