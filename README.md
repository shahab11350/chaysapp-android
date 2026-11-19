# CHAYSAPP — Android

Minimal offline Flutter shell for the CHAYSA app.

## Current stage
The app contains:
- The approved CHAYSA logo asset, centered in a deep burgundy header
- A curved lower edge on the header
- An otherwise empty warm-cream screen
- A locally stored, optional visitor-name welcome experience

The logo artwork is reused from `assets/chaysa_logo.png`; it is not redrawn.

## Welcome experience
- On the first visit, the app asks the visitor's name using the approved Persian copy. Entering a name is optional.
- The welcome card includes the original CHAYSA logo, a soft rounded shape, and a close control.
- Closing the first welcome prompt stores that choice locally, so the prompt is not shown again.
- When a visitor enters a name, it is saved only in Android app-local preferences. The app then shows “چه اسم زیبایی! ممنون [نام] عزیز” with a short supporting line.
- On later visits, the app greets the visitor by the saved name. The returning greeting remains visible for five seconds and fades out over 1.2 seconds.
- The name and welcome choice are not sent to CHAYSA's website or any server.

## Network isolation
- No CHAYSA website domain, API, or website route is used by the app's welcome feature.
- No external question-submission service, Suno embed, or Telegram link remains.
- The only website entry control is the approved gold button, which remains disabled.
- No HTTP client, WebView, URL launcher, or background network request is used.
- The Android APK workflow removes and verifies the absence of Android INTERNET and ACCESS_NETWORK_STATE permissions in generated manifests.

## Build and device verification
GitHub Actions analyzes the source, runs widget tests, builds an ARM64 release APK, verifies its signature and packaged permissions, and uploads the APK as a workflow artifact.

A temporary debug signing key is not suitable for stable in-place updates. Persistent signing configuration must be verified before distributing updates to existing installations.
