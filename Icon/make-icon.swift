// Draws the app icon. Run from the project folder: swift Icon/make-icon.swift
import AppKit

let canvas: CGFloat = 1024

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(
        srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

/// A fingertip on a slider that runs along the tile's edge. The shapes are flat because macOS adds
/// its own highlights and shadows.
func drawIcon() {
    // Apple's icon grid: an 824-point tile centred on a 1024-point canvas.
    let tileCorner: CGFloat = 186
    let tile = NSBezierPath(
        roundedRect: NSRect(x: 100, y: 100, width: 824, height: 824), xRadius: tileCorner, yRadius: tileCorner)
    NSGradient(starting: color(0x1DBFAE), ending: color(0x0A5A75))!.draw(in: tile, angle: -90)

    let slider = NSRect(x: 598, y: 172, width: 254, height: 680)
    let fingertip = NSPoint(x: 560, y: 560)
    let track = NSBezierPath(roundedRect: slider, xRadius: slider.width / 2, yRadius: slider.width / 2)
    color(0xFFFFFF, 0.26).setFill()
    track.fill()
    NSGraphicsContext.saveGraphicsState()
    track.addClip()
    NSColor.white.setFill()
    NSRect(x: slider.minX, y: slider.minY, width: slider.width, height: fingertip.y - slider.minY).fill()
    NSGraphicsContext.restoreGraphicsState()

    let radius: CGFloat = 178
    color(0xFFC145).setFill()
    NSBezierPath(ovalIn: NSRect(x: fingertip.x - radius, y: fingertip.y - radius, width: radius * 2, height: radius * 2)).fill()
}

func png(pixels: Int) throws -> Data {
    guard
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: bitmap)
    else { throw CocoaError(.fileWriteUnknown) }
    NSGraphicsContext.current = context
    let scale = CGFloat(pixels) / canvas
    context.cgContext.scaleBy(x: scale, y: scale)
    drawIcon()
    guard let data = bitmap.representation(using: .png, properties: [:]) else { throw CocoaError(.fileWriteUnknown) }
    return data
}

let files = FileManager.default
let iconset = files.temporaryDirectory.appendingPathComponent("EdgePad-\(UUID().uuidString).iconset")
try files.createDirectory(at: iconset, withIntermediateDirectories: true)
defer { try? files.removeItem(at: iconset) }
for points in [16, 32, 128, 256, 512] {
    try png(pixels: points).write(to: iconset.appendingPathComponent("icon_\(points)x\(points).png"))
    try png(pixels: points * 2).write(to: iconset.appendingPathComponent("icon_\(points)x\(points)@2x.png"))
}
let iconutil = try Process.run(
    URL(fileURLWithPath: "/usr/bin/iconutil"),
    arguments: ["--convert", "icns", iconset.path, "--output", "Icon/AppIcon.icns"])
iconutil.waitUntilExit()
print(iconutil.terminationStatus == 0 ? "Wrote Icon/AppIcon.icns" : "iconutil failed")
