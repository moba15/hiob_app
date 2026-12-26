# iOS Release & TestFlight Setup Guide (Linux-Friendly)

This guide explains how to activate signed iOS `.ipa` builds and automatic TestFlight uploads in `.github/workflows/releases.yml` without needing a local Mac.

## How the CI Workflow Works

The `build-ios` job in `.github/workflows/releases.yml` runs in two automatic stages on `macos-latest`:

- **Stage 1 — Unsigned Compile Check (active immediately)**:
  Runs on pull requests, pushes to `main`, version tags (`v*`), and manual `workflow_dispatch`. It installs CocoaPods and runs `make build-ios-no-codesign` to verify the iOS project compiles cleanly without an Apple Developer account.
- **Stage 2 — Signed IPA + TestFlight Upload (activates automatically once secrets are set)**:
  On version tags (`v*`) or manual `workflow_dispatch`, if the Apple signing secrets below are populated, the job imports the Distribution Certificate into a temporary macOS keychain, builds a signed `.ipa` with `make build-ios-ipa`, attaches it as a workflow artifact (`release-ios-ipa`), and uploads it to TestFlight via the App Store Connect API.

## App Identifiers & Capabilities Already Configured

| Setting | Value |
|---|---|
| Bundle Identifier | `de.bachmaier.smartHome` |
| Display Name | `HioB` |
| Device Family | Universal (iPhone + iPad) |
| Minimum iOS Version | `15.0` |
| Entitlements (`ios/Runner/Runner.entitlements`) | `aps-environment` (`production`), `com.apple.developer.networking.wifi-info` (`true`) |
| Export Compliance | `ITSAppUsesNonExemptEncryption = false` |
| Privacy Manifest | `ios/Runner/PrivacyInfo.xcprivacy` |

---

## Step 1: Register App ID & Capabilities (Apple Developer Portal)

