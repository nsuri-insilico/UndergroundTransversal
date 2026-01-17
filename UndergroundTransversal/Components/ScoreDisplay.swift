import SwiftUI

struct ScoreDisplay: View {
    let score: Int
    var label: String? = nil
    var size: ScoreSize = .medium
    var showMultiplier: Int? = nil
    var animated: Bool = false
    var glowColor: Color = .gameYellow

    @State private var displayedScore: Int = 0
    @State private var isGlowing = false

    enum ScoreSize {
        case small, medium, large, hero

        var fontSize: CGFloat {
            switch self {
            case .small: return 20
            case .medium: return 32
            case .large: return 48
            case .hero: return 72
            }
        }

        var labelSize: CGFloat {
            switch self {
            case .small: return 10
            case .medium: return 12
            case .large: return 14
            case .hero: return 18
            }
        }
    }

    var body: some View {
        VStack(spacing: 4) {
            if let label = label {
                Text(label.uppercased())
                    .font(.gameCaption(size.labelSize))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(2)
            }

            HStack(alignment: .lastTextBaseline, spacing: 8) {
                Text(formatScore(animated ? displayedScore : score))
                    .font(.gameScore(size.fontSize))
                    .foregroundStyle(.white)
                    .contentTransition(.numericText())
                    .glow(color: isGlowing ? glowColor : .clear, radius: 15)

                if let multiplier = showMultiplier, multiplier > 1 {
                    Text("×\(multiplier)")
                        .font(.gameHeadline(size.fontSize * 0.4))
                        .foregroundStyle(.gameYellow)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(
                            Capsule()
                                .fill(Color.gameYellow.opacity(0.2))
                        )
                        .pulse()
                }
            }
        }
        .onAppear {
            if animated {
                animateScore()
            }
        }
        .onChange(of: score) { oldValue, newValue in
            if animated {
                // Flash glow on score increase
                if newValue > oldValue {
                    withAnimation(.easeIn(duration: 0.1)) {
                        isGlowing = true
                    }
                    withAnimation(.easeOut(duration: 0.3).delay(0.1)) {
                        isGlowing = false
                    }
                }
                withAnimation(.spring(response: 0.2, dampingFraction: 0.8)) {
                    displayedScore = newValue
                }
            }
        }
    }

    private func formatScore(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }

    private func animateScore() {
        displayedScore = 0
        withAnimation(.easeOut(duration: 1.0)) {
            displayedScore = score
        }
    }
}

// MARK: - High Score Display
struct HighScoreDisplay: View {
    let score: Int
    var isNewRecord: Bool = false

    @State private var crownBounce = false

    var body: some View {
        VStack(spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: "crown.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.gameYellow)
                    .offset(y: crownBounce ? -3 : 0)

                Text("HIGH SCORE")
                    .font(.gameCaption(12))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(2)
            }

            Text(formatScore(score))
                .font(.gameScore(28))
                .foregroundStyle(isNewRecord ? .gameYellow : .white)
                .glow(color: isNewRecord ? .gameYellow : .clear, radius: 10)

            if isNewRecord {
                Text("NEW RECORD!")
                    .font(.gameHeadline(14))
                    .foregroundStyle(.gameGreen)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Color.gameGreen.opacity(0.2))
                            .overlay(
                                Capsule()
                                    .stroke(Color.gameGreen.opacity(0.5), lineWidth: 1)
                            )
                    )
                    .transition(.scale.combined(with: .opacity))
            }
        }
        .onAppear {
            if isNewRecord {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.5).repeatForever(autoreverses: true)) {
                    crownBounce = true
                }
            }
        }
    }

    private func formatScore(_ value: Int) -> String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        return formatter.string(from: NSNumber(value: value)) ?? "\(value)"
    }
}

#Preview {
    ZStack {
        Color.gameBackground.ignoresSafeArea()
        VStack(spacing: 30) {
            ScoreDisplay(score: 12500, label: "Score", size: .small)
            ScoreDisplay(score: 125430, size: .medium, showMultiplier: 3)
            ScoreDisplay(score: 1250000, label: "Final Score", size: .large, animated: true)
            ScoreDisplay(score: 999999, size: .hero, glowColor: .gameCyan)

            Divider().background(Color.white.opacity(0.2))

            HighScoreDisplay(score: 125430)
            HighScoreDisplay(score: 150000, isNewRecord: true)
        }
        .padding()
    }
}
