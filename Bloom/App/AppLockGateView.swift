import SwiftUI

struct AppLockGateView: View {
    @Environment(CycleStore.self) private var store

    var body: some View {
        VStack(spacing: 20) {
            Spacer()

            BloomLogoBadge(size: 56)

            Image(systemName: "faceid")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(BloomColors.accentInfo)
                .padding(.top, 8)

            Text("Bloom is Locked")
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text("Authenticate with Face ID to access your private cycle records.")
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .multilineTextAlignment(.center)
                .frame(maxWidth: 270)

            if let error = store.lastAuthError {
                Text(error)
                    .font(BloomTypography.micro)
                    .foregroundStyle(BloomColors.accentDanger)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 24)
            }

            Spacer()

            PrimaryCTAButton(title: "Unlock with Face ID") {
                Task {
                    await store.authenticateWithBiometrics()
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .task {
            await store.authenticateWithBiometrics()
        }
    }
}
