# Lab 02 - Digital Signatures

after the hashing lab i had a question. ok the hash tells me the file changed, but it doesn't tell me *who* sent it. and an attacker can just change the file and make a new hash for it lol

so this one is about digital signatures (non-repudiation)

## the scenario

Khalid is the finance manager. he sends an approval to the finance team:

> Approved: pay 50,000 SAR to Al-Noor Trading for invoice INV-2291. - Khalid, Finance Manager

two things can go wrong here:
- someone changes the amount on the way (50,000 → 500,000)
- or later Khalid says "i never approved this" 🙃

*(Khalid, the company and the invoice are all made up)*

## how it works (the way i understood it)

Khalid gets 2 keys:
- **private key** → only he has it. he signs with it
- **public key** → he gives it to everyone. they use it to check his signature

think of the private key like his personal stamp in his pocket, and the public key like a picture of the stamp that everyone has so they can compare.

## what i did

1. wrote the approval in notepad → `approval.txt`
2. made Khalid's keys and signed the file → `approval.sig` + `khalid_public.cer`. the keys came from a self-signed cert:
   ```powershell
   New-SelfSignedCertificate -Subject "CN=Khalid Finance Manager" -CertStoreLocation Cert:\CurrentUser\My
   ```
3. checked the signature with the public key
4. changed 50,000 to 500,000 → `approval_tampered.txt`, kept the same signature, checked again

![proof](signature-proof.png)

original → **VALID**
tampered → **INVALID**

## why the attacker loses

the signature isn't secret, anyone can copy `approval.sig`. but it only matches the exact content Khalid signed.
to make a new signature for 500,000 you need Khalid's private key, and the attacker doesn't have it.

and Khalid can't say "wasn't me" either, because nobody else has his private key. that's non-repudiation.

## things i learned

- hash = "did it change?"
- signature = "did it change?" + "who signed it?"
- signing doesn't hide anything, anyone can still read the file. if it's secret you need encryption too
- if someone steals the private key, they can sign as Khalid and it'll show as valid. that's why companies keep keys in smart cards / HSMs
- my cert is self-signed (i basically vouched for myself). in real life you need a CA to confirm the key actually belongs to Khalid

| i want to... | use |
|---|---|
| know if a file changed | hash |
| prove who sent it | digital signature |
| stop others from reading it | encryption |
