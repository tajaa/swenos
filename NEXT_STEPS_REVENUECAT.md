# RevenueCat Integration - Next Steps

## Current Status

✅ **BUILD SUCCEEDS** - The app compiles and runs
✅ All RevenueCat code is written and ready
✅ Code is temporarily commented out to allow building without SDK
⚠️ RevenueCat SDK needs to be added to Xcode project
⚠️ New files need to be added to Xcode project

## Files Created (Not Yet in Xcode Project)

These files exist in your filesystem but need to be added to the Xcode project:

1. **`SleepMachine/Models/SubscriptionModels.swift`**
   - Subscription models (tiers, periods, packages, status)
   - Premium feature definitions

2. **`SleepMachine/Services/RevenueCatManager.swift`**
   - Main RevenueCat service (requires SDK)
   - Handles subscriptions, purchases, restoration

3. **`SleepMachine/Services/RevenueCatManagerStub.swift`**
   - Temporary stub for testing UI without SDK
   - Delete this after adding real SDK

4. **Documentation Files:**
   - `REVENUECAT_SETUP.md`
   - `REVENUECAT_IMPLEMENTATION.md`
   - `NEXT_STEPS_REVENUECAT.md` (this file)

## Step-by-Step Integration Guide

### Step 1: Add Files to Xcode Project

1. Open `SleepMachine.xcodeproj` in Xcode
2. Right-click on the `Models` folder in the Project Navigator
3. Select "Add Files to SleepMachine..."
4. Navigate to and select: `SleepMachine/Models/SubscriptionModels.swift`
5. Make sure "Copy items if needed" is UNCHECKED (file is already in place)
6. Make sure "SleepMachine" target is CHECKED
7. Click "Add"

Repeat for Services folder:
8. Right-click on the `Services` folder
9. Add Files: Select both `RevenueCatManager.swift` and `RevenueCatManagerStub.swift`
10. Same settings as above

### Step 2: Add RevenueCat SDK Package

1. In Xcode, go to **File** → **Add Packages...**
2. In the search field, paste: `https://github.com/RevenueCat/purchases-ios-spm.git`
3. Select the latest version 4.x (e.g., 4.43.2)
4. Click "Add Package"
5. Ensure the package is added to the **SleepMachine** target
6. Click "Add Package" again to confirm

### Step 3: Uncomment RevenueCat Code

Once the files are added and SDK is installed, uncomment the following:

**In `SleepMachineApp.swift`:**
- Line 10: `@StateObject private var revenueCatManager = RevenueCatManager.shared`
- Lines 17-18: RevenueCat configuration
- Line 29: `.environmentObject(revenueCatManager)`

**In `PremiumManager.swift`:**
- Line 11: `@Published var subscriptionStatus`
- Lines 22-29: RevenueCat subscription observer
- Lines 38-50: RevenueCat integration in `checkPremiumStatus()`
- Lines 72-107: `migrateFromStoreKit()` function

### Step 4: Delete Stub File

Once the real RevenueCat SDK is working:
1. Delete `RevenueCatManagerStub.swift` from Xcode
2. This file was only for allowing builds without the SDK

### Step 5: Update API Key

In `RevenueCatManager.swift` line 16:
```swift
private let apiKey = "YOUR_REVENUECAT_PUBLIC_SDK_KEY_HERE"
```

Replace with your actual RevenueCat Public SDK Key from the dashboard.

### Step 6: Configure RevenueCat Dashboard

1. Create account at https://app.revenuecat.com
2. Create new project for "Sleep Machine"
3. Add iOS app with your Bundle ID: `com.sleepmachine.app`
4. Copy your **Public SDK Key**

### Step 7: Configure App Store Connect

1. Go to App Store Connect
2. Navigate to **My Apps** → **Sleep Machine** → **Monetization** → **Subscriptions**
3. Create subscription group (e.g., "Premium Subscription")
4. Create two subscriptions:

   **Monthly Subscription:**
   - Product ID: `com.sleepmachine.pro.monthly`
   - Duration: 1 month
   - Price: $4.99 (or your preferred price)

   **Yearly Subscription:**
   - Product ID: `com.sleepmachine.pro.yearly`
   - Duration: 1 year
   - Price: $29.99 (recommended for 50% savings)

5. Complete localization and metadata for both
6. Submit for review

### Step 8: Link Products in RevenueCat

