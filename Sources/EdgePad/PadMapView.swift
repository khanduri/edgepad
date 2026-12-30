import SliderCore
import SwiftUI

/// What the map shows right now.
@MainActor
final class PadMapModel: ObservableObject {
    /// Each edge's level from 0 to 1. An edge that cannot be controlled right now is missing.
    @Published var levels: [PadEdge: Double] = [:]
    @Published var finger: Touch?
    @Published var slidingEdge: PadEdge?
    @Published var pressedButton: Int?
}

/// A glass panel shaped like the trackpad, with each control where the finger finds it.
struct PadMapView: View {
    @ObservedObject var model: PadMapModel

    /// The same proportions as a MacBook trackpad.
    private static let padSize = CGSize(width: 440, height: 276)
    private static let sliderWidth: CGFloat = 36
    /// Centres each slider in the strip of trackpad that responds.
    private static let inset = (padSize.width * EdgeSlider.edgeWidth - sliderWidth) / 2
    /// Keeps the panel's corners concentric with the rounded slider ends.
    private static let corner = sliderWidth / 2 + inset
    private static let fingerSize: CGFloat = 30
    /// Room for the shadow the glass casts.
    private static let shadowRoom: CGFloat = 40

    var body: some View {
        HStack(spacing: 14) {
            LevelSlider(control: .on(.left), level: model.levels[.left]).frame(width: Self.sliderWidth)
            label(for: .left, alignment: .leading)
            Spacer(minLength: 0)
            label(for: .right, alignment: .trailing)
            LevelSlider(control: .on(.right), level: model.levels[.right]).frame(width: Self.sliderWidth)
        }
        .padding(Self.inset)
        .frame(width: Self.padSize.width, height: Self.padSize.height)
        .overlay(alignment: .top) { buttonRow }
        .overlay { fingertip }
        .modifier(GlassPanel(shape: RoundedRectangle(cornerRadius: Self.corner, style: .continuous)))
        .padding(Self.shadowRoom)
        .environment(\.colorScheme, .dark)
    }

    private var buttonRow: some View {
        HStack(spacing: Self.inset) {
            ForEach(ButtonControl.row.indices, id: \.self) { index in
                let isPressed = model.pressedButton == index
                Image(systemName: ButtonControl.row[index].symbol)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(isPressed ? .black.opacity(0.75) : .white.opacity(0.9))
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .background(.white.opacity(isPressed ? 1 : 0.14), in: Capsule())
            }
        }
        .frame(height: Self.padSize.height * TopButtons.rowHeight - Self.inset * 2)
        .padding(.top, Self.inset)
        .padding(.horizontal, Self.padSize.width * EdgeSlider.edgeWidth)
    }

    private func label(for edge: PadEdge, alignment: HorizontalAlignment) -> some View {
        let isResting = model.slidingEdge != nil && model.slidingEdge != edge
        return VStack(alignment: alignment, spacing: 1) {
            Text(EdgeControl.on(edge).name)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.secondary)
            Text(model.levels[edge].map { "\(Int(($0 * 100).rounded()))%" } ?? "Unavailable")
                .font(.system(size: model.levels[edge] == nil ? 15 : 26, weight: .semibold, design: .rounded))
                .monospacedDigit()
        }
        .opacity(isResting ? 0.35 : 1)
        .animation(.easeOut(duration: 0.15), value: isResting)
    }

    /// Helps find a control without looking down. Once one is in use, it says enough by itself.
    @ViewBuilder private var fingertip: some View {
        if model.slidingEdge == nil, model.pressedButton == nil, let finger = model.finger {
            Circle()
                .fill(.white.opacity(0.3))
                .frame(width: Self.fingerSize, height: Self.fingerSize)
                .position(x: finger.x * Self.padSize.width, y: (1 - finger.y) * Self.padSize.height)
        }
    }
}

/// A Control Center style slider: a rounded track that fills from the bottom.
private struct LevelSlider: View {
    let control: EdgeControl
    let level: Double?

    var body: some View {
        ZStack {
            Color.white.opacity(0.14)
            symbol.foregroundStyle(.white.opacity(level == nil ? 0.35 : 0.9))
            // The symbol turns dark exactly where the fill passes behind it.
            ZStack {
                Color.white
                symbol.foregroundStyle(.black.opacity(0.75))
            }
            .mask(alignment: .bottom) {
                GeometryReader { track in
                    Rectangle()
                        .frame(height: track.size.height * (level ?? 0))
                        .frame(maxHeight: .infinity, alignment: .bottom)
                }
            }
        }
        .clipShape(Capsule())
    }

    private var symbol: some View {
        Image(systemName: control.symbol, variableValue: level ?? 0)
            .font(.system(size: 15, weight: .semibold))
            .padding(.bottom, 13)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
    }
}

private struct GlassPanel<S: Shape>: ViewModifier {
    let shape: S

    func body(content: Content) -> some View {
        if #available(macOS 26, *) {
            content.glassEffect(.regular, in: shape)
        } else {
            content.background(.ultraThinMaterial, in: shape)
        }
    }
}
