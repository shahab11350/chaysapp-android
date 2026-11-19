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
- [ ] Verify the invitation URL and repair the Railway domain/deployment issue. The invitation.html page exists in the chaysa-store GitHub repository, but the live chaysa.up.railway.app address returned a Railway “Not Found / domain provisioned” page during testing. Do not silently switch customers to the backup deployment.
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

## Approved scope — 2026-11-19: empty offline shell
- [x] User approved removing all app content and retaining only the branded app shell, conditional on verified separation from the CHAYSA website.
- [x] Audit of the experimental branch found no CHAYSA website domain or route in the reviewed source, but did find unrelated network integrations: a Cloudflare Worker question endpoint, Suno WebView embeds, and a Telegram share URL.
- [x] Replace the feature-rich app with a minimal branded shell; retain only the existing CHAYSA logo asset and visual theme.
- [x] Remove product catalog, navigation, Q&A, music, invitation, tutorials, customer identity storage, URL launching, WebView, and HTTP request code.
- [x] Remove non-Flutter runtime dependencies.
- [ ] Verify generated Android manifests contain no INTERNET or ACCESS_NETWORK_STATE permissions.
- [ ] Run Flutter analyze and widget tests.
- [ ] Build and verify an installable ARM64 APK from this branch.
- [ ] Provide the APK to the user for physical installation and testing; do not proceed to another development stage before explicit user confirmation.
- [ ] No changes to main, production, or the installed app are authorized by this work.

- [x] First APK build attempt: Flutter analyze and the shell widget test passed; generated Android manifests were stripped of network permissions. APK packaging failed because the generated Android platform was detected as using the deleted v1 embedding.
- [ ] Regenerate the Android platform in a clean temporary Flutter project using v2 embedding, then rerun the full APK build and packaged-permission verification.

## Approved visual update — 2026-11-19
- [x] User approved the burgundy-and-cream shell preview.
- [x] Remove the unrelated circled number and the thin decorative rule above the logo; use the approved logo asset only.
- [x] Center the logo in a burgundy header with a curved lower edge; keep the rest of the screen empty and warm cream.
- [ ] Verify Flutter analyze and widget tests after the visual update.
- [ ] Build ARM64 APK and verify packaged network permissions and signature.
- [ ] Provide APK for physical device testing; no next development stage before user confirmation.


## Website entry button — approved, intentionally inactive — 2026-11-19
- [x] Owner approved that the only permitted app-to-website interaction will be the explicit website-entry button.
- [x] Add a gold “ورود به سایت چایسا” button at the top-right of the shared app header.
- [x] Store the approved destination in source: `https://chaysa.up.railway.app/`.
- [x] Keep the button disabled (`onPressed: null`); it must not open a browser or initiate any network activity yet.
- [x] Implement the control in reusable `ChaysaHeader` so future pages can share the same persistent header.
- [ ] Verify widget tests and Flutter analysis.
- [ ] Build APK and confirm packaged network permissions remain absent.
- [ ] Do not activate the button until the owner explicitly requests activation.


