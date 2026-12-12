# Lab 04 - Honeyfile (Deception)

in lab 03 i learned how to read logon events. but most of the log is normal stuff, so how do you spot the bad guy fast?

one trick from the deception lesson: put out something **nobody has a reason to touch**. if someone touches it, that alone is suspicious.

so i made a fake salaries file and put a "camera" on it.

## the scenario

`salaries_2026.csv` sits in a folder on a shared PC. it looks juicy but it's fake:

```
name,position,salary
Khalid,Finance Manager,38000
Sara,HR Lead,31000
```

no one in the company needs this file. so if it gets opened, someone is snooping 🕵️

*(names and numbers are made up)*

## the 2 keys

i didn't get this at first: watching a file needs **two** things, and one without the other logs nothing.

| key | what it does | think of it like |
|---|---|---|
| 1. audit policy | turns on file auditing for the whole PC | the power for the camera system |
| 2. SACL on the file | says *which* file to watch | the actual camera on the door |

## what i did (all GUI)

**1. made the bait.** `C:\HoneyLab\salaries_2026.csv` with the fake data above

**2. turned on file auditing** (key 1)

`secpol.msc` → Advanced Audit Policy Configuration → System Audit Policies → Object Access → **Audit File System** → Success

![audit policy](audit-policy.png)

same thing in cmd:
```
auditpol /set /subcategory:"File System" /success:enable
```

**3. put the camera on it** (key 2, the SACL)

folder → Properties → Security → Advanced → **Auditing** → Add
```
Principal:   Everyone
Type:        Success
Access:      Read
Applies to:  This folder, subfolders and files
```

**4. played the snoop.** opened the file in Notepad, read it, closed it

**5. checked the log.** Event Viewer → Windows Logs → Security → filter `4663`

```
Event ID: 4663   An attempt was made to access an object.

Subject:
    Account Name:   [hidden]

Object:
    Object Type:    File
    Object Name:    C:\HoneyLab\salaries_2026.csv

Process Information:
    Process Name:   C:\Program Files\WindowsApps\Microsoft.WindowsNotepad_...\Notepad\Notepad.exe

Access Request Information:
    Accesses:       ReadData (or ListDirectory)
    Access Mask:    0x1
```

caught 🚨 who, which file, with what program, and that the contents were read.

## the annoying part (noise)

i put the camera on the **whole folder**, not just the file. after a few minutes the log had **108** events, and only **3** were from Notepad.

the rest were `explorer.exe`, which is just File Explorer showing the folder, loading icons, previews etc. it "reads" the file too, so it gets logged.

took me a while to find the right event lol. lessons:
- watch the **smallest thing possible**. one file > a folder > a whole drive
- `explorer.exe` reading = someone probably just browsed the folder
- `notepad.exe` / `excel.exe` reading = someone opened it and saw the data
- `powershell.exe` reading = very suspicious, could be a script grabbing files

also notepad made 2 kinds of events:

| Accesses | Mask | meaning |
|---|---|---|
| `ReadAttributes` | `0x80` | looked at the file info (size, date) |
| `ReadData` | `0x1` | read the actual contents 🚨 |

the `ReadData` one is the proof someone saw the salaries.

## why this works

a normal employee has zero reason to open this file. so unlike most alerts there's almost no false positives, any access is worth checking.

same idea, other forms:
- **honeyfile**: fake file (this lab)
- **honeytoken**: fake data or credentials, like a fake admin account nobody should use
- **honeypot**: a whole fake server
- **honeynet**: a network of honeypots

## on the job

- real sensitive files (actual payroll, HR) get the same SACL so there's a trail if something leaks. there you also log **Failure**, to see who tried without permission
- companies push the audit policy with **GPO** instead of PC by PC, and send the logs to a **SIEM** that alerts on 4663 for the bait files
- quick exam check: auditing is on but no events show up for the file? → there's no SACL on it
