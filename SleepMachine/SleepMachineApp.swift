import SwiftUI

@main
struct SleepMachineApp: App {
    @StateObject private var audioManager = AudioManager.shared
    @StateObject private var premiumManager = PremiumManager.shared
    @StateObject private var storeKitManager = StoreKitManager.shared
    @StateObject private var iCloudSyncManager = iCloudSyncManager.shared

    init() {
        // Configure audio session for background playback
        AudioManager.shared.configureAudioSession()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(audioManager)
                .environmentObject(premiumManager)
                .environmentObject(storeKitManager)
                .environmentObject(iCloudSyncManager)
                .task {
                    // Initialize managers on app launch
                    await premiumManager.checkPremiumStatus()
                    await storeKitManager.loadProducts()
                    iCloudSyncManager.startObserving()
                }
        }
    }
}

struct ContentView: View {
    var body: some View {
        TabView {
            SoundLibraryView()
                .tabItem {
                    Label("Library", systemImage: "music.note.list")
                }

            PlayerView()
                .tabItem {
                    Label("Player", systemImage: "play.circle.fill")
                }

            SettingsView()
                .tabItem {
                    Label("Settings", systemImage: "gear")
                }
        }
    }
}
