# Hopfare

A native SwiftUI iPhone app for smarter subway-to-Uber transfers. Open `Hopfare.xcodeproj` in Xcode 26.1.1 or newer, choose the **Hopfare** scheme and an iPhone simulator, and run. Minimum deployment target: iOS 17. No packages or API keys required.

## Five screens

1. **Home** — Manhattan map, destination search, saved Home shortcut, brand and tagline.
2. **Pickup map** — tappable Uber prices above subway stations, recommended transfer, total estimated fare and savings.
3. **Comparison** — select another station and compare combined fares and travel times.
4. **Journey** — a subway-to-Uber itinerary for the selected station.
5. **Handoff** — open Uber with pickup and destination coordinates; booking is completed in Uber.

This is a functional **design beta**, not a live navigation or fare-comparison service. The origin is a fixed Union Square demo location. The blue map dot represents that sample starting point, not device GPS. Only the Union Square → DUMBO scenario is supported. Prices, subway fare, travel times, stops and map polylines are illustrative. The app does not request location permissions, collect analytics, or book rides. The Work shortcut opens the demo destination picker; saved-address editing is not implemented.

`Trip.swift` isolates sample data and fare arithmetic for replacement with routing and fare services. MapKit provides the interactive basemap and requires network connectivity. Uber availability and the final fare are confirmed externally.

## Build and test

```sh
xcodebuild -project Hopfare.xcodeproj -scheme Hopfare \
  -destination 'platform=iOS Simulator,name=iPhone 17' \
  -derivedDataPath build test CODE_SIGNING_ALLOWED=NO
```

The checked-in project is ready to open. If modifying `project.yml`, regenerate with `xcodegen generate` (XcodeGen is only needed for regeneration).

Tests cover total-cost calculations, the cheapest recommendation, selected pickup URL parameters, and the complete five-screen flow including changing stations.

## TestFlight

See [TestFlight setup](docs/TESTFLIGHT.md). Signing is configured for the selected kk5241@nyu.edu team (`KYH9RGG3U6`). No upload has been performed.
