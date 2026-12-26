import SwiftUI

struct AppLockView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack {
            Spacer()

            VStack(spacing: 16) {
                Image(systemName: "faceid")
                    .font(.system(size: 52, weight: .light))
                    .foregroundStyle(BloomColors.accentInfo)

                Text(store.settings.faceIDEnabled ? "Face ID is On" : "Face ID is Off")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(BloomColors.textPrimary)

                Text(
                    store.settings.faceIDEnabled
                        ? "Face ID is required every time you open Bloom. Disable it to skip the check on launch."
                        : "Enable Face ID to require biometric authentication every time you open Bloom."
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
                    CircularActionButton(systemImage: "chevron.left", accessibilityLabel: "Back") {
                        dismiss()
                    }
                    Spacer()
                }
                Text("App Lock")
                    .font(BloomTypography.navTitle)
                    .foregroundStyle(BloomColors.textPrimary)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 10)
            .background(BloomColors.bgCanvas)
        }
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: store.settings.faceIDEnabled ? "Disable Face ID" : "Enable Face ID"
            ) {
                store.toggleFaceID(!store.settings.faceIDEnabled)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
    }
}
