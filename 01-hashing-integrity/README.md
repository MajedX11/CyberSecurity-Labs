# Lab 01 - Hashing & Integrity

so after the integrity lesson i wanted to actually see it happen, not just memorize "hash = integrity" for the exam.

## the scenario

this is a real thing that happens to companies (payroll diversion):

HR prepares the monthly payroll file and sends it to finance so they can pay salaries.
before finance opens it, an attacker gets access to the file and changes **one employee's IBAN** to his own account.
name is the same, salary is the same, department is the same. only the IBAN changed.

if you just open the file and look at it, you probably won't notice anything.
the salary goes to the attacker and the employee finds out at the end of the month 💀

*(all names and IBANs here are fake obviously)*

## what i did

made two files:

- `payroll_dec.csv` → the original from HR
- `payroll_dec_tampered.csv` → same file, only Sara's IBAN changed to the attacker's

then hashed both:

```powershell
Get-FileHash .\payroll_dec*.csv -Algorithm SHA256
```

![proof](hash-proof.png)

| file | SHA-256 |
|---|---|
| payroll_dec.csv | `DC2387A748E427E6375E7B5ED78D3DF5B6813F50D764A2D010D5604955AB5E17` |
| payroll_dec_tampered.csv | `5CCEF3B204D98AE6A6FDA8F583DF76AC05B0DB5F591CDF8F9FB784202FD39B9B` |

the hashes are completely different. not "a little different", nothing in common.

## so how would this stop the attack?

HR hashes the file before sending it, and sends the hash to finance in a **different way** (teams message, call, whatever. not in the same email as the file).
finance hashes what they got and compares. doesn't match → don't pay, call HR.

the different channel part is important. if the attacker can change the file AND the hash in the same place, the check is useless.

## things i learned

- same file = same hash, always
- change anything (even one digit) = totally different hash. this is called the avalanche effect
- hashing doesn't hide anything. anyone can still read the salaries. it only tells you if something changed (integrity, not confidentiality)
- SolarWinds 2020 is a good example of where this goes wrong. the bad code was added *before* the update got hashed and signed, so all the checks passed. so the hash is only as good as the moment you made it
