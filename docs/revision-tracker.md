# CHAYSA app revision tracker

## Requested changes — version 1.2.0
- [x] Keep the home screen free of product listings and prices; show products only after the customer chooses Products.
- [x] Keep a clean home screen with clear action buttons.
- [x] Keep Invite Friends and Q&A inside the expandable “امکانات بیشتر” menu, not as bottom navigation items.
- [x] Replace the old More tab with the expandable “امکانات بیشتر” menu.
- [x] Put search in a compact field with a magnifying-glass icon in the top app bar.
- [x] Keep only Home and Products in the bottom navigation.
- [x] Remove home-page product categories and featured-product suggestions.
- [ ] Provide one subtle global music control on every app page; playback is opt-in, continues across navigation, can be stopped anywhere, and remembers the customer's last choice. Do not add Music to “امکانات بیشتر”.
- [x] Show Jalali and Gregorian dates together in a circular calendar.
- [x] Show a circular analog clock. Use the app's independently approved palette, not the website's green/gold palette.
- [x] Combine the “از عطر چای...” copy and the main introduction into one continuous text.
- [x] About page: state that currently only quality products from Taksoo are offered.
- [x] Tutorials: explain that the videos help customers make informed choices; open the tutorials section on the website.
- [x] Remove Telephone as a Q&A response method in the app.
- [ ] Keep a small, unobtrusive Exit icon on every app page. It opens the agreed farewell screen; actual exit happens only after “خدا به همراهت”.

## Remaining / verification
- [ ] Verify the invitation URL and repair the Railway domain/deployment issue. The `invitation.html` page exists in the `chaysa-store` GitHub repository, but the live `chaysa.up.railway.app` address returned a Railway “Not Found / domain provisioned” page during testing. Do not silently switch customers to the backup deployment.
- [ ] Test the Q&A submission end-to-end and confirm the website has no Telephone option.
- [ ] Verify the app-to-site cart import and checkout handoff on a real Android device; the app-side cart and URL payload tests are implemented, but live WebView behavior is still pending device verification.
- [ ] Verify the tutorials link and actual page on the live production domain.
- [ ] Compare the circular clock/calendar rendering against the website on a real Android device.
- [ ] Verify the generated 140.9 KB GLB model and seven animation clips on a physical Android device, including transparency, loading, touch capture, performance and natural movement. Voice and lip-sync remain open.
- [ ] Perform full customer-facing website feature audit and close any remaining app parity gaps.
- [ ] Test app exit behavior on Android devices.
- [ ] Measure final APK size and verify installation/update signing strategy before release.

## Design constraints
- Preserve the approved CHAYSA logo artwork exactly; do not redraw or alter its lettering, leaves, colors, or underline.
- Keep APK size modest; prefer optimized/vector or compressed assets and lazy loading.
- Do not expose administrative panels or credentials in the customer app.
- Product checkout continues on the website when the customer taps “تکمیل سفارش”.


## Approved visual identity update — 2026-11-15
- [x] Adopt the independent CHAYSA app palette: burgundy `#48213B` as the primary brand color, coral `#E85D75` for primary actions, blush pink `#F4A6A8` and lavender `#B9A0D8` for accents, and warm ivory `#FFF0E8` for page surfaces.
- [x] Apply the palette consistently across the app theme, app bars, navigation accents, cards, borders, mascot accents, and supporting UI; keep the website's color scheme unchanged.
- [x] Keep the approved CHAYSA logo artwork and its lettering unchanged; recolor only surrounding app UI and compatible decorative accents.


## Authoritative approved decisions — source of truth (2026-11-15)

This section supersedes any older checklist wording above when there is a conflict. Record a decision once, implement it once, and verify it before marking it complete. A requirement being recorded does not mean it has been implemented.

### App scope and change control
- Work on the Android app only. The website is frozen for this phase; do not deploy or edit the website unless Shahab explicitly authorizes it.
- Do not merge PR #3 or modify `main` without Shahab's explicit permission.
- Before each change, inspect the current branch, latest commit, existing implementation, and CI status. Reuse working code; do not repeat completed changes.
- Mark an item complete only after code inspection and relevant tests/device verification. CI success proves only the checks and build that actually ran; it does not prove feature completeness.

### Independent visual identity
- App palette: burgundy `#48213B` primary; coral `#E85D75` primary actions; blush `#F4A6A8` and lavender `#B9A0D8` accents; warm ivory `#FFF0E8` surfaces.
- Apply consistently across every app page and component. Keep the website's palette unchanged.
- Preserve the approved CHAYSA logo artwork exactly. The app mark uses “CHAYSA” with a small, separate “App” at the lower-right; do not alter the approved logo lettering or artwork.

