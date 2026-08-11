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
                    .foregroundStyle(selected ? Theme.darkOnBright : Theme.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .padding(.horizontal, 4)
                    .background(
                        RoundedRectangle(cornerRadius: 8, style: .continuous)
                            .fill(selected ? Theme.gold : Color.clear)
                    )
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
        .padding(4)
        .background(RoundedRectangle(cornerRadius: Theme.pillRadius, style: .continuous).fill(Theme.inset))
        .overlay(RoundedRectangle(cornerRadius: Theme.pillRadius, style: .continuous).strokeBorder(Theme.outline, lineWidth: 2))
    }
}

/// A pill toggle: blue track + right knob when on, grey + left knob when off.
struct ArcadeToggle: View {
    @Binding var isOn: Bool
    var body: some View {
        Capsule()
            .fill(isOn ? Theme.blue : Theme.toggleOff)
            .frame(width: 48, height: 28)
            .overlay(Capsule().strokeBorder(Theme.outline, lineWidth: 2))
            .overlay(alignment: isOn ? .trailing : .leading) {
                Circle().fill(Color(hex: "#F8F8F8")).frame(width: 20, height: 20).padding(2)
            }
            .animation(.easeOut(duration: 0.15), value: isOn)
            .contentShape(Capsule())
            .onTapGesture {
                isOn.toggle()
                Haptics.shared.tap()
                AudioEngine.shared.play(.tap)
            }
    }
}

/// A draggable slider (0...1) with an inset track, gold fill, and a bordered knob.
struct ArcadeSlider: View {
    @Binding var value: Double
    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let clamped = min(1, max(0, value))
            ZStack(alignment: .leading) {
                Capsule().fill(Theme.inset).frame(height: 8)
                    .overlay(Capsule().strokeBorder(Theme.outline, lineWidth: 2))
                Capsule().fill(Theme.gold).frame(width: max(8, w * clamped), height: 8)
                Circle().fill(Color(hex: "#F8F8F8")).frame(width: 18, height: 18)
                    .overlay(Circle().strokeBorder(Theme.outline, lineWidth: 2))
                    .offset(x: max(0, min(w - 18, w * clamped - 9)))
            }
            .frame(height: 20)
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { g in value = min(1, max(0, g.location.x / max(1, w))) }
            )
        }
        .frame(height: 20)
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
