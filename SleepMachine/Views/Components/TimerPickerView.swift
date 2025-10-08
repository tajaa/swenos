import SwiftUI

struct TimerPickerView: View {
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var premiumManager: PremiumManager

    let onSelectDuration: (TimeInterval) -> Void

    var body: some View {
        NavigationView {
            List {
                Section(header: Text("Timer Duration")) {
                    ForEach(TimerSettings.presetDurations, id: \.0) { preset in
                        Button(action: {
                            onSelectDuration(preset.1)
                            dismiss()
                        }) {
                            HStack {
                                Text(preset.0)
                                    .foregroundColor(.primary)
                                Spacer()
                                Image(systemName: "checkmark")
                                    .opacity(0)
                            }
                        }
                    }
                }

                if premiumManager.isPremium {
                    Section(header: Text("Extended Timer (Premium)")) {
                        ForEach(TimerSettings.premiumDurations, id: \.0) { preset in
                            Button(action: {
                                onSelectDuration(preset.1)
                                dismiss()
                            }) {
                                HStack {
                                    Text(preset.0)
                                        .foregroundColor(.primary)
                                    Spacer()
                                    Image(systemName: "crown.fill")
                                        .font(.caption)
                                        .foregroundColor(.yellow)
                                }
                            }
                        }
                    }
                } else {
                    Section(header: Text("Extended Timer")) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "crown.fill")
                                    .foregroundColor(.yellow)
                                Text("Premium Feature")
                                    .fontWeight(.semibold)
                            }
                            Text("Unlock extended timer durations up to 12 hours with Premium")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("Sleep Timer")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Cancel") {
                        dismiss()
                    }
                }
            }
        }
    }
}