### Chaysa cup companion
- Lightweight, expressive cup mascot with visibly dimensional hands, palms, legs, and shoes; cheerful, lively, kind expression (never sad).
- Present in a consistent corner position across pages. React naturally to customer actions, move toward the relevant area when appropriate, then return.
- Persian Iranian speech must be clear and natural, with coordinated lip movement and body/face expression. Keep dialogue short, interruptible, and context-aware; do not add redundant speech bubbles when voice is clear.
- The feature branch includes a generated GLB cup model with 32 nodes and seven named clips (Idle, Greeting, Point, Walk, Happy, Dance, Talk), rendered through a Flutter 3D viewer. The app selects action clips from customer interactions and returns to Idle; a 2.5D painter fallback remains for viewer failure. This code integration is not proof of real-device rendering or natural motion. Voice and lip-sync remain open. A passing APK build does not close this requirement.

### Music
- Never autoplay. The current embedded player URL no longer requests autoplay; the customer must press Play.
- Cross-page playback, a global stop control on every page and persistence of the customer's last on/off choice remain unimplemented because the current hosted embed does not provide a verified app-level audio stream/controller.
- No separate Music item in “امکانات بیشتر”; avoid duplicate controls.

### Tutorials and health guidance
- The app now shows the informed-choice explanation and the exact health/sensitivity warning before opening the existing website tutorials page.
- The website tutorial destination remains unchanged and still needs live-domain/device verification.

### Navigation and layout
- Keep the home page uncluttered, with no product list, prices, categories, or featured-product suggestions.
- Keep the narrow, fixed bottom navigation limited to “خانه” and “محصولات”.
- Search stays in a compact field with a magnifier at the top.
- The right-edge vertical action rail uses compact buttons, each with a small icon above its label inside the same button. Tapping an action opens its content centrally. Avoid oversized icons and left-aligned placement.
- “امکانات بیشتر” contains the relevant secondary actions, including “کارت پستال و دعوت‌نامه” and “پرسش و پاسخ”; do not create duplicate standalone controls.

### Customer identity and external handoffs
- First visit: ask for the customer's name through the agreed delicate tea-leaf interaction; allow skipping with ×. Save a supplied name locally and do not ask again on that device. If skipped, address the customer without a name.
- Product browsing, selection and cart remain in the app. On “ثبت سفارش”, hand off directly to the matching website checkout route while preserving product codes, categories and quantities. Customer details, final invoice and Telegram submission remain in the existing website flow; never send the customer to the website home page or restart the selection flow.
- “کارت پستال و دعوت‌نامه” is one app action that opens the corresponding website section. Creation/sharing tools belong on the website; do not build a duplicate creation tool in the app during this phase.

### Invitation and Q&A handoff
- The app routes “دعوت دوستان” and “پرسش و پاسخ” to their existing website sections inside the app WebView; no website code or service was changed in this pass.
- Multi-recipient invitation behavior and robust server-side Q&A abuse/link filtering remain dependent on the website and are not verified by app-side route tests.

### Q&A and exit
- Q&A must be functional and connected to the shared backend, not a mock screen. Require first name, last name, Telegram username, and question. Keep the “@” fixed and separate; Telegram is the only reply channel; remove phone. Apply robust server-side abuse/spam/link filtering and specific validation messages.
- Exit icon is available on every page. Tapping it only opens the agreed farewell screen. Actual exit occurs only after “خدا به همراهت”. Keep the agreed farewell copy and do not add a “برگشت به چایسا” button.

### Quality gates
- Prioritize security, privacy, stability, accessibility, mobile layout, and modest APK size. Do not represent server-side functionality as complete when it is only a local UI placeholder.
- Before calling a release/installable build ready, verify the actual artifact exists, its download is available, and its build corresponds to the latest intended commit.

## App-only implementation pass — 2026-11-16

- [x] Add an exit control to the app bar of every native app page (home/products, WebView, tutorials, music, Q&A and invitations). It opens the native farewell screen; actual exit is triggered only by the button labelled “خدا به همراهت”.
- [x] Replace the unused single-recipient invitation draft with a multi-recipient composer (up to 20 manually entered people). Each recipient gets a distinct URL using the existing invitation.html query parameters and style keys, so the website remains the source of the invitation artwork and wording.
- [x] Add preview, per-recipient Android system sharing, and copy-all-links actions. The share sheet exposes only the compatible apps installed on the device; WhatsApp, Telegram, Rubika, Bale and Instagram Direct availability is not guaranteed until device testing.
- [x] Wire “دعوت دوستان” to the app composer and “پرسش و پاسخ” to the native Q&A form.
- [x] Add contextual Chaysa responses to product selection, cart quantity changes, checkout preparation, music selection, invitation actions, Q&A submission, WebView refresh and Home navigation. Remove the global pointer-down listener that could interfere with tap targets; the mascot remains directly tappable.
- [x] Correct the Q&A text normalization and link checks that previously used over-escaped regular expressions. The app now checks required fields, name length, Telegram username format, common direct/shortened/spaced domain patterns (including WhatsApp, Telegram, Rubika, Bale and Instagram forms), normalized Persian insults, direct threat phrases and common promotional spam phrases. Request and response waits are bounded and the HTTP client is closed in finally.
- [ ] Verify Q&A delivery against the existing Worker endpoint and confirm server-side filtering/rate limiting. No Worker or website code was changed; client-side checks can be bypassed by a modified client.
- [ ] Verify the native share sheet, invitation preview, global exit placement and final exit behavior on physical Android devices.
- [ ] Cross-page music playback, a persistent global stop control and stored playback choice remain open; the current hosted embed does not expose a verified app-level playback controller.
- [ ] Verify the GLB viewer, action-specific clips and natural movement on a physical Android device. Voice and lip-sync remain open.
- [ ] Re-run CI after this pass and verify the new debug APK artifact before considering this branch build current.

