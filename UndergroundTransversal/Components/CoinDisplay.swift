import SwiftUI

struct CoinDisplay: View {
    let amount: Int
    var showPlus: Bool = false
    var size: CoinDisplaySize = .medium
    var animated: Bool = false

    @State private var displayedAmount: Int = 0
    @State private var coinRotation: Double = 0

    enum CoinDisplaySize {
        case small, medium, large

        var iconSize: CGFloat {
            switch self {
            case .small: return 20
            case .medium: return 28
            case .large: return 40
            }
        }

        var fontSize: CGFloat {
            switch self {
            case .small: return 14
            case .medium: return 18
            case .large: return 28
            }
        }

        var padding: CGFloat {
            switch self {
            case .small: return 8
            case .medium: return 12
            case .large: return 16
            }
        }
    }

    var body: some View {
        HStack(spacing: 8) {
            // Coin icon
            ZStack {
                Circle()
                    .fill(LinearGradient.goldGradient)
                    .frame(width: size.iconSize, height: size.iconSize)
                    .shadow(color: .coinGold.opacity(0.5), radius: 4)

                Circle()
                    .stroke(Color.coinGoldDark, lineWidth: 2)
                    .frame(width: size.iconSize, height: size.iconSize)

                Text("$")
                    .font(.system(size: size.iconSize * 0.5, weight: .bold))
                    .foregroundStyle(Color.coinGoldDark)
            }
            .rotation3DEffect(.degrees(coinRotation), axis: (x: 0, y: 1, z: 0))

            // Amount
            HStack(spacing: 2) {
                if showPlus {
                    Text("+")
                        .foregroundStyle(.gameGreen)
                }
                Text(formatAmount(animated ? displayedAmount : amount))
                    .contentTransition(.numericText())
            }
            .font(.gameScore(size.fontSize))
            .foregroundStyle(.white)
        }
        .padding(.horizontal, size.padding)
        .padding(.vertical, size.padding * 0.6)
        .background(
            Capsule()
                .fill(Color.black.opacity(0.4))
                .overlay(
                    Capsule()
                        .stroke(Color.coinGold.opacity(0.3), lineWidth: 1)
                )
        )
        .onAppear {
            if animated {
                animateCount()
                startCoinSpin()
            }
        }
        .onChange(of: amount) { _, newValue in
            if animated {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    displayedAmount = newValue
                }
            }
        }
    }

    private func formatAmount(_ value: Int) -> String {
        if value >= 1_000_000 {
            return String(format: "%.1fM", Double(value) / 1_000_000)
        } else if value >= 10_000 {
            return String(format: "%.1fK", Double(value) / 1_000)
        }
        return "\(value)"
    }

    private func animateCount() {
        displayedAmount = 0
        withAnimation(.easeOut(duration: 0.5)) {
            displayedAmount = amount
        }
    }

    private func startCoinSpin() {
        withAnimation(.linear(duration: 3).repeatForever(autoreverses: false)) {
            coinRotation = 360
        }
    }
}

#Preview {
    ZStack {
        Color.gameBackground.ignoresSafeArea()
        VStack(spacing: 20) {
            CoinDisplay(amount: 8750, size: .small)
            CoinDisplay(amount: 8750, size: .medium)
            CoinDisplay(amount: 125000, size: .large, animated: true)
            CoinDisplay(amount: 50, showPlus: true, size: .medium)
        }
    }
}
