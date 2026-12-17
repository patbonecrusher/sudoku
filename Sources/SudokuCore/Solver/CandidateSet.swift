import Foundation

/// Bit `d` (1...9) set means digit `d` is a live candidate. Bit 0 is unused.
public enum CandidateSet {
    public static let full: UInt16 = 0b0000_0011_1111_1110

    @inline(__always) public static func bit(_ digit: Int) -> UInt16 { 1 << digit }

    @inline(__always) public static func contains(_ mask: UInt16, _ digit: Int) -> Bool {
        mask & bit(digit) != 0
    }

    @inline(__always) public static func removing(_ digit: Int, from mask: UInt16) -> UInt16 {
        mask & ~bit(digit)
    }

    @inline(__always) public static func count(_ mask: UInt16) -> Int { mask.nonzeroBitCount }

    public static func digits(in mask: UInt16) -> [Int] {
        (1...9).filter { contains(mask, $0) }
    }
}
