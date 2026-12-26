import SwiftUI

struct AppLockGateView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var needsAutoAuth = true

    var body: some View {
        let lang = store.language

        VStack(spacing: 20) {
            Spacer()

            BloomLogoBadge(size: 64)

            Image(systemName: "faceid")
                .font(.system(size: 48, weight: .light))
                .foregroundStyle(BloomColors.accentInfo)
                .padding(.top, 8)

            Text(L10n.t("Bloom is Locked", fr: "Bloom est verrouillé", lang: lang))
                .font(BloomTypography.modalHeader)
                .foregroundStyle(BloomColors.textPrimary)

            Text(L10n.t(
                "Authenticate with Face ID to access your private cycle records.",
                fr: "Authentifiez-vous avec Face ID pour accéder à vos données privées de cycle.",
                lang: lang
            ))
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

            PrimaryCTAButton(title: L10n.t("Unlock with Face ID", fr: "Déverrouiller avec Face ID", lang: lang)) {
                Task {
                    await store.authenticateWithBiometrics()
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .bloomCanvasBackground()
        .onChange(of: scenePhase) { _, newPhase in
            if newPhase == .background {
                needsAutoAuth = true
            }
        }
        .task(id: scenePhase) {
            guard scenePhase == .active, needsAutoAuth else { return }
            needsAutoAuth = false
            await store.authenticateWithBiometrics()
        }
    }
}
