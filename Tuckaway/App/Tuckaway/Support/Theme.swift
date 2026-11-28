import SwiftUI
import TuckawayCore

/// Visual design tokens. Warm, soft and high-contrast enough for WCAG AA on text.
enum Theme {
    static let cream = Color(red: 1.0, green: 0.976, blue: 0.937)
    static let paper = Color(red: 0.996, green: 0.957, blue: 0.894)
    static let ink = Color(red: 0.25, green: 0.19, blue: 0.15)
    static let inkSoft = Color(red: 0.45, green: 0.37, blue: 0.31)
    static let accent = Color(red: 0.89, green: 0.45, blue: 0.36)
    static let accentDeep = Color(red: 0.75, green: 0.33, blue: 0.26)
    static let leaf = Color(red: 0.36, green: 0.64, blue: 0.42)
    static let sky = Color(red: 0.36, green: 0.58, blue: 0.80)
    static let gold = Color(red: 0.95, green: 0.76, blue: 0.31)
    static let shadow = Color.black.opacity(0.12)

    static func title(_ size: Font.TextStyle = .largeTitle) -> Font { .system(size, design: .rounded).weight(.heavy) }
    static func body(_ size: Font.TextStyle = .body) -> Font { .system(size, design: .rounded).weight(.medium) }

    static func color(hex: String) -> Color {
        var h = hex.trimmingCharacters(in: CharacterSet(charactersIn: "#"))
        if h.count == 3 { h = h.map { "\($0)\($0)" }.joined() }
        let v = UInt32(h, radix: 16) ?? 0xCCCCCC
        return Color(red: Double((v >> 16) & 255) / 255, green: Double((v >> 8) & 255) / 255, blue: Double(v & 255) / 255)
    }

    static func color(for tier: DifficultyTier) -> Color {
        switch tier {
        case .relaxed: return leaf
        case .easy: return sky
        case .medium: return gold
        case .hard: return accent
        case .expert: return Color(red: 0.49, green: 0.31, blue: 0.72)
        }
    }
}

/// Big, friendly primary button with a pressed "squish".
struct ChunkyButtonStyle: ButtonStyle {
    var color: Color = Theme.accent
    var foreground: Color = .white
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(Theme.body(.title3).weight(.bold))
            .foregroundStyle(foreground)
            .padding(.vertical, 14)
            .padding(.horizontal, 22)
            .frame(minHeight: 52)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(color)
                    .shadow(color: color.opacity(0.45), radius: 0, x: 0, y: configuration.isPressed ? 1 : 5)
            )
            .offset(y: configuration.isPressed ? 4 : 0)
            .animation(.spring(response: 0.18, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

/// Soft card used across menus.
struct Card<Content: View>: View {
    var padding: CGFloat = 16
    @ViewBuilder var content: Content
    var body: some View {
        content
            .padding(padding)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.cream))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.ink.opacity(0.08), lineWidth: 1))
            .shadow(color: Theme.shadow, radius: 10, x: 0, y: 6)
    }
}

/// Small coin / star counter pill.
struct CounterPill: View {
    let image: String
    let value: Int
    var body: some View {
        HStack(spacing: 6) {
            Image(image).resizable().scaledToFit().frame(width: 22, height: 22).accessibilityHidden(true)
            Text(value, format: .number).font(Theme.body(.headline)).monospacedDigit().foregroundStyle(Theme.ink)
        }
        .padding(.horizontal, 12).padding(.vertical, 6)
        .background(Capsule().fill(Theme.cream))
        .overlay(Capsule().stroke(Theme.ink.opacity(0.1)))
    }
}

/// The cozy background used behind menus.
struct MenuBackground: View {
    var body: some View {
        LinearGradient(colors: [Color(red: 1.0, green: 0.90, blue: 0.78), Color(red: 0.98, green: 0.80, blue: 0.70)],
                       startPoint: .top, endPoint: .bottom)
            .ignoresSafeArea()
    }
}
