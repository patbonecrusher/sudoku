import SudokuCore
import SwiftUI

/// The nine-by-nine board: paper, grid lines, and a cell for every digit and its notes.
struct BoardView: View {
    let game: Game
    var selection: Int?
    /// The cell a hint is pointing at.
    var hinted: Int?
    var highlightHouses = true
    var highlightSame = true
    var markMistakes = true
    /// Called with a cell when it is tapped. Without it the board is only a picture.
    var tap: ((Int) -> Void)?

    @Environment(AppSettings.self) private var settings

    var body: some View {
        GeometryReader { proxy in
            let side = min(proxy.size.width, proxy.size.height), cell = side / 9
            let theme = settings.theme
            let chosen = selection.map { game.values[$0] } ?? 0
            ZStack(alignment: .topLeading) {
                Rectangle().fill(LinearGradient(colors: theme.paper, startPoint: .top, endPoint: .bottom))
                ForEach(0..<81, id: \.self) { index in
                    let face = CellView(digit: game.values[index], notes: game.notes[index], isGiven: game.isGiven(index),
                                        isWrong: markMistakes && game.isWrong(index), shade: shade(index, chosen: chosen),
                                        isHinted: hinted == index, chosen: highlightSame ? chosen : 0, side: cell, theme: theme)
                    Group {
                        if let tap {
                            Button { tap(index) } label: { face }
                                .buttonStyle(.plain)
                                .accessibilityIdentifier("cell-\(index)")
                                .accessibilityLabel("Row \(index / 9 + 1), column \(index % 9 + 1)")
                                .accessibilityValue(spoken(index))
                                .accessibilityAddTraits(selection == index ? .isSelected : [])
                        } else {
                            face
                        }
                    }
                    .offset(x: CGFloat(index % 9) * cell, y: CGFloat(index / 9) * cell)
                }
                GridLines(color: theme.line).allowsHitTesting(false)
            }
            .frame(width: side, height: side)
            .clipShape(.rect(cornerRadius: side * 0.03))
            .overlay { RoundedRectangle(cornerRadius: side * 0.03).strokeBorder(theme.line.opacity(0.9), lineWidth: max(side * 0.007, 2)) }
            .shadow(color: .black.opacity(0.45), radius: side * 0.03, y: side * 0.012)
            .frame(width: proxy.size.width, height: proxy.size.height)
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func shade(_ index: Int, chosen: Int) -> CellView.Shade {
        guard let selection else { return .none }
        if index == selection { return .selected }
        if highlightSame && chosen != 0 && game.values[index] == chosen { return .same }
        if highlightHouses && (index / 9 == selection / 9 || index % 9 == selection % 9 || Units.boxIndex[index] == Units.boxIndex[selection]) { return .house }
        return .none
    }

    private func spoken(_ index: Int) -> String {
        let digit = game.values[index]
        if digit == 0 {
            let notes = CandidateSet.digits(in: game.notes[index])
            return notes.isEmpty ? String(localized: "empty") : String(localized: "notes \(notes.map(String.init).joined(separator: " "))")
        }
        if game.isGiven(index) { return String(localized: "\(digit), clue") }
        return markMistakes && game.isWrong(index) ? String(localized: "\(digit), wrong") : "\(digit)"
    }
}

/// One cell: its digit, or its notes in a small three-by-three.
struct CellView: View, Equatable {
    enum Shade { case none, house, same, selected }

    let digit: Int
    let notes: UInt16
    let isGiven: Bool
    let isWrong: Bool
    let shade: Shade
    let isHinted: Bool
    /// The digit in the chosen cell, picked out among the notes. 0 for none.
    let chosen: Int
    let side: CGFloat
    let theme: BoardTheme

    var body: some View {
        ZStack {
            background
            if digit != 0 {
                Text(verbatim: "\(digit)")
                    .font(.system(size: side * 0.62, weight: isGiven ? .semibold : .regular, design: .rounded))
                    .foregroundStyle(isWrong ? theme.wrong : isGiven ? theme.clue : theme.pen)
                    .transition(.scale(scale: 0.6).combined(with: .opacity))
            } else if notes != 0 {
                VStack(spacing: 0) {
                    ForEach(0..<3, id: \.self) { row in
                        HStack(spacing: 0) {
                            ForEach(1..<4, id: \.self) { column in
                                let note = row * 3 + column
                                Text(verbatim: "\(note)")
                                    .font(.system(size: side * 0.25, weight: note == chosen ? .heavy : .medium, design: .rounded))
                                    .foregroundStyle(note == chosen ? theme.pen : theme.clue.opacity(0.62))
                                    .opacity(CandidateSet.contains(notes, note) ? 1 : 0)
                                    .frame(width: side * 0.29, height: side * 0.29)
                            }
                        }
                    }
                }
            }
            if isHinted {
                RoundedRectangle(cornerRadius: side * 0.14)
                    .strokeBorder(theme.pen, lineWidth: max(side * 0.08, 2.5))
                    .padding(side * 0.04)
            }
        }
        .frame(width: side, height: side)
        .contentShape(.rect)
        .animation(.snappy(duration: 0.15), value: digit)
    }

    @ViewBuilder
    private var background: some View {
        switch shade {
        case .none: Color.clear
        case .house: theme.line.opacity(0.09)
        case .same: theme.accent.opacity(0.38)
        case .selected: theme.accent.opacity(0.78)
        }
    }
}

/// Thin lines between the cells and heavy ones between the boxes.
private struct GridLines: View {
    let color: Color

    var body: some View {
        Canvas { context, size in
            let cell = size.width / 9
            for heavy in [false, true] {
                var path = Path()
                for line in 1..<9 where (line % 3 == 0) == heavy {
                    let at = (CGFloat(line) * cell).rounded()
                    path.move(to: CGPoint(x: at, y: 0)); path.addLine(to: CGPoint(x: at, y: size.height))
                    path.move(to: CGPoint(x: 0, y: at)); path.addLine(to: CGPoint(x: size.width, y: at))
                }
                context.stroke(path, with: .color(color.opacity(heavy ? 0.9 : 0.28)), lineWidth: heavy ? max(size.width * 0.006, 1.5) : 1)
            }
        }
    }
}