## Optional visitor welcome experience — approved implementation — 2026-11-19
- [x] Use the owner's approved first-visit copy: “دوست عزیز! / به چایسا اپ خوش آمدی / اسمت چیه؟ / اگه دلت خواست این پایین اسمتو بنویس”.
- [x] Show the original CHAYSA logo, unchanged, in a small cream rounded tile at the upper-right of each welcome card.
- [x] Provide a close control on the first-visit prompt. Store the opt-out locally so it does not reappear on later visits.
- [x] Store a voluntarily entered visitor name only in app-local preferences; do not transmit it to the website or any server.
- [x] After saving a name, show “چه اسم زیبایی! / ممنون [نام] جان” and the approved supporting line.
- [x] On later visits, show “[نام] عزیز! / خوش برگشتی به چایسا / امیدواریم اینجا انتخاب خوبی داشته باشی.”
- [x] Keep the returning greeting visible for 5 seconds, then fade it over 1.2 seconds. The post-registration thank-you card uses a short 3-second hold and the same fade.
- [x] Run Flutter analyze and all 5 widget tests successfully on GitHub Actions.
- [ ] Build an ARM64 APK; verify the final packaged APK has no INTERNET or ACCESS_NETWORK_STATE permissions and has a valid signature.
- [x] Diagnose and fix the Android platform copy issue by removing the checked-out platform before copying the generated v2 project.
- [x] Add a workflow check that inserts and verifies Android v2 embedding metadata in the generated app manifest.
- [ ] APK build remains blocked: the latest two workflow runs still terminate with `Build failed due to use of deleted Android v1 embedding.` Although Dart analysis and all widget tests pass and the generated manifest metadata check passes, the APK build has not passed. The precise remaining v1-embedding reference has not yet been isolated; no APK artifact was produced. Do not claim the app is build-ready or proceed to physical testing until the source of this failure is identified and the APK passes packaged-permission and signature verification.
- [ ] Deliver the APK for physical testing. No production or main-branch changes are authorized.


## APK build investigation follow-up — 2026-11-19
- [x] Rechecked the latest GitHub Actions job logs instead of relying on the older v1-embedding diagnosis.
- [x] Confirmed the most recent completed run reached Android platform generation successfully; its actual blocker was the welcome thank-you widget test leaving the 3-second delayed timer pending after the widget was disposed.
- [x] Updated `test/widget_test.dart` to flush the async save and advance the thank-you timer explicitly rather than calling `pumpAndSettle` while that timer is pending.
- [x] Verified the updated test file was committed on `maintenance/disconnect-app-from-store-website-2026-11-19` at commit `f8d7f67ba19533611c17922c44622eea3f179828`.
- [ ] Re-run workflow `44563438038` is in progress; await its completed result before declaring the test fix successful or proceeding to APK packaging.
- [ ] No APK has yet been built or delivered. Final APK permission and signature checks remain mandatory. No changes to `main` or production.


## Diagnostic workflow shell correction — 2026-11-19
- [x] Inspected failed diagnostic run `44563798244` logs. The workflow stopped with exit code 2 because the diagnostic shell script had over-escaped parentheses in a `find` expression; this was a workflow-script syntax error, not an app-source or Android embedding finding.
- [x] Replaced the fragile `find` expression with a piped filename filter and simplified legacy-API grep patterns to avoid shell escaping errors.
- [x] Fetched the workflow file again and verified the corrected diagnostic commands are present on the isolated maintenance branch.
- [ ] Await a fresh Actions run on commit `644693cb288bfca018a2fbddc23b340767a761d8` to obtain the actual legacy-embedding diagnostic output and continue root-cause analysis.
- [ ] APK has not been built; permission and signature verification have not run. Production and `main` remain untouched.


## Android v1-embedding false detection — 2026-11-19
- [x] Inspected completed Actions run `44564239643`: Flutter analysis and all 5 widget tests passed; the diagnostic shell step also passed, but APK build exited 1 with the deleted-v1-embedding message.
- [x] Confirmed `MainActivity.kt` imports `io.flutter.embedding.android.FlutterActivity` and the generated source manifest contains the v2 metadata value.
- [x] Traced Flutter 3.50.0's embedding detector in `packages/flutter_tools/lib/src/project.dart`: it reads the exact XML attribute names `android:name` and `android:value`.
- [x] Identified the cause: Python ElementTree rewrote Android XML namespace prefixes as `ns0:`, so Flutter could not find `android:name="flutterEmbedding"` even though the metadata existed.
- [x] Updated both workflow XML-writing scripts to register and preserve the standard `android` namespace prefix; added a post-permission-edit assertion that the app manifest still contains Flutter-readable v2 metadata.
- [ ] Run the updated workflow and confirm Flutter accepts the generated manifest and builds the APK.
- [ ] If the build succeeds, verify final APK network permissions and signature before providing the artifact.
- [ ] No APK has yet been produced or delivered. No changes to `main`, production, or the installed app.


