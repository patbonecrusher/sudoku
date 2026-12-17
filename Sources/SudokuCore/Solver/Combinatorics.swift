import Foundation

/// All k-element combinations of `array`, order-preserving.
func combinations<T>(_ array: [T], _ k: Int) -> [[T]] {
    guard k > 0, k <= array.count else { return k == 0 ? [[]] : [] }
    if k == array.count { return [array] }
    var result: [[T]] = []
    func recurse(_ start: Int, _ chosen: [T]) {
        if chosen.count == k {
            result.append(chosen)
            return
        }
        guard start < array.count else { return }
        var remaining = array.count - start
        let needed = k - chosen.count
        var i = start
        while remaining >= needed {
            recurse(i + 1, chosen + [array[i]])
            i += 1
            remaining -= 1
        }
    }
    recurse(0, [])
    return result
}

/// Human-readable "R#C#" label for a flat 0..<81 index.
func describe(_ index: Int) -> String { "R\(index / 9 + 1)C\(index % 9 + 1)" }
