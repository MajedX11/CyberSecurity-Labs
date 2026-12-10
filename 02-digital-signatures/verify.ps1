param([string]$File = "approval.txt")
$cert = New-Object System.Security.Cryptography.X509Certificates.X509Certificate2("$PWD\khalid_public.cer")
$pub = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPublicKey($cert)
$sig = [IO.File]::ReadAllBytes("$PWD\approval.sig")
$ok = $pub.VerifyData([IO.File]::ReadAllBytes("$PWD\$File"), $sig, [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
Write-Host "  content: $(Get-Content "$PWD\$File" -Raw)"
if ($ok) { Write-Host "  Signature VALID" -ForegroundColor Green } else { Write-Host "  Signature INVALID" -ForegroundColor Red }
