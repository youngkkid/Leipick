# Leipick · QA

## Executed on the development Mac
- Application run and tested through its Xcode scheme. Debug: 3 unit tests (reference calculation, JSON CRUD round trip, corrupt store non-overwrite). Release-configured UI test on iPhone 17 Pro simulator iOS 26.5 covered launch, onboarding/new records when first run, persistence after relaunch, five product surfaces, editor, Settings and Milestones. The UI test enables testability; it does not add any sample-data or alternate-routing code.
- Unsigned device Release compile succeeded. No team/profile, upload, distribution archive or on-device hardware run claimed.
- The Release iPhone app was installed on the iPad Air 11-inch M4 simulator (iOS 26.5), launched, terminated and relaunched successfully in compatibility mode. This is a startup smoke check, not full iPad UI interaction testing.
- iOS 18.0 is the deployment target. No iOS 18 runtime was available here; testing on a physical iOS 18 phone and on the current shipping iOS remains a release gate.
- 5 different native English iPhone 17 Pro PNG captures, each exactly 1206 × 2622, from XCTest screen capture. These are unscaled screenshots of data entered on a simulator. Icon: original generated 1024 × 1024 opaque PNG.
- All five screenshots and lowercase release-bundle IDs are checked by the project handoff; no simulator build caches, signing keys or test results are included.

## Recheck before submission
Create a fresh record, change the parameters, inspect each domain tool, edit/delete, then relaunch. Check VoiceOver navigation, the largest text sizes, keyboard actions and device contrast on a real phone. For distribution, set the correct signing team, verify the policy/contact URL for this publisher and prepare true product metadata. No App Store approval is guaranteed.
