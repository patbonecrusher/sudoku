import SudokuCore
import SwiftUI

/// The puzzle being solved: the board, the digit keys, the count of how it is going and the controls. Lays itself out
/// for portrait or landscape.
struct GameScreen: View {
    let model: GameModel
    let leave: () -> Void
    /// Starts another puzzle of the level in the settings.
    let another: () -> Void

    @Environment(AppSettings.self) private var settings
    @Environment(\.scenePhase) private var scenePhase
    @FocusState private var keyboardFocus: Bool
    @State private var confirmingRestart = false
    @State private var showingSettings = false
    @State private var help: Help?
    /// A first puzzle, with the clock held back until the how-to-play page has been put away.
    @State private var introducing = false

    /// Why the how-to-play page is up.
    private enum Help: String, Identifiable {
        /// Unasked, before a first puzzle.
        case introduction
        case asked
        var id: String { rawValue }
    }

    var body: some View {
        GeometryReader { proxy in
            let k = ChromeScale.factor(for: proxy.size)
            ZStack {
                LinearGradient(colors: settings.theme.backdrop, startPoint: .top, endPoint: .bottom).ignoresSafeArea()
                Group {
                    if let halves = proxy.foldHalves() {
                        foldedLayout(boardArea: halves.main, panelArea: halves.side)
                    } else if proxy.size.width > proxy.size.height * 1.2 && proxy.size.width >= 600 {
                        // Beside the board when the screen is clearly wider than tall; otherwise above and below it.
                        besideLayout(proxy.size)
                    } else {
                        stackedLayout
                    }
                }
                if model.showingResult {
                    ResultCard(model: model, leave: leave, another: another).transition(.opacity).zIndex(7)
                }
            }
            .modifier(ChromeScale(factor: k))
        }
        .preferredColorScheme(.dark)
        .tint(settings.theme.accent)
        // A keyboard, where there is one: digits, arrows, delete, N for notes, U to undo and H for a hint.
        .focusable()
        .focused($keyboardFocus)
        .focusEffectDisabled()
        .onKeyPress(phases: .down, action: key)
        .sensoryFeedback(.impact(weight: .light), trigger: model.placeCount) { _, _ in settings.hapticsOn }
        .sensoryFeedback(.selection, trigger: model.noteCount) { _, _ in settings.hapticsOn }
        .sensoryFeedback(.error, trigger: model.wrongCount) { _, _ in settings.hapticsOn }
        .sensoryFeedback(trigger: model.showingResult) { _, shown in shown && settings.hapticsOn ? .success : nil }
        .onChange(of: scenePhase) { _, phase in if phase != .active { model.stop() } else if !introducing { model.resume() } }
        .onAppear {
            keyboardFocus = true
            // Before a first puzzle, offer the rules and hold the clock until they are put away. Not in a demo.
            if !settings.seenHowToPlay && UserDefaults.standard.string(forKey: "demo") == nil {
                settings.seenHowToPlay = true
                introducing = true
                // The new-puzzle sheet is still on its way out, and a sheet cannot go up until it has gone.
                Task {
                    try? await Task.sleep(for: .seconds(0.7))
                    help = .introduction
                }
            } else {
                model.resume()
            }
        }
        .onDisappear { model.stop() }
        .sheet(isPresented: $showingSettings) { SettingsScreen() }
        .sheet(item: $help, onDismiss: { introducing = false; model.resume() }) { RulesScreen(firstTime: $0 == .introduction) }
    }

    private func key(_ press: KeyPress) -> KeyPress.Result {
        switch press.key {
        case .upArrow: model.move(dx: 0, dy: -1)
        case .downArrow: model.move(dx: 0, dy: 1)
        case .leftArrow: model.move(dx: -1, dy: 0)
        case .rightArrow: model.move(dx: 1, dy: 0)
        case .delete, .deleteForward, .space, "0": model.erase()
        case "n": model.notesMode.toggle()
        case "u": model.undo()
        case "h": model.showHint()
        default:
            guard let digit = Int(press.characters), (1...9).contains(digit) else { return .ignored }
            model.enter(digit)
        }
        return .handled
    }

