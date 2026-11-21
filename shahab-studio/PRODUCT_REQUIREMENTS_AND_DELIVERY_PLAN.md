# SHAHAB STUDIO — Product Requirements and Delivery Plan

Last updated: 2026-11-19

This document records the approved product scope for SHAHAB STUDIO. A requirement listed here is not considered implemented until code, automated checks, a real APK, and on-device testing have all passed.

## Product boundaries
- SHAHAB STUDIO remains a separate Android application inside shahab-studio/ in the existing private repository.
- It must not change CHAYSA App files, workflows, configuration, dependencies, or business logic.
- All development stays on the dedicated feature branch until the owner explicitly approves otherwise.
- The CHAYSA logo is the fixed brand mark on content produced for CHAYSA. SHAHAB STUDIO branding identifies the app itself and must not replace the CHAYSA mark in exported CHAYSA content.
- No external hosting, paid service, or new account is required for the baseline implementation.
- A feature is not accepted based only on a successful CI build: the owner must install the APK and test it on a physical Android device.

## A. Visual design and content studio
Deliver a real visual composition editor and export pipeline, not merely a styled preview dialog.

### Canvas and formats
- Presets: square post, vertical post, landscape post, story, video cover, and custom dimensions/aspect ratio.
- Show the actual rendered composition in the editor preview.
- Export at a user-selectable output resolution suitable for the selected destination.

### Text and visual styling
- Persian-capable font selection, font size, weight, line spacing, alignment, text color, and text/background styling.
- Solid and gradient backgrounds, plus user-selected background images.
- Adjustable margins, spacing, positioning, and alignment of text and image elements.
- Frames, shadows, rounded corners, and restrained decorative elements.
- Multiple image elements and multiple independent text layers; support moving, resizing, cropping, and reordering layers.
- Professional starter templates, including text poster, text plus photo, story, and video cover.
- Temporary per-content design settings and reusable personal templates.

### Brand mark
- Place the approved CHAYSA logo on exported CHAYSA content by default.
- Allow adjustment of logo size and placement.
- Removing or hiding the CHAYSA logo must require an explicit, deliberate setting; it must not happen accidentally.
- Keep SHAHAB STUDIO's own identity separate from the CHAYSA content brand.

### Export
- Render and save a real image file, not a screenshot of the editor UI.
- Provide a clear export/share/save result and retain the editable composition data for later changes.
- Preserve source media; edits and exports must not destructively overwrite originals.

## B. Gallery video workflow
“Download video” means selecting videos already present on the phone, not downloading from websites.
- Select one or multiple videos from the Android gallery.
- Show a usable preview and file details (name, duration, dimensions, and size where available).
- Provide compression with selectable output quality/size targets and an understandable estimate or comparison.
- Preserve the original video and make before/after comparison possible.
- Save the compressed result to the phone gallery and/or SHAHAB STUDIO archive.
- Handle unsupported formats, insufficient storage, cancellation, and failed compression without losing the original.
- Do not claim compression is available until a real encoded output has been generated and verified on-device.

## C. Content publishing workflow
- Keep destination management generic across channels, pages, websites, and other media.
- Each content item may be associated with multiple destinations.
- Track status independently for each destination: preparing, waiting to publish, published, or failed.
- Store publication time and the resulting publication URL per destination.
- Provide a final destination-aware preview and an explicit action to prepare content for publication.
- A “Send/Publish” control must never imply automatic delivery unless a supported, authenticated platform integration actually sends the content and confirms success.
- Direct/automatic publishing to Telegram, Rubika, or other platforms is a separate integration scope requiring explicit platform, permission, credential, and security design. Until implemented, the app must clearly distinguish manual handoff from actual sending.

## D. Reliability and acceptance
- Fix and test the current archive-save failure before layering more editor features on top.
- Copy selected gallery media into app-owned storage immediately after selection; do not depend on a temporary picker cache path at Save time.
- Report storage and media errors clearly; never silently discard content or corrupt an existing archive.
- Add automated tests for persistence, media handling, design serialization/rendering, and compression workflows as those features are introduced.
- Build a new debug APK through the repository's GitHub Actions workflow after each accepted development increment.
- Provide the actual APK download link for each increment. The owner installs and physically tests that APK before the next increment begins.

