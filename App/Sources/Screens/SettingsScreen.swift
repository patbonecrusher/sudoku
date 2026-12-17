import SudokuCore
import SwiftUI

struct SettingsScreen: View {
    @Environment(AppSettings.self) private var settings
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        @Bindable var settings = settings
        NavigationStack {
            Form {
                Section("Board") {
                    ScrollView(.horizontal) {
                        HStack(spacing: 12) {
                            ForEach(BoardTheme.all) { theme in
                                Button { settings.themeID = theme.id } label: { ThemeSwatch(theme: theme, selected: theme.id == settings.themeID) }
                                    .buttonStyle(.plain)
                                    .accessibilityLabel("\(theme.localizedName) board")
                                    .accessibilityAddTraits(theme.id == settings.themeID ? .isSelected : [])
                            }
                        }
                        .padding(.vertical, 4)
                    }
                    .scrollIndicators(.hidden)
                }
                Section {
                    Toggle("Mark mistakes", isOn: $settings.markMistakes)
                    Toggle("Shade the row, column and box", isOn: $settings.highlightHouses)
                    Toggle("Pick out matching digits", isOn: $settings.highlightSame)
                    Toggle("Tidy notes as digits go in", isOn: $settings.tidyNotes)
                    Toggle("Show the clock", isOn: $settings.showClock)
                } header: {
                    Text("Playing")
                } footer: {
                    Text("Tidying rubs a digit out of the notes in its row, column and box when you enter it.")
                }
                Section("Feedback") {
                    Toggle("Sound", isOn: $settings.soundOn)
                    Toggle("Haptics", isOn: $settings.hapticsOn)
                }
                Section("About") {
                    LabeledContent("Version", value: Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "")
                }
            }
            .navigationTitle("Settings")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
        }
        .preferredColorScheme(.dark)
    }
}

/// A small picture of a theme: one box of its board, with a clue, a digit in pen and the chosen cell.
private struct ThemeSwatch: View {
    let theme: BoardTheme
    let selected: Bool

    private static let digits = [5, 0, 7, 0, 3, 0, 8, 0, 1]

    var body: some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 10).fill(LinearGradient(colors: theme.backdrop, startPoint: .top, endPoint: .bottom))
                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(0..<3, id: \.self) { column in
                                let index = row * 3 + column
                                Text(verbatim: Self.digits[index] == 0 ? " " : "\(Self.digits[index])")
                                    .font(.system(size: 12, weight: index == 4 ? .regular : .semibold, design: .rounded))
                                    .foregroundStyle(index == 4 ? theme.pen : theme.clue)
                                    .frame(width: 18, height: 18)
                                    .background(index == 4 ? theme.accent.opacity(0.78) : .clear)
                                    .border(theme.line.opacity(0.28), width: 0.5)
                            }
                        }
                    }
                }
                .background(LinearGradient(colors: theme.paper, startPoint: .top, endPoint: .bottom))
                .clipShape(.rect(cornerRadius: 4))
                .overlay { RoundedRectangle(cornerRadius: 4).strokeBorder(theme.line.opacity(0.9), lineWidth: 1) }
            }
            .frame(width: 92, height: 72)
            .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(selected ? theme.accent : .clear, lineWidth: 3) }
            Text(theme.localizedName).font(.caption).foregroundStyle(selected ? .primary : .secondary)
        }
    }
}
