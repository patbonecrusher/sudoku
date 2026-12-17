import SudokuCore
import SwiftUI

/// Choosing how hard the next puzzle is.
struct NewPuzzleSheet: View {
    let start: () -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                Section {
                    Picker("Level", selection: $settings.level) {
                        ForEach(Level.allCases) { level in
                            VStack(alignment: .leading, spacing: 2) {
                                Text(level.localizedName)
                                Text(level.localizedBlurb).font(.caption).foregroundStyle(.secondary)
                            }
                            .tag(level)
                        }
                    }
                    .pickerStyle(.inline)
                    .labelsHidden()
                } header: {
                    Text("Level")
                } footer: {
                    Text("Every puzzle is made on the spot, has exactly one solution and can be solved without guessing. Its level is the hardest technique it takes, not how few clues it has.")
                }
                Section {
                    Toggle("Mark mistakes", isOn: $settings.markMistakes)
                } footer: {
                    Text("A wrong digit turns red as soon as you enter it. Turn this off to find your own mistakes.")
                }
            }
            .navigationTitle("New Puzzle")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("Cancel") { dismiss() } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Play") {
                        dismiss()
                        start()
                    }
                    .bold()
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}
