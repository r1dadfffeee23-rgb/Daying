import SwiftUI

enum DayingTheme {
    static let background = Color(red: 0.035, green: 0.05, blue: 0.045)
    static let surface = Color(red: 0.07, green: 0.09, blue: 0.08)
    static let accent = Color(red: 0.55, green: 1.0, blue: 0.35)
    static let accentSoft = Color(red: 0.55, green: 1.0, blue: 0.35, opacity: 0.16)
    static let text = Color.white
    static let muted = Color.white.opacity(0.62)
}

struct DayingBackground: View {
    var body: some View {
        ZStack {
            DayingTheme.background.ignoresSafeArea()
            RadialGradient(
                colors: [DayingTheme.accent.opacity(0.18), .clear],
                center: .topTrailing,
                startRadius: 20,
                endRadius: 420
            )
            .ignoresSafeArea()
            RadialGradient(
                colors: [Color.green.opacity(0.08), .clear],
                center: .bottomLeading,
                startRadius: 20,
                endRadius: 360
            )
            .ignoresSafeArea()
        }
    }
}

struct DayingCard<Content: View>: View {
    private let content: Content

    init(@ViewBuilder content: () -> Content) {
        self.content = content()
    }

    var body: some View {
        content
            .padding(18)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [Color.white.opacity(0.08), Color.white.opacity(0.025)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                in: RoundedRectangle(cornerRadius: 24, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 24, style: .continuous)
                    .stroke(Color.white.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: .black.opacity(0.35), radius: 18, y: 10)
    }
}

struct DayingAccentButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(DayingTheme.background)
            .padding(.horizontal, 18)
            .padding(.vertical, 12)
            .background(DayingTheme.accent, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .shadow(color: DayingTheme.accent.opacity(0.35), radius: 16, y: 8)
    }
}
