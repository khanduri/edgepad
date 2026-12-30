// Draws the app icon. Run from the project folder: swift Icon/make-icon.swift
import AppKit

let canvas: CGFloat = 1024
/// Pixels per point of the canvas for the size being drawn.
var scale: CGFloat = 1

func color(_ hex: UInt32, _ alpha: CGFloat = 1) -> NSColor {
    NSColor(
        srgbRed: CGFloat(hex >> 16 & 0xFF) / 255, green: CGFloat(hex >> 8 & 0xFF) / 255,
        blue: CGFloat(hex & 0xFF) / 255, alpha: alpha)
}

func rounded(_ rect: NSRect, _ radius: CGFloat) -> NSBezierPath {
    NSBezierPath(roundedRect: rect, xRadius: radius, yRadius: radius)
}

/// Shadows ignore the drawing scale, so their sizes are scaled here.
func withShadow(_ color: NSColor, blur: CGFloat, drop: CGFloat, _ draw: () -> Void) {
    NSGraphicsContext.saveGraphicsState()
    let shadow = NSShadow()
    shadow.shadowColor = color
    shadow.shadowBlurRadius = blur * scale
    shadow.shadowOffset = NSSize(width: 0, height: -drop * scale)
    shadow.set()
    draw()
    NSGraphicsContext.restoreGraphicsState()
}

func drawIcon() {
    // Apple's icon grid: an 824-point tile centred on a 1024-point canvas.
    let tile = rounded(NSRect(x: 100, y: 100, width: 824, height: 824), 186)
    withShadow(color(0x000000, 0.3), blur: 20, drop: 10) {
        color(0x1B2340).setFill()
        tile.fill()
    }
    NSGradient(starting: color(0x34406E), ending: color(0x141A31))!.draw(in: tile, angle: -90)

    let padRect = NSRect(x: 192, y: 302, width: 640, height: 420)
    let pad = rounded(padRect, 72)
    withShadow(color(0x000000, 0.45), blur: 36, drop: 16) {
        color(0xE9EDF6).setFill()
        pad.fill()
    }
    NSGradient(starting: color(0xFBFCFF), ending: color(0xD3DAEA))!.draw(in: pad, angle: -90)

    // The live edge, wider than on the real pad so it still reads at small sizes.
    let edge = NSRect(x: padRect.maxX - 168, y: padRect.minY, width: 168, height: padRect.height)
    NSGraphicsContext.saveGraphicsState()
    pad.addClip()
    color(0x9CC7FF).setFill()
    edge.fill()
    let level = NSRect(x: edge.minX, y: edge.minY, width: edge.width, height: edge.height * 0.6)
    NSGradient(starting: color(0x2F9BFF), ending: color(0x0A62F0))!.draw(in: level, angle: -90)
    NSGraphicsContext.restoreGraphicsState()

    let finger = NSRect(x: edge.midX - 62, y: level.maxY - 62, width: 124, height: 124)
    withShadow(color(0x04245F, 0.5), blur: 22, drop: 8) {
        NSColor.white.setFill()
        NSBezierPath(ovalIn: finger).fill()
    }
}

func png(pixels: Int) throws -> Data {
    guard
        let bitmap = NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: pixels, pixelsHigh: pixels, bitsPerSample: 8, samplesPerPixel: 4,
            hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0),
        let context = NSGraphicsContext(bitmapImageRep: bitmap)
    else { throw CocoaError(.fileWriteUnknown) }
    NSGraphicsContext.current = context
    scale = CGFloat(pixels) / canvas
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
