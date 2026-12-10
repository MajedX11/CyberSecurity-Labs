# Lab 01 · Hashing & Integrity

> **Concept:** Integrity (the "I" in the CIA triad)
> **Tool:** Windows PowerShell `Get-FileHash` (SHA-256)
> **Time:** 5 minutes

## 🎯 Goal
Prove that changing **one character** in a file completely changes its hash, which is how tampering gets detected.

## 🧪 Steps

**1. Create the original file**
```
Transfer 1000 SAR to account 12345
```
Saved as `original.txt`.

**2. Hash it**
```powershell
Get-FileHash .\original.txt -Algorithm SHA256
```

**3. Tamper with it:** change `1000` → `9000` and save as `tampered.txt`.

**4. Hash both**
```powershell
Get-FileHash .\*.txt -Algorithm SHA256
```

## 📊 Results

| File | Content | SHA-256 |
|---|---|---|
| original.txt | Transfer **1000** SAR… | `306D3D5E64B7B8C1054695EC6B96EC567741F8CEEA7890CE167759AFB6AC11C9` |
| tampered.txt | Transfer **9000** SAR… | `D839F05723540F8E211F540751A8A5DD91C45F6122C6FE0ACEAA6B528B5874EA` |

➡️ **1 character changed → 63 of 64 hex digits changed.**
This is the **avalanche effect**: a tiny input change produces a completely different hash.

## 🌍 Real-world link: SolarWinds (2020)
Attackers slipped malicious code into SolarWinds Orion's build process. The poisoned update was then hashed and signed as if it were genuine, so customers' integrity checks passed. Lesson: hashing proves a file **hasn't changed since it was hashed**, so you must also protect *where* and *when* the hash is created.

## 💼 On the job
A finance team receives a payment file from a partner. The partner sends the SHA-256 over a **separate channel** (phone or a signed email). Before processing, the analyst runs `Get-FileHash` and compares. Mismatch → stop, escalate, don't pay.

## ✅ Takeaways
- Same input → same hash, every time
- Any change → totally different hash
- Hashing gives **integrity**, not confidentiality (it doesn't hide the data)
- Share the expected hash over a **different channel** than the file
