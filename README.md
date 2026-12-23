<p align="center">
<img src="https://i.imgur.com/pU5A58S.png" alt="Microsoft Active Directory Logo"/>
</p>

<h1>On-premises Active Directory Deployed in the Cloud (Azure)</h1>

<h2>Description</h2>
In this lab, I deployed an on-premises style <b>Active Directory Domain Services (AD DS)</b> environment across two Windows virtual machines inside a Microsoft Azure Virtual Network. I configured a static private IP address on the domain controller (<code>DC-1</code>), promoted it to the <code>mydomain.com</code> forest with integrated DNS, pointed the member machine (<code>Client-1</code>) to <code>DC-1</code> as its custom DNS server, and joined <code>Client-1</code> to the domain. From there, I structured custom Organizational Units (<code>_ADMINS</code>, <code>_CLIENTS</code>, and <code>_EMPLOYEES</code>), delegated domain administrator and Remote Desktop permissions, automated bulk provisioning of 50 employee accounts with PowerShell, configured a domain-wide <b>Account Lockout Policy</b> through Group Policy, and deleted the Resource Group afterward to keep Azure costs clean.
<br />


<h2>Languages and Utilities Used</h2>

- <b>Microsoft Azure Portal</b> (Virtual Machines, Virtual Networks, Static Private IPs, Custom DNS)
- <b>Server Manager</b> (AD DS and DNS Server Roles)
- <b>Active Directory Users and Computers (ADUC)</b>
- <b>Group Policy Management Editor</b> (Default Domain Policy)
- <b>Windows PowerShell &amp; PowerShell ISE</b> (<code>New-ADUser</code>, <code>Get-ADDomain</code>, <code>ping</code>, <code>ipconfig /all</code>)
- <b>Remote Desktop Protocol (RDP)</b>

<h2>Environments Used</h2>

- <b>Microsoft Azure (Azure for Students)</b>
- <b>Domain Controller</b> (<code>DC-1</code>, Windows Server, Static Private IP: <code>10.0.0.4</code>, Domain: <code>mydomain.com</code>)
- <b>Domain-Joined Client</b> (<code>Client-1</code>, Windows, Private IP: <code>10.0.0.5</code>, Custom DNS: <code>10.0.0.4</code>)

<h2>Program walk-through:</h2>

