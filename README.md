# ImageForge Studio

ImageForge Studio is the unified macOS photo-editing product built from the original Image Plus, Image Crop, and ImageSize codebases.

## Product Direction

ImageForge Studio is positioned as a premium macOS editor for fast single-image edits, batch preparation, clean exports, metadata-safe workflows, and creator/e-commerce production work.

The product should feel precise, calm, and professional. Avoid novelty-first AI effects, noisy copy, and paywall dark patterns. Free users should understand the value of Pro without feeling tricked.

## Current Implementation

- `Image Plus` was copied into this standalone `ImageForgeStudio` product folder and rebranded to `ImageForge Studio`.
- The app target, bundle identifier, scheme, menu title, window title, and visible in-app product strings now use ImageForge Studio.
- `FeatureAccess.swift` defines the Free/Pro feature gates.
- `SubscriptionStore.swift` adds StoreKit 2 purchase, restore, transaction updates, and entitlement refresh plumbing.
- `BatchProcessor.swift` introduces a shared batch engine that reuses the existing crop, resize, EXIF, and export functions from `ImageTools`.
- `BatchWindowController.swift` adds a first Batch Workspace available from `File > Batch Workspace...`.
- `StudioHomeWindowController.swift` adds a premium first-run shell with product actions.
- `PaywallWindowController.swift` adds a StoreKit-ready Pro plans screen with purchase and restore actions.
- `PrivacyInfo.xcprivacy` is included in the app target for App Store privacy manifest readiness.
- Premium gates are wired into the current editor UI for:
  - professional export formats,
  - metadata preservation,
  - artistic effects,
  - blur effects,
  - transform tools,
  - logo watermarking.

## Subscription Products

Configure these product IDs in App Store Connect or a local StoreKit configuration file:

- `com.dayonesoftware.imageforgestudio.pro.monthly`
- `com.dayonesoftware.imageforgestudio.pro.yearly`

The yearly product is preferred by the purchase flow when both products are available.

## Free Feature Set

- Import and edit one image.
- Basic adjustment sliders.
- Basic crop.
- Basic resize.
- Export to JPG, JPEG, and PNG.
- Basic text watermarking.

## Pro Feature Set

- Batch processing.
- Professional exports: JPE, JP2, JPX, TIFF, TIF, GIF, BMP, HEIF, HEIC.
- EXIF and creation date preservation.
- Artistic effects.
- Blur effects.
- Transform tools.
- Logo/image watermarking.
- Saved profiles and advanced production presets.

## Build

```sh
xcodebuild -project "ImageForge Studio.xcodeproj" -scheme "ImageForge Studio" -configuration Debug build CODE_SIGNING_ALLOWED=NO
```

Expected result: `BUILD SUCCEEDED`.

The build may emit an AppIntents metadata warning because the app does not use AppIntents. That warning is harmless.

## Next Product Work

1. Build a modern unified shell around the existing editor: left navigation, central canvas, right inspector, bottom export queue.
2. Expand the Batch workspace with crop presets, rename templates, overwrite review, and reusable export profiles.
3. Migrate `.ipp`, `.icp`, and `.isp` profile formats into a single JSON-based profile format.
4. Replace the legacy editor panels with native inspector sections using the new `ImageForgeDesign` system.
5. Replace the legacy app icon assets with a new ImageForge Studio icon set.
6. Add focused unit tests around `FeatureAccess`, batch path generation, resize modes, and export gating.

See `APP_STORE_RELEASE.md` for review notes, privacy, signing, and final QA.
