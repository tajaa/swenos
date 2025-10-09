# RevenueCat Setup Instructions

## Step 1: Add RevenueCat SDK

### Option A: Using Xcode (Recommended)
1. Open `SleepMachine.xcodeproj` in Xcode
2. Go to **File** → **Add Packages...**
3. In the search field, paste: `https://github.com/RevenueCat/purchases-ios-spm.git`
4. Select the latest version (4.x recommended)
5. Add the package to the **SleepMachine** target
6. Click **Add Package**

### Option B: Using Command Line
Run the following command from the project root:

```bash
xcodebuild -resolvePackageDependencies
```

Note: You may need to add the package reference to project.pbxproj manually first.

## Step 2: Configure RevenueCat

1. Create a RevenueCat account at https://app.revenuecat.com
2. Create a new project for Sleep Machine
3. Add your iOS app using the Bundle ID from the project
4. Copy your **Public SDK Key** from the RevenueCat dashboard

## Step 3: Configure App Store Connect

1. Log in to App Store Connect
2. Go to **My Apps** → **Sleep Machine** → **Monetization** → **Subscriptions**
3. Create subscription products with these suggested IDs:
   - `com.sleepmachine.pro.monthly` - Monthly subscription
   - `com.sleepmachine.pro.yearly` - Annual subscription
4. Configure pricing and localization
5. Submit for review if needed

## Step 4: Link Products in RevenueCat

1. In RevenueCat dashboard, go to **Products**
2. Add your App Store subscription product IDs
3. Create **Entitlements** (e.g., "pro" or "premium")
4. Create an **Offering** (e.g., "default") with your subscription products
5. Attach the entitlement to your products

## Step 5: Add API Key to Project

Once you have the SDK installed and configured, update the API key in `RevenueCatManager.swift`:

```swift
private let apiKey = "YOUR_REVENUECAT_PUBLIC_SDK_KEY_HERE"
```

⚠️ **Important**: Never commit your RevenueCat API key to version control. Consider using Xcode build configurations or environment variables for production builds.

## Testing

Use RevenueCat's Sandbox mode to test subscriptions without real purchases:
- Enable Sandbox testing in the RevenueCat dashboard
- Use sandbox test accounts from App Store Connect
- Verify subscription status changes in RevenueCat dashboard

## Resources

- RevenueCat iOS Documentation: https://docs.revenuecat.com/docs/ios
- RevenueCat Quickstart: https://docs.revenuecat.com/docs/getting-started
- Sample Integration: https://github.com/RevenueCat/purchases-ios/tree/main/Examples