    // MARK: Layouts

    private var board: some View {
        BoardView(game: model.game, selection: model.selection, hinted: model.hint?.cell, highlightHouses: settings.highlightHouses,
                  highlightSame: settings.highlightSame, markMistakes: settings.markMistakes, tap: model.select)
    }

    private var stackedLayout: some View {
        VStack(spacing: 8) {
            header
            StatusStrip(model: model)
            // The board takes all the width there is; what is left over is shared above and below the keys.
            board.layoutPriority(1)
            Spacer(minLength: 0)
            prompt
            ToolRow(model: model)
            DigitPad(model: model).frame(minHeight: 50, maxHeight: 92)
            Spacer(minLength: 0)
        }
        .frame(maxWidth: 900)
        .padding(.horizontal, 8)
        // The outside of a folded iPhone has no status bar above the app, so the title needs a margin of its own.
        .padding(.top, 6)
        .padding(.bottom, 2)
    }

    private func besideLayout(_ size: CGSize) -> some View {
        HStack(spacing: 14) {
            board
            panel(columns: 3).frame(maxWidth: 440)
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 8)
    }

    /// Half open on a folding iPhone: the board on the half that stands up like a screen, and everything that is
    /// touched often on the half that lies flat under the hand.
    private func foldedLayout(boardArea: CGRect, panelArea: CGRect) -> some View {
        ZStack(alignment: .topLeading) {
            board
                .padding(8)
                .frame(width: boardArea.width, height: boardArea.height)
                .offset(x: boardArea.minX, y: boardArea.minY)
            // One row of keys on a wide half, three rows on a tall one.
            panel(columns: panelArea.width > panelArea.height * 1.25 ? 9 : 3)
                .frame(maxWidth: 520)
                .padding(8)
                .frame(width: panelArea.width, height: panelArea.height)
                .offset(x: panelArea.minX, y: panelArea.minY)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
    }

    /// Everything but the board, in a column.
    private func panel(columns: Int) -> some View {
        VStack(spacing: 8) {
            header
            StatusStrip(model: model)
            prompt
            ToolRow(model: model)
            DigitPad(model: model, columns: columns).frame(minHeight: columns == 9 ? 46 : 120, maxHeight: columns == 9 ? 92 : 330)
            Spacer(minLength: 0)
        }
    }

    // MARK: Pieces

    private var header: some View {
        HStack(alignment: .center) {
            menu
            Spacer()
            VStack(spacing: 1) {
                Text(model.level.localizedName).font(.subheadline.weight(.semibold)).lineLimit(1)
                if settings.showClock {
                    Text(verbatim: model.elapsed.clock)
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                        .contentTransition(.numericText())
                        .accessibilityLabel(model.elapsed.spokenClock)
                }
            }
            .accessibilityElement(children: .combine)
            .accessibilityIdentifier("title")
            Spacer()
            hintButton
        }
    }

    private var menu: some View {
        Menu {
            Button("Fill In Notes", systemImage: "square.grid.3x3", action: model.fillNotes)
            Button("Start Again", systemImage: "arrow.counterclockwise") { confirmingRestart = true }.disabled(!model.canUndo)
            Button("How to Play", systemImage: "book") { help = .asked }
            Button("Settings", systemImage: "gearshape") { showingSettings = true }
            Divider()
            Button("Main Menu", systemImage: "house", action: leave)
        } label: {
            Image(systemName: "line.3.horizontal.circle.fill")
                .font(.title)
                .symbolRenderingMode(.hierarchical)
                .frame(minWidth: 44, minHeight: 44)
        }
        .accessibilityLabel("Menu")
        // On the menu button, so that on an iPad the question appears beside it rather than mid-screen.
        .confirmationDialog("Rub out everything you have entered?", isPresented: $confirmingRestart, titleVisibility: .visible) {
            Button("Start Again", role: .destructive, action: model.restart)
        }
    }

    private var hintButton: some View {
        Button(action: model.showHint) {
            Image(systemName: "lightbulb.circle.fill")
                .font(.title)
                .symbolRenderingMode(.hierarchical)
                .frame(minWidth: 44, minHeight: 44)
        }
        .disabled(!model.canHint)
        .opacity(model.canHint ? 1 : 0.35)
        .accessibilityLabel("Hint")
    }

    /// A line under the board: the hint that was asked for, a message, or what to do next.
    private var prompt: some View {
        Group {
            if let hint = model.hint {
                Label(hint.localizedText, systemImage: "lightbulb.fill")
                    .foregroundStyle(settings.theme.accent)
                    .accessibilityIdentifier("hint")
            } else if let message = model.message {
                Text(message).foregroundStyle(.white)
            } else if model.selection == nil && !model.showingResult {
                Label("Tap a cell, then a digit", systemImage: "hand.tap")
            } else if model.notesMode {
                Label("Notes are on: digits are penciled in", systemImage: "pencil")
            } else {
                Text(verbatim: " ")
            }
        }
        .font(.subheadline)
        .foregroundStyle(.secondary)
        .multilineTextAlignment(.center)
        .lineLimit(2)
        .minimumScaleFactor(0.8)
        .frame(maxWidth: .infinity, minHeight: 40)
        .animation(.smooth(duration: 0.2), value: model.hint)
    }
}

/// How the puzzle is going: mistakes made, hints taken and cells still to fill.
struct StatusStrip: View {
    let model: GameModel