## First successful offline-shell APK build — 2026-11-19
- [x] Workflow run `44564718879` completed successfully on the isolated maintenance branch.
- [x] Flutter analysis completed successfully and all 5 widget tests passed.
- [x] Generated Android v2 embedding metadata retained the standard `android:` XML namespace; Flutter accepted the project and the deleted-v1-embedding failure is resolved.
- [x] Built ARM64 release APK: `app-release.apk`, reported size 17.1 MB.
- [x] Inspected packaged APK permissions with Android `aapt`: neither `android.permission.INTERNET` nor `android.permission.ACCESS_NETWORK_STATE` is present.
- [x] Verified APK signature with `apksigner`; APK Signature Scheme v2 verification passed.
- [x] Uploaded GitHub Actions artifact `chaysapp-android-arm64-release-apk`, artifact ID `14551537991`; run URL: https://github.com/shahab11350/chaysapp-android/actions/runs/44564718879
- [!] Persistent Android release-signing secrets were not configured. This APK was signed with a temporary debug key. It is suitable for installation and functional testing, but must not be treated as a production release or as an update-compatible signed build. A persistent release key must be configured before any public release/update distribution.
- [ ] Owner to download, install, and physically test this APK on the Android device; await explicit confirmation before the next development stage.
- [ ] No changes to `main`, production website, or installed production app. The website-entry button remains disabled.


## Website button visual refinement — 2026-11-19
- [x] Moved the gold “ورود به سایت چایسا” control out of the burgundy logo area and below its curved lower edge, aligned to the upper-right of the cream page area; kept it inside the reusable ChaysaHeader component for future pages.
- [x] Changed the control to a stretched capsule with a subtly bowed lower edge echoing the header curve; retained the approved gold color and label.
- [x] Kept the control disabled (onPressed: null); no browser launch, network permission, or background connection was added.
- [x] Added a stable widget key and assertions for placement, width, color, and inactive state.
- [ ] Run Flutter analysis and all widget tests on this commit.
- [ ] Build a fresh ARM64 APK and repeat packaged network-permission and signature checks before asking the owner to install it.
- [ ] This is a branch-only visual change; no merge to main, production deployment, or activation of the website button is authorized.


## Widget-test selector correction — 2026-11-19
- [x] Investigated failed workflow run `44568353895`: Flutter analysis passed; 3 widget tests passed and 2 failed because the tests selected `find.byType(ClipPath)` while the UI correctly contains two separate clipped shapes (the header curve and the curved website button). The failures were ambiguous test selectors, not evidence of a runtime layout defect.
- [x] Added stable key `header-curve` to the header ClipPath and updated both affected assertions to target that exact header element.
- [x] Code commit: `33d105d9684c5b02c54c1500ca32df8cb9c6fdfc`; test commit: `6e2aeb8e7182501ae38c1cf1c0bfc883e76824d0`.
- [ ] Re-run Flutter analysis, all widget tests, APK build, packaged network-permission check, and signature verification on the corrected head before treating the change as verified.
- [ ] No merge to `main`, production deployment, or activation of the website button.


## Header website button correction — 2026-11-19
- [x] Move the gold “ورود به سایت چایسا” button from below the header into the burgundy header, at the upper-left corner.
- [x] Replace the distorted wide curved capsule with a compact gold rounded-rectangle button.
- [x] Keep the official logo centered and unchanged.
- [x] Keep the website button disabled; no browser launch, network permission, API call, or background connection is added.
- [ ] Run Flutter analysis and widget tests, build a fresh APK, and verify the packaged APK before requesting physical device testing.
- This correction is confined to branch `maintenance/disconnect-app-from-store-website-2026-11-19`; do not merge to main or production without explicit owner authorization.

