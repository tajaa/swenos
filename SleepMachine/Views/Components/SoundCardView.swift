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
            VStack(spacing: 12) {
                // Icon and premium badge
                ZStack(alignment: .topTrailing) {
                    Circle()
                        .fill(isPlaying ? AnyShapeStyle(Color.blue.opacity(0.15)) : AnyShapeStyle(Material.ultraThinMaterial))
                        .frame(width: 80, height: 80)
                        .overlay(
                            Image(systemName: sound.category.icon)
                                .font(.system(size: 32))
                                .foregroundColor(isPlaying ? .blue : .primary)
                        )

                    if sound.isPremium && !isPremium {
                        Image(systemName: "crown.fill")
                            .font(.system(size: 14))
                            .foregroundColor(.yellow)
                            .padding(4)
                            .background(Circle().fill(Color.black.opacity(0.7)))
                            .offset(x: 5, y: -5)
                    }
                }

                // Sound name
                Text(sound.name)
                    .font(.system(size: 15, weight: .semibold, design: .rounded))
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
                    .foregroundColor(.primary)

                // Favorite button
                Button(action: onFavoriteToggle) {
                    Image(systemName: isFavorite ? "heart.fill" : "heart")
                        .font(.system(size: 16))
                        .foregroundColor(isFavorite ? .red : .gray)
                }
                .buttonStyle(.plain)
            }
            .padding(18)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 18)
                    .fill(Material.regularMaterial)
                    .shadow(color: Color.black.opacity(0.12), radius: 6, x: 0, y: 2)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18)
                    .stroke(isPlaying ? Color.blue : Color.clear, lineWidth: 2.5)
            )
        }
        .buttonStyle(.plain)
    }
}
