# Test-only signing key

`ambulink-test.jks` signs the **test APK** built by GitHub Actions, so the APK always has
the same fingerprint and Google sign-in works in testing. It is public on purpose and
must never be used for the Play Store; the store build uses a separate private key
(android/key.properties, never committed).

SHA-1:   2C:65:12:5B:0F:F7:AA:A8:26:27:F0:93:0E:50:C8:05:01:9A:F8:54
SHA-256: FA:C3:3D:1E:F1:A4:95:41:7D:63:E9:3A:99:E6:A8:AD:2E:3C:00:6B:ED:71:60:8E:3E:2F:7E:47:C8:11:1D:74
