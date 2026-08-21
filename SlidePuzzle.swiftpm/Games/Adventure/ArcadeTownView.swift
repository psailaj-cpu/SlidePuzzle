import SwiftUI

/// The Arcade Town scene, drawn entirely from SwiftUI shapes (asset-free). Each
/// prop is dim + greyed until its build task is done; the next prop pulses with a
/// star badge when the player has a star to spend, and tapping it calls `onFix`.
struct ArcadeTownView: View {
    let completed: Int
    let canFix: Bool
    let onFix: () -> Void

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            ZStack {
                ground(w: w, h: h)

                // 0 — Moon (top-right)
                place(0, geo, x: 0.82, y: 0.20, w: w * 0.17, h: w * 0.17) { moon }
                // 1 — Cabinet 1 (left)
                place(1, geo, x: 0.24, y: 0.60, w: w * 0.20, h: w * 0.30) { cabinet(Theme.red) }
                // 2 — Neon marquee (center-top)
                place(2, geo, x: 0.44, y: 0.28, w: w * 0.46, h: w * 0.13) { marquee(w: w) }
                // 3 — Cabinet 2 (right)
                place(3, geo, x: 0.80, y: 0.62, w: w * 0.20, h: w * 0.30) { cabinet(Theme.blue) }
                // 4 — Street lamp (center)
                place(4, geo, x: 0.60, y: 0.50, w: w * 0.10, h: h * 0.42) { streetLamp }
                // 5 — Bench (bottom-center)
                place(5, geo, x: 0.52, y: 0.86, w: w * 0.26, h: w * 0.13) { bench }
                // 6 — Fountain (bottom-left)
                place(6, geo, x: 0.24, y: 0.87, w: w * 0.28, h: w * 0.16) { fountain }
                // 7 — Party bunting (top)
                place(7, geo, x: 0.5, y: 0.08, w: w * 0.86, h: w * 0.10) { bunting(w: w) }
            }
            .frame(width: w, height: h)
        }
    }

    // MARK: Placement

    @ViewBuilder
    private func place<C: View>(_ index: Int, _ geo: GeometryProxy,
                                x: CGFloat, y: CGFloat, w: CGFloat, h: CGFloat,
                                @ViewBuilder _ content: () -> C) -> some View {
        content()
            .frame(width: w, height: h)
            .modifier(TownPropModifier(done: index < completed,
                                       isNext: index == completed,
                                       canFix: canFix,
                                       onFix: onFix))
            .position(x: geo.size.width * x, y: geo.size.height * y)
    }

    // MARK: Backdrop (always present)

    private func ground(w: CGFloat, h: CGFloat) -> some View {
        VStack(spacing: 0) {
            Spacer()
            ZStack(alignment: .top) {
                Rectangle().fill(Theme.boardFrame)
                Rectangle().fill(Theme.outline).frame(height: 3)
            }
            .frame(height: h * 0.16)
        }
        .frame(width: w, height: h)
    }

    // MARK: Props (drawn in their "fixed" colors; the modifier greys them until done)

    private var moon: some View {
        Circle()
            .fill(Theme.gold)
            .overlay(Circle().strokeBorder(Theme.outline, lineWidth: 3))
            .overlay(alignment: .topTrailing) {
                Image(systemName: "sparkle")
                    .font(.system(size: 13, weight: .black))
                    .foregroundStyle(Theme.textLight)
                    .offset(x: 4, y: -2)
            }
            .shadow(color: Theme.gold.opacity(0.6), radius: 12)
    }

    private func cabinet(_ tint: Color) -> some View {
        GeometryReader { g in
            let s = g.size
            VStack(spacing: s.height * 0.04) {
                RoundedRectangle(cornerRadius: 6, style: .continuous)
                    .fill(Theme.inset)
                    .overlay(RoundedRectangle(cornerRadius: 6, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2))
                    .frame(height: s.height * 0.36)
                    .padding(.horizontal, s.width * 0.12)
                    .padding(.top, s.width * 0.12)
                Circle().fill(Theme.gold).frame(width: s.width * 0.16, height: s.width * 0.16)
                Spacer(minLength: 0)
            }
            .frame(width: s.width, height: s.height)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(tint)
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2.5))
                    .shadow(color: Theme.outline, radius: 0, y: 3)
            )
        }
    }

    private func marquee(w: CGFloat) -> some View {
        Text("ARCADE")
            .font(Theme.display(w * 0.05))
            .foregroundStyle(Theme.darkOnBright)
            .lineLimit(1).minimumScaleFactor(0.5)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 10, style: .continuous)
                    .fill(Theme.gold)
                    .overlay(RoundedRectangle(cornerRadius: 10, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2.5))
                    .shadow(color: Theme.gold.opacity(0.5), radius: 10)
            )
    }

    private var streetLamp: some View {
        GeometryReader { g in
            let s = g.size
            ZStack(alignment: .top) {
                // pole
                RoundedRectangle(cornerRadius: 3)
                    .fill(Theme.card)
                    .overlay(RoundedRectangle(cornerRadius: 3).strokeBorder(Theme.outline, lineWidth: 2))
                    .frame(width: s.width * 0.22, height: s.height)
                // lamp head
                Circle()
                    .fill(Theme.gold)
                    .overlay(Circle().strokeBorder(Theme.outline, lineWidth: 2.5))
                    .frame(width: s.width * 0.7, height: s.width * 0.7)
                    .shadow(color: Theme.gold.opacity(0.7), radius: 14)
            }
            .frame(width: s.width, height: s.height)
        }
    }

    private var bench: some View {
        GeometryReader { g in
            let s = g.size
            ZStack {
                RoundedRectangle(cornerRadius: 5)
                    .fill(Theme.green)
                    .overlay(RoundedRectangle(cornerRadius: 5).strokeBorder(Theme.outline, lineWidth: 2.5))
                    .frame(height: s.height * 0.34)
                    .shadow(color: Theme.outline, radius: 0, y: 3)
                HStack {
                    Rectangle().fill(Theme.card).frame(width: s.width * 0.08)
                    Spacer()
                    Rectangle().fill(Theme.card).frame(width: s.width * 0.08)
                }
                .frame(height: s.height * 0.7)
                .padding(.horizontal, s.width * 0.1)
                .padding(.top, s.height * 0.3)
            }
            .frame(width: s.width, height: s.height, alignment: .top)
        }
    }

    private var fountain: some View {
        GeometryReader { g in
            let s = g.size
            ZStack(alignment: .bottom) {
                Ellipse()
                    .fill(Theme.blue)
                    .overlay(Ellipse().strokeBorder(Theme.outline, lineWidth: 2.5))
                    .frame(height: s.height * 0.5)
                    .shadow(color: Theme.outline, radius: 0, y: 3)
                Capsule()
                    .fill(Theme.blue)
                    .overlay(Capsule().strokeBorder(Theme.outline, lineWidth: 2))
                    .frame(width: s.width * 0.16, height: s.height * 0.7)
                    .padding(.bottom, s.height * 0.18)
                Image(systemName: "drop.fill")
                    .font(.system(size: s.width * 0.18, weight: .bold))
                    .foregroundStyle(Theme.textLight)
                    .padding(.bottom, s.height * 0.5)
            }
            .frame(width: s.width, height: s.height, alignment: .bottom)
        }
    }

    private func bunting(w: CGFloat) -> some View {
        GeometryReader { g in
            let s = g.size
            let count = 9
            let flagW = s.width / CGFloat(count)
            ZStack(alignment: .top) {
                Rectangle().fill(Theme.outline).frame(height: 2)
                HStack(spacing: 0) {
                    ForEach(0..<count, id: \.self) { i in
                        Triangle()
                            .fill(Theme.hueColor(i))
                            .frame(width: flagW * 0.82, height: s.height * 0.7)
                            .frame(width: flagW)
                    }
                }
            }
            .frame(width: s.width, height: s.height, alignment: .top)
        }
    }
}