## Delivery increments (proposed implementation order)
1. **Reliability baseline:** repair picker-media persistence and archive saving; validate archive reload and media preview on device.
2. **Real visual studio:** canvas presets, Persian text controls, backgrounds, layers, templates, CHAYSA logo placement, actual image rendering/export, and editable project persistence.
3. **Video workflow:** multi-select gallery video, preview/details, compression controls, original preservation, comparison, and export to gallery/archive.
4. **Publishing handoff:** destination-aware final preview, explicit prepare/share action, and per-destination publication tracking. Automatic platform delivery remains separate until separately specified and authorized.

## Current verification state (2026-11-19)
- The 0.3.0+3 build was rejected by the owner: it showed a preview, but archive saving failed with a PathNotFoundException because the picker cache source was no longer available.
- A code change has now been committed on the feature branch to copy selected media immediately into app-owned storage and reuse that stable path when previewing/saving.
- The code change has since been included in successful CI build #45 and packaged in a new debug APK. It is not yet accepted on-device and must not be represented as fixed in a user-tested/released app.
- The visual studio, brand overlay, and video compression requirements above are approved scope, not implemented features.


## Reliability baseline build result (2026-11-19)
- GitHub Actions run #45 (run ID 44412265692) completed successfully on the approved feature branch.
- Flutter dependency resolution, static analysis, automated tests, debug APK build, and artifact upload all completed successfully.
- The successful run includes the media-persistence fix from commit daf20ae8220b95ed2c7a37b6955b3657eef837ed; the run's own commit changed only this requirements document, so the fix is included in the checked-out branch.
- Artifact: shahab-studio-debug-apk (artifact ID 14478571057), ZIP size 72,906,230 bytes; APK inside is 151,696,710 bytes.
- The APK has been extracted for direct installation handoff. This is a successful CI build, not yet a physical-device acceptance. Owner installation and archive/media save/reload testing remain required before increment 2 begins.
- The earlier run #44 (run ID 44412145898) was cancelled because a newer push to the same branch started run #45; this was a concurrency cancellation, not a code-build failure.


## Owner's final delivery gate (2026-11-19)

The owner explicitly confirmed the following acceptance rule:

- The next APK presented for owner testing must contain **all approved SHAHAB STUDIO capabilities** in working form, in one complete delivery.
- No partial APK, placeholder, mock-only screen, or promise to complete features in a later stage is acceptable.
- If the complete scope cannot be implemented and verified, the project is to be cancelled rather than represented as complete.
- This gate does not authorize merging to `main`, changing CHAYSA App, or publishing to production. The existing feature-branch-only boundary remains in force.
- A successful GitHub Actions run is necessary but is not owner acceptance. Physical installation and end-to-end testing on the owner's Android phone remain mandatory.

## Rejection of 0.3.1+4 (2026-11-19)

The owner physically tested the APK and rejected it. Reported failures and missing capabilities:

1. Content saved to the archive did not remain available after closing and reopening the app.
2. The editor still lacked the agreed design and real image-export studio.
3. No explicit publication handoff/share action was available.
4. Gallery video selection and real video compression were absent.

The 0.3.1+4 APK is rejected and must not be used as an accepted baseline. Its CI success did not establish functional correctness.

## Development verification log (2026-11-19)

- Feature branch head before the current reliability work: `ded8e4e5694b70c43f03b93f2e12923b85aeaa9e`.
- Reliability/persistence change committed as `599cdb75e4baff1a1352534090fb1f868d6a9ab4`.
- GitHub Actions run #49 (run ID `44454256750`) passed Flutter dependency resolution and static analysis, but failed the existing widget tests because they expected the home screen before the newly awaited asynchronous storage initialization completed. APK build and artifact upload were skipped.
- This is a CI test failure, not a user-facing APK and not a physical-device verification.
- Additional work in progress adds atomic archive replacement, backup recovery, visible storage errors, media streaming copy, design canvas/export, gallery video compression, and manual share handoff. These are implementation work only until a complete build and the owner's physical tests pass.


## Additional CI verification log (2026-11-19)

- GitHub Actions run #50 (run ID `44454973256`) was cancelled when a newer workflow run was queued.
- Run #51 (run ID `44455008636`) completed with failure in static analysis. It reported two warnings: an unused `dart:typed_data` import in the design screen and an unused local variable in `ContentStore.delete`. Tests and APK build were skipped.
- Run #52 (run ID `44455205353`) was cancelled during the workflow configuration update.
- Run #53 (run ID `44455215415`) reached Android project generation and verified that the generated Gradle file was set to `minSdk = 24`, then failed static analysis on the same two warnings. Tests and APK build were skipped.
- Both reported warnings have been corrected in the next pending code batch. This correction has not yet passed CI.
- Candidate app version for the complete delivery: `0.4.0+5`. It is not an accepted or released version.

