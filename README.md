# Sleep Machine - White Noise & Sleep Sounds App

A clean, minimal iOS app for sleep sounds and white noise with premium features unlocked via in-app purchase.

## Features

### Free Tier
- 8 basic sounds (rain, ocean, white noise, fan, thunder, stream, pink noise, brown noise)
- Basic playback controls (play/pause, volume)
- Simple timer functionality (up to 2 hours)
- Favorite sounds

### Premium Tier (via IAP)
- 20+ additional premium sounds
- Mix multiple sounds simultaneously
- Extended timer options (up to 12 hours)
- Fade in/out controls
- Background playback
- iCloud sync for preferences

## Architecture

### No Backend/Authentication
- ✅ All functionality works offline
- ✅ No user registration or login screens
- ✅ No third-party authentication
- ✅ Premium status determined by App Store receipt only

### StoreKit 2 Integration
- Single non-consumable IAP for lifetime premium access
- Automatic receipt validation via StoreKit 2's Transaction API
- Purchase restoration support
- Local caching of premium status

### iCloud Sync (Automatic)
- Uses `NSUbiquitousKeyValueStore` for settings sync
- Syncs: favorites, last played sounds, volume levels, timer settings
- No custom login UI - automatic via user's iCloud account
- Gracefully handles iCloud unavailable state

### Local Data Storage
- `UserDefaults` for app settings and premium status
- All audio files bundled locally (no streaming)
- iCloud KV store for cross-device sync

## Project Structure

```
SleepMachine/
├── SleepMachineApp.swift           # Main app entry point
├── Models/
│   ├── Sound.swift                 # Sound model with 28 built-in sounds
│   ├── SoundCategory.swift         # Sound categories
│   ├── PlaybackState.swift         # Playback state management
│   └── TimerSettings.swift         # Timer configuration
├── Services/
│   ├── AudioManager.swift          # AVAudioEngine for playback & mixing
│   ├── StoreKitManager.swift       # StoreKit 2 IAP handling
│   ├── PremiumManager.swift        # Premium status & validation
│   └── iCloudSyncManager.swift     # Automatic iCloud sync
├── ViewModels/
│   ├── SoundLibraryViewModel.swift
│   ├── PlayerViewModel.swift
│   └── SettingsViewModel.swift
├── Views/
│   ├── SoundLibraryView.swift      # Main sound selection screen
│   ├── PlayerView.swift            # Audio player with controls
│   ├── SettingsView.swift          # Settings & restore purchases
│   ├── PremiumUpsellView.swift     # Premium unlock modal
│   └── Components/
│       ├── SoundCardView.swift
│       ├── TimerPickerView.swift
│       └── VolumeControlView.swift
└── Resources/
    └── Sounds/                     # Audio files (you need to add these)
```

## Setup Instructions

### 1. Xcode Project Setup
1. Create a new iOS app project in Xcode
2. Set minimum deployment target to iOS 16.0+
3. Add all Swift files to your project

### 2. Configure Capabilities

#### Enable In-App Purchase
1. In Xcode, select your project target
2. Go to "Signing & Capabilities"
3. Click "+ Capability"
4. Add "In-App Purchase"

#### Enable iCloud
1. In "Signing & Capabilities"
2. Add "iCloud" capability
3. Enable "Key-value storage"

### 3. App Store Connect Setup

1. **Create In-App Purchase**
   - Go to App Store Connect
   - Select your app
   - Go to "Features" → "In-App Purchases"
   - Create a new "Non-Consumable" product
   - Product ID: `com.sleepmachine.premium.lifetime` (or update in code)
   - Price: $4.99 (or your preferred price)
   - Add localizations and descriptions

2. **Update Configuration.storekit**
   - Replace `YOUR_TEAM_ID` with your actual Team ID
   - Update product IDs if you changed them
   - Add this file to your Xcode project

### 4. Add Audio Files

You need to add audio files to the project:

1. Create or acquire audio files for each sound in `Sound.allSounds`
2. Supported formats: `.mp3`, `.m4a`, `.wav`
3. Add files to `Resources/Sounds/` in Xcode
4. Ensure files are added to the app target

Audio file naming convention (filename in `Sound` model):
- `rain.mp3` / `rain.m4a`
- `ocean.mp3` / `ocean.m4a`
- etc.

### 5. Info.plist Configuration

Add these keys to your Info.plist:

```xml
<key>UIBackgroundModes</key>
<array>
    <string>audio</string>
</array>

<key>NSUbiquitousContainers</key>
<dict>
    <key>iCloud.$(CFBundleIdentifier)</key>
    <dict/>
</dict>
```

### 6. Testing

#### Test In-App Purchases
1. In Xcode, go to "Product" → "Scheme" → "Edit Scheme"
2. Select "Run" → "Options"
3. Under "StoreKit Configuration", select "Configuration.storekit"
4. Run the app in simulator or device
5. Test purchases (won't charge real money in sandbox)

#### Test StoreKit Sandbox
1. Create a sandbox tester account in App Store Connect
2. Sign out of App Store on your device
3. Run the app and attempt a purchase
4. Sign in with sandbox account when prompted

#### Test iCloud Sync
1. Sign in to iCloud on multiple devices/simulators
2. Change settings on one device
3. Verify they sync to other devices

## Key Implementation Details

### Premium Status Verification
Premium status is verified using StoreKit 2's automatic receipt validation:
- On app launch: Check `Transaction.currentEntitlements`
- On purchase: Verify transaction via `VerificationResult`
- On restore: Sync entitlements from App Store
- Cached locally in `UserDefaults` for offline access

### Audio Mixing
- Uses `AVAudioEngine` with multiple `AVAudioPlayerNode` instances
- Each sound has independent volume control
- Master volume controls all sounds simultaneously
- Premium feature with free users limited to single sound

### Background Audio
- Audio session configured with `.playback` category
- Required background mode enabled in capabilities
- Continues playing when app is backgrounded

### Timer with Fade Out
- Timer uses Combine's `Timer.publish()`
- Premium users get fade-out effect over configurable duration
- Gradually reduces volume before stopping playback

## Customization

### Change Premium Price
Update in `StoreKitManager.swift`:
```swift
static let premiumProductID = "your.product.id"
```

### Add More Sounds
Add to `Sound.allSounds` in `Sound.swift`:
```swift
Sound(name: "New Sound", filename: "new_sound", category: .nature, isPremium: true)
```

### Modify Free vs Premium Split
Change `isPremium` flag on sounds in `Sound.swift`

### Adjust Timer Durations
Edit `TimerSettings.presetDurations` and `premiumDurations`

## Privacy & Data

### Data Collected
- ✅ No personal information collected
- ✅ No analytics or tracking
- ✅ No user accounts

### Data Stored Locally
- User preferences (UserDefaults)
- Premium unlock status (UserDefaults)
- Favorite sounds (UserDefaults + iCloud KV)

### iCloud Data
- Settings sync only (no personal data)
- User can disable via iOS Settings → iCloud

## App Store Submission

### Required Information
1. App privacy details (no data collected)
2. Age rating (4+)
3. App screenshots
4. App description highlighting features
5. Keywords for search optimization

### Before Submission
- [ ] Test all IAP flows
- [ ] Test restore purchases
- [ ] Test background audio
- [ ] Test iCloud sync
- [ ] Add all audio files
- [ ] Update product URLs (privacy, terms, support)
- [ ] Replace placeholder Team ID
- [ ] Test on real devices
- [ ] Submit for App Review

## License

Update with your license information.

## Support

- Email: support@yourapp.com (update in SettingsViewModel.swift)
- Privacy: https://yourapp.com/privacy (update in SettingsViewModel.swift)
- Terms: https://yourapp.com/terms (update in SettingsViewModel.swift)
