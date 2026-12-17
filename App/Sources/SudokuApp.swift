import SwiftUI

@main
struct SudokuApp: App {
    @State private var settings = AppSettings()
    @State private var stats = StatsStore()

    var body: some Scene {
        WindowGroup {
            RootView()
                .environment(settings)
                .environment(stats)
        }
    }
}
