# Lab 03 - AAA & Logon Auditing

AAA = Authentication, Authorization, Accounting.
i understood the first two pretty fast, but Accounting felt kind of abstract. like ok "we log stuff"... so where is it? what does it actually look like?

so in this lab i tried to break into an account on my own PC and then went looking for the evidence.

## the scenario

someone in the office keeps trying to get into a coworker's account (`khalid.test`) by guessing passwords.
later he says "i never touched it" 🙂

can the logs prove what happened?

*(the account is made up, it doesn't even exist on the machine)*

## what i did

**1. turned on logon auditing** (this is the Accounting part)

```powershell
auditpol /set /subcategory:"Logon" /success:enable /failure:enable
auditpol /get /subcategory:"Logon"
```
```
Logon/Logoff
  Logon                     Success and Failure
```

if this is off there's no evidence at all, so it's step one.

**2. played the attacker, 3 wrong guesses** (Authentication)

```powershell
runas /user:khalid.test cmd
```
tried `123456`, `password`, `Khalid2026`:
```
RUNAS ERROR: Unable to run - cmd
1326: The user name or password is incorrect.
```
notice windows doesn't say *which* one was wrong (the user or the password). that's on purpose, it doesn't help the attacker.

**3. went looking for the evidence**

```powershell
Get-WinEvent -FilterHashtable @{LogName='Security'; Id=4625} -MaxEvents 3
```
```
17:49:11  user=khalid.test  logonType=2  status=0xc0000064
17:49:11  user=khalid.test  logonType=2  status=0xc0000064
17:49:11  user=khalid.test  logonType=2  status=0xc0000064
```

all 3 attempts are there, with the time and the account they went after. you can see the same thing in the GUI too:
`eventvwr.msc` → Windows Logs → Security → Filter → `4625`

![event viewer](Event%20Viewer.png)

`aaa.ps1` does the whole thing in one go if you want to try it (run as admin).

## reading the log

| thing | meaning |
|---|---|
| **4625** | failed logon |
| **4624** | successful logon |
| **1102** | someone cleared the security log 🚩 |
| logon type `2` | sitting at the keyboard |
| logon type `3` | over the network (shared folder etc) |
| logon type `10` | RDP (remote desktop) |
| `0xC0000064` | that username doesn't exist |
| `0xC000006A` | the user exists, the password is wrong |

## what i got from this

- `0xC0000064` means they're guessing usernames (user enumeration). `0xC000006A` is worse, they already have a real username and are going after the password
- one fail = someone typo'd. 50 fails in a minute = brute force
- lots of 4625s and then a **4624** on the same account = they guessed it and got in. that's the one you really don't want to see
- for type 3 / 10 the event also shows the attacker's source IP
- an attacker with admin can wipe the log, but wiping it creates event 1102. that's why companies ship logs off the machine to a **SIEM** right away

## on the job

this is basically SOC work: alerts on lots of 4625s, account lockout after X tries, and checking the logs when someone says "wasn't me".
no logs = no proof. with logs it's just a timeline.
