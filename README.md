# CHAYSAPP — Android

Flutter Android companion app for the CHAYSA store.

## Home screen and navigation

- The app opens on its own CHAYSA home screen; it does not immediately open the website.
- Retains the compact top bar with the logo and search field, Jalali/Gregorian calendar, analog clock, introduction, primary Products action, expandable “امکانات بیشتر”, music shortcut, Exit action, and fixed Home / Products bottom bar.
- Keeps the approved app palette: burgundy, coral, blush pink, lavender and warm ivory.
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

## Website and release limitations

- The approved production address remains `https://chaysa.up.railway.app/`; do not silently switch to the backup Railway deployment.
- The production domain has previously returned a Railway “Not Found / domain provisioned” response. Route mapping does not prove live-site availability.
- The website repository is separate and remains unchanged by this Android-only work.
- This branch and its APK are previews until Flutter analysis, tests, Android build, live-domain checks and device-level navigation tests pass.
- The debug APK is for testing, not a signed production release. Configure a persistent signing key before distributing updates.
