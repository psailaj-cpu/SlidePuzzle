import SwiftUI

/// A custom segmented control matching the design: an inset black-outlined well
/// with the selected segment filled gold (dark text).
struct ArcadeSegmented<T: Hashable>: View {
    let options: [T]
    let title: (T) -> String
    @Binding var selection: T

    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                let selected = option == selection
                Text(title(option))
                    .font(Theme.display(12))
                    .foregroundStyle(selected ? Theme.textLight : Theme.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 4)
                    .background(selected ? Theme.red : Color.clear)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        if option != selection {
                            withAnimation(.easeOut(duration: 0.12)) { selection = option }
                            Haptics.shared.tap()
                            AudioEngine.shared.play(.tap)
                        }
                    }
            }
        }
        .background(Rectangle().fill(Theme.inset))
        .overlay(Rectangle().strokeBorder(Theme.outline, lineWidth: 2.5))
    }
}

/// A square toggle: red track + right paper knob when on, grey + left knob off.
struct ArcadeToggle: View {
    @Binding var isOn: Bool
    var body: some View {
        Rectangle()
            .fill(isOn ? Theme.red : Theme.toggleOff)
            .frame(width: 54, height: 30)
            .overlay(Rectangle().strokeBorder(Theme.outline, lineWidth: 2.5))
            .overlay(alignment: isOn ? .trailing : .leading) {
                Rectangle().fill(Theme.card)
                    .overlay(Rectangle().strokeBorder(Theme.outline, lineWidth: 2))
                    .frame(width: 20, height: 20).padding(3)
            }
            .animation(.easeOut(duration: 0.15), value: isOn)
            .contentShape(Rectangle())
            .onTapGesture {
                isOn.toggle()
                Haptics.shared.tap()
                AudioEngine.shared.play(.tap)
            }
    }
}

/// A draggable slider (0...1): inset track, red fill, and a gold square knob.
struct ArcadeSlider: View {
    @Binding var value: Double
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let clamped = min(1, max(0, value))
            ZStack(alignment: .leading) {
                Rectangle().fill(Theme.inset).frame(height: 14)
                    .overlay(Rectangle().strokeBorder(Theme.outline, lineWidth: 2.5))
                Rectangle().fill(Theme.red).frame(width: max(8, w * clamped), height: 14)
                Rectangle().fill(Theme.gold).frame(width: 18, height: 26)
                    .overlay(Rectangle().strokeBorder(Theme.outline, lineWidth: 2.5))
                    .offset(x: max(0, min(w - 18, w * clamped - 9)))
            }
            .frame(height: 26)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in value = min(1, max(0, g.location.x / max(1, w))) }
            )
        }
        .frame(height: 26)
    }
}

/// An uppercase-labelled chunky card (a titled section container).
struct LabeledCard<Content: View>: View {
    let title: String
    @ViewBuilder var content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title.uppercased())
                .font(Theme.label(11, .heavy))
                .foregroundStyle(Theme.textSecondary)
            content
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .chunky(radius: Theme.cardRadius, depth: 3, fill: Theme.card, border: 2.5)
    }
}
