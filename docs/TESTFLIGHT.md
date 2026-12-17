# TestFlight setup

## Prepared in this repository

- Signing team: `KYH9RGG3U6` (kk5241@nyu.edu).
- Native iPhone application and shared Hopfare scheme, Release archive configuration.
- Bundle ID: `com.kanishkkundu.hopfare` (change it if unavailable in your team).
- Version 1.0.0, build 1, iOS 17 minimum, portrait orientation.
- 1024px app icon, generated launch screen, privacy manifest, export encryption declaration.
- No third-party dependencies, analytics SDKs, or backend secrets.

## Account-dependent steps

1. In Xcode → Hopfare target → Signing & Capabilities, select the intended paid Apple Developer Program team. Keep automatic signing enabled. Confirm the bundle identifier belongs to that team.
2. Create the matching iOS app record in App Store Connect (name Hopfare, primary language English, SKU `hopfare-ios`).
3. Select **Any iOS Device (arm64)** and choose **Product → Archive**.
4. In Organizer, choose **Distribute App → App Store Connect** and validate/upload using your account. Increment the build number for subsequent uploads.
5. After processing, complete TestFlight beta details and export compliance. Add internal testers; external testers may require Beta App Review.

Suggested beta description:

> Hopfare explores lower-cost trips combining subway travel with an Uber pickup. This design beta demonstrates one sample route from Union Square to DUMBO. Tap station prices, compare pickups, follow a sample itinerary, and continue in Uber. Prices, paths and travel times are illustrative; they are not live quotes or turn-by-turn guidance. No login is required.

Suggested test instructions:

> Tap Where to?, choose DUMBO, tap station fare pins, compare alternate pickups, select Let’s hop, and continue to the Uber handoff. Please report readability, map interaction, layout issues, and any incorrect carry-over of the selected pickup. Opening Uber leaves Hopfare and does not book a ride.

Before live-service distribution, integrate real destination search, device location with appropriate permission handling, transit routing/service alerts, and an authorized source of ride estimates. Verify accessibility on physical devices, provide a support contact and privacy policy, and update App Store privacy disclosures to reflect the actual release.

Apple references:
- [Preparing your app for distribution](https://developer.apple.com/documentation/Xcode/preparing-your-app-for-distribution)
- [Uploading builds](https://developer.apple.com/help/app-store-connect/manage-builds/upload-builds/)
