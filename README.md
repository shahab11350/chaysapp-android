# CHAYSA Android

The Android app opens the official CHAYSA website inside the app using Flutter WebView.

## Product decision

The website is the single source of truth for storefront content and behavior. The app does not maintain a second, incomplete product catalogue or a separate checkout implementation. The official site pages, forms, product catalogue, shopping flow, health-advisor section, tutorials, Q&A, invitation tools, and music remain available inside the app's WebView.

The app provides:
- In-app navigation to the published CHAYSA website sections.
- JavaScript-enabled website rendering.
- Back, refresh, loading, and retry controls.
- External handling for non-HTTPS schemes such as telephone and email links.

## Scope and safety

- No 3D companion, mascot overlay, GLB asset, or 3D viewer dependency.
- No changes to the website source, website services, or production deployment.
- The app branch is `feat/chaysa-real-3d-companion`; PR #4 remains unmerged unless the owner explicitly authorizes merging.
- Website behavior still depends on the live website and its backend services. A successful APK build does not by itself prove checkout/payment behavior; those flows must be validated on a physical device without placing a real order.
