# Sleep Machine - Quick Setup Guide

## ✅ What's Completed

Your Sleep Machine app is fully implemented with:
- ✅ 19 Swift files across Models, Services, ViewModels, and Views
- ✅ StoreKit 2 integration for IAP
- ✅ iCloud sync for settings (no login required)
- ✅ Audio mixing with AVAudioEngine
- ✅ Premium feature gating
- ✅ Complete UI with SwiftUI
- ✅ Background audio support
- ✅ Sleep timer with fade-out

## 🚀 Next Steps to Get Running

### 1. Create Xcode Project

```bash
# Open Xcode and create a new project
# File → New → Project
# Choose: iOS → App
# Interface: SwiftUI
# Language: Swift
# Minimum Deployment: iOS 16.0+
```

### 2. Add Files to Xcode

1. **Drag all files from `SleepMachine/` into your Xcode project**
   - SleepMachineApp.swift → root of project
   - Models/ → create group in Xcode
   - Services/ → create group in Xcode
   - ViewModels/ → create group in Xcode
   - Views/ → create group in Xcode
   - Configuration.storekit → root of project

2. **Replace the default ContentView.swift with our implementation**
   - The ContentView is already defined in SleepMachineApp.swift

3. **Copy Info.plist settings**
   - Merge the provided Info.plist with your project's Info.plist
   - Or manually add the keys for background audio and iCloud

### 3. Configure Xcode Capabilities

#### In-App Purchase
1. Select your project target
2. Go to "Signing & Capabilities"
3. Click "+ Capability"
4. Add "In-App Purchase"

#### iCloud (Key-Value Storage)
1. In "Signing & Capabilities"
2. Click "+ Capability"
3. Add "iCloud"
4. Check "Key-value storage"

### 4. Add Audio Files

**IMPORTANT:** You need to add actual audio files for the app to work!

Create or acquire audio files for these sounds:

**Free Sounds (8 total):**
- rain.mp3
- ocean.mp3
- white_noise.mp3
- fan.mp3
- thunder.mp3
- stream.mp3
- pink_noise.mp3
- brown_noise.mp3

**Premium Sounds (21 total):**
- forest.mp3
- campfire.mp3
- wind.mp3
- crickets.mp3
- waterfall.mp3
- lake.mp3
- underwater.mp3
- ceiling_fan.mp3
- air_conditioner.mp3
- airplane.mp3
- space.mp3
- city_rain.mp3
- train.mp3
- cafe.mp3
- library.mp3
- cat_purr.mp3
- washing_machine.mp3
- hair_dryer.mp3
- vacuum.mp3
- dishwasher.mp3
- frogs.mp3

**How to add audio files:**
1. Create a `Sounds` folder in Xcode
2. Drag audio files into this folder
3. Ensure "Add to targets" is checked for your app target
4. Supported formats: `.mp3`, `.m4a`, `.wav`

**Where to get audio files:**
- Record your own
- Use royalty-free sound libraries (Freesound.org, Zapsplat.com)
- Commission from audio professionals
- Use text-to-audio AI tools
- Purchase from audio marketplaces

### 5. Configure StoreKit Testing

1. In Xcode menu: Product → Scheme → Edit Scheme
2. Select "Run" → "Options"
3. Under "StoreKit Configuration", select "Configuration.storekit"
4. This allows testing IAP without real charges

### 6. Update Product IDs (Optional)

If you want to use a different product ID:

1. Edit `StoreKitManager.swift` line 11:
```swift
static let premiumProductID = "your.custom.product.id"
```

2. Update `Configuration.storekit` with the same ID

3. Create matching product in App Store Connect

### 7. Build and Run

```bash
# In Xcode
# Select a simulator or device
# Press Cmd+R to build and run
```

### 8. Test Core Functionality

#### Test Free Features:
- ✅ Browse sound library
- ✅ Play free sounds
- ✅ Adjust volume
- ✅ Set timer (basic durations)
- ✅ Add sounds to favorites

#### Test Premium Features:
- ✅ Tap premium sounds → shows upsell
- ✅ Purchase premium in StoreKit
- ✅ Access premium sounds after purchase
- ✅ Mix multiple sounds
- ✅ Extended timer options
- ✅ Restore purchases

#### Test iCloud Sync:
- ✅ Change favorites on one device
- ✅ Verify sync to other devices
- ✅ Test with iCloud disabled (graceful degradation)

