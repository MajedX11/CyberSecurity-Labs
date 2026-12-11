# Lab 03 - AAA: who tried to log in?
# run as admin
param([string]$Out = "$PSScriptRoot\output.txt")

Add-Type @"
using System; using System.Runtime.InteropServices;
public class Logon {
  [DllImport("advapi32.dll", SetLastError=true, CharSet=CharSet.Unicode)]
  public static extern bool LogonUser(string u, string d, string p, int type, int prov, out IntPtr tok);
}
"@

# 1) make sure Windows records logons (Accounting)
auditpol /set /subcategory:"Logon" /success:enable /failure:enable | Out-Null

# 2) someone tries to get into "khalid.test" with wrong passwords (Authentication fails)
$start = Get-Date
foreach ($guess in "123456", "password", "Khalid2026") {
    $t = [IntPtr]::Zero
    $ok = [Logon]::LogonUser("khalid.test", ".", $guess, 2, 0, [ref]$t)
    "try '$guess' -> $(if ($ok) {'OK'} else {'DENIED'})"
}
Start-Sleep 2

# 3) read the log: who failed, when, and why
"`n--- failed logons (4625) ---"
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625; StartTime=$start} |
  ForEach-Object {
    $x = [xml]$_.ToXml(); $d = @{}; $x.Event.EventData.Data | % { $d[$_.Name] = $_.'#text' }
    "{0}  user={1}  logonType={2}  status={3}" -f $_.TimeCreated.ToString('HH:mm:ss'), $d.TargetUserName, $d.LogonType, $d.SubStatus
  }

"`n--- last successful logon (4624) ---"
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4624} -MaxEvents 50 |
  Where-Object { $_.Properties[8].Value -in 2,7,11 } | Select-Object -First 1 |
  ForEach-Object { "{0}  logonType={1}  (that's you, logging into your PC)" -f $_.TimeCreated.ToString('yyyy-MM-dd HH:mm'), $_.Properties[8].Value }