    @Environment(AppSettings.self) private var settings

    var body: some View {
        HStack(spacing: 0) {
            // Counting mistakes would give them away to someone who has asked not to be told.
            if settings.markMistakes { figure(String(localized: "Mistakes"), model.game.mistakes, "mistakes") }
            figure(String(localized: "Hints"), model.game.hints, "hints")
            figure(String(localized: "To go"), model.game.emptyCells, "to-go")
        }
        .padding(.vertical, 6)
        .background(.white.opacity(0.06), in: .rect(cornerRadius: 14))
    }

    private func figure(_ name: String, _ value: Int, _ identifier: String) -> some View {
        VStack(spacing: 0) {
            Text(verbatim: "\(value)")
                .font(.title3.weight(.bold).monospacedDigit())
                .contentTransition(.numericText())
                .animation(.smooth, value: value)
            Text(name).font(.caption2).foregroundStyle(.secondary).lineLimit(1)
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(name)
        .accessibilityValue(Text(verbatim: "\(value)"))
        .accessibilityIdentifier(identifier)
    }
}

extension EnvironmentValues {
    /// Marks the button for the main action, which `ControlButtonStyle` fills with the accent colour.
    @Entry var isProminent = false
}

/// The capsule buttons of the menus and cards. The main action is filled with the theme's accent colour.
struct ControlButtonStyle: ButtonStyle {
    let accent: Color
    /// Fill the available width, as the menu buttons do.
    var wide = false

    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration, accent: accent, wide: wide) }

    private struct Face: View {
        let configuration: Configuration
        let accent: Color
        let wide: Bool
        @Environment(\.isProminent) private var prominent
        @Environment(\.isEnabled) private var enabled
        @Environment(\.chromeScale) private var k

        var body: some View {
            configuration.label
                .font(.headline)
                .lineLimit(1)
                .minimumScaleFactor(0.8)
                .padding(.horizontal, 18)
                .frame(minWidth: 108, maxWidth: wide ? .infinity : nil, minHeight: (wide ? 52 : 46) * k)
                .background(prominent ? AnyShapeStyle(accent) : AnyShapeStyle(.white.opacity(0.14)), in: .capsule)
                .foregroundStyle(prominent ? .black : .white)
                .opacity(enabled ? (configuration.isPressed ? 0.7 : 1) : 0.35)
                .contentShape(.capsule)
        }
    }
}
