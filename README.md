# CHAYSAPP — Android

Independent Flutter Android app for the CHAYSA store.

## Current app behavior

- Opens to the CHAYSA app home screen; it does not automatically launch the website.
- Keeps the app's burgundy, coral, blush-pink, lavender and warm-ivory visual identity.
- Preserves the home, search shortcut, expandable “امکانات بیشتر” section, music shortcut, exit action, and the two-item bottom navigation.
- The app does not maintain a second product catalogue. Product browsing, cart selection, checkout and order submission run on the existing CHAYSA website inside the app's WebView.
- Website pages remain inside the app. Links that normally open a new browser tab are redirected into the same WebView, and Android Back navigates WebView history before leaving the page.

## App button destinations

| App action | Website destination |
|---|---|
| Products / search / bottom Products | `products.html` |
| Postcard and invitation | `invitation.html` |
| Q&A | `#questions` on the home page |
| About | `#about` on the home page |
| Tutorials | `tutorials.html` |
| Music | `#chaysaMusicPlayer` on the home page |
| Exit | `exit.html` |

The product website page owns the live catalogue, cart, checkout form and order submission. The app does not duplicate these flows.

## Website and release limitations

- The approved production address remains `https://chaysa.up.railway.app/`. Do not silently switch to the backup Railway deployment.
- The production domain has previously returned Railway “Not Found / domain provisioned” responses. Route mapping in the app does not prove that the live website is currently healthy; verify the domain before producing a customer-ready release.
- The website repository is separate and remains unchanged by this Android-only work.
- This branch and its APK are previews until Flutter analysis, tests, Android build, live-domain checks and device-level navigation tests pass.
- Configure a persistent signing key before distributing updates that must install over the same app.

## Build

GitHub Actions runs Flutter analysis, tests and a debug APK build for pull requests targeting `main` and pushes to `main`. The debug APK is for testing, not a signed production release.
