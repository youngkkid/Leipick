# Leipick · QA

## Executed on the development Mac
- Application run and tested through its Xcode scheme. Debug: 3 unit tests (reference calculation, JSON CRUD round trip, corrupt store non-overwrite). Release-configured UI test on iPhone 17 Pro simulator iOS 26.5 covered launch, onboarding/new records when first run, persistence after relaunch, five product surfaces, editor, Settings and Milestones. The UI test enables testability; it does not add any sample-data or alternate-routing code.
- Unsigned device Release compile succeeded. No team/profile, upload, distribution archive or on-device hardware run claimed.
- The Release iPhone app was installed on the iPad Air 11-inch M4 simulator (iOS 26.5), launched, terminated and relaunched successfully in compatibility mode. This startup check was followed by a separate automated end-to-end iPad journey (details below).
- iOS 18.0 is the deployment target. No iOS 18 runtime was available here; testing on a physical iOS 18 phone and on the current shipping iOS remains a release gate.
- 5 different native English iPhone 17 Pro PNG captures, each exactly 1206 × 2622, from XCTest screen capture. These are unscaled screenshots of data entered on a simulator. Icon: original generated 1024 × 1024 opaque PNG.
- All five screenshots and lowercase release-bundle IDs are checked by the project handoff; no simulator build caches, signing keys or test results are included.

## Recheck before submission
Create a fresh record, change the parameters, inspect each domain tool, edit/delete, then relaunch. Check VoiceOver navigation, the largest text sizes, keyboard actions and device contrast on a real phone. For distribution, set the correct signing team, verify the policy/contact URL for this publisher and prepare true product metadata. No App Store approval is guaranteed.

## Independent and tablet checks

The full Release UI journey additionally passed on an iPad Air 11-inch M4 simulator (iOS 26.4.1), running the iPhone app in compatibility mode. It exercised the record workspace and all three domain tools, relaunch, Settings, milestones and the offline policy. The iPad test did not require a separate native tablet target.

Independent iPhone SE run on iOS 26.5 with enlarged Dynamic Type: 3 unit tests and 1 UI journey passed. Genuine store PNGs were separately inspected for readability and keyboard overlap. No physical device or iOS 18 runtime result is inferred.

The main workspace also launched and was visually checked on a 414 × 896 point iPhone 11 simulator (XR-equivalent viewport; 828 × 1792 native pixels). This was a layout smoke check, not an iPhone XR hardware test.

## HTTPS policy update · 29 December 2026

- Publisher URL: https://leipick-privacy.felinecord7.chatgpt.site. TLS-validated HTTP 200 on the development Mac. The unsigned device Release build passed; its bundled plist and HTML were inspected with the original Bundle ID, iOS 18 deployment target and iPhone-only device family preserved.
- Release-configured PrivacyTests.testPublishedPolicyAndOfflineCopy passed on the iPhone 17 Pro simulator (iOS 26.5): Settings opened the real hosted policy, the Offline copy control opened the bundled page without network navigation, and Online policy returned to the hosted page. The integration test needs network connectivity.
- The navigation delegate also routes failed requests, non-success HTTP responses and disallowed main-frame navigation to the same offline loader. Automatic network failure was reviewed in source, not forced by disconnecting the Mac. JavaScript is disabled and the web view uses nonpersistent storage. No signed archive, physical device, iOS 18 runtime, store submission or publisher support-contact verification is claimed for this update. Screenshots and core features were unchanged.

## Visual refresh · 29 December 2026

- Applied #2B2D2F charcoal, #D8C8B8 warm beige, #F1C40F yellow with light derived surfaces and dark high-contrast text. Original generated 1024 × 1024 RGB monogram icon installed. Existing product behavior and privacy configuration unchanged.
- Debug unit suite (3 tests), unsigned device Release build, full Release iPhone 17 Pro simulator UI suite (journey and published-policy/offline-copy tests) passed on iOS 26.5. Five updated 1206 × 2622 PNGs exported from the actual Release-configured UI journey, visually checked and verified as distinct 8-bit RGB without alpha, replacing prior images in the separate desktop screenshot folder.
- Bundle ID, iPhone-only device family, iOS 18 deployment target and HTTPS policy configuration verified in the final compiled app. New physical-device or iOS 18 run not claimed.
