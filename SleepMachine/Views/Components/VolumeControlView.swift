import SwiftUI

struct VolumeControlView: View {
    let title: String
    @Binding var volume: Float
    let icon: String

    var body: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Spacer()
                Text("\(Int(volume * 100))%")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }

            HStack(spacing: 12) {
                Image(systemName: "speaker.fill")
                    .font(.caption)
                    .foregroundColor(.gray)

                Slider(value: $volume, in: 0...1)
                    .tint(.blue)

                Image(systemName: "speaker.wave.3.fill")
                    .font(.caption)
                    .foregroundColor(.gray)
            }
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray6))
        )
    }
}

struct CompactVolumeControl: View {
    @Binding var volume: Float

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "speaker.fill")
                .font(.caption)
                .foregroundColor(.gray)

            Slider(value: $volume, in: 0...1)
                .tint(.blue)

            Image(systemName: "speaker.wave.3.fill")
                .font(.caption)
                .foregroundColor(.gray)

            Text("\(Int(volume * 100))%")
                .font(.caption)
                .foregroundColor(.secondary)
                .frame(width: 40)
        }
    }
}
