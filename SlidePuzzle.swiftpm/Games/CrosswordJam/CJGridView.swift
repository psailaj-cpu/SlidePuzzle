import SwiftUI

/// The crossword grid: empty cells are dark wells; a cell reveals its letter on a
/// gold tile once a word covering it is found.
struct CJGridView: View {
    let vm: CrosswordJamViewModel

    private let spacing: CGFloat = 4

    var body: some View {
        let level = vm.level
        GeometryReader { geo in
            let cw = (geo.size.width - spacing * CGFloat(level.cols - 1)) / CGFloat(level.cols)
            let ch = (geo.size.height - spacing * CGFloat(level.rows - 1)) / CGFloat(level.rows)
            let cell = max(0, min(cw, ch))
            VStack(spacing: spacing) {
                ForEach(0..<level.rows, id: \.self) { r in
                    HStack(spacing: spacing) {
                        ForEach(0..<level.cols, id: \.self) { c in
                            cellView(r, c, cell)
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .aspectRatio(CGFloat(level.cols) / CGFloat(level.rows), contentMode: .fit)
    }

    @ViewBuilder
    private func cellView(_ r: Int, _ c: Int, _ size: CGFloat) -> some View {
        if let letter = vm.level.solution[r][c] {
            let show = vm.isRevealed(row: r, col: c)
            let radius = max(4, size * 0.16)
            RoundedRectangle(cornerRadius: radius, style: .continuous)
                .fill(show ? Theme.gold : Theme.inset)
                .frame(width: size, height: size)
                .overlay(RoundedRectangle(cornerRadius: radius, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2))
                .overlay(
                    Text(show ? String(letter).uppercased() : " ")
                        .font(Theme.display(size * 0.5))
                        .foregroundStyle(Theme.darkOnBright)
                )
                .animation(.spring(response: 0.3, dampingFraction: 0.6), value: show)
        } else {
            Color.clear.frame(width: size, height: size)
        }
    }
}
