# Build Scripts Guide

Quick command-line build scripts for rapid development without opening Xcode.

## Scripts

### `./quick-build.sh`
Fast incremental build and hot-reload to simulator.

**Features:**
- ✅ Incremental builds (only compiles changed files)
- ✅ Auto-boots iPhone 16 simulator if not running
- ✅ Hot-reload preserves app data between rebuilds
- ✅ Console output for debugging
- ✅ Clear status messages

**Usage:**
```bash
./quick-build.sh
```

### `./quick-clean.sh`
Perform a clean build when needed (fixes weird build issues).

**Usage:**
```bash
./quick-clean.sh
./quick-build.sh
```

## Prerequisites

1. **Create Xcode Project First**
   - Open Xcode
   - Create new iOS App project
   - Name: `SleepMachine`
   - Save at root of this directory
   - Add all Swift files from `SleepMachine/` folder
   - Configure capabilities (In-App Purchase, iCloud)

2. **Verify Bundle ID**
   - Default in script: `com.sleepmachine.app`
   - If you use a different bundle ID, edit `quick-build.sh` line 7

3. **iPhone 16 Simulator**
   - Scripts default to iPhone 16
   - To use different device, edit the device selection in scripts

## Typical Workflow

```bash
# First time: create Xcode project and add files (see SETUP_GUIDE.md)

# Day-to-day development:
# 1. Make code changes in your editor
# 2. Run quick build
./quick-build.sh

# If you get weird build errors:
./quick-clean.sh
./quick-build.sh
```

## Configuration

Edit variables at top of `quick-build.sh`:

```bash
PROJECT_PATH="SleepMachine.xcodeproj"  # Your .xcodeproj path
SCHEME="SleepMachine"                   # Your scheme name
BUNDLE_ID="com.sleepmachine.app"       # Your bundle identifier
BUILD_DIR="build"                       # Build output directory
```

## What Gets Preserved

Between rebuilds, these persist in the simulator:
- ✅ Premium unlock status (if purchased in sandbox)
- ✅ User preferences and favorites
- ✅ Volume settings
- ✅ Timer preferences
- ✅ iCloud sync data

This means you don't have to reconfigure the app after every rebuild!

## Troubleshooting

### "Build failed"
- Make sure Xcode project exists at `SleepMachine.xcodeproj`
- Verify scheme name matches in Xcode
- Try running `./quick-clean.sh` first

### "No iPhone 16 simulator found"
- Open Xcode → Window → Devices and Simulators
- Add an iPhone 16 simulator
- Or edit script to use different device (e.g., "iPhone 15")

### App doesn't launch
- Check console output for errors
- Verify bundle ID matches in Xcode project settings
- Ensure all capabilities are configured

### StoreKit not working
- In Xcode: Product → Scheme → Edit Scheme → Run → Options
- Select StoreKit Configuration: `Configuration.storekit`
- This setting persists, only needed once

## Speed Comparison

| Method | First Build | Incremental | Hot Reload |
|--------|-------------|-------------|------------|
| Xcode UI | ~30s | ~15s | ✅ Yes |
| quick-build.sh | ~25s | **~5s** | ✅ Yes |

The quick-build script is significantly faster for incremental builds!

## Console Output

The script launches with `--console` flag, showing:
- Print statements
- Error messages
- StoreKit transaction logs
- Audio session events

Perfect for debugging without Xcode console.

## Tips

- **Keep Simulator Open**: Subsequent builds are faster
- **Edit in Any Editor**: VSCode, Vim, whatever you prefer
- **Watch Mode**: Use `fswatch` or similar to auto-rebuild on file changes
- **Multiple Simulators**: Script uses first booted simulator

## Auto-rebuild on Save (Optional)

Install `fswatch` and create a watch script:

```bash
# Install fswatch
brew install fswatch

# Watch for changes and auto-rebuild
fswatch -o SleepMachine/**/*.swift | xargs -n1 -I{} ./quick-build.sh
```

Now every time you save a .swift file, it automatically rebuilds!
