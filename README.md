# CHAYSAPP — Android

Independent Flutter Android app for the CHAYSA store.

## Current stage

This is the first installable app scaffold. It includes:
- Home, categories, search, product details and more sections
- Persian right-to-left layout
- Bright cream, green, yellow, coral and sky palette
- Local sample products for interface testing
- GitHub Actions workflow that analyzes, tests and builds a debug APK

## Important limitations of this first build

- Sample products and descriptions are placeholders, not live store inventory.
- Product photos, official approved CHAYSA logo artwork and final brand assets are not connected yet.
- Ordering and payment are not implemented in the app. The intended flow is to open the matching product order page on the existing store website after verified URLs are supplied.
- FAQ, contact and invitation sections are interface placeholders pending connection to real services.
- No customer accounts, checkout, or backend API are included yet.

## Build

The GitHub Actions workflow runs on pushes to `main` and can also be started manually. It uploads a debug APK as an Actions artifact for device testing.

The debug APK is for the first UI/device test. Before distributing updates that must install over the same app, configure a persistent signing key and keep the Android application ID and signing key unchanged.

## Isolated preview builds

For a preview APK, point site-backed pages and the guide API at the isolated preview host:

flutter build apk --dart-define=CHAYSA_BASE_URL=https://<preview-host>/

If the question form is also tested, provide a separate test Worker URL:

flutter build apk --dart-define=CHAYSA_BASE_URL=https://<preview-host>/ --dart-define=CHAYSA_QUESTION_API_URL=https://<test-worker-host>/

The defaults remain the existing production endpoints. Do not use a preview APK to submit live questions or orders; the separate question Worker must also be isolated before testing that flow.

