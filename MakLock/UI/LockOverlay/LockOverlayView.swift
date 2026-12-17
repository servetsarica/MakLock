import SwiftUI

/// The lock overlay UI: blur background with centered unlock card.
/// Touch ID triggers automatically on appear — no user interaction needed for the happy path.
struct LockOverlayView: View {
    let appName: String
    let bundleIdentifier: String
    let isPrimary: Bool
    let onDismiss: () -> Void
    let onCancel: () -> Void

    @ObservedObject private var localization = LocalizationManager.shared

    @State private var isVisible = false
    @State private var showPasswordInput = false
    @State private var authState: AuthState = .authenticating
    @State private var errorMessage: String?

    private enum AuthState {
        case authenticating
        case waitingForUser
    }

    var body: some View {
        ZStack {
            if showPasswordInput {
                PasswordInputView(
                    onSuccess: {
                        onDismiss()
                    },
                    onCancel: {
                        showPasswordInput = false
                    }
                )
                .transition(.opacity)
            } else {
                // Unlock card
                VStack(spacing: 18) {
                    // App icon
                    AppIconView(bundleIdentifier: bundleIdentifier, size: 64)

                    // Title
                    Text("\(appName) is Locked")
                        .font(MakLockTypography.largeTitle)
                        .foregroundColor(MakLockColors.textPrimary)

                    if authState == .authenticating {
                        // Touch ID in progress
                        ProgressView()
                            .controlSize(.regular)
                            .padding(.top, 4)

                        Text("Authenticating...")
                            .font(MakLockTypography.body)
                            .foregroundColor(MakLockColors.textSecondary)
                    } else {
                        // Touch ID failed or cancelled — show options
                        if let errorMessage {
                            Text(errorMessage)
                                .font(MakLockTypography.caption)
                                .foregroundColor(MakLockColors.error)
                        }

                        PrimaryButton("Try Again", icon: "touchid") {
                            attemptTouchID()
                        }
                        .padding(.top, 4)

                        SecondaryButton("Use Password Instead") {
                            OverlayWindowService.shared.enableKeyboardInput()
                            withAnimation(MakLockAnimations.standard) {
                                showPasswordInput = true
                            }
                        }
                    }

                    Button("Cancel") {
                        onCancel()
                    }
                    .buttonStyle(.plain)
                    .font(MakLockTypography.caption)
                    .foregroundColor(MakLockColors.textSecondary)
                    .padding(.top, 4)

                    // Dev mode skip button
                    #if DEBUG
                    Button("Skip (Dev)") {
                        onDismiss()
                    }
                    .font(MakLockTypography.caption)
                    .foregroundColor(MakLockColors.error)
                    .padding(.top, 4)
                    #endif
                }
                .frame(width: 340)
                .padding(32)
                .background(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .fill(MakLockColors.cardDark)
                        .overlay(
                            RoundedRectangle(cornerRadius: 16, style: .continuous)
                                .stroke(Color.white.opacity(0.12), lineWidth: 1)
                        )
                        .shadow(color: .black.opacity(0.45), radius: 20, y: 8)
                )
                .scaleEffect(isVisible ? 1.0 : 0.9)
                .opacity(isVisible ? 1.0 : 0.0)
                .transition(.opacity)
            }
        }
        .frame(width: LockOverlayWindow.windowSize.width, height: LockOverlayWindow.windowSize.height)
        .environment(\.locale, localization.locale)
        .onAppear {
            withAnimation(MakLockAnimations.overlayAppear) {
                isVisible = true
            }
            // Only the primary screen triggers Touch ID (prevents duplicate system prompts)
            if isPrimary {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    attemptTouchID()
                }
            }
        }
    }

    private func attemptTouchID() {
        authState = .authenticating
        errorMessage = nil

        // Lower overlay level and pass through mouse so system Touch ID dialog gets full focus
        OverlayWindowService.shared.setTouchIDMode(true)

        AuthenticationService.shared.authenticateWithTouchID(
            reason: String(localized: "Unlock \(appName)")
        ) { result in
            // Restore overlay level and mouse capture
            OverlayWindowService.shared.setTouchIDMode(false)

            switch result {
            case .success:
                onDismiss()
            case .failure(let error):
                authState = .waitingForUser
                errorMessage = error.localizedDescription
            case .cancelled:
                authState = .waitingForUser
            }
        }
    }
}
