import SwiftUI

// MARK: - Game Colors
extension Color {
    // Primary palette - Vibrant subway/urban colors
    static let gameYellow = Color(red: 1.0, green: 0.82, blue: 0.0)
    static let gameOrange = Color(red: 1.0, green: 0.5, blue: 0.0)
    static let gameRed = Color(red: 0.95, green: 0.2, blue: 0.2)
    static let gamePink = Color(red: 1.0, green: 0.4, blue: 0.6)
    static let gamePurple = Color(red: 0.6, green: 0.2, blue: 0.8)
    static let gameBlue = Color(red: 0.2, green: 0.5, blue: 1.0)
    static let gameCyan = Color(red: 0.0, green: 0.85, blue: 0.9)
    static let gameGreen = Color(red: 0.2, green: 0.85, blue: 0.4)

    // UI Colors
    static let gameBackground = Color(red: 0.08, green: 0.08, blue: 0.12)
    static let gameCardBackground = Color(red: 0.12, green: 0.12, blue: 0.18)
    static let gameOverlay = Color.black.opacity(0.7)

    // Coin colors
    static let coinGold = Color(red: 1.0, green: 0.84, blue: 0.0)
    static let coinGoldDark = Color(red: 0.85, green: 0.65, blue: 0.0)

    // Text colors
    static let gameTextPrimary = Color.white
    static let gameTextSecondary = Color.white.opacity(0.7)
    static let gameTextMuted = Color.white.opacity(0.5)
}

// MARK: - Gradients
extension LinearGradient {
    static let sunsetGradient = LinearGradient(
        colors: [.gameOrange, .gameRed, .gamePink],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let oceanGradient = LinearGradient(
        colors: [.gameCyan, .gameBlue, .gamePurple],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let neonGradient = LinearGradient(
        colors: [.gameGreen, .gameCyan, .gameBlue],
        startPoint: .leading,
        endPoint: .trailing
    )

    static let goldGradient = LinearGradient(
        colors: [.coinGold, .coinGoldDark, .coinGold],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    static let playButtonGradient = LinearGradient(
        colors: [
            Color(red: 0.2, green: 0.85, blue: 0.4),
            Color(red: 0.1, green: 0.7, blue: 0.3)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let menuBackgroundGradient = LinearGradient(
        colors: [
            Color(red: 0.15, green: 0.1, blue: 0.25),
            Color(red: 0.08, green: 0.05, blue: 0.15),
            Color(red: 0.05, green: 0.02, blue: 0.1)
        ],
        startPoint: .top,
        endPoint: .bottom
    )

    static let hudGradient = LinearGradient(
        colors: [Color.black.opacity(0.8), Color.black.opacity(0.0)],
        startPoint: .top,
        endPoint: .bottom
    )
}

// MARK: - Game Fonts
extension Font {
    static func gameTitle(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black, design: .rounded)
    }

    static func gameHeadline(_ size: CGFloat) -> Font {
        .system(size: size, weight: .bold, design: .rounded)
    }

    static func gameBody(_ size: CGFloat) -> Font {
        .system(size: size, weight: .semibold, design: .rounded)
    }

    static func gameCaption(_ size: CGFloat) -> Font {
        .system(size: size, weight: .medium, design: .rounded)
    }

    static func gameScore(_ size: CGFloat) -> Font {
        .system(size: size, weight: .black, design: .monospaced)
    }
}

// MARK: - Button Styles
struct GameButtonStyle: ButtonStyle {
    let gradient: LinearGradient
    let shadowColor: Color

    init(gradient: LinearGradient = .playButtonGradient, shadowColor: Color = .gameGreen) {
        self.gradient = gradient
        self.shadowColor = shadowColor
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.gameHeadline(20))
            .foregroundStyle(.white)
            .padding(.horizontal, 40)
            .padding(.vertical, 16)
            .background(
                RoundedRectangle(cornerRadius: 16)
                    .fill(gradient)
                    .shadow(color: shadowColor.opacity(0.5), radius: configuration.isPressed ? 5 : 15, y: configuration.isPressed ? 2 : 6)
            )
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.3), lineWidth: 2)
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.gameBody(16))
            .foregroundStyle(.white)
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.white.opacity(0.15))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.white.opacity(0.3), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

struct IconButtonStyle: ButtonStyle {
    let size: CGFloat
    let backgroundColor: Color

    init(size: CGFloat = 50, backgroundColor: Color = .white.opacity(0.15)) {
        self.size = size
        self.backgroundColor = backgroundColor
    }

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: size * 0.4, weight: .bold))
            .foregroundStyle(.white)
            .frame(width: size, height: size)
            .background(
                Circle()
                    .fill(backgroundColor)
                    .overlay(
                        Circle()
                            .stroke(Color.white.opacity(0.2), lineWidth: 1)
                    )
            )
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.spring(response: 0.2, dampingFraction: 0.6), value: configuration.isPressed)
    }
}

// MARK: - Card Style Modifier
struct GameCardModifier: ViewModifier {
    var padding: CGFloat = 16
    var cornerRadius: CGFloat = 20

    func body(content: Content) -> some View {
        content
            .padding(padding)
            .background(
                RoundedRectangle(cornerRadius: cornerRadius)
                    .fill(Color.gameCardBackground)
                    .overlay(
                        RoundedRectangle(cornerRadius: cornerRadius)
                            .stroke(
                                LinearGradient(
                                    colors: [Color.white.opacity(0.2), Color.white.opacity(0.05)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                ),
                                lineWidth: 1
                            )
                    )
                    .shadow(color: .black.opacity(0.3), radius: 10, y: 5)
            )
    }
}

extension View {
    func gameCard(padding: CGFloat = 16, cornerRadius: CGFloat = 20) -> some View {
        modifier(GameCardModifier(padding: padding, cornerRadius: cornerRadius))
    }
}

// MARK: - Glow Effect Modifier
struct GlowModifier: ViewModifier {
    let color: Color
    let radius: CGFloat

    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(0.8), radius: radius / 2)
            .shadow(color: color.opacity(0.5), radius: radius)
            .shadow(color: color.opacity(0.3), radius: radius * 1.5)
    }
}

extension View {
    func glow(color: Color, radius: CGFloat = 10) -> some View {
        modifier(GlowModifier(color: color, radius: radius))
    }
}

// MARK: - Shimmer Effect
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    LinearGradient(
                        colors: [
                            .clear,
                            .white.opacity(0.3),
                            .clear
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                    .frame(width: geometry.size.width * 0.5)
                    .offset(x: -geometry.size.width * 0.25 + phase * geometry.size.width * 1.5)
                    .mask(content)
                }
            )
            .onAppear {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    phase = 1
                }
            }
    }
}

extension View {
    func shimmer() -> some View {
        modifier(ShimmerModifier())
    }
}

// MARK: - Pulse Animation Modifier
struct PulseModifier: ViewModifier {
    @State private var isPulsing = false

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPulsing ? 1.05 : 1.0)
            .onAppear {
                withAnimation(.easeInOut(duration: 0.8).repeatForever(autoreverses: true)) {
                    isPulsing = true
                }
            }
    }
}

extension View {
    func pulse() -> some View {
        modifier(PulseModifier())
    }
}