## CHAYSA CLOCK and Jalali calendar — approved implementation scope — 2026-11-19
- [x] Implement the approved circular burgundy clock with a gold circular border, the title `CHAYSA CLOCK`, English digits, and no extra lower labels.
- [x] Place the clock centrally at the top of the page, directly below the curved app header; retain the existing welcome experience below it.
- [x] Calculate the clock from UTC plus Tehran's current official UTC+03:30 offset, independent of the phone's configured time zone.
- [x] Convert the Tehran calendar date to Jalali locally in the app; do not fetch time or calendar data from the network.
- [x] Display hours, minutes, seconds, and a three-digit millisecond field. Refresh at 50 ms while the app is resumed and stop the timer while the app is inactive.
- [ ] Run Flutter analysis and all widget tests, including Tehran-offset and Jalali-date checks.
- [ ] Build a fresh ARM64 APK and verify the packaged APK still contains no INTERNET or ACCESS_NETWORK_STATE permission and has a valid signature.
- [ ] Provide the APK for physical device testing; visual and functional approval on the phone remains pending.
- This implementation is confined to `maintenance/disconnect-app-from-store-website-2026-11-19`. Do not merge to `main`, publish to production, or activate the website button without explicit authorization.

## Welcome-card positioning and clock millisecond visibility — 2026-11-19
- [x] Center the first-visit name-registration card, post-registration thank-you card, and returning-visitor greeting vertically in the available page area below the clock, while preserving horizontal centering.
- [x] Slightly reduce all three welcome-card variants: maximum width 380 px and more compact internal padding; preserve their approved copy, logo, close behavior, local name storage, and existing display/fade timing.
- [x] Slow the millisecond display refresh from 50 ms to 100 ms so changes remain faster than seconds but are easier to follow visually.
- [x] Add a stable welcome-card key and widget assertions for its compact width and vertical centering.
- [ ] Run Flutter analysis and all widget tests.
- [ ] Build a fresh ARM64 APK; verify the packaged APK still has no INTERNET or ACCESS_NETWORK_STATE permission and its signature is valid.
- [ ] Provide the APK for physical installation and user verification. This is not a production release; no merge to main or production deployment is authorized.


## Clock/calendar compact sizing to resolve welcome-card overflow — 2026-11-19
- [x] Inspected failed Actions run 44580854779 and its Flutter test logs: the welcome-card layout overflowed vertically by 47 px; dependent registration/thank-you/returning-card tests failed as a consequence.
- [x] Reduced the circular clock/calendar diameter from 252 px to 200 px to recover vertical space for the approved welcome cards.
- [x] Scaled the title, Jalali date, digital time, millisecond digits, internal padding, and vertical gaps proportionally; preserved the burgundy face, gold border, English digits, Tehran time calculation, 100 ms refresh, and clock placement.
- [x] Added a widget assertion for the new 200 × 200 clock dimensions.
- [ ] Run Flutter analysis and all widget tests; confirm the overflow and centering assertions pass.
- [ ] Build a fresh ARM64 APK and verify no INTERNET or ACCESS_NETWORK_STATE permissions and a valid APK signature.
- [ ] Provide the verified APK for physical installation and user testing. No merge to main or production deployment is authorized.

## Welcome-card compact-screen overflow correction — 2026-11-19
- [x] Reproduced the latest Actions failure on the isolated maintenance branch: the welcome card's natural height exceeded the available area below the 200 px clock on the workflow's compact test viewport, causing a 47 px RenderFlex overflow and hiding the registration/thank-you content.
- [x] Replaced the fixed-height-constrained card placement with a centered scale-down fit. The card retains its approved content, dimensions, typography and behavior when space is sufficient, and scales proportionally only when the available viewport is too small; horizontal centering and vertical centering below the clock are retained.
- [ ] Re-run Flutter analysis and all widget tests; confirm no layout overflow and all welcome-card interactions pass.
- [ ] Build a fresh ARM64 APK; verify packaged network permissions and APK signature.
- [ ] Deliver the verified APK for physical device testing. No changes to main or production.

