# ImageForge Studio App Store Release Notes

## Required App Store Connect Setup

Create an auto-renewable subscription group for ImageForge Studio Pro with these product IDs:

- `com.dayonesoftware.imageforgestudio.pro.monthly`
- `com.dayonesoftware.imageforgestudio.pro.yearly`

Both products must be submitted with the first app version that exposes the paywall. The app shows a non-empty paywall even when products are not configured, but App Review expects real products and prices to load in the review environment.

## Review Notes

Recommended notes for App Review:

ImageForge Studio is a Mac photo-editing and batch-export app. The free tier supports single-image editing and JPG/PNG exports. The Pro subscription unlocks batch processing, professional export formats, EXIF/creation-date preservation, premium effects, transforms, and logo watermarking. Purchases and restore use StoreKit 2. No external payment links are present.

## Privacy

`PrivacyInfo.xcprivacy` declares:

- no tracking,
- no collected data types,
- no tracking domains,
- no required-reason API declarations.

If analytics, crash reporting, cloud sync, account login, or third-party SDKs are added later, update both the privacy manifest and App Store privacy labels before submission.

## Signing And Distribution

Before archive:

1. Set the correct Apple Developer Team.
2. Keep the bundle identifier as `com.dayonesoftware.imageforgestudio` or update the subscription product IDs and App Store Connect app record together.
3. Enable the App Sandbox entitlement.
4. Keep `com.apple.security.files.user-selected.read-write` for user-selected image input and export folders.
5. Archive with the Release configuration from Xcode.
6. Validate the archive in Organizer before upload.

## Final Manual QA

- Launch app and verify Studio Home appears.
- Open Single Image Editor.
- Import JPG, PNG, HEIC.
- Export free JPG and PNG.
- Confirm TIFF/HEIC/GIF/BMP export opens the Pro paywall when not subscribed.
- Confirm premium effect toggles open the Pro paywall when not subscribed.
- Confirm Restore Purchases is visible from Studio Home and Pro paywall.
- With a StoreKit test subscription active, verify Pro gates unlock.
- Run a batch export from `File > Batch Workspace...`.
- Verify output files are unique and do not overwrite originals.
