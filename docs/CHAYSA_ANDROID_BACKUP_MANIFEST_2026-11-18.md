# CHAYSA Android Backup Manifest — 2026-11-18

## Source snapshot

- Repository: `shahab11350/chaysapp-android` (private)
- Captured branch: `main`
- Captured commit: `aa9fb4c6fb5ed45e8a345d56fdb807919afb6d23`
- Snapshot branch: `backup/full-snapshot-2026-11-18`
- Open PR head snapshots: #2, #3, #4, #5, #6 under `backup/2026-11-18/pr-<number>`

## Build artifact

- GitHub Actions run #185 / ID `44087856505`
- Artifact name: `chaysapp-android-webview-arm64`
- Branch: `feat/chaysa-real-3d-companion`
- Commit: `c8202f1307e3842562a4c5675eee3bc24bdc1cde`
- ZIP SHA-256: `331de89b13008ee1650638600d30aed33b713842278a819b302683720583a76e`
- Contents: `app-debug.apk`
- Extracted APK SHA-256: `3db7fad9e9485046014b55f11f60e1994861d7a1eff2467685be0775aed10f65`

This is a debug build from PR #4's feature branch, not a release-signed APK and not a build of the captured `main` branch. The most recent PR #6 CI run (ID `44274624928`) failed and produced no artifact.

## Verification and limits

- Source snapshot and open-PR snapshots were created at their exact commit SHAs.
- The Actions ZIP passed `unzip -t`; the extracted file was identified as an Android APK and its SHA-256 was calculated.
- No Android source code was modified by this backup operation.
- Signing keystore, passwords, and other secrets are not part of the repository snapshot or debug APK; recovery must use a separate secure process.
- The APK does not replace the source snapshot. The private GitHub repository remains the authoritative source for app code.


## External question API dependency not captured

- `lib/main.dart` points to the Cloudflare Worker `black-mud-3a10` at `https://black-mud-3a10.faryadereza.workers.dev/`.
- The Worker source and live configuration are not present in this repository snapshot. Its current Cloudflare state was not rechecked in this backup session.
- Its deployed code and secure secret-recovery record must be exported separately before the Android app and its backend can be called fully backed up.