/// A downward-pointing triangle (bunting flag).
private struct Triangle: Shape {
    func path(in rect: CGRect) -> Path {
        var p = Path()
        p.move(to: CGPoint(x: rect.minX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.maxX, y: rect.minY))
        p.addLine(to: CGPoint(x: rect.midX, y: rect.maxY))
        p.closeSubpath()
        return p
    }
}

/// Dims + desaturates a prop until it's built; pulses the next buildable prop and
/// makes it tappable when the player has a star to spend.
private struct TownPropModifier: ViewModifier {
    let done: Bool
    let isNext: Bool
    let canFix: Bool
    let onFix: () -> Void

    func body(content: Content) -> some View {
        content
            .saturation(done ? 1 : 0)
            .opacity(done ? 1 : 0.4)
            .overlay { if isNext && canFix { PropHighlight() } }
            .contentShape(Rectangle())
            .onTapGesture { if isNext && canFix { onFix() } }
            .animation(.spring(response: 0.4, dampingFraction: 0.7), value: done)
    }
}

/// A pulsing gold ring + star badge marking the next prop to fix.
private struct PropHighlight: View {
    @State private var on = false

    var body: some View {
        RoundedRectangle(cornerRadius: 14, style: .continuous)
            .stroke(Theme.gold, lineWidth: 3)
            .scaleEffect(on ? 1.08 : 0.96)
            .opacity(on ? 0.3 : 0.95)
            .overlay(alignment: .topTrailing) {
                Image(systemName: "star.fill")
                    .font(.system(size: 15, weight: .black))
                    .foregroundStyle(Theme.gold)
                    .padding(5)
                    .background(Circle().fill(Theme.card))
                    .overlay(Circle().strokeBorder(Theme.outline, lineWidth: 2))
                    .offset(x: 8, y: -8)
            }
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) { on = true }
            }
    }
}
