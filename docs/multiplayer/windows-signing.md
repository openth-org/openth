# Signing OpenTH.exe on Windows

Without a signature, Windows SmartScreen shows "Windows protected your PC"
with "Unknown publisher", and many players stop there. Since 8 December 2026
`OpenTH.exe` in every release is signed with OpenTH's code signing
certificate, so Windows names the publisher ("Open Source Developer" and the
maintainer's name).

A signature alone does not end the SmartScreen warning: Microsoft builds the
reputation of a certificate from how many people run its files, over weeks.
Until then players still click **More info**, then **Run anyway** (the
website's install steps say so). A signed exe can also be sent to Microsoft
for review at https://www.microsoft.com/wdsi/filesubmission ("Software
developer", product "Microsoft Defender SmartScreen", "Incorrectly
detected"); the first one was sent on 8 December 2026.

## The certificate

Certum's "Open Source Code Signing in the cloud" (365 days, about 49 EUR,
https://shop.certum.eu). Certum issues it to a natural person after an
identity check and puts "Open Source Developer" before the name. The private
key never leaves Certum's cloud (SimplySign): signing needs a one-time code
from the SimplySign phone app, or the TOTP seed behind those codes.

- Valid 8 December 2026 to **8 December 2027**. Files signed before that keep
  their signature afterwards, because each one carries a timestamp from
  Certum's time server.
- Certum's identity check is valid until **6 March 2027**. A renewal after
  that date needs a new check, so renew in good time.
- Chain: the certificate, Certum Code Signing 2021 CA, Certum Trusted Network
  CA 2, Certum Trusted Network CA (a root Windows already trusts).

When the certificate is renewed, the new one has a new thumbprint; the
workflow checks only that the signer is an "Open Source Developer"
certificate with a valid chain and a timestamp, so it needs no change. Only
the secret `CERTUM_OTP` changes if Certum issues a new SimplySign QR code.

## The workflow

`.github/workflows/sign-windows.yml` runs when a release is published, if the
repository variable `WINDOWS_SIGNING` is `on`:

1. On Linux it waits (up to an hour) for the release's `-win64.zip` and looks
   in `OpenTH.exe`'s certificate table. An exe that is signed already (a
   stable release made from a signed test build) is left as it is.
2. On GitHub's Windows machine it downloads `ssign` (a small open-source
   SimplySign client, https://github.com/Le-Syl21/ssign, MIT; not Certum's own
   tool), pinned by version and SHA-256, and signs `OpenTH.exe` with SHA-256
   and Certum's timestamp.
3. Windows' own `signtool verify /pa` and `Get-AuthenticodeSignature` check
   the result: the signature must be valid, the signer an "Open Source
   Developer" certificate, and a timestamp present. It also prints the exe's
   version (for example 1.6.0).
4. It puts the signed exe back into the zip (every other file unchanged; the
   job compares the file lists), keeps the zip as the run's artifact,
   replaces the zip on the release and puts the new SHA-256 into the notes.

Only `OpenTH.exe` is signed, not the libraries beside it (SDL, FFmpeg and
the others are not ours to sign).

By hand: Actions > Windows signing > Run workflow, "Use workflow from" the
release's tag. With "publish" off the signed zip is only kept as the run's
artifact. GitHub offers this button only while the workflow is on the default
branch (master).

## The secrets

They are in the GitHub environment `windows-signing` (Settings >
Environments; needs admin rights on openth-org/openth). Its deployment rule
lets only release tags (`mp-*`) use them, not a pushed branch. Nobody can
read them back from GitHub; workflows can only use them, and GitHub masks
them in the logs.

| Name | Value |
| --- | --- |
| `CERTUM_EMAIL` | the e-mail address of the Certum account |
| `CERTUM_OTP` | the `otpauth://` text of the SimplySign QR code (the TOTP seed) |

The maintainer keeps a copy of both in their password manager. The seed signs
as OpenTH until the SimplySign QR code is issued again, so it is read only
from the environment and never printed. If it ever leaks, have Certum issue a
new SimplySign QR code (that ends the old seed), put the new text into
`CERTUM_OTP`, and, if files were signed that are not ours, ask Certum to
revoke the certificate.

## Checking a download

In PowerShell:

    Get-AuthenticodeSignature .\OpenTH.exe | Format-List Status, SignerCertificate, TimeStamperCertificate

`Status` must be `Valid`, the signer "Open Source Developer ...", issued by
"Certum Code Signing 2021 CA". Or right-click `OpenTH.exe` > Properties >
Digital Signatures.

The macOS app has its own signature from Apple: see
[macos-signing.md](macos-signing.md).