1. Enroll in the [Apple Developer Program](https://developer.apple.com/programs/) and note your **Team ID** (found under **Membership details**).
2. Go to **Certificates, Identifiers & Profiles → Identifiers → + → App IDs → App**.
3. Set:
   - **Description**: `HioB Smart Home`
   - **Bundle ID (Explicit)**: `de.bachmaier.smartHome`
4. Enable these **Capabilities**:
   - **Push Notifications**
   - **Access WiFi Information**
5. Click **Continue → Register**.

---

## Step 2: Generate iOS Distribution Certificate (`.p12`) on Linux

You do not need a Mac or Xcode Keychain Access to create a distribution certificate. Run the following on Linux with OpenSSL:

```bash
# 1. Generate a 2048-bit RSA private key and Certificate Signing Request (CSR)
openssl genrsa -out ios_distribution.key 2048
openssl req -new -key ios_distribution.key -out ios_distribution.csr \
  -subj "/CN=HioB iOS Distribution/C=DE"
```

1. Open **Apple Developer Portal → Certificates → + → Apple Distribution**.
2. Upload `ios_distribution.csr` and download the generated `distribution.cer`.
3. Convert the `.cer` + `.key` into a password-protected `.p12` bundle compatible with macOS Keychain (`-legacy` is required on OpenSSL 3.x so `security import` on macOS accepts it cleanly):

```bash
# 2. Convert DER certificate from Apple to PEM
openssl x509 -in distribution.cer -inform DER -out ios_distribution.pem -outform PEM

# 3. Export .p12 (choose a strong password and save it for IOS_P12_PASSWORD)
openssl pkcs12 -export -legacy \
  -inkey ios_distribution.key \
  -in ios_distribution.pem \
  -out ios_distribution.p12

# 4. Base64-encode for GitHub Secrets (single line, no line breaks)
base64 -w 0 ios_distribution.p12 > ios_distribution.p12.b64
```

> Keep `ios_distribution.key`, `ios_distribution.p12`, and the password stored securely (e.g., in a password manager). Never commit them to git.

---

## Step 3: Create an App Store Distribution Provisioning Profile

1. Open **Apple Developer Portal → Profiles → + → Distribution → App Store Connect**.
2. Select App ID `de.bachmaier.smartHome`.
3. Select the **Apple Distribution** certificate created in Step 2.
4. Name it (e.g., `HioB App Store`) and download `HioB_App_Store.mobileprovision`.
5. Base64-encode it:

```bash
base64 -w 0 HioB_App_Store.mobileprovision > profile.mobileprovision.b64
```

The CI workflow automatically reads the profile's `UUID` and `Name` from the `.mobileprovision` file at build time.

---

## Step 4: Create the App & API Key in App Store Connect

1. Open [App Store Connect](https://appstoreconnect.apple.com/) → **Apps → + → New App**:
   - **Platform**: iOS
   - **Name**: `HioB`
   - **Primary Language**: English
   - **Bundle ID**: `de.bachmaier.smartHome`
   - **SKU**: e.g. `de.bachmaier.smartHome`
2. Create an App Store Connect API Key for CI uploads:
   - Go to **Users and Access → Integrations → App Store Connect API → Team Keys → +**.
   - **Name**: `GitHub Actions CI`
   - **Access**: `App Manager` (minimum role required to upload builds to TestFlight).
   - Download the `AuthKey_<KEY_ID>.p8` file (Apple only allows downloading it once!).
   - Record the **Key ID** and **Issuer ID**.
3. Base64-encode the `.p8` key:

```bash
base64 -w 0 AuthKey_XXXXXXXXXX.p8 > appstore_api_key.p8.b64
```

---

## Step 5: Verify Firebase + APNs Push Notifications

1. In [Firebase Console](https://console.firebase.google.com/) (`hiob-60f81` → **Project Settings → Cloud Messaging → Apple app configuration**), ensure your APNs Authentication Key (`.p8`), Key ID, and Team ID are uploaded for `de.bachmaier.smartHome`.
2. Deploy the updated Supabase Edge Function (`supabase/functions/send-notification/index.ts`) so FCM dispatches include the `apns` silent background tickle payload (`apns-push-type: background`, `content-available: 1`).
3. *(Optional)* `lib/firebase_options.dart` already supplies `DefaultFirebaseOptions.ios`. If you also want `GoogleService-Info.plist` bundled in the native target, base64-encode it into the optional `GOOGLE_SERVICE_INFO_PLIST` secret.

---

## Step 6: Configure GitHub Repository Secrets

Add these secrets in **GitHub → Repository → Settings → Secrets and variables → Actions**:

| Secret Name | Required For | Description |
|---|---|---|
| `IOS_BUILD_CERTIFICATE_BASE64` | Signed IPA | Contents of `ios_distribution.p12.b64` |
| `IOS_P12_PASSWORD` | Signed IPA | Password used when exporting `ios_distribution.p12` |
| `IOS_PROVISIONING_PROFILE_BASE64` | Signed IPA | Contents of `profile.mobileprovision.b64` |
| `IOS_TEAM_ID` | Signed IPA | 10-character Apple Developer Team ID |
| `APP_STORE_CONNECT_API_KEY_ID` | TestFlight Upload | Key ID of the App Store Connect `.p8` key |
| `APP_STORE_CONNECT_API_ISSUER_ID` | TestFlight Upload | Issuer ID (UUID) from App Store Connect API page |
| `APP_STORE_CONNECT_API_PRIVATE_KEY_BASE64` | TestFlight Upload | Contents of `appstore_api_key.p8.b64` |
| `GOOGLE_SERVICE_INFO_PLIST` | Optional | Base64-encoded `GoogleService-Info.plist` (fallback uses `DefaultFirebaseOptions.ios`) |

*(Existing secrets `SUPABASE_URL` and `SUPABASE_ANON_KEY` are reused automatically by the iOS job.)*

---

## Step 7: Trigger a Release & App Review Notes

1. Push a version tag (e.g., `git tag v0.1.0-alpha.4 && git push origin v0.1.0-alpha.4`) or run **Actions → Build Releases → Run workflow**.
   - Tag versions like `v0.1.000-alpha.4` are automatically normalized to strict Apple SemVer (`0.1.0`) for `CFBundleShortVersionString` (`ITMS-90060`), while `CFBundleVersion` uses `git rev-list --count HEAD`.
2. Wait ~5–15 minutes after upload for Apple to finish processing the build in **App Store Connect → TestFlight**.
3. **Before submitting to App Store Review**:
   - Provide screenshots for both **iPhone** and **iPad** (since the app is Universal).
   - Provide a **Privacy Policy URL** and complete the App Privacy questionnaire in App Store Connect.
   - In **App Review Notes**, explain that HioB is a self-hosted smart home client for ioBroker (local LAN gRPC/WebViews + optional Wi-Fi SSID detection for automatic local/remote server switching).
   - **iOS Background Push Note**: Unlike Android high-priority FCM, iOS throttles silent `content-available: 1` background pushes and does not wake force-quit apps.
