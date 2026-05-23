# SpeedBall Run — Progress

## Session: Feb 10-11, 2026

### Completed
- Added iOS platform to Flutter project
- Firebase iOS app registered and configured (GoogleService-Info.plist)
- firebase_options.dart regenerated with iOS credentials
- App icons + splash screen generated for iOS
- CocoaPods installed with all dependencies
- Bundle ID set to `io.arcadelab.speedballrun` (both platforms)
- Display name corrected to "SpeedBall Run"
- iOS deployment target set to 15.0
- Xcode: auto signing (Team: Luminary, LLC.), Sign in with Apple capability, Google Sign-In URL scheme
- iOS release build + IPA built
- Android AAB built with version code +3 (name fix)
- Fixed Google Sign-In ApiException:10 on Android (added Play Store SHA-1 to Firebase)
- Enabled Apple Sign-In provider in Firebase Console
- Committed and pushed all changes to GitHub
- Fixed Add Goal screen transparent background → gradient
- Implemented accountability features:
  - No pause — timer runs until completion
  - Delete only for never-started goals
  - Tap title to edit (dialog)
  - Completion is permanent
  - Running indicator replaces pause button
- Updated tests for new behavior (8/8 pass)
- Built both AAB + IPA at version 1.0.0+4
- Set up PLAN.md + PROGRESS.md workflow

### Current Build Status
- **Version:** 1.0.0+4
- **Android AAB:** `build/app/outputs/bundle/release/app-release.aab` — ready to upload
- **iOS IPA:** `build/ios/ipa/` — ready to upload via Transporter

### App Store Status
- **Android (Play Store):** Closed testing submitted with earlier build. v4 AAB ready to upload with accountability features + name fix.
- **iOS (App Store):** App created in App Store Connect. Agreement issue was blocking — may need Apple support to resolve. IPA v4 ready for Transporter upload.

### Blockers
- App Store Connect agreement sync issue — account holder signed on dev site but App Store Connect still shows popup. Email sent to Apple support.

### Next Session
- Upload AAB v4 to Play Store closed testing
- Upload IPA v4 via Transporter to App Store Connect (if agreement clears)
- TestFlight internal testing
- App Store listing (screenshots, descriptions, privacy details)
- Any additional feature work from user
