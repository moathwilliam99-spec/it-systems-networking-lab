<#
.SYNOPSIS
    Creates Active Directory user accounts in bulk from a CSV file and assigns RBAC groups.
.EXAMPLE
    .\New-BulkADUsers.ps1 -CsvPath .\users-template.csv -DomainDns "corp.lab" -WhatIf
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({ Test-Path $_ -PathType Leaf })]
    [string]$CsvPath,

    [Parameter(Mandatory = $true)]
    [string]$DomainDns,

    [switch]$ForceChangeAtLogon = $true
)

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    throw "ActiveDirectory PowerShell module is required (install RSAT or run on a Domain Controller)."
}
Import-Module ActiveDirectory -ErrorAction Stop

$users = Import-Csv -Path $CsvPath

foreach ($row in $users) {
    $sam = $row.SamAccountName.Trim()
    $ouPath = $row.OrganizationalUnit.Trim()
    $group = $row.SecurityGroup.Trim()

    if (-not $sam -or -not $ouPath) {
        Write-Warning "Skipping row with missing SamAccountName or OrganizationalUnit."
        continue
    }

    if (Get-ADUser -Filter "SamAccountName -eq '$sam'" -ErrorAction SilentlyContinue) {
        Write-Warning "User '$sam' already exists. Skipping."
        continue
    }

    $upn = "$sam@$DomainDns"
    $initialPassword = ConvertTo-SecureString -String $row.TempPassword -AsPlainText -Force

    if ($PSCmdlet.ShouldProcess($sam, "Create AD user in $ouPath and add to $group")) {
        try {
            New-ADUser `
                -Name "$($row.FirstName) $($row.LastName)" `
                -GivenName $row.FirstName `
                -Surname $row.LastName `
                -SamAccountName $sam `
                -UserPrincipalName $upn `
                -Title $row.Title `
                -Department $row.Department `
                -Path $ouPath `
                -AccountPassword $initialPassword `
                -ChangePasswordAtLogon ([bool]$ForceChangeAtLogon) `
                -Enabled $true `
                -ErrorAction Stop

            if ($group) {
                Add-ADGroupMember -Identity $group -Members $sam -ErrorAction Stop
            }

            Write-Output "Created '$sam' in '$ouPath' (Group: $group)"
        }
        catch {
            Write-Error "Failed to provision '$sam': $_"
        }
    }
}
