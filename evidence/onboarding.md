# Onboarding test: one command, two nodes

- **Date:** 2026-12-27
- **Run on:** Windows VM `DESKTOP-MQJROCR` (`192.168.56.10`)
- **Second node:** Ubuntu VM `lab01-amina` (`192.168.56.20`), reached over SSH
- **Test employee:** `test-user2`, group `operators`

The same command was run twice in PowerShell as administrator:

```powershell
powershell -ExecutionPolicy Bypass -File C:\capstone\scripts\onboard.ps1 -Login test-user2 -FullName "Test User" -Group operators
```

## First run: the employee is created

```text
Group operators created
Temporary password for test-user2: ***********
User test-user2 created
Added to operators
Added to Users
Folder C:\Company\test-user2 created
[sudo: authenticate] Password:
Group operators: already exists
User test-user2: created
Membership test-user2 in operators: created
Folder /srv/company/test-user2: created
Done: test-user2 is ready on lab01-amina
Connection to 192.168.56.20 closed.
```

The lines before the `sudo` password come from Windows, the lines after it
come from Ubuntu. The group `operators` already existed on Ubuntu because an
earlier test of `onboard.sh` had created it.

## Second run: nothing is duplicated

```text
Group operators already exists
User test-user2 already exists
Already in operators
Already in Users
Folder C:\Company\test-user2 already exists
[sudo: authenticate] Password:
Group operators: already exists
User test-user2: already exists
Membership test-user2 in operators: already exists
Folder /srv/company/test-user2: already exists
Done: test-user2 is ready on lab01-amina
Connection to 192.168.56.20 closed.
```

## Screenshot

![Both onboarding runs](onboarding-two-runs.png)

## Result

One command created the employee on both nodes. Running it again was safe:
no errors and no duplicates.
