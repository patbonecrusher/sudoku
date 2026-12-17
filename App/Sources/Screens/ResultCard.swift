import SudokuCore
import SwiftUI

/// A solved puzzle: how long it took, and how cleanly.
struct ResultCard: View {
    let model: GameModel
    let leave: () -> Void
    let another: () -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var flawless: Bool { model.game.mistakes == 0 && model.game.hints == 0 }

    private var detail: String {
        var text = String(localized: "\(model.level.localizedName) puzzle, in \(model.game.elapsed.clock).")
        if model.wasBest { text += " " + String(localized: "Your best time at this level.") }
        return text
    }

    var body: some View {
        let theme = settings.theme
        ZStack {
            Color.black.opacity(0.45).ignoresSafeArea()
            if !reduceMotion { ConfettiView(colors: [theme.accent, theme.pen, theme.paper[0], .white]) }
            VStack(spacing: 14) {
                Image(systemName: flawless ? "trophy.fill" : "checkmark.seal.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(theme.accent)
                    .accessibilityHidden(true)
                Text("Solved!").font(.title2.weight(.bold)).accessibilityIdentifier("result-title")
                Text(detail).font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center).accessibilityIdentifier("result-detail")
                HStack(spacing: 22) {
                    figure(String(localized: "Mistakes"), model.game.mistakes)
                    figure(String(localized: "Hints"), model.game.hints)
                }
                if flawless { Text("Not one mistake, and no hints.").font(.caption).foregroundStyle(.secondary) }
                HStack(spacing: 10) {
                    Button("Menu", action: leave).accessibilityIdentifier("result-menu")
                    Button("New Puzzle", action: another).environment(\.isProminent, true)
                }
                .buttonStyle(ControlButtonStyle(accent: theme.accent))
                .padding(.top, 4)
            }
            .padding(22)
            .frame(maxWidth: 330)
            .background(.regularMaterial, in: .rect(cornerRadius: 24))
            .shadow(color: .black.opacity(0.5), radius: 24, y: 10)
            .padding()
        }
    }

    private func figure(_ name: String, _ value: Int) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: "\(value)").font(.system(size: 40, weight: .bold, design: .rounded).monospacedDigit())
            Text(name).font(.caption).foregroundStyle(.secondary)
        }
        .accessibilityElement(children: .combine)
    }
}
