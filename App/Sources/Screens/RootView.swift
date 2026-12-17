import SudokuCore
import SwiftUI

/// Switches between the main menu and the puzzle being solved.
struct RootView: View {
    @Environment(AppSettings.self) private var settings
    @Environment(StatsStore.self) private var stats
    @State private var sounds = SoundPlayer()
    @State private var game: GameModel?
    @State private var hasSavedGame = GameModel.hasSavedGame
    /// True while a new puzzle is being made.
    @State private var making = false

    var body: some View {
        ZStack {
            if let game {
                GameScreen(model: game, leave: leave, another: startPuzzle)
                    .id(ObjectIdentifier(game))
                    .transition(.opacity)
            } else {
                HomeScreen(canContinue: hasSavedGame, continuePuzzle: continuePuzzle, startPuzzle: startPuzzle)
                    .transition(.opacity)
            }
            if making {
                // Most puzzles take a few hundredths of a second to make; only a slow one gets to show this.
                ProgressView("Making a puzzle")
                    .padding(24)
                    .background(.regularMaterial, in: .rect(cornerRadius: 18))
                    .transition(.opacity.animation(.smooth.delay(0.4)))
            }
        }
        .modifier(DemoFrame())
        .animation(.smooth(duration: 0.35), value: game.map(ObjectIdentifier.init))
        .onChange(of: settings.soundOn, initial: true) { _, on in sounds.enabled = on }
        .task { openDemoIfAsked() }
    }

    /// Makes a puzzle of the level in the settings and opens it.
    private func startPuzzle() {
        guard !making else { return }
        game?.stop()
        GameModel.discardSavedGame()
        let level = settings.level
        making = true
        Task {
            let puzzle = await Task.detached(priority: .userInitiated) { PuzzleMaker.make(level) }.value
            stats.addStart(puzzle.level)
            making = false
            game = GameModel(game: Game(puzzle), settings: settings, stats: stats, sounds: sounds)
        }
    }

    private func continuePuzzle() {
        game = GameModel.restore(settings: settings, stats: stats, sounds: sounds)
        if game == nil { hasSavedGame = false }
    }

    private func leave() {
        game?.stop()
        game = nil
        hasSavedGame = GameModel.hasSavedGame
    }

    /// `-demo <name>` opens a prepared position, for screenshots and testing. See `Demo`.
    private func openDemoIfAsked() {
        let defaults = UserDefaults.standard
        if defaults.object(forKey: "demoLandscape") != nil {
            // YES turns the screen sideways, NO turns it back.
            let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
            scene?.requestGeometryUpdate(.iOS(interfaceOrientations: defaults.bool(forKey: "demoLandscape") ? .landscapeRight : .portrait))
        }
        guard let name = defaults.string(forKey: "demo"), let prepared = Demo.game(named: name) else { return }
        let model = GameModel(game: prepared, settings: settings, stats: stats, sounds: sounds)
        if defaults.object(forKey: "demoFrozen") == nil || defaults.bool(forKey: "demoFrozen") { model.pace = 0 }
        model.prepareForDemo(selection: defaults.object(forKey: "demoSelect") as? Int ?? Int(defaults.string(forKey: "demoSelect") ?? ""),
                             notes: defaults.bool(forKey: "demoNotes"))
        if defaults.bool(forKey: "demoHint") { model.showHint() }
        game = model
    }
}

/// `-demoFrame 466x678` draws the app in a box of that many points, scaled to fit the screen, to preview layouts for
/// screens this simulator does not have.
private struct DemoFrame: ViewModifier {
    private let size: CGSize? = {
        let parts = (UserDefaults.standard.string(forKey: "demoFrame") ?? "").split(separator: "x").compactMap { Double($0) }
        return parts.count == 2 ? CGSize(width: parts[0], height: parts[1]) : nil
    }()

    func body(content: Content) -> some View {
        if let size {
            GeometryReader { proxy in
                let scale = min(proxy.size.width / size.width, proxy.size.height / size.height, 1)
                content
                    .frame(width: size.width, height: size.height)
                    .clipped()
                    .border(.red)
                    .scaleEffect(scale)
                    .frame(width: proxy.size.width, height: proxy.size.height)
            }
        } else {
            content
        }
    }
}
