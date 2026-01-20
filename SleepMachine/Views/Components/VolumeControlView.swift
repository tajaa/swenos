import SwiftUI

struct VolumeControlView: View {
    let title: String
    @Binding var volume: Float
    let icon: String

    var body: some View {
        VStack(spacing: 12) {
            HStack {
                Label {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold, design: .rounded))
                } icon: {
                    Image(systemName: icon)
                }
                .foregroundColor(.primary)
                
                Spacer()
                
                Text("\(Int(volume * 100))%")
                    .font(.system(size: 14, weight: .bold, design: .rounded))
                    .foregroundColor(.secondary)
                    .monospacedDigit()
            }

            CustomVolumeSlider(value: $volume)
                .frame(height: 28)
        }
        .padding(20)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
        .shadow(color: Color.black.opacity(0.05), radius: 8, x: 0, y: 2)
    }
}

struct CompactVolumeControl: View {
    @Binding var volume: Float

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: "speaker.fill")
                .font(.caption2)
                .foregroundColor(.secondary)

            CustomVolumeSlider(value: $volume)
                .frame(height: 24)

            Image(systemName: "speaker.wave.3.fill")
                .font(.caption2)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Custom Thick Slider
struct CustomVolumeSlider: View {
    @Binding var value: Float
    
    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Background Track
                Capsule()
                    .fill(Color.secondary.opacity(0.15))
                    .frame(height: geometry.size.height)
                
                // Active Fill
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [.blue, .purple],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: max(geometry.size.height, CGFloat(value) * geometry.size.width), height: geometry.size.height)
                    .animation(.interactiveSpring(response: 0.3, dampingFraction: 0.7), value: value)
                
                // Touch/Drag Area
                // We don't render a knob, the whole bar is the touch target
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { gesture in
                        let percentage = Float(gesture.location.x / geometry.size.width)
                        self.value = min(max(percentage, 0), 1)
                    }
            )
        }
    }
}