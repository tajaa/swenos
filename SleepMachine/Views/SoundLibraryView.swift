import SwiftUI

struct SoundLibraryView: View {
    @StateObject private var viewModel = SoundLibraryViewModel()
    @EnvironmentObject var audioManager: AudioManager
    @EnvironmentObject var premiumManager: PremiumManager

    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible())
    ]

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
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
                }
                .padding(.top)
            }
            .navigationTitle("Sleep Sounds")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    if !premiumManager.isPremium {
                        Button(action: {
                            viewModel.showPremiumUpsell = true
                        }) {
                            HStack(spacing: 4) {
                                Image(systemName: "crown.fill")
                                Text("Premium")
                            }
                            .font(.system(size: 14, weight: .bold, design: .rounded))
                            .foregroundColor(.yellow)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(
                                Capsule()
                                    .fill(Color.yellow.opacity(0.2))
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
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.secondary)
                .font(.body)

            TextField("Search sounds...", text: $viewModel.searchText)
                .textFieldStyle(.plain)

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
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 16)
                .fill(Material.ultraThinMaterial)
                .shadow(color: Color.black.opacity(0.08), radius: 4, x: 0, y: 1)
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
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.system(size: 13, design: .rounded))
                Text(title)
                    .font(.system(size: 15, weight: isSelected ? .semibold : .medium, design: .rounded))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .background(
                Capsule()
                    .fill(isSelected ? AnyShapeStyle(Color.blue) : AnyShapeStyle(Material.thinMaterial))
                    .shadow(color: Color.black.opacity(isSelected ? 0.15 : 0.06), radius: isSelected ? 3 : 2, x: 0, y: 1)
            )
            .foregroundColor(isSelected ? .white : .primary)
        }
    }
}
