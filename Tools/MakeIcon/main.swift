// Draws the app icon.
// usage: swift run MakeIcon App/Assets.xcassets/AppIcon.appiconset/AppIcon.png
import AppKit
import CoreGraphics
import ImageIO

let args = CommandLine.arguments
guard args.count > 1 else { print("usage: MakeIcon <out.png>"); exit(2) }

func rgb(_ hex: UInt32, _ alpha: CGFloat = 1) -> CGColor {
    CGColor(srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}
let space = CGColorSpace(name: CGColorSpace.sRGB)!
func gradient(_ colors: [CGColor]) -> CGGradient { CGGradient(colorsSpace: space, colors: colors as CFArray, locations: nil)! }

guard let ctx = CGContext(data: nil, width: 1024, height: 1024, bitsPerComponent: 8, bytesPerRow: 0, space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else { exit(2) }

// A dark green table, darker towards the corners. iOS rounds the corners itself, so the tile fills the image.
ctx.drawRadialGradient(gradient([rgb(0x2C8263), rgb(0x0F3023)]), startCenter: CGPoint(x: 512, y: 600), startRadius: 0, endCenter: CGPoint(x: 512, y: 512), endRadius: 760, options: [.drawsAfterEndLocation])

// One box of a puzzle, on cream paper, lying a little askew.
let cell: CGFloat = 236, side = cell * 3
ctx.translateBy(x: 512, y: 512)
ctx.rotate(by: -.pi / 22)
let paper = CGRect(x: -side / 2, y: -side / 2, width: side, height: side)
let outline = CGPath(roundedRect: paper, cornerWidth: 56, cornerHeight: 56, transform: nil)
ctx.saveGState()
ctx.setShadow(offset: CGSize(width: 0, height: -22), blur: 46, color: rgb(0, 0.6))
ctx.addPath(outline); ctx.setFillColor(rgb(0xF1E9D7)); ctx.fillPath()
ctx.restoreGState()
ctx.saveGState()
ctx.addPath(outline); ctx.clip()
ctx.drawLinearGradient(gradient([rgb(0xFDFAF1), rgb(0xEFE5CF)]), start: CGPoint(x: 0, y: side / 2), end: CGPoint(x: 0, y: -side / 2), options: [])

/// The rectangle of a cell, counted from the top left.
func rect(_ row: Int, _ column: Int) -> CGRect {
    CGRect(x: -side / 2 + CGFloat(column) * cell, y: side / 2 - CGFloat(row + 1) * cell, width: cell, height: cell)
}

// The chosen cell, in gold.
ctx.setFillColor(rgb(0xE2B45C, 0.85)); ctx.fill(rect(1, 1))

ctx.setStrokeColor(rgb(0x2B2A26, 0.45)); ctx.setLineWidth(7)
for line in 1..<3 {
    let at = -side / 2 + CGFloat(line) * cell
    ctx.move(to: CGPoint(x: at, y: -side / 2)); ctx.addLine(to: CGPoint(x: at, y: side / 2))
    ctx.move(to: CGPoint(x: -side / 2, y: at)); ctx.addLine(to: CGPoint(x: side / 2, y: at))
}
ctx.strokePath()
ctx.restoreGState()
ctx.addPath(CGPath(roundedRect: paper.insetBy(dx: 9, dy: 9), cornerWidth: 48, cornerHeight: 48, transform: nil))
ctx.setStrokeColor(rgb(0x2B2A26)); ctx.setLineWidth(18); ctx.strokePath()

// Clues in black and one digit in pen.
let rounded = NSFont.systemFont(ofSize: 178, weight: .semibold).fontDescriptor.withDesign(.rounded)!
NSGraphicsContext.current = NSGraphicsContext(cgContext: ctx, flipped: false)
func digit(_ text: String, _ row: Int, _ column: Int, _ color: CGColor) {
    let string = NSAttributedString(string: text, attributes: [.font: NSFont(descriptor: rounded, size: 178)!, .foregroundColor: NSColor(cgColor: color)!])
    let size = string.size(), box = rect(row, column)
    string.draw(at: CGPoint(x: box.midX - size.width / 2, y: box.midY - size.height / 2))
}
let ink = rgb(0x1B1B19)
digit("5", 0, 0, ink); digit("7", 0, 2, ink); digit("3", 1, 1, rgb(0x1D5FBE)); digit("8", 2, 0, ink); digit("1", 2, 2, ink)

guard let image = ctx.makeImage(),
      let destination = CGImageDestinationCreateWithURL(URL(fileURLWithPath: args[1]) as CFURL, "public.png" as CFString, 1, nil) else { exit(2) }
CGImageDestinationAddImage(destination, image, nil)
guard CGImageDestinationFinalize(destination) else { exit(2) }
