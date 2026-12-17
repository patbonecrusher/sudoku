import SudokuCore
import SwiftUI

/// The main menu.
struct HomeScreen: View {
    let canContinue: Bool
    let continuePuzzle: () -> Void
    let startPuzzle: () -> Void

    @Environment(AppSettings.self) private var settings
    /// `-demoHelp YES` opens the how-to-play page straight away, and `-demoSheet stats` any other, for screenshots.
    @State private var sheet: Sheet? = UserDefaults.standard.bool(forKey: "demoHelp") ? .rules : Sheet(rawValue: UserDefaults.standard.string(forKey: "demoSheet") ?? "")

    private enum Sheet: String, Identifiable {
        case newPuzzle, stats, settings, rules
        var id: String { rawValue }
    }

    var body: some View {
        GeometryReader { proxy in
            // Side by side whenever the space is wider than tall and wide enough for both; otherwise stacked.
            let landscape = proxy.size.width > proxy.size.height && proxy.size.width >= 560
            let k = ChromeScale.factor(for: proxy.size)
            ZStack {
                LinearGradient(colors: settings.theme.backdrop, startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                VStack(spacing: landscape ? 10 : 22) {
                    title(size: (landscape ? 38 : 46) * k)
                    let layout = landscape ? AnyLayout(HStackLayout(alignment: .center, spacing: 32)) : AnyLayout(VStackLayout(spacing: 22))
                    layout {
                        BoardView(game: Demo.preview, selection: 30)
                            // Bigger on big screens, but never so big that it crowds the buttons.
                            .frame(maxWidth: 520, maxHeight: landscape ? proxy.size.height * 0.7 : proxy.size.height * 0.42)
                            // On a short screen the picture gives way so the buttons always fit.
                            .layoutPriority(-1)
                            .accessibilityHidden(true)
                        buttons.frame(maxWidth: 340 * k)
                    }
                }
                .padding(landscape ? 12 : 24)
                .modifier(ChromeScale(factor: k))
            }
        }
        .preferredColorScheme(.dark)
        .tint(settings.theme.accent)
        .sheet(item: $sheet) { sheet in
            switch sheet {
            case .newPuzzle: NewPuzzleSheet(start: startPuzzle)
            case .stats: StatsScreen()
            case .settings: SettingsScreen()
            case .rules: RulesScreen()
            }
        }
    }

    private func title(size: CGFloat) -> some View {
        Text("Sudoku")
            .font(.system(size: size, weight: .bold, design: .serif))
            .foregroundStyle(LinearGradient(colors: [.white, settings.theme.accent], startPoint: .top, endPoint: .bottom))
            .minimumScaleFactor(0.6)
            .lineLimit(1)
    }

    private var buttons: some View {
        VStack(spacing: 12) {
            if canContinue {
                Button("Continue Puzzle", systemImage: "play.fill", action: continuePuzzle).environment(\.isProminent, true)
            }
            Button("New Puzzle", systemImage: "plus") { sheet = .newPuzzle }.environment(\.isProminent, !canContinue)
            HStack(spacing: 12) {
                Button("Stats", systemImage: "chart.bar.fill") { sheet = .stats }
                Button("How to Play", systemImage: "book.fill") { sheet = .rules }
            }
            Button("Settings", systemImage: "gearshape.fill") { sheet = .settings }
        }
        .buttonStyle(ControlButtonStyle(accent: settings.theme.accent, wide: true))
    }
}
