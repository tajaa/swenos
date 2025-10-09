import SwiftUI

@main
struct SleepMachineApp: App {
    @StateObject private var audioManager = AudioManager.shared
    @StateObject private var premiumManager = PremiumManager.shared
    @StateObject private var storeKitManager = StoreKitManager.shared
    @StateObject private var cloudSyncManager = iCloudSyncManager.shared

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
                .environmentObject(cloudSyncManager)
                .task {
                    // Initialize managers on app launch
                    await premiumManager.checkPremiumStatus()
                    await storeKitManager.loadProducts()
                    cloudSyncManager.startObserving()
                }
        }
    }
}

struct ContentView: View {
    @EnvironmentObject var audioManager: AudioManager
    @State private var selectedTab = 0

    private var hasActiveSounds: Bool {
        !audioManager.playbackState.activeSounds.isEmpty
    }

    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $selectedTab) {
                SoundLibraryView()
                    .tabItem {
                        Label("Library", systemImage: "music.note.list")
                    }
                    .tag(0)

                PlayerView()
                    .tabItem {
                        Label("Player", systemImage: "play.circle.fill")
                    }
                    .tag(1)

                SettingsView()
                    .tabItem {
                        Label("Settings", systemImage: "gear")
                    }
                    .tag(2)
            }

            // Mini-player appears above tab bar when sounds are playing
            if hasActiveSounds {
                MiniPlayerView(selectedTab: $selectedTab)
                    .transition(AnyTransition.move(edge: .bottom))
            }
        }
        .animation(Animation.spring(response: 0.3), value: hasActiveSounds)
    }
}