## 📱 App Store Submission Checklist

Before submitting to App Store Connect:

### App Store Connect Setup
- [ ] Create app entry in App Store Connect
- [ ] Configure In-App Purchase product:
  - Product ID: `com.sleepmachine.premium.lifetime`
  - Type: Non-Consumable
  - Price: $4.99 (or your choice)
  - Localizations and descriptions
- [ ] Add app screenshots
- [ ] Write app description
- [ ] Set age rating (4+)
- [ ] Add keywords for ASO

### Code Updates Required
- [ ] Update URLs in `SettingsViewModel.swift`:
  - Privacy policy URL
  - Terms of service URL
  - Support email
  - App Store review URL
- [ ] Update Team ID in `Configuration.storekit`
- [ ] Add all 29 audio files
- [ ] Test on real iOS devices (not just simulator)
- [ ] Test purchases in sandbox environment

### App Privacy
For App Store privacy questions:
- ✅ No data collection
- ✅ No user accounts
- ✅ No analytics or tracking
- ✅ iCloud sync uses Apple's system (no custom data)

### Submit for Review
- [ ] Archive build in Xcode
- [ ] Upload to App Store Connect
- [ ] Complete all metadata
- [ ] Submit for review
- [ ] Respond to any App Review questions

## 🔧 Customization

### Change Premium Price
1. Edit `Configuration.storekit`
2. Update price in App Store Connect
3. Price auto-updates in UI via StoreKit

### Add More Sounds
Edit `Models/Sound.swift`:
```swift
Sound(
    name: "Your Sound",
    filename: "your_sound",
    category: .nature,
    isPremium: true,
    description: "Description here"
)
```

### Modify Free/Premium Split
Change `isPremium: true/false` on sounds in `Sound.swift`

### Adjust Timer Durations
Edit `TimerSettings.swift`:
- `presetDurations` - free timers
- `premiumDurations` - premium only timers

### Custom Branding
- Update app name in Info.plist
- Add app icon (create in Assets.xcassets)
- Customize colors in views
- Modify SF Symbol icons

## 🐛 Troubleshooting

### Audio not playing?
- ✅ Check audio files are in bundle
- ✅ Check file names match exactly
- ✅ Check audio session configuration
- ✅ Test on real device (simulator audio issues)

### StoreKit not working?
- ✅ Verify Configuration.storekit is selected
- ✅ Check product ID matches exactly
- ✅ Create sandbox tester account
- ✅ Sign out of App Store on device

### iCloud not syncing?
- ✅ Verify iCloud capability enabled
- ✅ Sign in to iCloud on devices
- ✅ Check iCloud storage available
- ✅ Wait up to 60 seconds for sync

### Premium not unlocking?
- ✅ Check transaction verification
- ✅ Test restore purchases
- ✅ Clear app and reinstall
- ✅ Check App Store Connect product status

## 📚 Key Files Reference

| File | Purpose |
|------|---------|
| `SleepMachineApp.swift` | App entry point, environment setup |
| `StoreKitManager.swift` | IAP purchase and restore logic |
| `PremiumManager.swift` | Premium status verification |
| `AudioManager.swift` | Audio playback and mixing |
| `iCloudSyncManager.swift` | Settings sync across devices |
| `Sound.swift` | All 29 sounds defined here |
| `Configuration.storekit` | StoreKit testing configuration |

## 🎯 Success Criteria

Your app is ready when:
- ✅ All audio files play correctly
- ✅ Purchase flow works in StoreKit testing
- ✅ Premium features unlock after purchase
- ✅ Restore purchases works
- ✅ Background audio continues playing
- ✅ Timer stops playback correctly
- ✅ iCloud sync works between devices
- ✅ App works offline
- ✅ No crashes or errors

## 💡 Tips

1. **Test thoroughly in StoreKit sandbox before submitting**
2. **All audio files must loop seamlessly for best UX**
3. **High quality audio (256kbps+) for better sound**
4. **Keep app binary under 100MB if possible**
5. **Test on oldest supported iOS version (16.0)**
6. **Use TestFlight for beta testing before release**

## 📞 Support

If you need help:
1. Check README.md for detailed documentation
2. Review Apple's StoreKit 2 documentation
3. Test in StoreKit sandbox environment
4. Check Xcode console for error messages

Good luck with your app! 🚀
