import SudokuCore
import SwiftUI

/// The nine digit keys, each with how many of that digit are still to be placed. One row of nine, or three of three.
struct DigitPad: View {
    let model: GameModel
    var columns = 9

    @Environment(AppSettings.self) private var settings
    @Environment(\.chromeScale) private var k

    var body: some View {
        Grid(horizontalSpacing: columns == 9 ? 5 : 8, verticalSpacing: 8) {
            ForEach(0..<(9 / columns), id: \.self) { row in
                GridRow {
                    ForEach(1...columns, id: \.self) { column in key(row * columns + column) }
                }
            }
        }
    }

    private func key(_ digit: Int) -> some View {
        let left = model.game.remaining(digit)
        let usable = left > 0 && model.selection != nil
        return Button { model.enter(digit) } label: {
            VStack(spacing: -2) {
                Text(verbatim: "\(digit)")
                    .font(.system(size: (columns == 9 ? 27 : 30) * k, weight: .semibold, design: .rounded))
                    .foregroundStyle(model.notesMode ? settings.theme.accent : .white)
                Text(verbatim: left > 0 ? "\(left)" : " ")
                    .font(.system(size: 11 * k, weight: .medium, design: .rounded).monospacedDigit())
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.white.opacity(0.12), in: .rect(cornerRadius: 10))
            .overlay { RoundedRectangle(cornerRadius: 10).strokeBorder(settings.theme.accent.opacity(digit == model.chosenDigit ? 0.9 : 0), lineWidth: 1.5) }
            .contentShape(.rect)
        }
        .buttonStyle(PressStyle())
        .disabled(!usable)
        .opacity(left == 0 ? 0.25 : 1)
        .accessibilityIdentifier("digit-\(digit)")
        .accessibilityLabel(Text(verbatim: "\(digit)"))
        .accessibilityValue(left == 0 ? String(localized: "all placed") : String(localized: "\(left) left"))
    }
}

/// Undo, erase and the notes switch.
struct ToolRow: View {
    let model: GameModel

    @Environment(AppSettings.self) private var settings
    @Environment(\.chromeScale) private var k

    var body: some View {
        HStack(spacing: 8) {
            tool(String(localized: "Undo"), "arrow.uturn.backward", action: model.undo).disabled(!model.canUndo).accessibilityIdentifier("undo")
            tool(String(localized: "Erase"), "eraser", action: model.erase).disabled(!model.canErase).accessibilityIdentifier("erase")
            tool(String(localized: "Notes"), model.notesMode ? "pencil.circle.fill" : "pencil", on: model.notesMode) { model.notesMode.toggle() }
                .accessibilityIdentifier("notes")
                .accessibilityValue(model.notesMode ? String(localized: "on") : String(localized: "off"))
        }
    }

    private func tool(_ title: String, _ symbol: String, on: Bool = false, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: symbol)
                Text(title).lineLimit(1).minimumScaleFactor(0.7)
            }
            .font(.subheadline.weight(.semibold))
            .frame(maxWidth: .infinity, minHeight: 42 * k)
            .background(on ? AnyShapeStyle(settings.theme.accent) : AnyShapeStyle(.white.opacity(0.12)), in: .capsule)
            .foregroundStyle(on ? .black : .white)
            .contentShape(.capsule)
        }
        .buttonStyle(PressStyle())
    }
}

/// Dims a key while it is held down, and when it cannot be used.
struct PressStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View { Face(configuration: configuration) }

    private struct Face: View {
        let configuration: Configuration
        @Environment(\.isEnabled) private var enabled

        var body: some View {
            configuration.label.opacity(enabled ? (configuration.isPressed ? 0.6 : 1) : 0.4)
        }
    }
}
