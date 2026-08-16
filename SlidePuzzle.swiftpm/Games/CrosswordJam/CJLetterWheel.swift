import SwiftUI
import Foundation

/// The letter wheel: letters arranged on a circle. Drag across them to build a
/// word; a gold path connects the selected letters. Release validates the word.
struct CJLetterWheel: View {
    let vm: CrosswordJamViewModel

    var body: some View {
        GeometryReader { geo in
            let s = min(geo.size.width, geo.size.height)
            let center = CGPoint(x: geo.size.width / 2, y: geo.size.height / 2)
            let radius = s * 0.34
            let tile = s * 0.20
            let pos = positions(count: vm.wheel.count, center: center, radius: radius)

            ZStack {
                Circle()
                    .fill(Theme.card)
                    .frame(width: s * 0.92, height: s * 0.92)
                    .overlay(Circle().strokeBorder(Theme.outline, lineWidth: 3))
                    .position(center)
                    .shadow(color: Theme.outline, radius: 0, y: 4)

                Path { p in
                    for (k, idx) in vm.selection.enumerated() where idx < pos.count {
                        if k == 0 { p.move(to: pos[idx]) } else { p.addLine(to: pos[idx]) }
                    }
                }
                .stroke(Theme.gold, style: StrokeStyle(lineWidth: 7, lineCap: .round, lineJoin: .round))

                ForEach(vm.wheel.indices, id: \.self) { i in
                    let selected = vm.selection.contains(i)
                    Text(String(vm.wheel[i]).uppercased())
                        .font(Theme.display(tile * 0.5))
                        .foregroundStyle(selected ? Theme.darkOnBright : Theme.textPrimary)
                        .frame(width: tile, height: tile)
                        .background(Circle().fill(selected ? Theme.gold : Theme.raised))
                        .overlay(Circle().strokeBorder(Theme.outline, lineWidth: 2.5))
                        .position(pos[i])
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in
                        guard let i = hit(g.location, pos, tile * 0.62) else { return }
                        if vm.selection.isEmpty { vm.beginSelection(at: i) }
                        else { vm.extendSelection(to: i) }
                    }
                    .onEnded { _ in vm.endSelection() }
            )
        }
    }

    private func positions(count: Int, center: CGPoint, radius: CGFloat) -> [CGPoint] {
        (0..<count).map { i in
            let a = -CGFloat.pi / 2 + CGFloat(i) * (2 * CGFloat.pi / CGFloat(count))
            return CGPoint(x: center.x + radius * cos(a), y: center.y + radius * sin(a))
        }
    }

    private func hit(_ p: CGPoint, _ pos: [CGPoint], _ r: CGFloat) -> Int? {
        for (i, c) in pos.enumerated() where hypot(p.x - c.x, p.y - c.y) <= r { return i }
        return nil
    }
}