1. In RevenueCat dashboard, go to **Products**
2. Click **+ New** to add products
3. Add both product IDs from App Store Connect
4. Go to **Entitlements**, create entitlement: `pro`
5. Go to **Offerings**, create offering: `default`
6. Add both products to the "default" offering
7. Attach the "pro" entitlement to both products

### Step 9: Update Premium Upsell View (Optional)

The current `PremiumUpsellView.swift` uses the old one-time purchase flow.
To enable subscriptions, you can:

**Option A:** Replace the entire file with the subscription version from `RevenueCatManager.swift` comments
**Option B:** Create a new `PremiumSubscriptionView.swift` and switch to it
**Option C:** Keep current one-time purchase and add subscriptions as an alternative

The new subscription UI code is in `REVENUECAT_IMPLEMENTATION.md` under section 4.

### Step 10: Update Settings View (Optional)

Similarly, `SettingsView.swift` can be enhanced to show:
- Current subscription plan (Monthly/Yearly)
- Renewal/expiration date
- "Manage Subscription" button

The enhanced code is in `REVENUECAT_IMPLEMENTATION.md` under section 5.

## Testing

### Test Without RevenueCat (Current State)

✅ App builds and runs
✅ Old StoreKit purchase flow still works
✅ Premium sounds locked/unlocked correctly

### Test With RevenueCat (After Integration)

1. **Sandbox Testing:**
   - Use sandbox test accounts from App Store Connect
   - Test monthly subscription purchase
   - Test yearly subscription purchase
   - Test subscription restoration
   - Test auto-renewal (check after 5 minutes in sandbox)

2. **Migration Testing:**
   - Install old version with StoreKit purchase
   - Update to RevenueCat version
   - Verify purchase migrates automatically
   - Check console logs for migration status

3. **UI Testing:**
   - Verify subscription packages load from RevenueCat
   - Check pricing displays correctly
   - Test "Popular" badge on yearly plan
   - Verify subscription management in Settings

## Troubleshooting

### Build Fails After Adding SDK

**Error:** "Cannot find 'Purchases' in scope"
- Clean build folder: Cmd+Shift+K
- Delete derived data
- Restart Xcode
- Verify SDK is in Package Dependencies

### No Packages Loading

**Symptom:** Empty subscription list in upsell view
- Check RevenueCat API key is correct
- Verify "default" offering exists in dashboard
- Check products are added to offering
- Check console logs for API errors

### Purchases Fail

**Error:** Various purchase errors
- Verify sandbox account is signed in
- Check product IDs match exactly
- Ensure products are "Ready to Submit" in App Store Connect
- Check RevenueCat dashboard for error details

### Migration Not Working

**Symptom:** Old purchases don't restore
- Check console logs for migration messages
- Verify StoreKit transaction is visible
- Try manual "Restore Purchases" button
- Contact RevenueCat support if persistent

## Important Security Notes

⚠️ **Never commit your RevenueCat API key to version control**

Consider using build configurations:
1. Create `.xcconfig` files for Debug/Release
2. Store API key there
3. Add `.xcconfig` to `.gitignore`
4. Reference in code: `Configuration.revenueCatAPIKey`

Or use environment variables:
1. Set in Xcode scheme
2. Access via `ProcessInfo.processInfo.environment["REVENUECAT_API_KEY"]`

## Revenue Model Summary

Based on this implementation:

**Free Tier:**
- Basic sounds (non-premium)
- 5-minute listening limit per session
- Sleep timer (basic)

**Premium Tier** (via subscription):
- All 50+ premium sounds
- Unlimited listening time
- Mix multiple sounds
- Advanced sleep timer
- iCloud sync
- Ad-free

**Pricing Strategy:**
- Monthly: $4.99/month
- Yearly: $29.99/year (save 50%)
- Makes yearly very attractive
- Good monthly recurring revenue (MRR)

## Support Resources

- **RevenueCat Docs:** https://docs.revenuecat.com/docs/ios
- **RevenueCat Quickstart:** https://docs.revenuecat.com/docs/getting-started
- **Community Forum:** https://community.revenuecat.com
- **Sample Code:** https://github.com/RevenueCat/purchases-ios/tree/main/Examples

## Questions?

Common questions answered in `REVENUECAT_IMPLEMENTATION.md`:
- How does StoreKit migration work?
- What happens to existing lifetime purchase users?
- How to handle edge cases?
- Monitoring and analytics setup

---

**Current Date:** 2025-10-09
**Status:** Ready for integration
**Next Action:** Add files to Xcode project + Add RevenueCat SDK package
**Build Status:** ✅ **SUCCEEDS** (without RevenueCat, using old StoreKit)
