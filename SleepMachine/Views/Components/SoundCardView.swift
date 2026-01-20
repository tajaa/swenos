import SwiftUI

struct SoundCardView: View {
    let sound: Sound
    let isFavorite: Bool
    let isPremium: Bool
    let isPlaying: Bool
    let onTap: () -> Void
    let onFavoriteToggle: () -> Void

    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 16) {
                // Icon Container
                ZStack(alignment: .topTrailing) {
                    // Background Glow for playing state
                    if isPlaying {
                        Circle()
                            .fill(
                                LinearGradient(
                                    colors: [.blue.opacity(0.6), .purple.opacity(0.6)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .blur(radius: 20)
                            .frame(width: 70, height: 70)
                    }

                    // Main Icon Circle
                    Circle()
                        .fill(isPlaying ? AnyShapeStyle(.thinMaterial) : AnyShapeStyle(.ultraThinMaterial))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: sound.category.icon)
                                .font(.system(size: 32))
                                .symbolEffect(.bounce, value: isPlaying) // iOS 17 animation
                                .foregroundStyle(
                                    isPlaying ?
                                    LinearGradient(colors: [.blue, .purple], startPoint: .top, endPoint: .bottom) :
                                    LinearGradient(colors: [.primary.opacity(0.8), .primary.opacity(0.8)], startPoint: .top, endPoint: .bottom)
                                )
                        )
                        .shadow(color: Color.black.opacity(0.1), radius: 10, x: 0, y: 5)

                    // Premium Badge
                    if sound.isPremium && !isPremium {
                        ZStack {
                            Circle()
                                .fill(.black)
                                .frame(width: 24, height: 24)
                            Image(systemName: "crown.fill")
                                .font(.system(size: 12))
                                .foregroundColor(.yellow)
                        }
                        .offset(x: 4, y: -4)
                        .shadow(radius: 2)
                    }
                }

                // Text Content
                VStack(spacing: 4) {
                    Text(sound.name)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                        .multilineTextAlignment(.center)
                        .lineLimit(1)
                        .foregroundColor(.primary)

                    // Category label (optional, adds context)
                    Text(sound.category.rawValue.capitalized)
                        .font(.system(size: 12, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
                }

                // Action Bar
                HStack {
                    Spacer()
                    Button(action: onFavoriteToggle) {
                        Image(systemName: isFavorite ? "heart.fill" : "heart")
                            .font(.system(size: 18))
                            .foregroundStyle(isFavorite ? .red : .secondary.opacity(0.5))
                            .contentTransition(.symbolEffect(.replace))
                    }
                    Spacer()
                }
                .padding(.top, 4)
            }
            .padding(20)
            .background(
                ZStack {
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(.ultraThinMaterial)
                    
                    if isPlaying {
                        RoundedRectangle(cornerRadius: 24, style: .continuous)
                            .strokeBorder(
                                LinearGradient(
                                    colors: [.blue.opacity(0.3), .purple.opacity(0.3)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1.5
                            )
                    }
                }
            )
            .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: Color.black.opacity(0.05), radius: 10, x: 0, y: 4)
            .scaleEffect(isPlaying ? 1.02 : 1.0)
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: isPlaying)
        }
        .buttonStyle(ScaleButtonStyle())
    }
}

// Reusing the button style from ProgressiveNoiseCard
fileprivate struct ScaleButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: configuration.isPressed)
    }
}