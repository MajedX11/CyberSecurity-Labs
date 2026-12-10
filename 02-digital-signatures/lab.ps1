# usage:
#   .\lab.ps1 sign                          -> makes Khalid's keys, signs approval.txt
#   .\lab.ps1 verify                        -> checks approval.txt
#   .\lab.ps1 verify approval_tampered.txt  -> checks the edited one
param([string]$Action = "verify", [string]$File = "approval.txt")

if ($Action -eq "sign") {
    $cert = New-SelfSignedCertificate -Subject "CN=Khalid Finance Manager" -CertStoreLocation Cert:\CurrentUser\My -KeySpec Signature
    $key = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
    $sig = $key.SignData([IO.File]::ReadAllBytes("$PWD\$File"), [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
    [IO.File]::WriteAllBytes("$PWD\approval.sig", $sig)
    Export-Certificate -Cert $cert -FilePath "$PWD\khalid_public.cer" | Out-Null
    # delete the private key when done, no need to keep it around
    Remove-Item "Cert:\CurrentUser\My\$($cert.Thumbprint)" -DeleteKey
    Write-Host "  signed $File -> approval.sig + khalid_public.cer"
}
else {
    $cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2("$PWD\khalid_public.cer")
    $pub = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPublicKey($cert)
    $sig = [IO.File]::ReadAllBytes("$PWD\approval.sig")
    $ok = $pub.VerifyData([IO.File]::ReadAllBytes("$PWD\$File"), $sig, [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
    Write-Host "  content: $(Get-Content "$PWD\$File" -Raw)"
    if ($ok) { Write-Host "  Signature VALID" -ForegroundColor Green } else { Write-Host "  Signature INVALID" -ForegroundColor Red }
}
