# Bulk Active Directory User Provisioning Script
# Prompts securely for the initial password (no plain-text credentials stored in script).

$PASSWORD_FOR_USERS = Read-Host -AsSecureString "Enter initial password for new users"
$NUMBER_OF_ACCOUNTS_TO_CREATE = 50

Function Generate-RandomName {
    $c = @('b','c','d','f','g','h','j','k','l','m','n','p','q','r','s','t','v','w','x','z')
    $v = @('a','e','i','o','u','y')
    $name = ""
    for ($i = 0; $i -lt (Get-Random -Min 3 -Max 7); $i++) {
        $name += if ($i % 2 -eq 0) { $c[(Get-Random -Max $c.Count)] } else { $v[(Get-Random -Max $v.Count)] }
    }
    return $name
}

$dn = (Get-ADDomain).DistinguishedName
for ($count = 1; $count -le $NUMBER_OF_ACCOUNTS_TO_CREATE; $count++) {
    $fn = Generate-RandomName
    $ln = Generate-RandomName
    $u = "$fn.$ln"
    Write-Host "Creating user: $u" -BackgroundColor Black -ForegroundColor Cyan
    New-ADUser -Name $u -GivenName $fn -Surname $ln -DisplayName $u -SamAccountName $u `
               -UserPrincipalName "$u@mydomain.com" `
               -AccountPassword $PASSWORD_FOR_USERS `
               -PasswordNeverExpires $true `
               -Path "OU=_EMPLOYEES,$dn" `
               -Enabled $true
}
