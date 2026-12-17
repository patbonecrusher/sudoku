// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "Sudoku",
    platforms: [.macOS("15.0"), .iOS("18.0")],
    products: [
        // The solver, the puzzle maker and the game in play. Used by the app, which is built from App/project.yml.
        .library(name: "SudokuCore", targets: ["SudokuCore"]),
    ],
    targets: [
        .target(name: "SudokuCore", path: "Sources/SudokuCore"),
        .executableTarget(name: "MakeIcon", path: "Tools/MakeIcon"),
        .testTarget(name: "SudokuCoreTests", dependencies: ["SudokuCore"], path: "Tests/SudokuCoreTests"),
    ]
)
