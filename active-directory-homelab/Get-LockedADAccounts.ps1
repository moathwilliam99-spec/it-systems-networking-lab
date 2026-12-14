<#
.SYNOPSIS
    Lists locked-out Active Directory user accounts and optionally unlocks them.
.EXAMPLE
    .\Get-LockedADAccounts.ps1
    .\Get-LockedADAccounts.ps1 -SamAccountName jdoe -Unlock
#>
[CmdletBinding(SupportsShouldProcess = $true)]
param(
    [string]$SamAccountName,
    [switch]$Unlock
)

if (-not (Get-Module -ListAvailable -Name ActiveDirectory)) {
    throw "ActiveDirectory PowerShell module is required (install RSAT or run on a Domain Controller)."
}
Import-Module ActiveDirectory -ErrorAction Stop

$lockedAccounts = Search-ADAccount -LockedOut -UsersOnly | Where-Object {
    -not $SamAccountName -or $_.SamAccountName -eq $SamAccountName
}

if (-not $lockedAccounts) {
    Write-Output "No matching locked-out accounts found."
    return
}

foreach ($account in $lockedAccounts) {
    $details = Get-ADUser -Identity $account.SamAccountName -Properties LockedOut, AccountLockoutTime, BadPwdCount, LastBadPasswordAttempt

    [PSCustomObject]@{
        SamAccountName         = $details.SamAccountName
        Name                   = $details.Name
        LockedOut              = $details.LockedOut
        AccountLockoutTime     = $details.AccountLockoutTime
        BadPwdCount            = $details.BadPwdCount
        LastBadPasswordAttempt = $details.LastBadPasswordAttempt
        DistinguishedName      = $details.DistinguishedName
    }

    if ($Unlock -and $PSCmdlet.ShouldProcess($details.SamAccountName, "Unlock AD account")) {
        Unlock-ADAccount -Identity $details.SamAccountName -ErrorAction Stop
        Write-Output "Unlocked account: $($details.SamAccountName)"
    }
}
