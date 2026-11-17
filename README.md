# CHAYSAPP — Android

Flutter Android companion app for the CHAYSA store.

## Home screen and navigation

- The app opens on its own CHAYSA home screen; it does not immediately open the website.
- Retains the compact top bar and search field, Jalali/Gregorian calendar, analog clock, introduction, primary Products action, expandable “امکانات بیشتر”, one home-screen music shortcut, and fixed Home / Products bottom bar. An exit icon in each app page's app bar opens the native farewell screen; the app closes only after “خدا به همراهت”.
- Shows a compact animated 3D cup companion in a consistent corner overlay across app routes. Its bundled GLB model has named idle, greeting, pointing, walking, happy, dance and talk clips, selected by app interactions; a painter fallback remains available if 3D rendering fails.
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
| Invitation | Native multi-recipient composer; each personalized link renders the existing invitation.html page and is shared through Android's system share sheet |
| Q&A | Native required-fields form using the existing Q&A Worker endpoint; client-side validation blocks common links, normalized Persian insults, direct threats and common spam phrases |
| About | `index.html#about` |
| Tutorials | `tutorials.html` |
| Music | `index.html#chaysaMusicPlayer` |
| Exit | Native in-app farewell screen; final exit requires “خدا به همراهت” |

These paths and anchors were checked against the website repository. This does not prove that the live Railway domain is healthy.

The app-to-site cart handoff uses the existing product and invoice controls inside the website WebView. The website repository and its Telegram order endpoint are not modified by this Android change.

## Build prerequisites

Before running `flutter pub get` locally, run `python3 tool/generate_chaysa_companion.py`; this creates the compact `assets/chaysa_companion.glb` model. CI performs this step automatically. Android cleartext access for the 3D viewer is restricted to its local `localhost` and `127.0.0.1` asset server.

## Work still pending

- The app now wires the generated 3D GLB model and seven named animation clips to a 3D viewer. Natural voice, lip-sync and physical-device checks of rendering, transparency, touch handling and motion quality remain pending.
- Cross-page music playback, a global stop control and persistence of the customer's music choice are not implemented. The current embedded player is opt-in only.
- Invitations support up to 20 manually entered recipients, with a separate URL per person using the existing website invitation template. Sharing targets depend on the apps installed on the Android device; real-device verification remains pending.
- Q&A now uses the app form and the existing Worker endpoint. The app performs local field, username, common-link and profanity checks; robust server-side filtering and endpoint behavior have not been independently verified or changed.
- The current feature branch needs a fresh CI run for these latest invitation, Q&A and exit changes, followed by real Android device verification.

## Website and release limitations

- The approved production address remains `https://chaysa.up.railway.app/`; do not silently switch to the backup Railway deployment.
- The production domain has previously returned a Railway “Not Found / domain provisioned” response. Route mapping does not prove live-site availability.
- The website repository is separate and remains unchanged by this Android-only work.
- This branch and its APK are previews until Flutter analysis, tests, Android build, live-domain checks and device-level navigation tests pass.
- The debug APK is for testing, not a signed production release. Configure a persistent signing key before distributing updates.
