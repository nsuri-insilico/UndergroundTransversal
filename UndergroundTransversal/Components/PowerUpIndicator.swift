import SwiftUI

struct PowerUpIndicator: View {
    let powerUp: PowerUpType
    let remainingTime: TimeInterval
    let totalDuration: TimeInterval

    @State private var isFlashing = false

    private var progress: Double {
        remainingTime / totalDuration
    }

    private var isLow: Bool {
        remainingTime < 3.0
    }

    var body: some View {
        HStack(spacing: 8) {
            // Icon with circular progress
            ZStack {
                Circle()
                    .stroke(Color.white.opacity(0.2), lineWidth: 3)
                    .frame(width: 40, height: 40)

                Circle()
                    .trim(from: 0, to: progress)
                    .stroke(powerUp.color, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                    .frame(width: 40, height: 40)
                    .rotationEffect(.degrees(-90))

                Image(systemName: powerUp.icon)
                    .font(.system(size: 18, weight: .bold))
                    .foregroundStyle(powerUp.color)
                    .opacity(isFlashing && isLow ? 0.5 : 1.0)
            }

            // Name and time
            VStack(alignment: .leading, spacing: 2) {
                Text(powerUp.rawValue)
                    .font(.gameBody(12))
                    .foregroundStyle(.white)

                Text(formatTime(remainingTime))
                    .font(.gameCaption(10))
                    .foregroundStyle(isLow ? .gameRed : .gameTextSecondary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(powerUp.color.opacity(0.2))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(powerUp.color.opacity(0.5), lineWidth: 1)
                )
        )
        .onAppear {
            if isLow {
                startFlashing()
            }
        }
        .onChange(of: isLow) { _, newValue in
            if newValue {
                startFlashing()
            }
        }
    }

    private func formatTime(_ time: TimeInterval) -> String {
        let seconds = Int(time)
        return "\(seconds)s"
    }

    private func startFlashing() {
        withAnimation(.easeInOut(duration: 0.3).repeatForever(autoreverses: true)) {
            isFlashing = true
        }
    }
}

// MARK: - Active Power-Ups Stack
struct ActivePowerUpsView: View {
    let powerUps: [PowerUpType: TimeInterval]
    let totalDurations: [PowerUpType: TimeInterval]

    var body: some View {
        VStack(alignment: .trailing, spacing: 8) {
            ForEach(Array(powerUps.keys), id: \.self) { powerUp in
                if let remaining = powerUps[powerUp],
                   let total = totalDurations[powerUp] {
                    PowerUpIndicator(
                        powerUp: powerUp,
                        remainingTime: remaining,
                        totalDuration: total
                    )
                    .transition(.move(edge: .trailing).combined(with: .opacity))
                }
            }
        }
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: powerUps.count)
    }
}

#Preview {
    ZStack {
        Color.gameBackground.ignoresSafeArea()
        VStack(spacing: 20) {
            PowerUpIndicator(powerUp: .magnet, remainingTime: 8.5, totalDuration: 10)
            PowerUpIndicator(powerUp: .jetpack, remainingTime: 2.0, totalDuration: 10)
            PowerUpIndicator(powerUp: .multiplier, remainingTime: 15, totalDuration: 20)
            PowerUpIndicator(powerUp: .shield, remainingTime: 5, totalDuration: 5)
        }
    }
}
