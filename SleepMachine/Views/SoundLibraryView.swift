import SwiftUI

struct SoundLibraryView: View {
    @StateObject private var viewModel = SoundLibraryViewModel()
    @EnvironmentObject var audioManager: AudioManager
    @EnvironmentObject var premiumManager: PremiumManager

    let columns = [
        GridItem(.flexible(), spacing: 16),
        GridItem(.flexible(), spacing: 16)
    ]

    var body: some View {
        NavigationView {
            ZStack {
                // Background
                LinearGradient(
                    colors: [
                        Color.blue.opacity(0.05),
                        Color.purple.opacity(0.05)
                    ],
                    startPoint: .top,
                    endPoint: .bottom
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Progressive Noise Card
                        ProgressiveNoiseCard()
                            .padding(.horizontal)

                        // Search bar
                        searchBar

                        // Category filter
                        categoryFilter

                        // Sound grid
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(viewModel.filteredSounds) { sound in
                                SoundCardView(
                                    sound: sound,
                                    isFavorite: viewModel.isFavorite(sound),
                                    isPremium: premiumManager.isPremium,
                                    isPlaying: audioManager.playbackState.activeSounds.contains(where: { $0.sound.id == sound.id }),
                                    onTap: {
                                        viewModel.playSound(sound)
                                    },
                                    onFavoriteToggle: {
                                        viewModel.toggleFavorite(sound)
                                    }
                                )
                            }
                        }
                        .padding(.horizontal)
                        .padding(.bottom, 100) // Space for MiniPlayer
                    }
                    .padding(.top)
                }
            }
            .navigationTitle("Sleep Sounds")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !premiumManager.isPremium {
                        Button(action: {
                            viewModel.showPremiumUpsell = true
                        }) {
                            HStack(spacing: 6) {
                                Image(systemName: "crown.fill")
                                Text("Premium")
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                            .padding(.horizontal, 14)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(
                                        LinearGradient(
                                            colors: [.yellow, .orange],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .shadow(color: .orange.opacity(0.4), radius: 6, x: 0, y: 3)
                            )
                        }
                    }
                }
            }
            .sheet(isPresented: $viewModel.showPremiumUpsell) {
                PremiumUpsellView()
            }
        }
    }

    private var searchBar: some View {
        HStack(spacing: 12) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
                .font(.system(size: 18, weight: .semibold))

            TextField("Search sounds...", text: $viewModel.searchText)
                .font(.system(size: 16, design: .rounded))

            if !viewModel.searchText.isEmpty {
                Button(action: {
                    viewModel.searchText = ""
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 20, style: .continuous)
                .fill(.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 5)
        )
        .padding(.horizontal)
    }

    private var categoryFilter: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                // All category
                CategoryChip(
                    title: "All",
                    icon: "square.grid.2x2",
                    isSelected: viewModel.selectedCategory == nil,
                    action: {
                        viewModel.selectedCategory = nil
                    }
                )

                // Individual categories
                ForEach(SoundCategory.allCases, id: \.self) { category in
                    CategoryChip(
                        title: category.rawValue,
                        icon: category.icon,
                        isSelected: viewModel.selectedCategory == category,
                        action: {
                            viewModel.selectedCategory = category
                        }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 8) // Space for shadows
        }
    }
}

struct CategoryChip: View {
    let title: String
    let icon: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 14))
                Text(title)
                    .font(.system(size: 15, weight: isSelected ? .bold : .medium, design: .rounded))
            }
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(
                Group {
                    if isSelected {
                        Capsule()
                            .fill(
                                LinearGradient(
                                    colors: [.blue, .indigo],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .shadow(color: .blue.opacity(0.4), radius: 8, x: 0, y: 4)
                    } else {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .shadow(color: Color.black.opacity(0.05), radius: 4, x: 0, y: 2)
                    }
                }
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

fileprivate struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}