## 3D companion integration pass — 2026-11-17

- The standard-library generator produces a 140,896-byte GLB with 32 nodes and seven named clips: Idle, Greeting, Point, Walk, Happy, Dance and Talk. The generator validates the GLB header and animation targets.
- The companion uses `model_viewer_plus` 1.9.3 (Apache-2.0) over the app's existing `webview_flutter` stack. A JavaScript channel reports the available clips; contextual app events switch animations with crossfade, and action clips return to looping Idle.
- CI generates the model before dependency resolution and bundles it into the APK. Android cleartext access is limited by Network Security Configuration to localhost and 127.0.0.1. Flutter's generated minSdk is preserved rather than lowered.
- The initial `flutter_3d_controller` 2.3.0 integration passed analysis and all 15 tests in CI #181, but APK compilation failed because its transitive `flutter_inappwebview_android` 1.1.3 Gradle script uses the removed `proguard-android.txt` default under the Flutter 3.50/AGP 9 toolchain. That dependency was removed rather than patched in the pub cache.
- CI run #182 for commit `da605c508b6e4b7e2e75ed430aecb291c5b84cb2` completed successfully at 2026-11-17 11:52:47 UTC: Flutter analysis passed, all 15 tests passed, the arm64 debug APK built, and artifact upload succeeded.
- Artifact: `chaysapp-debug-apk-arm64`, ID `14325197689`, archive size 52,275,413 bytes, not expired. Download: https://github.com/shahab11350/chaysapp-android/actions/runs/44076854763/artifacts/14325197689
- This is a debug APK, not a release build. Successful CI confirms asset bundling and compilation, not real-device visual quality. Physical-device rendering, transparency, touch capture, performance and natural-motion verification remain pending. A painter fallback remains for viewer failure.
- `main` remains at `aa9fb4c6fb5ed45e8a345d56fdb807919afb6d23`; PR #4 remains open and unmerged (`dirty` merge state). No website files or production services were changed.

### Reference-document availability

docs/CHAYSA_PROJECT_MASTER.md and docs/CHAYSA_SYSTEM_SPEC.md were not present on the inspected main branch or this feature branch. This tracker remains the only available in-repository project decision record; no replacement master/spec documents were fabricated.



## Android architecture correction — 2026-11-17

- Owner decision: remove the 3D character and all companion/mascot implementation from the Android project.
- Owner decision: the Android app must expose the complete official CHAYSA website experience inside the app, rather than maintain a partial native catalogue and hand off checkout to a separate website page.
- The official website is the source of truth. The app now loads `https://chaysa.up.railway.app/` in an in-app WebView and provides in-app shortcuts to Home, Products, Health Advisor, Buying & Services Guide, Q&A, Tutorials, Invitations, About, Music, and Exit.
- This architecture keeps website content and checkout logic on the existing site and avoids duplicating product prices, catalogue data, or order rules in the Android client.
- The WebView enables JavaScript, supports HTTPS navigation, offers back/refresh controls, and displays a functional retry screen for main-frame loading failures. Non-HTTPS schemes are delegated to Android handlers.
- Removed the 3D viewer dependency, 3D asset generator, and tests tied to GLB animation clips. No website source, backend service, production deployment, or `main` branch is changed.
- CI run 44083181452 completed successfully on 2026-11-17 at 12:32:37 UTC: Flutter analysis passed, all 3 app tests passed, ARM64 debug APK build succeeded, and artifact upload succeeded.
- Artifact: `chaysapp-android-webview-arm64`, ID `14327173984`, archive size 43,312,384 bytes, SHA-256 `53809953fa31408f9fed7aa9d904f120eda7cb50c5e78acc1e9782e35d143f18`, expires 2026-12-01. The downloaded ZIP was inspected and contains `app-debug.apk` (78,082,193 bytes).
- Live site pages were fetched successfully for Home, Products, Health Advisor, Buying & Services Guide, Q&A, Tutorials, Invitations, and Exit. The About shortcut was aligned to the site's actual `/#about` link; the Music shortcut opens Home, where the music embed is present.
- Browser automation of the shopping journey could not be run because the external browser-automation service refused to start due to its separate exhausted wallet. No live order was submitted.
- A physical Android-device check is still required for WebView rendering, cart/checkout controls, payment handoff, external sharing intents, and device compatibility. No claim of end-to-end checkout verification is made.
