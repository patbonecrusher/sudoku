import Foundation

/// Precomputed index tables for the 9 rows, 9 columns, 9 boxes, and per-cell peers.
/// All indices are flat 0..<81, row-major (`row * 9 + col`).
public enum Units {
    public static let rows: [[Int]] = (0..<9).map { r in (0..<9).map { c in r * 9 + c } }
    public static let cols: [[Int]] = (0..<9).map { c in (0..<9).map { r in r * 9 + c } }
    public static let boxes: [[Int]] = (0..<9).map { b -> [Int] in
        let br = (b / 3) * 3, bc = (b % 3) * 3
        return (0..<3).flatMap { dr in (0..<3).map { dc in (br + dr) * 9 + (bc + dc) } }
    }
    public static let all: [[Int]] = rows + cols + boxes

    public static let boxIndex: [Int] = (0..<81).map { idx in
        let r = idx / 9, c = idx % 9
        return (r / 3) * 3 + (c / 3)
    }

    public static let peers: [[Int]] = (0..<81).map { idx -> [Int] in
        let r = idx / 9, c = idx % 9, b = boxIndex[idx]
        var set = Set(rows[r])
        set.formUnion(cols[c])
        set.formUnion(boxes[b])
        set.remove(idx)
        return Array(set)
    }
}