## Welcome-card viewport-centering correction — 2026-11-19
- [x] Investigated failed workflow run `44583983104`: the first-card centering assertion expected the center of the available area below the clock, but the nested `SingleChildScrollView` / `ConstrainedBox` / `IntrinsicHeight` layout placed the card 76.5 logical pixels lower.
- [x] Removed the nested scroll/intrinsic-height layout from the page's available viewport. The clock remains at the top of the content area; the welcome-card region now occupies the actual remaining viewport through `Expanded`, and `Center` positions the card at the vertical and horizontal center of that region.
- [x] Retained `FittedBox(BoxFit.scaleDown)` so the complete card scales proportionally when the available region is too small; no fixed screen coordinates or fixed card position were introduced.
- [x] Added a compact-screen widget test at 360 × 640 logical pixels. It checks that the card remains within the page, below the clock, and centered in the available area.
- [x] Re-read the updated source and test files from this branch and verified the new layout and compact-screen assertion are present.
- [ ] Run Flutter analysis and the complete widget-test suite on the updated branch.
- [ ] Only after all tests pass, build a fresh ARM64 APK and verify packaged network permissions and APK signature.
- [ ] Deliver the verified APK for physical device testing. No merge to `main`, production deployment, or website-button activation is authorized.


## Expandable games hub and CHAYSA game navigation — 2026-11-19
- [x] Added the active home-screen button «بیا تو بازی کن» using the approved gold fill, thick burgundy outline, rounded corners, bold burgundy text, and intrinsic-width treatment.
- [x] Added a dedicated «بازی‌های چایسا» hub page. It currently contains only «چرخ مهربانی» and is structured so additional game entries can be added later.
- [x] Connected «چرخ مهربانی» to its own dedicated page and verified the back-navigation path in widget tests.
- [x] Kept the website-entry button disabled and made no network-permission, website, production, or business-logic changes.
- [ ] Run Flutter analysis and the complete widget-test suite on this commit.
- [ ] Build a fresh ARM64 APK; verify the packaged APK contains no INTERNET or ACCESS_NETWORK_STATE permission and has a valid signature.
- [ ] Provide the APK for physical installation and owner testing. Do not merge to main or publish to production without separate explicit authorization.
- The current wheel destination is a navigation shell only; the approved saucer artwork and wheel mechanics are not implemented by this navigation task.


## Games hub viewport-test correction — 2026-11-19
- [x] The first CI run confirmed the new home-to-games-hub-to-kindness-wheel navigation test passes.
- [x] Flutter analysis passed. Two welcome-card centering tests exposed a 4 px test-calculation offset caused by the new button's 8 px bottom padding; corrected the expected center to use the actual remaining viewport boundary.
- [ ] Re-run all widget tests and the complete ARM64 APK, permission, and signature checks.
- No production, main-branch, website-button, or game-mechanics changes.


## Physical APK test findings — 2026-11-19
- [ ] Owner reports that the welcome-card area is positioned too low / partially outside the visible screen; adjust its placement in a later correction while preserving the approved appearance and behavior.
- [ ] Owner reports that the «ثبت اسم» (name registration) button is not accessible on the physical device. Treat this as a blocking usability defect: inspect the actual welcome-card layout and available viewport, then ensure the registration action is visible and reachable without changing the approved name-storage behavior.
- [ ] Do not start CHAYSA kindness-wheel implementation until these physical-test findings are addressed and a corrected APK is built and physically verified by the owner.
- [ ] No code change, merge to main, production deployment, or business-logic change is authorized by recording these findings.


