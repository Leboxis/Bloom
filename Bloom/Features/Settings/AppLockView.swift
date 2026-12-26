import SwiftUI

struct AppLockView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        let lang = store.language

        VStack {
            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "faceid")
                    .font(.system(size: 52, weight: .light))
                    .foregroundStyle(BloomColors.accentInfo)

                Text(
                    store.settings.faceIDEnabled
                        ? L10n.t("Face ID is On", fr: "Face ID est activé", lang: lang)
                        : L10n.t("Face ID is Off", fr: "Face ID est désactivé", lang: lang)
                )
                .font(.system(size: 18, weight: .semibold))
                .foregroundStyle(BloomColors.textPrimary)

                Text(
                    store.settings.faceIDEnabled
                        ? L10n.t(
                            "Face ID is required every time you open Bloom. Disable it to skip the check on launch.",
                            fr: "Face ID est demandé à chaque ouverture de Bloom. Désactivez-le pour ouvrir l’app sans vérification.",
                            lang: lang
                        )
                        : L10n.t(
                            "Enable Face ID to require biometric authentication every time you open Bloom.",
                            fr: "Activez Face ID pour protéger l’accès à Bloom par authentification biométrique.",
                            lang: lang
                        )
                )
                .font(BloomTypography.bodySmall)
                .foregroundStyle(BloomColors.textSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(3)
                .frame(maxWidth: 280)
            }

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .navigationBarBackButtonHidden(true)
        .safeAreaInset(edge: .top) {
            ZStack {
                HStack {
                    CircularActionButton(
                        systemImage: "chevron.left",
                        accessibilityLabel: L10n.t("Back", fr: "Retour", lang: lang)
                    ) {
                        dismiss()
                    }
                    Spacer()
                }
                Text(L10n.t("App Lock", fr: "Verrouillage", lang: lang))
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: store.settings.faceIDEnabled
                    ? L10n.t("Disable Face ID", fr: "Désactiver Face ID", lang: lang)
                    : L10n.t("Enable Face ID", fr: "Activer Face ID", lang: lang)
            ) {
                store.toggleFaceID(!store.settings.faceIDEnabled)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
    }
}
