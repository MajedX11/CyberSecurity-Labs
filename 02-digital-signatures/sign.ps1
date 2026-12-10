# makes a key pair for "Khalid", signs approval.txt, exports his public key
$cert = New-SelfSignedCertificate -Subject "CN=Khalid Finance Manager" -CertStoreLocation Cert:\CurrentUser\My -KeySpec Signature

$key = [System.Security.Cryptography.X509Certificates.RSACertificateExtensions]::GetRSAPrivateKey($cert)
$sig = $key.SignData([IO.File]::ReadAllBytes("$PWD\approval.txt"), [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1)
[IO.File]::WriteAllBytes("$PWD\approval.sig", $sig)

Export-Certificate -Cert $cert -FilePath "$PWD\khalid_public.cer" | Out-Null

# delete the private key when done, no need to keep it around
Remove-Item "Cert:\CurrentUser\My\$($cert.Thumbprint)" -DeleteKey
