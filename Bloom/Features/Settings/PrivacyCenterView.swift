import SwiftUI

struct PrivacyCenterView: View {
    @Environment(CycleStore.self) private var store

    @State private var isImporting = false
    @State private var showResetConfirmation = false

    private var lang: AppLanguage { store.language }

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(L10n.t("Local analysis", fr: "Analyses locales", lang: lang))
                            .font(BloomTypography.bodyLarge)
                            .foregroundStyle(BloomColors.textPrimary)
                        Text(L10n.t(
                            "\(store.records.count) days · \(store.records.values.filter { $0.ovulation != nil }.count) ovulation clues",
                            fr: "\(store.records.count) jours · \(store.records.values.filter { $0.ovulation != nil }.count) indices d’ovulation",
                            lang: lang
                        ))
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                    }
                    Spacer()
                    InfoButton(content: EvidenceTopic.privacy.content(lang: lang))
                }
                .padding(16)
                .bloomCard(cornerRadius: BloomGeometry.cardRadius)

                VStack(alignment: .leading, spacing: 12) {
                    HStack {
                        Text(L10n.t("Apple Health", fr: "Apple Santé", lang: lang))
                            .font(BloomTypography.bodyLarge)
                            .foregroundStyle(BloomColors.textPrimary)
                        Spacer()
                        InfoButton(content: EvidenceTopic.healthKit.content(lang: lang))
                    }

                    PrimaryCTAButton(
                        title: L10n.t("Import temperatures", fr: "Importer les températures", lang: lang),
                        isDisabled: isImporting
                    ) {
                        Task {
                            isImporting = true
                            await store.importHealthKitData()
                            isImporting = false
                        }
                    }

                    if isImporting {
                        ProgressView()
                            .frame(maxWidth: .infinity)
                    }
                    if let count = store.lastHealthKitImportCount {
                        Text(L10n.t("\(count) clues added", fr: "\(count) indices ajoutés", lang: lang))
                            .font(BloomTypography.caption)
                            .foregroundStyle(BloomColors.accentFertile)
                    }
                    if let error = store.lastHealthKitError {
                        Text(error)
                            .font(BloomTypography.caption)
                            .foregroundStyle(BloomColors.accentDanger)
                    }
                }
                .padding(16)
                .bloomCard(cornerRadius: BloomGeometry.cardRadius)

                ShareLink(item: store.exportJSONString()) {
                    Label(L10n.t("Export my data", fr: "Exporter mes données", lang: lang), systemImage: "square.and.arrow.up")
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.textPrimary)
                        .frame(maxWidth: .infinity)
                        .frame(height: BloomGeometry.ctaHeight)
                        .bloomCard(cornerRadius: BloomGeometry.ctaRadius)
                }

                Button {
                    showResetConfirmation = true
                } label: {
                    Text(L10n.t("Delete all data", fr: "Supprimer toutes les données", lang: lang))
                        .font(BloomTypography.bodyMedium)
                        .foregroundStyle(BloomColors.accentDanger)
                        .frame(maxWidth: .infinity)
                        .frame(height: 44)
                }
                .confirmationDialog(
                    L10n.t("Delete all data?", fr: "Supprimer toutes les données ?", lang: lang),
                    isPresented: $showResetConfirmation,
                    titleVisibility: .visible
                ) {
                    Button(L10n.t("Delete", fr: "Supprimer", lang: lang), role: .destructive) {
                        store.resetAllData()
                    }
                    Button(L10n.t("Cancel", fr: "Annuler", lang: lang), role: .cancel) {}
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 20)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .navigationTitle(L10n.t("Privacy", fr: "Confidentialité", lang: lang))
        .navigationBarTitleDisplayMode(.inline)
    }
}
