# CHAYSAPP — Android

Minimal offline Flutter shell for the CHAYSA app.

## Current stage
The app intentionally contains only:
- The approved CHAYSA logo asset, centered in a deep burgundy header
- A curved lower edge on the header
- An otherwise empty warm-cream screen

The logo artwork is reused from `assets/chaysa_logo.png`; it is not redrawn. No separate app title, number, or decorative top rule is displayed.

All product data, pages, forms, links, embedded media, and interactive features have been removed.

## Network isolation
- No CHAYSA website domain, API, or website route is referenced by the app.
- No external question-submission service, Suno embed, or Telegram link remains.
- Network, browser, and persistent-storage packages are not app dependencies.
- The Android APK workflow removes and verifies the absence of Android INTERNET and ACCESS_NETWORK_STATE permissions in generated manifests.
- The app source contains no HTTP client, WebView, URL launcher, or network request code.

This is source-level and build-manifest isolation. The APK build and merged-manifest checks must pass before this stage can be considered build-verified. Physical device testing is still required.

## Build and device verification
GitHub Actions analyzes the source, runs widget tests, builds an ARM64 release APK, verifies its signature, and uploads the APK as a short-lived workflow artifact.

A temporary debug signing key is not suitable for stable in-place updates. Persistent signing configuration must be verified before distributing updates to existing installations.


## Website entry button
A gold “ورود به سایت چایسا” control is present at the top-right of the shared header and is intentionally disabled. Its approved destination is `https://chaysa.up.railway.app/`, but no browser launch or network activity is possible until the owner explicitly authorizes activation. Future pages should reuse the shared `ChaysaHeader` widget.
