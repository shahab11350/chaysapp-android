# CHAYSA app revision tracker

## Requested changes — version 1.2.0
- [x] Keep the home screen free of product listings and prices; show products only after the customer chooses Products.
- [x] Keep a clean home screen with clear action buttons.
- [x] Keep Invite Friends and Q&A inside the expandable “امکانات بیشتر” menu, not as bottom navigation items.
- [x] Replace the old More tab with the expandable “امکانات بیشتر” menu.
- [x] Put search in a compact field with a magnifying-glass icon in the top app bar.
- [x] Keep only Home and Products in the bottom navigation.
- [x] Remove home-page product categories and featured-product suggestions.
- [x] Show a small Music icon on the home screen; retain Music in the More menu.
- [x] Show Jalali and Gregorian dates together in a circular calendar.
- [x] Show a circular analog clock, styled with the website's green/gold palette.
- [x] Combine the “از عطر چای...” copy and the main introduction into one continuous text.
- [x] About page: state that currently only quality products from Taksoo are offered.
- [x] Tutorials: explain that the videos help customers make informed choices; open the tutorials section on the website.
- [x] Remove Telephone as a Q&A response method in the app.
- [x] Add an Exit button to the home screen and make the farewell action close the app rather than returning to its home route.

## Remaining / verification
- [ ] Verify the invitation URL and repair the Railway domain/deployment issue. The `invitation.html` page exists in the `chaysa-store` GitHub repository, but the live `chaysa.up.railway.app` address returned a Railway “Not Found / domain provisioned” page during testing. Do not silently switch customers to the backup deployment.
- [ ] Test the Q&A submission end-to-end and confirm the website has no Telephone option.
- [ ] Verify the tutorials link and actual page on the live production domain.
- [ ] Compare the circular clock/calendar rendering against the website on a real Android device.
- [ ] Design and integrate the Chaysa cup mascot as a lightweight 3D asset/animation only after selecting an optimized format; avoid adding a heavy 3D engine or large bundled media without measuring APK size.
- [ ] Perform full customer-facing website feature audit and close any remaining app parity gaps.
- [ ] Test app exit behavior on Android devices.
- [ ] Measure final APK size and verify installation/update signing strategy before release.

## Design constraints
- Preserve the approved CHAYSA logo artwork exactly; do not redraw or alter its lettering, leaves, colors, or underline.
- Keep APK size modest; prefer optimized/vector or compressed assets and lazy loading.
- Do not expose administrative panels or credentials in the customer app.
- Product checkout continues on the website when the customer taps “تکمیل سفارش”.

## Requested changes — independent app palette (2026-11-19)
- [x] Replace the app's green primary palette with burgundy and gold while keeping the website palette unchanged.
- [x] Apply burgundy `#701D38` as the app primary color, gold `#C9A34A` as the secondary/accent color, and warm cream `#FFF8EF` as the app background.
- [x] Replace the pale green product-category avatar tint with a pale rose tint.
- [x] Preserve the approved CHAYSA logo artwork and all business logic, product data, URLs, and ordering behavior.
- [ ] Run Flutter analysis and widget tests on this branch.
- [ ] Build a test APK and verify installation and visual appearance on a physical Android device.