<p align="center">
1.) I created a dedicated Azure Resource Group (<code>rg-coursecareers-lab5</code>) containing both virtual machines (<code>DC-1</code> and <code>Client-1</code>) along with their shared Virtual Network (<code>DC-1-vnet</code>), network interfaces, Network Security Groups, OS disks, and public IP addresses so every lab resource could be managed and removed cleanly together. <br/>
<img src="images/01-azure-rg-vms.png" height="80%" width="80%" alt="Azure Resource Group rg-coursecareers-lab5 showing DC-1, Client-1, and supporting resources"/>
<br />
<br />
2.) On <code>DC-1</code>'s network interface (<code>dc-1543</code>), I changed the IPv4 private IP assignment from Dynamic to <b>Static</b> (<code>10.0.0.4</code>) on subnet <code>default (10.0.0.0/24)</code> so the domain controller and DNS server maintain a fixed internal address. <br/>
<img src="images/02-dc1-static-ip.png" height="80%" width="80%" alt="DC-1 network interface configured with static private IP 10.0.0.4"/>
<br />
<br />
3.) On <code>Client-1</code>'s network interface (<code>client-1172</code>), I switched DNS servers from Virtual network inherited to <b>Custom</b> and entered <code>10.0.0.4</code> so <code>Client-1</code> resolves <code>mydomain.com</code> directly through <code>DC-1</code>. <br/>
<img src="images/03-client1-custom-dns.png" height="80%" width="80%" alt="Client-1 network interface configured with custom DNS server 10.0.0.4"/>
<br />
<br />
4.) From <code>Client-1</code>, I verified network connectivity and domain DNS settings in PowerShell using <code>whoami</code>, <code>ping -n 3 10.0.0.4</code> (0% packet loss, &lt;1ms RTT), and <code>ipconfig /all</code>, confirming Primary DNS Suffix <code>mydomain.com</code>, IPv4 address <code>10.0.0.5</code>, and DNS Server <code>10.0.0.4</code>. <br/>
<img src="images/04-client1-ping-ipconfig.png" height="80%" width="80%" alt="PowerShell on Client-1 verifying ping to DC-1 and ipconfig /all showing mydomain.com and DNS 10.0.0.4"/>
<br />
<br />
5.) On <code>DC-1</code>, I installed the <b>Active Directory Domain Services (AD DS)</b> and <b>DNS</b> server roles and promoted the server to a domain controller for the new forest <code>mydomain.com</code>, verified in Server Manager. <br/>
<img src="images/05-dc1-server-manager-adds.png" height="80%" width="80%" alt="Server Manager Dashboard on DC-1 showing AD DS and DNS roles active"/>
<br />
<br />
6.) In <b>Active Directory Users and Computers (ADUC)</b>, I created three top-level Organizational Units (<code>_ADMINS</code>, <code>_CLIENTS</code>, and <code>_EMPLOYEES</code>) and provisioned a dedicated administrator account (<code>Jane Doe</code> / <code>jane_admin</code>) inside <code>_ADMINS</code> with membership in <b>Domain Admins</b> and <b>Domain Users</b>. <br/>
<img src="images/06-aduc-ous-and-admin.png" height="80%" width="80%" alt="ADUC showing _ADMINS, _CLIENTS, and _EMPLOYEES OUs with Jane Doe in Domain Admins"/>
<br />
<br />
7.) After joining <code>Client-1</code> to <code>mydomain.com</code>, I moved its computer object into the <code>_CLIENTS</code> Organizational Unit in ADUC so workstation policies can be scoped cleanly. <br/>
<img src="images/07-aduc-client1-domain-joined.png" height="80%" width="80%" alt="ADUC showing Client-1 computer object inside the _CLIENTS OU"/>
<br />
<br />
8.) On <code>Client-1</code>, I opened <b>System Properties -&gt; Remote -&gt; Remote Desktop Users</b> and added <code>MYDOMAIN\Domain Users</code> so standard domain accounts can authenticate to the workstation over RDP. <br/>
<img src="images/08-client1-rdp-domain-users.png" height="80%" width="80%" alt="Client-1 Remote Desktop Users dialog with MYDOMAIN\Domain Users added"/>
<br />
<br />
9.) Back on <code>DC-1</code>, I ran <a href="Generate-Names-Create-Users.ps1"><code>Generate-Names-Create-Users.ps1</code></a> in PowerShell ISE (prompting securely for the initial password with <code>Read-Host -AsSecureString</code>) to automate creating 50 employee accounts inside the <code>_EMPLOYEES</code> OU, then verified all 50 accounts in ADUC. <br/>
<img src="images/09-dc1-powershell-bulk-users.png" height="80%" width="80%" alt="PowerShell ISE bulk user creation script alongside 50 created users in the _EMPLOYEES OU"/>
<br />
<br />
10.) Finally, I opened the <b>Default Domain Policy</b> in Group Policy Management Editor (<code>Computer Configuration -&gt; Policies -&gt; Windows Settings -&gt; Security Settings -&gt; Account Policies -&gt; Account Lockout Policy</code>) and configured an <b>Account lockout threshold</b> of <code>5 invalid logon attempts</code> with a <code>30 minutes</code> lockout duration and <code>30 minutes</code> reset counter. <br/>
<img src="images/10-gpo-account-lockout-policy.png" height="80%" width="80%" alt="Group Policy Management Editor showing Account Lockout Policy set to 5 invalid logon attempts and 30 minutes"/>
</p>

<h2>Key Observations &amp; Cleanup</h2>

- <b>Security Hygiene:</b> The bulk provisioning script uses <code>Read-Host -AsSecureString</code> so no plain-text passwords are stored in scripts or committed to source control.
- <b>Resource Cleanup:</b> After capturing all verification screenshots, I closed the RDP sessions and deleted the <code>rg-coursecareers-lab5</code> Resource Group in the Azure Portal so both VMs, disks, and public IPs were removed and would not continue consuming Azure credits.
