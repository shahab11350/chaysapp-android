# CHAYSAPP — Android

Flutter Android companion app for the CHAYSA store.

## Home screen and navigation

- The app opens on its own CHAYSA home screen; it does not immediately open the website.
- Retains the compact top bar and search field, Jalali/Gregorian calendar, analog clock, introduction, primary Products action, expandable “امکانات بیشتر”, one home-screen music shortcut, Exit action, and fixed Home / Products bottom bar.
- Shows a lightweight cup companion in a consistent corner overlay across app routes. It reacts to touch with short, contextual Persian text bubbles and movement.
- On first launch, the customer may enter a name or skip with ×. A supplied name is stored locally on that device and reused on later visits.
- Keeps the approved app palette: burgundy, coral, blush pink, lavender and warm ivory.
- The tutorials screen presents the health and sensitivity warning before opening the existing website tutorials.
- Music never starts automatically; the customer must press Play inside the embedded player.
- The home screen has no product list. Products opens the native app catalogue, where customers select products and quantities.
- Secondary website sections open in the app's WebView. Product selection and cart stay in the app; “ثبت سفارش” opens the existing website checkout with the selected product codes, categories and quantities transferred. Customer details, final invoice and Telegram submission remain in the existing website flow.
- Android Back navigates the website's WebView history before returning to the app home screen.

## Verified app-action destinations

| App action | Existing website destination |
|---|---|
| Products, search submit, bottom Products | Native app catalogue; order handoff to `products.html` checkout |
| Postcard / invitation | `invitation.html` |
| Q&A | `index.html#questions` |
| About | `index.html#about` |
| Tutorials | `tutorials.html` |
| Music | `index.html#chaysaMusicPlayer` |
| Exit | `exit.html` |

These paths and anchors were checked against the website repository. This does not prove that the live Railway domain is healthy.

The app-to-site cart handoff uses the existing product and invoice controls inside the website WebView. The website repository and its Telegram order endpoint are not modified by this Android change.

## Work still pending

- The cup companion is a lightweight painter-based 2.5D illustration, not a full 3D model. Natural voice, lip-sync and physical-device motion checks remain pending.
- Cross-page music playback, a global stop control and persistence of the customer's music choice are not implemented. The current embedded player is opt-in only.
- Invitation and Q&A open their existing website sections. Multi-recipient invitation behavior and server-side Q&A validation still depend on the website and have not been changed or verified in this app-only pass.
- The latest feature-branch commits still need a fresh CI run and real Android device verification.

## Website and release limitations

- The approved production address remains `https://chaysa.up.railway.app/`; do not silently switch to the backup Railway deployment.
- The production domain has previously returned a Railway “Not Found / domain provisioned” response. Route mapping does not prove live-site availability.
- The website repository is separate and remains unchanged by this Android-only work.
- This branch and its APK are previews until Flutter analysis, tests, Android build, live-domain checks and device-level navigation tests pass.
- The debug APK is for testing, not a signed production release. Configure a persistent signing key before distributing updates.
