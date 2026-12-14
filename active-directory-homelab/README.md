# Enterprise Active Directory and Windows Server Homelab

Documentation and PowerShell automation scripts for a virtualized Windows Server 2019/2022 Active Directory Domain Services (AD DS) environment supporting Windows 11 and Ubuntu Linux client endpoints.

## Lab Topology

- Domain Controller: Windows Server 2019/2022 (`DC01.corp.lab`, static IP `192.168.10.10/24`)
- Roles Installed: AD DS, DNS Server, DHCP Server
- Domain Clients: Windows 11 Pro (`WS-WIN11-01`), Ubuntu Desktop/Server (`LX-UBUNTU-01` joined via SSSD/realmd)
- Internal Domain: `corp.lab` (`CORP` NetBIOS)

## Organizational Unit (OU) Hierarchy

OUs separate user accounts, workstations, servers, and security groups so Group Policy Objects (GPOs) apply cleanly by scope:

```text
corp.lab
├── Corp-Users
│   ├── IT-Admin
│   ├── Support-Tier1
│   ├── Finance
│   └── Operations
├── Corp-Workstations
│   ├── Windows-11
│   └── Linux-Endpoints
├── Corp-Servers
├── Corp-Groups
│   └── RBAC-Roles
└── Disabled-Accounts
```

## Role-Based Access Control (RBAC) Groups

| Security Group | Scope | Purpose |
|---|---|---|
| `GG-IT-Admins` | Global | Domain administration and server maintenance |
| `GG-Helpdesk-Tier1` | Global | Delegated password resets and account unlocks under `Corp-Users` |
| `GG-Finance-Staff` | Global | Access to Finance network shares and reporting apps |
| `GG-Ops-Staff` | Global | Standard user access to Operations resources |
| `DL-Share-Finance-RW` | Domain Local | Read/write NTFS and share permissions on `\\DC01\Finance` |
| `DL-Workstation-USB-Allow` | Domain Local | Exception group for authorized removable storage devices |

Access follows the IGDLA pattern: user accounts are placed in Global Groups (`GG-*`), Global Groups are nested inside Domain Local Groups (`DL-*`), and permissions are assigned to the Domain Local Groups.

## Group Policy Object (GPO) Baselines

1. **Default Domain Password Policy** (linked at domain root):
   - Minimum password length: 12 characters
   - Password complexity: Enabled
   - Maximum password age: 90 days
   - Account lockout threshold: 5 invalid logon attempts
   - Lockout duration / reset counter: 15 minutes

2. **Baseline - Endpoint Security** (linked to `Corp-Workstations`):
   - Disable guest account and rename local Administrator reference
   - Enable Windows Defender Firewall across Domain and Private profiles
   - Screen lock timeout: 10 minutes of inactivity (`Interactive logon: Machine inactivity limit`)
   - Disable SMBv1 client/server protocols

3. **Baseline - USB Removable Storage Restriction** (linked to `Corp-Workstations`):
   - `Computer Configuration > Administrative Templates > System > Removable Storage Access`
   - Set `All Removable Storage classes: Deny all access` to Enabled for standard endpoints
   - Security filtering excludes `DL-Workstation-USB-Allow` for approved exception devices

## DHCP and DNS Configuration

- **DHCP Scope (`192.168.10.0/24`)**:
  - Address Pool: `192.168.10.100` to `192.168.10.200`
  - Router (Option 003): `192.168.10.1`
  - DNS Server (Option 006): `192.168.10.10`
  - DNS Domain Name (Option 015): `corp.lab`
  - Static Reservations: Assigned by MAC address for servers, network printers, and lab management hosts (e.g., `192.168.10.20` for `PRT-LAB-01`)

- **DNS Zones**:
  - Forward Lookup Zone: `corp.lab` (Active Directory-integrated, secure dynamic updates only)
  - Reverse Lookup Zone: `10.168.192.in-addr.arpa` (PTR records for `DC01` and static reservations)
  - External Forwarders: Configured upstream DNS forwarders for non-internal name resolution

## PowerShell Administration Scripts

- [`New-BulkADUsers.ps1`](New-BulkADUsers.ps1) - Reads [`users-template.csv`](users-template.csv), creates AD accounts in the target OU, assigns RBAC security groups, and supports `-WhatIf`.
- [`Get-LockedADAccounts.ps1`](Get-LockedADAccounts.ps1) - Lists currently locked-out AD user accounts with lockout timestamps and bad password counts, with an optional `-Unlock` switch for Tier 1 remediation.

### Example Usage

```powershell
# Preview bulk onboarding without making changes
.\New-BulkADUsers.ps1 -CsvPath .\users-template.csv -DomainDns "corp.lab" -WhatIf

# Check for locked-out accounts
.\Get-LockedADAccounts.ps1

# Audit and unlock a specific locked account
.\Get-LockedADAccounts.ps1 -SamAccountName jdoe -Unlock -Confirm:$false
```
