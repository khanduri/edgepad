import SliderCore
import SwiftUI

/// What the map shows right now.
@MainActor
final class PadMapModel: ObservableObject {
    /// The volume from 0 to 1, or nil when the sound output has no volume control.
    @Published var volume: Double?
    @Published var finger: Touch?
    @Published var isSliding = false
}

/// A drawing of the trackpad with each control where the finger finds it.
struct PadMapView: View {
    @ObservedObject var model: PadMapModel

    static let padSize = CGSize(width: 480, height: 300)
    private static let margin: CGFloat = 24
    private static let corner: CGFloat = 18
    private static let fingerSize: CGFloat = 26

    private var stripWidth: CGFloat { Self.padSize.width * EdgeSlider.edgeWidth }

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.primary.opacity(0.06)
            HStack(spacing: 0) {
                Text("Normal trackpad")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                volumeStrip
            }
            if let finger = model.finger { dot(for: finger) }
        }
        .frame(width: Self.padSize.width, height: Self.padSize.height)
        .clipShape(RoundedRectangle(cornerRadius: Self.corner, style: .continuous))
        .overlay {
            RoundedRectangle(cornerRadius: Self.corner, style: .continuous)
                .strokeBorder(Color.primary.opacity(0.25))
        }
        .padding(Self.margin)
    }

    private var volumeStrip: some View {
        ZStack(alignment: .bottom) {
            Color.accentColor.opacity(0.18)
            Color.accentColor.opacity(model.isSliding ? 0.85 : 0.55)
                .frame(height: Self.padSize.height * (model.volume ?? 0))
            VStack {
                Text(model.volume.map { "\(Int(($0 * 100).rounded()))%" } ?? "None")
                    .font(.callout.weight(.semibold).monospacedDigit())
                Spacer()
                Image(systemName: "chevron.up")
                Text("Volume").font(.caption)
                Image(systemName: "chevron.down")
                Spacer()
                Image(systemName: model.volume == nil ? "speaker.slash.fill" : "speaker.wave.2.fill")
            }
            .padding(.vertical, 14)
        }
        .frame(width: stripWidth)
    }

    private func dot(for finger: Touch) -> some View {
        Circle()
            .fill(Color.primary.opacity(0.35))
            .overlay { Circle().strokeBorder(Color.primary.opacity(0.7), lineWidth: 1.5) }
            .frame(width: Self.fingerSize, height: Self.fingerSize)
            .position(x: finger.x * Self.padSize.width, y: (1 - finger.y) * Self.padSize.height)
    }
}
