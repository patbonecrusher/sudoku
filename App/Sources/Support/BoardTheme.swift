import SwiftUI

/// The colours of the screen, the paper the puzzle is printed on, and the ink.
struct BoardTheme: Identifiable, Equatable {
    let id: String
    let name: String
    /// The screen behind everything, top to bottom.
    let backdrop: [Color]
    /// The board, top to bottom.
    let paper: [Color]
    /// The grid lines.
    let line: Color
    /// The digits the puzzle came with.
    let clue: Color
    /// The digits and notes the player writes.
    let pen: Color
    /// A digit that is wrong.
    let wrong: Color
    let accent: Color

    static let all: [BoardTheme] = [
        BoardTheme(id: "classic", name: "Classic",
                   backdrop: [Color(hex: 0x1D2A24), Color(hex: 0x0E1512)],
                   paper: [Color(hex: 0xFCF8EE), Color(hex: 0xF1E9D7)],
                   line: Color(hex: 0x2B2A26), clue: Color(hex: 0x1B1B19), pen: Color(hex: 0x1D5FBE), wrong: Color(hex: 0xC8281E),
                   accent: Color(hex: 0xE2B45C)),
        BoardTheme(id: "midnight", name: "Midnight",
                   backdrop: [Color(hex: 0x141A2B), Color(hex: 0x080A12)],
                   paper: [Color(hex: 0x2A3557), Color(hex: 0x1E2745)],
                   line: Color(hex: 0xB4C0E2), clue: Color(hex: 0xF4F6FC), pen: Color(hex: 0x8CC4FF), wrong: Color(hex: 0xFF8172),
                   accent: Color(hex: 0xE8C16E)),
        BoardTheme(id: "burgundy", name: "Burgundy",
                   backdrop: [Color(hex: 0x3A2A20), Color(hex: 0x1A120D)],
                   paper: [Color(hex: 0xF8EEE0), Color(hex: 0xEDDCC6)],
                   line: Color(hex: 0x4A2420), clue: Color(hex: 0x3A1A16), pen: Color(hex: 0x1F6F5C), wrong: Color(hex: 0xC8281E),
                   accent: Color(hex: 0xF0B36A)),
        BoardTheme(id: "slate", name: "Slate",
                   backdrop: [Color(hex: 0x26282C), Color(hex: 0x101113)],
                   paper: [Color(hex: 0x3C3F46), Color(hex: 0x2F3137)],
                   line: Color(hex: 0xC2C6CE), clue: Color(hex: 0xF4F4F4), pen: Color(hex: 0x7BDCEC), wrong: Color(hex: 0xFF7B6B),
                   accent: Color(hex: 0xF08A4B)),
    ]
}

extension Color {
    init(hex: UInt32) {
        self.init(.sRGB, red: Double(hex >> 16 & 0xFF) / 255, green: Double(hex >> 8 & 0xFF) / 255, blue: Double(hex & 0xFF) / 255)
    }
}
