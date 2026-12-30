import SliderCore
import SwiftUI

/// What the map shows right now.
@MainActor
final class PadMapModel: ObservableObject {
    /// Each edge's level from 0 to 1. An edge that cannot be controlled right now is missing.
    @Published var levels: [PadEdge: Double] = [:]
    @Published var finger: Touch?
    @Published var slidingEdge: PadEdge?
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
                strip(for: .left)
                Text("Normal trackpad")
                    .font(.callout)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                strip(for: .right)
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

    private func strip(for edge: PadEdge) -> some View {
        let control = EdgeControl.on(edge)
        let level = model.levels[edge]
        return ZStack(alignment: .bottom) {
            Color.accentColor.opacity(0.18)
            Color.accentColor.opacity(model.slidingEdge == edge ? 0.85 : 0.55)
                .frame(height: Self.padSize.height * (level ?? 0))
            VStack {
                Text(level.map { "\(Int(($0 * 100).rounded()))%" } ?? "None")
                    .font(.callout.weight(.semibold).monospacedDigit())
                Spacer()
                Image(systemName: "chevron.up")
                Text(control.name).font(.caption).minimumScaleFactor(0.8).lineLimit(1)
                Image(systemName: "chevron.down")
                Spacer()
                Image(systemName: control.symbol).opacity(level == nil ? 0.4 : 1)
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