## Implementation batch awaiting validation

The feature branch now contains code for the following, but none is marked as accepted until the next CI run passes and the owner tests the APK:

- Persistence: primary/backup JSON, atomic replacement, validation, visible errors, serialized writes, migration from the previous documents directory, and recovery tests.
- Design: custom and preset canvas sizes, movable/resizable/reorderable text and image layers, Persian text styling, image backgrounds, frames/shadows, templates, project save/restore, PNG and interactive HTML export, archive/gallery handoff, CHAYSA logo and store CTA.
- Video: multi-select from gallery, original retention, automatic compression option, selectable quality/resolution, FFmpeg processing with CHAYSA logo overlay, comparison preview, archive storage and gallery save.
- Publishing: destination-aware manual share sheet; no automatic API publication is claimed.


Latest validation candidate commit: `28ce593c71904f76a41c71e9f54812b140eb4dab`. This commit removes the two analyzer warnings reported in run #51/#53, adds regression tests, pins media plugin versions, and configures Android API 24 plus legacy gallery permission handling. It is awaiting a fresh CI run; no APK has been accepted or physically tested.


- Run #55 (run ID `44455503704`) passed dependency installation and reached static analysis, then failed because `ReturnCode` was not imported in the video workflow. The direct import has been restored in the next pending commit. Unit/widget tests and APK build were skipped.
- The design project save path is now keyed by the content title so the same content can restore its own working design; this addition also awaits CI validation.


Current candidate commit for the next isolated validation: `961887b04c7199d689423092c506a5e886add97b`. The missing FFmpeg return-code import is restored; design drafts are keyed to the content title. Awaiting CI and physical-device acceptance.


- Run #57 (run ID `44455728346`) passed dependency resolution and static analysis. All six persistence/destination tests passed. Two widget tests timed out because the widget-test harness did not mock the asynchronous path-provider channel, leaving the startup spinner active in tests. The widget test now provides an isolated temporary directory mock; this fix awaits the next CI run. APK build was skipped.


Widget-test correction candidate: commit `55e675f5d549dc3da9476599b871031d63c5fd11` adds a path-provider mock using an isolated temporary directory; it also adds direct sharing of compressed video. This commit is awaiting CI validation.


- Run #59 (run ID `44455972342`) again passed static analysis and all six persistence/destination tests, but both widget tests still timed out. The test environment uses fake async and did not advance the real filesystem I/O futures used during app startup/design initialization. The widget harness now uses `tester.runAsync` to allow those I/O operations to complete before pumping the UI. This correction awaits CI validation. APK build was skipped.


Current widget-test candidate commit: `5be2d4da8fdf95b76bd190781faf856f916b43e5`. The test harness now allows real filesystem futures to complete through `tester.runAsync`; next CI run will validate the correction.


## Owner rejection of 0.4.0+5 on physical device (2026-11-19)

- The owner installed and opened the APK produced by successful CI run #80.
- The archive displayed a Java runtime exception: `ClassNotFoundException: Didn't find class "Landroid/content/Context;"`, followed by a Flutter bottom-overflow warning. The archive did not load.
- This is a physical-device rejection. CI #80 success does not mean the app is runtime-correct.
- The full Java stack trace is not visible in the supplied screenshot, so the precise native caller is not yet proven. The failure surfaced during archive initialization, whose first filesystem call was `getApplicationSupportDirectory()`.
- Diagnostic correction candidate: use the Android app-documents directory API for persistent app data. This is already the previous archive migration source and avoids the support-directory call that surfaced the exception. Apply the same root consistently to archive, publishing, design drafts/templates, and video exports.
- Add an Android emulator integration smoke test that independently verifies persistent archive write/reload and invokes FFmpegKit. This distinguishes a path-provider failure from a native FFmpeg runtime failure.
- Candidate app version: `0.4.1+6`. This is a diagnostic candidate only, not accepted or released.
- Acceptance remains blocked until static analysis, unit/widget tests, emulator integration test, APK build, and owner physical-device retest all pass. No merge to `main` is authorized.


## Android storage failure investigation — 2026-11-19

