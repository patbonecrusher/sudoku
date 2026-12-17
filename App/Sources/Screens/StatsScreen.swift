import SudokuCore
import SwiftUI

/// The player's record at each level.
struct StatsScreen: View {
    @Environment(StatsStore.self) private var stats
    @Environment(\.dismiss) private var dismiss
    @State private var confirmingReset = false

    var body: some View {
        NavigationStack {
            List {
                if stats.isEmpty {
                    ContentUnavailableView("No puzzles yet", systemImage: "chart.bar", description: Text("Your times at each level will appear here."))
                } else {
                    ForEach(Level.allCases) { level in
                        let record = stats.record(for: level)
                        if record.started > 0 {
                            Section(level.localizedName) {
                                LabeledContent("Solved", value: String(localized: "\(record.solved) of \(record.started) started"))
                                if record.solved > 0, let best = record.bestTime {
                                    LabeledContent("Best time", value: best.clock).accessibilityIdentifier("stats-best")
                                    LabeledContent("Average time", value: record.averageTime.clock)
                                    LabeledContent("Without a mistake or a hint", value: "\(record.flawless)")
                                    LabeledContent("Mistakes a puzzle", value: average(record.mistakes, record.solved))
                                    LabeledContent("Hints a puzzle", value: average(record.hints, record.solved))
                                }
                            }
                        }
                    }
                    Section { Button("Reset Statistics", role: .destructive) { confirmingReset = true } }
                }
            }
            .navigationTitle("Statistics")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } } }
            .confirmationDialog("Erase all statistics?", isPresented: $confirmingReset, titleVisibility: .visible) {
                Button("Reset Statistics", role: .destructive, action: stats.reset)
            }
        }
        .preferredColorScheme(.dark)
    }

    private func average(_ total: Int, _ count: Int) -> String {
        (Double(total) / Double(max(count, 1))).formatted(.number.precision(.fractionLength(1)))
    }
}