## CHAYSA kindness wheel — first interactive prototype — 2026-11-19
- [x] Owner clarified that “انجام شود” authorizes building the game prototype and running its initial tests in this conversation; it does not authorize production release or merging to main.
- [x] Selected `flutter_fortune_wheel` version `1.3.2`, MIT-licensed, compatible with the app's Dart SDK constraint (`>=3.4.0 <4.0.0`); the package supports custom sector styling and disabling drag gestures.
- [x] Added an eight-sector equal-slice wheel using temporary neutral section labels (بخش ۱ تا بخش ۸); actual prize names, reward funding, odds, and winner rules remain undefined and are not implied by this prototype.
- [x] Placed the existing official CHAYSA logo asset over the wheel center; tapping the logo starts the wheel animation. Drag-based spinning is disabled so the logo is the start control.
- [x] Applied the approved burgundy background to the game page and retained a porcelain-white wheel face with gold edging as a first-pass adaptation of the approved saucer schematic.
- [ ] Run Flutter analysis and all widget tests; verify the package API, animation, center tap, and all eight sectors in CI.
- [ ] Build an ARM64 test APK only after CI passes; verify packaged network permissions and APK signature.
- [ ] Initial prototype only: no actual prizes, probability policy, eligibility rules, charity accounting, backend, network access, or production release. No changes to main or production.
- [ ] Physical appearance and touch behavior remain pending owner review on a device.

## Kindness-wheel widget-test finder correction — 2026-11-19
- [x] Inspected failed Actions run `44596889902`: Flutter analysis passed; 9 widget tests passed and 1 failed because the test searched for the wheel's sector labels as standalone `Text` widgets.
- [x] Confirmed the sector labels are children rendered by `flutter_fortune_wheel`'s custom wheel painter, so they are not independently discoverable through `find.text`; this was a test-selector mismatch, not proof that the eight sectors were absent.
- [x] Updated the navigation test to inspect the actual `FortuneWheel.items` collection and assert that it contains exactly eight sectors, while retaining the center-logo, spin, status, and back-navigation checks.
- [ ] Re-read the changed test and this tracker entry, then rerun Flutter analysis and all widget tests.
- [ ] Only after all tests pass, build the ARM64 APK and verify packaged network permissions and signature.
- [ ] No merge to `main`, production deployment, or changes to business rules are authorized.

## Fortune-wheel test import correction — 2026-11-19
- [x] Checked rerun `44597419157`: the revised sector-count assertion exposed a missing direct test import for `FortuneWheel`; Dart analysis stopped before widget tests.
- [x] Added the explicit `flutter_fortune_wheel` package import to `test/widget_test.dart`.
- [ ] Re-read the updated test and tracker entry, then rerun analysis and the full widget suite.
- [ ] APK build, packaged network-permission verification, and signature verification remain pending.
- [ ] All changes remain on the maintenance branch; no production or `main` changes.


## Kindness-wheel prototype CI and APK verification — 2026-11-19
- [x] Workflow run `44597581802` completed with conclusion `success` on the isolated maintenance branch at commit `b2e4b2fd22778d678521d28647f4a07566baba82`.
- [x] Flutter setup and Dart analysis passed.
- [x] All widget tests passed, including the corrected eight-sector `FortuneWheel.items` assertion and wheel navigation checks.
- [x] Built the optimized ARM64 release APK successfully.
- [x] Verified the packaged APK contains neither `android.permission.INTERNET` nor `android.permission.ACCESS_NETWORK_STATE`.
- [x] APK signature verification passed.
- [x] Uploaded artifact `chaysapp-android-arm64-release-apk`, artifact ID `14567256676`, from workflow run `44597581802`; artifact expires 2026-12-03.
- [!] The APK is a test build signed with the temporary debug key; it is suitable for physical installation/testing, not production release or update-compatible distribution.
- [ ] Owner to download, install, and physically test the APK; visual fidelity to the approved flowered porcelain saucer and touch behavior remain subject to device review.
- [ ] Do not begin another development stage until the owner has physically tested this APK and explicitly confirmed the result.
- [ ] No merge to `main`, production deployment, website-button activation, or changes to prize/business rules.