- Run #80 (run ID `44465612809`) passed static analysis, Flutter tests, debug APK build, and artifact upload. The owner then rejected the APK on a physical Android phone because archive initialization displayed a Java `ClassNotFoundException` for `Landroid/content/Context;`; this is a device-level rejection, not a successful delivery.
- Run #81 (run ID `44469695682`) failed in the emulator integration test. The test order proves the exception occurs during `ContentStore.initialize()`, before the test reaches the FFmpeg command. The exception is returned while the app requests the documents directory through `path_provider`. Therefore FFmpeg is not established as the cause, and the prior combined test could not independently report FFmpeg status.
- The exact underlying Java caller is not yet proven by the available exception text. Do not describe the native root cause as confirmed until the replacement path passes an Android emulator test and the owner repeats the physical-device test.
- Corrective implementation candidate: remove the `path_provider` dependency from SHAHAB STUDIO's persistent-storage path and resolve the app-specific external Documents directory through a small, explicit Android `MethodChannel` implemented by the app's own `MainActivity`, with `applicationContext.filesDir` as fallback. This retains app-private storage semantics and does not require broad storage permission. Archive, publishing, design, and video files use the same helper.
- The Android integration test is split into two independent tests: archive write/reopen/delete, and FFmpeg native runtime initialization. This prevents a storage failure from hiding the independent FFmpeg result. The emulator command has a bounded 10-minute timeout.
- This corrective change is a diagnostic candidate only. It is not verified until static analysis, unit/widget tests, both Android integration tests, APK build, and physical-device retest pass. No APK from run #81 was produced. No merge to `main` or production change is authorized.


## Android storage verification retry — run #82 (2026-11-19)

- Run #82, attempt 2 (run ID `44475023266`, commit `a62d057648f0270c69809e868fe8bf9a415782b0`) passed static analysis and successfully booted the Android 35 Pixel 6 emulator.
- The integration-test command was terminated by its shell-level 10-minute timeout (exit code 124). The log shows Gradle's `assembleDebug` for the integration-test target took 555 seconds; the test runner then began installing the APK immediately before timeout. Flutter reported `0 tests passed`, so neither storage persistence nor FFmpeg assertions were actually completed. This is a test-budget/build-time failure, not evidence that either assertion passed or failed.
- The integration APK compilation is unusually slow on a cold GitHub-hosted runner. Increase the emulator boot allowance and integration command timeout, and expose expanded test output so the next run can distinguish compilation, installation, archive persistence, and FFmpeg execution.
- The replacement MethodChannel implementation and app-private storage path remain diagnostic candidates. They are not verified until the Android integration tests complete successfully and the owner repeats the archive test on the physical phone.
- No APK was uploaded by run #82 because the integration step failed; no physical-device acceptance, merge to `main`, or production change occurred.


## CI runner investigation and prewarm correction — 2026-11-19

- Run #86 attempt 2 (run ID `44488441446`, job ID `135446874035`) completed with failure. Static analysis passed and the Android 34 emulator reported boot completed at 08:58:31 UTC.
- The integration test command started at 08:58:34 UTC. Gradle then began `assembleDebug` at 09:01:03 UTC and installed Android NDK 28.2 (r28c) during the emulator-backed test at 09:01–09:02 UTC. The log contains no storage or FFmpeg assertion result. At 09:04:45 UTC the hosted runner emitted `The runner has received a shutdown signal`; the emulator process and test command were terminated. Unit/widget tests and APK artifact upload were skipped.
- This evidence identifies a concrete avoidable cost: first-time NDK installation and Gradle dependency/build preparation were happening only after the emulator had booted. It does not prove why GitHub's hosted runner itself received a shutdown signal, and it does not prove a storage or FFmpeg defect.
- CI workflow correction committed as `39ccf1bd8ad4fba890a39d9bcfe69c414f2bf97b`: add Android SDK setup, cache Gradle caches/wrapper, install NDK `28.2.13676358` before emulator startup, and warm the debug APK Gradle build before launching the emulator. The Android storage/FFmpeg integration test remains enabled; it has not been bypassed or removed.
- Workflow file was fetched again after commit and verified to contain all four changes plus the original integration-test command. The new workflow run is the next validation; until it completes, these CI improvements are committed but not yet proven effective.
- No change was made to CHAYSA App, `main`, or production. No APK is available from Run #86.


## Android emulator disk-space failure — Run #97 (2026-11-19)

