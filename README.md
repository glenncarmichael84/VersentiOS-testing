# Spotted

A small iOS app for collecting cars by photographing them, built for two people
(you and your son) to install on your own iPhones. Snap a car, let AI guess the
make, model and year, then keep, correct or add to the details.

Built with SwiftUI for iOS 26, with Liquid Glass surfaces, SF Symbols and SF Pro.

## What's in it

- **Home tab** — collection stats (total spotted, makes collected, most-spotted
  brand, rarest find, this month, oldest/newest year, top location) plus a
  brand-distribution chart.
- **My Cars tab** — searchable, filterable cards. Each card shows a thumbnail,
  the manufacturer logo, make, model, year and where it was spotted. Tap a card
  for the full screen: photo carousel, details, an AI fun fact, and an Apple
  Maps pin.
- **Friends tab** — placeholder ("coming soon").
- **Add a car** — the native `+` in the My Cars nav bar opens the native camera
  (with the built-in retake/use step), runs AI identification, then an editable
  form with cascading make → model pickers and an optional year.

## Requirements

- A Mac with **Xcode 26** (iOS 26 SDK).
- An iPhone running **iOS 26** to run it on hardware (the camera needs a real
  device; the Simulator falls back to the photo library).
- A free Apple ID is enough to build and install. Note a free account re-signs
  every 7 days, so you reinstall from Xcode about weekly.

## Open and run

1. Double-click `Spotted.xcodeproj`.
2. Select the **Spotted** target → **Signing & Capabilities** → set your **Team**
   to your Apple ID. If signing complains the bundle id is taken, change
   `PRODUCT_BUNDLE_IDENTIFIER` (e.g. `com.yourname.spotted`).
3. Plug in your iPhone, pick it as the run destination, and press Run.

The project uses Xcode's synchronised folder groups: every file under
`Spotted/` is part of the target automatically, so there's nothing to wire up.

## Add your Claude API key

AI identification and fun facts call the Claude API directly from the app. In
the app: **Home → gear → Claude API key**, paste a key from
`console.anthropic.com`, and save. It's stored only in this device's Keychain.
The app works without a key; you just fill in details by hand.

## Brand logos

SF Symbols has no car-brand logos, so the app ships with a tinted SF Symbol
fallback. To show real logos, add image sets to `Assets.xcassets/Logos` named
`logo-<slug>`, where the slug is the lower-cased make with spaces and hyphens as
single hyphens. Examples:

- Toyota → `logo-toyota`
- Mercedes-Benz → `logo-mercedes-benz`
- Alfa Romeo → `logo-alfa-romeo`

Use PDF (single scale, preserve vector data) or 3x PNGs. Logo artwork is
trademarked; source it yourself and keep it to this personal app.

## Make / model data

The pickers are driven by `Spotted/vehicles.json` (a curated list, not
exhaustive). Add makes or models there, or just type a custom value in the
picker's search field and choose "Use …".

## Turning on iCloud sync later

The data model is already CloudKit-ready. When you have a paid Apple Developer
Program membership:

1. Target → **Signing & Capabilities** → **+ Capability** → **iCloud**, tick
   **CloudKit**, and add a container.
2. In `SpottedApp.swift`, change `cloudKitDatabase: .none` to
   `cloudKitDatabase: .automatic`.

Your existing local cars stay; new changes then sync across your devices.

## Project layout

```
Spotted/
  Models/        Car, Photo (SwiftData)
  Data/          vehicle catalogue, brand styling, preview data
  Services/      Claude API client, Keychain, location, camera, settings
  Views/
    Home/        stats dashboard + chart
    MyCars/      card list + detail
    Add/         capture + new/edit forms
    Friends/     placeholder
    Settings/    API key + storage info
    Shared/      glass card, brand logo, searchable picker
  vehicles.json  bundled make/model data
```
