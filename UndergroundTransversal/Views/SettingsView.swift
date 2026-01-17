import SwiftUI

struct SettingsView: View {
    @Bindable var gameState: GameState

    @State private var contentOpacity: Double = 0
    @State private var contentOffset: CGFloat = 20

    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Background
                LinearGradient.menuBackgroundGradient
                    .ignoresSafeArea()

                VStack(spacing: 0) {
                    // Header
                    header
                        .padding(.top, geometry.safeAreaInsets.top + 10)

                    // Settings content
                    ScrollView(showsIndicators: false) {
                        VStack(spacing: 24) {
                            // Audio section
                            audioSection

                            // Graphics section
                            graphicsSection

                            // Controls section
                            controlsSection

                            // About section
                            aboutSection

                            // Danger zone
                            dangerZone
                        }
                        .padding(.horizontal, 20)
                        .padding(.top, 24)
                        .padding(.bottom, geometry.safeAreaInsets.bottom + 40)
                    }
                    .opacity(contentOpacity)
                    .offset(y: contentOffset)
                }
            }
        }
        .ignoresSafeArea()
        .onAppear {
            withAnimation(.easeOut(duration: 0.3).delay(0.1)) {
                contentOpacity = 1
                contentOffset = 0
            }
        }
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            // Back button
            Button(action: { gameState.goToMainMenu() }) {
                Image(systemName: "chevron.left")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
                    .background(Circle().fill(Color.white.opacity(0.15)))
            }

            Spacer()

            Text("SETTINGS")
                .font(.gameHeadline(24))
                .foregroundStyle(.white)

            Spacer()

            // Spacer for balance
            Color.clear.frame(width: 44, height: 44)
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Audio Section
    private var audioSection: some View {
        SettingsSection(title: "Audio", icon: "speaker.wave.3.fill", iconColor: .gameCyan) {
            VStack(spacing: 16) {
                SettingsToggle(
                    title: "Music",
                    icon: "music.note",
                    isOn: $gameState.musicEnabled,
                    color: .gamePurple
                )

                SettingsToggle(
                    title: "Sound Effects",
                    icon: "speaker.wave.2.fill",
                    isOn: $gameState.sfxEnabled,
                    color: .gameBlue
                )

                SettingsToggle(
                    title: "Haptic Feedback",
                    icon: "iphone.radiowaves.left.and.right",
                    isOn: $gameState.hapticEnabled,
                    color: .gameOrange
                )
            }
        }
    }

    // MARK: - Graphics Section
    private var graphicsSection: some View {
        SettingsSection(title: "Graphics", icon: "paintbrush.fill", iconColor: .gamePink) {
            VStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Quality")
                        .font(.gameBody(14))
                        .foregroundStyle(.white)

                    Picker("Quality", selection: $gameState.graphicsQuality) {
                        Text("Low").tag(0)
                        Text("Medium").tag(1)
                        Text("High").tag(2)
                    }
                    .pickerStyle(.segmented)
                    .colorMultiply(.gamePink)
                }

                HStack {
                    Image(systemName: "battery.100")
                        .foregroundStyle(.gameGreen)

                    Text("Higher quality uses more battery")
                        .font(.gameCaption(12))
                        .foregroundStyle(.gameTextSecondary)

                    Spacer()
                }
            }
        }
    }

    // MARK: - Controls Section
    private var controlsSection: some View {
        SettingsSection(title: "Controls", icon: "hand.draw.fill", iconColor: .gameGreen) {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Swipe Sensitivity")
                            .font(.gameBody(14))
                            .foregroundStyle(.white)

                        Text("How responsive swipes are")
                            .font(.gameCaption(11))
                            .foregroundStyle(.gameTextSecondary)
                    }

                    Spacer()

                    Text("Normal")
                        .font(.gameBody(14))
                        .foregroundStyle(.gameCyan)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(
                            Capsule()
                                .fill(Color.gameCyan.opacity(0.2))
                        )
                }

                Divider().background(Color.white.opacity(0.1))

                // Control hints
                VStack(spacing: 12) {
                    ControlHint(direction: "Swipe Left/Right", action: "Change Lane")
                    ControlHint(direction: "Swipe Up", action: "Jump")
                    ControlHint(direction: "Swipe Down", action: "Roll")
                }
            }
        }
    }

    // MARK: - About Section
    private var aboutSection: some View {
        SettingsSection(title: "About", icon: "info.circle.fill", iconColor: .gameYellow) {
            VStack(spacing: 12) {
                AboutRow(label: "Version", value: "1.0.0")
                AboutRow(label: "Build", value: "2024.01.16")

                Divider().background(Color.white.opacity(0.1))

                HStack(spacing: 16) {
                    SocialButton(icon: "star.fill", label: "Rate Us", color: .gameYellow) {
                        // Open App Store
                    }

                    SocialButton(icon: "square.and.arrow.up", label: "Share", color: .gameBlue) {
                        // Share app
                    }
                }
            }
        }
    }

    // MARK: - Danger Zone
    private var dangerZone: some View {
        SettingsSection(title: "Data", icon: "externaldrive.fill", iconColor: .gameRed) {
            VStack(spacing: 12) {
                Button(action: {
                    // Reset progress
                }) {
                    HStack {
                        Image(systemName: "arrow.counterclockwise")
                            .foregroundStyle(.gameRed)

                        Text("Reset All Progress")
                            .font(.gameBody(14))
                            .foregroundStyle(.gameRed)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(.gameTextMuted)
                    }
                    .padding(.vertical, 8)
                }
            }
        }
    }
}

// MARK: - Settings Section
struct SettingsSection<Content: View>: View {
    let title: String
    let icon: String
    let iconColor: Color
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Section header
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(iconColor)

                Text(title.uppercased())
                    .font(.gameCaption(12))
                    .foregroundStyle(.gameTextSecondary)
                    .tracking(2)
            }

            // Section content
            content
        }
        .gameCard(padding: 20, cornerRadius: 20)
    }
}

// MARK: - Settings Toggle
struct SettingsToggle: View {
    let title: String
    let icon: String
    @Binding var isOn: Bool
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: icon)
                .font(.system(size: 18))
                .foregroundStyle(color)
                .frame(width: 30)

            Text(title)
                .font(.gameBody(14))
                .foregroundStyle(.white)

            Spacer()

            Toggle("", isOn: $isOn)
                .labelsHidden()
                .tint(color)
        }
    }
}

// MARK: - Control Hint
struct ControlHint: View {
    let direction: String
    let action: String

    var body: some View {
        HStack {
            Text(direction)
                .font(.gameCaption(12))
                .foregroundStyle(.gameTextSecondary)

            Spacer()

            Text(action)
                .font(.gameBody(12))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - About Row
struct AboutRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.gameBody(14))
                .foregroundStyle(.gameTextSecondary)

            Spacer()

            Text(value)
                .font(.gameBody(14))
                .foregroundStyle(.white)
        }
    }
}

// MARK: - Social Button
struct SocialButton: View {
    let icon: String
    let label: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(color)

                Text(label)
                    .font(.gameCaption(11))
                    .foregroundStyle(.gameTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 12)
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(color.opacity(0.1))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(color.opacity(0.3), lineWidth: 1)
                    )
            )
        }
        .buttonStyle(.plain)
    }
}

#Preview {
    SettingsView(gameState: GameState())
}