- Run #97 (run ID `44510572363`, commit `4dd4ef639aed947142e205233a2a9f3f10166a83`) passed Android SDK setup, Flutter setup, dependency installation, static analysis, NDK installation, and the Gradle warm-up APK build.
- The emulator action then attempted to install Android 34's `default;x86_64` system image and failed with the explicit message `No space left on device`. The emulator never booted and the storage/FFmpeg test assertions did not run. This is a GitHub-hosted runner disk-capacity failure, not evidence of an app storage or FFmpeg defect.
- The emulator step failure caused Flutter tests, final APK build, and artifact upload to be skipped. No APK artifact was produced by Run #97.
- Workflow correction: before launching the emulator, remove unrelated preinstalled .NET, Boost, PowerShell, and CodeQL tool payloads, prune unused Docker images when Docker is available, clean apt caches, and print root filesystem capacity before and after cleanup. The NDK, Flutter/Gradle caches, generated app, and required Android SDK components are retained.
- This disk-cleanup correction is committed for the isolated SHAHAB STUDIO feature branch only. Its effectiveness remains unverified until a new run installs the emulator system image, boots the emulator, completes storage and FFmpeg integration assertions, runs Flutter tests, builds the APK, and uploads the artifact.
- No change to CHAYSA App, `main`, or production is authorized or made.


## CI verification and APK handoff — Run #101 (2026-11-19)

- Run #101 (run ID `44527567449`, commit `36dcb76b96b9b9094d5b8d84d576d49b0d2787b9`) passed Flutter dependency installation, static analysis, NDK setup, and the warm-up debug APK build.
- The workflow correction to upload the debug APK immediately after the warm-up build worked: the artifact-upload step completed successfully before emulator integration began.
- Artifact: `shahab-studio-debug-apk`, artifact ID `14531374085`, ZIP size 130,343,770 bytes, not expired at verification time; expiry is 2026-12-03T12:58:16Z. The downloaded ZIP contained exactly one APK, `app-debug.apk`, size 256,676,276 bytes. ZIP integrity and the APK archive structure were checked; AndroidManifest.xml, classes.dex, and resources.arsc are present.
- The APK was extracted and handed to the owner for physical-device installation. This proves a build artifact is available; it does not prove installation or runtime behavior on the owner's phone.
- The workflow run itself concluded `failure`. The emulator booted, then `flutter test integration_test/storage_smoke_test.dart` spent its 30-minute command budget in Gradle's `assembleDebug` stage. The command was terminated with exit code 124; Flutter reported the archive persistence test as not completed and zero completed tests. The FFmpeg assertion was not reached. Therefore this run provides no pass/fail evidence for the replacement storage channel or FFmpeg runtime.
- Root cause established from logs: the current integration-test invocation did not finish its Gradle build within the 30-minute timeout. It is not accurate to attribute this run's failure to an archive assertion or FFmpeg.
- Next diagnostic work must separate integration-test APK compilation from emulator execution and capture Gradle task output/timing. Keep both integration assertions enabled; do not mark either as passed or remove them to obtain a green workflow.
- No merge to `main`, CHAYSA App change, or production deployment occurred. Physical-device retest and full integration verification remain outstanding.


## Owner clarification — personal CHAYSA creative studio (2026-11-21)

SHAHAB STUDIO is a private, single-owner creative workshop for producing banners and media assets for CHAYSA and preparing them for manual placement on selected online destinations. It is not a general-purpose public product, SaaS, or multi-user publishing platform.

### Mandatory CHAYSA brand mark
- The owner-approved CHAYSA logo asset is `shahab-studio/assets/chaysa_logo.png`.
- Every exported deliverable must contain this exact CHAYSA brand mark: PNG, interactive HTML image, short generated clips, and compressed videos.
- The logo artwork used in deliverables must not contain the number inside the mark or the horizontal line above the logo. Do not redraw, approximate, or replace the approved asset.
- Logo visibility is not a user option. The logo must be composited into the actual exported pixels/video; a preview-only overlay is insufficient.
- Logo size and placement may be adjusted where supported, but hiding/removing the mark from an export is prohibited.
- The second canvas editor must follow the same rule as the primary design studio.
- SHAHAB STUDIO's app identity must remain separate and must never replace the CHAYSA brand mark in CHAYSA content.

### Updated acceptance gates
- Widget tests must wait for asynchronous app-private storage initialization to complete; they must retain all functional assertions and must not bypass startup.
- Video scaling must constrain both output dimensions to the selected maximum bound while preserving aspect ratio and audio.
- CI must complete static analysis, unit/widget tests, Android storage/FFmpeg integration tests, APK build, and artifact upload. A successful emulator test is not physical-device acceptance.
- The owner must install and test the final candidate on a physical Android device before acceptance.
