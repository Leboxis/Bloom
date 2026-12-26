import SwiftUI
import UniformTypeIdentifiers

struct SettingsView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var searchText: String = ""
    @State private var showResetConfirmation = false
    @State private var showDeleteConfirmation = false
    @State private var showImportImporter = false
    @State private var showImportConfirmation = false
    @State private var pendingImportJSON: String?
    @State private var activeModal: SettingsModal?
    @State private var infoAlertTitle: String?
    @State private var infoAlertMessage: String = ""

    enum SettingsModal: Identifiable {
        case exportBackup
        case doctorsReport
        case messages
        var id: Int { hashValue }
    }

    private var lang: AppLanguage { store.language }

    private func matches(_ keywords: String...) -> Bool {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return true }
        return keywords.contains { $0.lowercased().contains(query) }
    }

    var body: some View {
        @Bindable var bindableStore = store

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    searchBar

                    if searchText.isEmpty {
                        supportBanner
                    }

                    // Account & Security
                    if matches("App Security", "Face ID", "Sécurité", "Compte", "Verrouillage") {
                        settingsSection(L10n.t("Account & Security", fr: "Compte & Sécurité", lang: lang)) {
                            NavigationLink {
                                AppLockView()
                            } label: {
                                settingsNavRow(
                                    icon: "faceid",
                                    color: BloomColors.accentInfo,
                                    title: L10n.t("App Security", fr: "Sécurité de l’app", lang: lang),
                                    subtitle: store.settings.faceIDEnabled
                                        ? L10n.t("Secured with Face ID", fr: "Protégé par Face ID", lang: lang)
                                        : L10n.t("Off", fr: "Désactivé", lang: lang)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // My Data
                    if matches("Manage Profiles", "Apple Health", "Backup", "Export", "Privacy", "Données", "Profils", "Santé", "Exporter", "Confidentialité") {
                        settingsSection(L10n.t("My Data", fr: "Mes données", lang: lang)) {
                            settingsActionRow(
                                icon: "person.2.fill",
                                color: BloomColors.accentFertile,
                                title: L10n.t("Manage Profiles", fr: "Gérer les profils", lang: lang),
                                trailingText: store.settings.activeProfileName
                            ) {
                                presentInfo(
                                    L10n.t("Manage Profiles", fr: "Gérer les profils", lang: lang),
                                    L10n.t(
                                        "Active local profile: \(store.settings.activeProfileName). All profiles remain encrypted on this device.",
                                        fr: "Profil local actif : \(store.settings.activeProfileName). Toutes les données restent chiffrées sur cet appareil.",
                                        lang: lang
                                    )
                                )
                            }
                            divider
                            NavigationLink {
                                PrivacyCenterView()
                            } label: {
                                settingsNavRow(
                                    icon: "lock.shield.fill",
                                    color: BloomColors.accentFertile,
                                    title: L10n.t("Privacy & Health", fr: "Confidentialité & Santé", lang: lang)
                                )
                            }
                            .buttonStyle(.plain)
                            divider
                            settingsActionRow(
                                icon: "doc.text.fill",
                                color: BloomColors.accentFertile,
                                title: L10n.t("Import from Bloom Backup", fr: "Importer une sauvegarde Bloom", lang: lang)
                            ) {
                                showImportImporter = true
                            }
                            divider
                            settingsActionRow(
                                icon: "square.and.arrow.up",
                                color: BloomColors.accentFertile,
                                title: L10n.t("Export My Data", fr: "Exporter mes données", lang: lang)
                            ) {
                                activeModal = .exportBackup
                            }
                        }
                    }

                    // Health Profile
                    if matches("Download Doctors Report", "Health Profile", "Médecin", "Rapport", "Santé") {
                        settingsSection(L10n.t("Health Profile", fr: "Profil santé", lang: lang)) {
                            settingsActionRow(
                                icon: "doc.text",
                                color: BloomColors.accentBleed,
                                title: L10n.t("Download Doctors Report", fr: "Télécharger le rapport médical", lang: lang)
                            ) {
                                activeModal = .doctorsReport
                            }
                        }
                    }

                    // App Preferences
                    if matches("Language", "Langue", "Calendar Style", "Calendrier", "Light Mode", "Dark Mode", "Sombre", "Clair", "Haptic", "Vibration", "Data Options", "Context", "Contexte", "Messages", "Préférences") {
                        settingsSection(L10n.t("App Preferences", fr: "Préférences", lang: lang)) {
                            settingsActionRow(
                                icon: "globe",
                                color: BloomColors.accentPrefs,
                                title: L10n.t("Language", fr: "Langue", lang: lang),
                                trailingText: store.language.rawValue
                            ) {
                                store.settings.languageName = (store.language == .en) ? AppLanguage.fr.rawValue : AppLanguage.en.rawValue
                                HapticManager.selection(enabled: store.settings.hapticsEnabled)
                                store.save()
                            }
                            divider
                            NavigationLink {
                                CalendarStylePickerView()
                            } label: {
                                settingsNavRow(
                                    icon: "calendar",
                                    color: BloomColors.accentPrefs,
                                    title: L10n.t("Calendar Style", fr: "Style du calendrier", lang: lang),
                                    trailingText: store.settings.calendarStyle.localizedTitle(lang: lang)
                                )
                            }
                            .buttonStyle(.plain)
                            divider
                            settingsToggleRow(
                                icon: store.settings.isDarkMode ? "moon.fill" : "sun.max.fill",
                                color: BloomColors.accentPrefs,
                                title: store.settings.isDarkMode
                                    ? L10n.t("Dark Mode", fr: "Mode sombre", lang: lang)
                                    : L10n.t("Light Mode", fr: "Mode clair", lang: lang),
                                isOn: $bindableStore.settings.isDarkMode
                            )
                            .onChange(of: store.settings.isDarkMode) {
                                store.save()
                            }
                            divider
                            settingsToggleRow(
                                icon: "iphone.radiowaves.left.and.right",
                                color: BloomColors.accentPrefs,
                                title: L10n.t("Haptic Feedback", fr: "Retours haptiques", lang: lang),
                                isOn: $bindableStore.settings.hapticsEnabled
                            )
                            .onChange(of: store.settings.hapticsEnabled) {
                                store.save()
                            }
                            divider
                            NavigationLink {
                                DataOptionsView()
                            } label: {
                                settingsNavRow(
                                    icon: "slider.horizontal.3",
                                    color: BloomColors.accentPrefs,
                                    title: L10n.t("Manage Data Options", fr: "Options de cycle", lang: lang)
                                )
                            }
                            .buttonStyle(.plain)
                            divider
                            NavigationLink {
                                CycleContextView()
                            } label: {
                                settingsNavRow(
                                    icon: "person.crop.circle",
                                    color: BloomColors.accentPrefs,
                                    title: L10n.t("Context & goals", fr: "Contexte & objectifs", lang: lang),
                                    trailingText: store.preferences.trackingGoal.localizedTitle(lang: lang)
                                )
                            }
                            .buttonStyle(.plain)
                            divider
                            settingsActionRow(
                                icon: "envelope.fill",
                                color: BloomColors.accentPrefs,
                                title: L10n.t("App Messages", fr: "Messages", lang: lang)
                            ) {
                                activeModal = .messages
                            }
                        }
                    }

                    // Support
                    if matches("Help", "Contact Us", "Support", "Aide", "Contacter") {
                        settingsSection(L10n.t("Support", fr: "Assistance", lang: lang)) {
                            settingsActionRow(
                                icon: "questionmark.circle",
                                color: BloomColors.accentFertile,
                                title: L10n.t("Help", fr: "Aide", lang: lang)
                            ) {
                                presentInfo(
                                    L10n.t("Help", fr: "Aide", lang: lang),
                                    L10n.t(
                                        "Tap any day in the Calendar tab to view or edit period, intimacy, symptom, and note logs.",
                                        fr: "Touchez n’importe quel jour du calendrier pour consulter ou enregistrer règles, symptômes, intimité et notes.",
                                        lang: lang
                                    )
                                )
                            }
                            divider
                            settingsActionRow(
                                icon: "bubble.left.fill",
                                color: BloomColors.accentFertile,
                                title: L10n.t("Contact Us", fr: "Nous contacter", lang: lang)
                            ) {
                                presentInfo(
                                    L10n.t("Contact Us", fr: "Nous contacter", lang: lang),
                                    L10n.t(
                                        "Reach our independent team anytime at support@bloom.app.",
                                        fr: "Contactez notre équipe indépendante à tout moment : support@bloom.app.",
                                        lang: lang
                                    )
                                )
                            }
                        }
                    }

                    // About
                    if matches("About Bloom", "About", "À propos", "Sources", "Sciences") {
                        settingsSection(L10n.t("About", fr: "À propos", lang: lang)) {
                            NavigationLink {
                                AboutBloomView()
                            } label: {
                                HStack(spacing: 12) {
                                    BloomLogoBadge()
                                    Text(L10n.t("About Bloom", fr: "À propos de Bloom", lang: lang))
                                        .font(BloomTypography.bodyMedium)
                                        .foregroundStyle(BloomColors.textPrimary)
                                    Spacer()
                                    chevron
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)
                            divider
                            NavigationLink {
                                EvidenceCenterView()
                            } label: {
                                settingsNavRow(
                                    icon: "book.fill",
                                    color: BloomColors.accentInfo,
                                    title: L10n.t("Scientific sources", fr: "Sources scientifiques", lang: lang)
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Legal
                    if matches("Privacy Policy", "Terms", "EULA", "Legal", "Confidentialité", "Conditions", "Légal") {
                        settingsSection(L10n.t("Legal", fr: "Mentions légales", lang: lang)) {
                            settingsActionRow(
                                icon: "hand.raised.fill",
                                color: BloomColors.neutralBadge,
                                title: L10n.t("Privacy Policy", fr: "Politique de confidentialité", lang: lang)
                            ) {
                                presentInfo(
                                    L10n.t("Privacy Policy", fr: "Politique de confidentialité", lang: lang),
                                    L10n.t(
                                        "Bloom collects zero personal data. Everything stays encrypted locally on your device.",
                                        fr: "Bloom ne collecte aucune donnée personnelle. Tout reste chiffré localement sur votre appareil.",
                                        lang: lang
                                    )
                                )
                            }
                            divider
                            settingsActionRow(
                                icon: "doc.plaintext",
                                color: BloomColors.neutralBadge,
                                title: L10n.t("Terms of Service", fr: "Conditions d’utilisation", lang: lang)
                            ) {
                                presentInfo(
                                    L10n.t("Terms of Service", fr: "Conditions d’utilisation", lang: lang),
                                    L10n.t(
                                        "Bloom is provided for personal cycle awareness and is not a medical or contraceptive tool.",
                                        fr: "Bloom est un outil de suivi personnel et ne remplace ni un avis médical ni une contraception.",
                                        lang: lang
                                    )
                                )
                            }
                            divider
                            settingsActionRow(
                                icon: "checkmark.seal",
                                color: BloomColors.neutralBadge,
                                title: L10n.t("End User License Agreement", fr: "Contrat de licence (CLUF)", lang: lang)
                            ) {
                                presentInfo(
                                    "CLUF / EULA",
                                    L10n.t(
                                        "Standard Apple Licensed Application End User License Agreement applies.",
                                        fr: "Le contrat de licence standard d’Apple s’applique.",
                                        lang: lang
                                    )
                                )
                            }
                        }
                    }

                    // Danger Zone
                    if matches("Reset All Data", "Delete Account", "Danger", "Réinitialiser", "Supprimer") {
                        settingsSection(L10n.t("Danger Zone", fr: "Zone sensible", lang: lang)) {
                            settingsDangerRow(
                                icon: "arrow.counterclockwise",
                                title: L10n.t("Reset All Data", fr: "Réinitialiser toutes les données", lang: lang)
                            ) {
                                showResetConfirmation = true
                            }
                            divider
                            settingsDangerRow(
                                icon: "trash",
                                title: L10n.t("Delete Account", fr: "Supprimer le profil local", lang: lang)
                            ) {
                                showDeleteConfirmation = true
                            }
                        }
                    }
                }
                .padding(.horizontal, BloomGeometry.horizontalPadding)
                .padding(.bottom, 32)
            }
            .background(BloomColors.bgCanvas.ignoresSafeArea())
            .safeAreaInset(edge: .top) {
                ZStack {
                    HStack {
                        CircularActionButton(
                            systemImage: "xmark",
                            accessibilityLabel: L10n.t("Close", fr: "Fermer", lang: lang)
                        ) {
                            dismiss()
                        }
                        Spacer()
                    }
                    Text(L10n.t("Settings", fr: "Réglages", lang: lang))
                        .font(BloomTypography.navTitle)
                        .foregroundStyle(BloomColors.textPrimary)
                }
                .padding(.horizontal, BloomGeometry.horizontalPadding)
                .padding(.vertical, 10)
                .background(BloomColors.bgCanvas)
            }
            .confirmationDialog(
                L10n.t("Reset all logged cycle data?", fr: "Réinitialiser toutes les données enregistrées ?", lang: lang),
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button(L10n.t("Reset All Data", fr: "Tout réinitialiser", lang: lang), role: .destructive) {
                    store.resetAllData()
                }
                Button(L10n.t("Cancel", fr: "Annuler", lang: lang), role: .cancel) {}
            } message: {
                Text(L10n.t(
                    "This permanently erases all local cycle records and ovulation clues.",
                    fr: "Cette action efface définitivement vos cycles et indices d’ovulation locaux.",
                    lang: lang
                ))
            }
            .confirmationDialog(
                L10n.t("Delete local profile and all data?", fr: "Supprimer le profil local et toutes les données ?", lang: lang),
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button(L10n.t("Delete Account", fr: "Supprimer", lang: lang), role: .destructive) {
                    store.resetAllData()
                }
                Button(L10n.t("Cancel", fr: "Annuler", lang: lang), role: .cancel) {}
            } message: {
                Text(L10n.t(
                    "Bloom stores no server account. This deletes your local profile and resets the app.",
                    fr: "Bloom ne stocke aucun compte serveur. Cela supprime votre profil local et réinitialise l’app.",
                    lang: lang
                ))
            }
            .confirmationDialog(
                L10n.t("Import this backup?", fr: "Importer cette sauvegarde ?", lang: lang),
                isPresented: $showImportConfirmation,
                titleVisibility: .visible
            ) {
                Button(L10n.t("Replace local data", fr: "Remplacer les données locales", lang: lang), role: .destructive) {
                    importPendingBackup()
                }
                Button(L10n.t("Cancel", fr: "Annuler", lang: lang), role: .cancel) {
                    pendingImportJSON = nil
                }
            } message: {
                Text(L10n.t(
                    "Your current local data will be replaced.",
                    fr: "Vos données locales actuelles seront remplacées.",
                    lang: lang
                ))
            }
            .fileImporter(
                isPresented: $showImportImporter,
                allowedContentTypes: [.json]
            ) { result in
                prepareBackupImport(result)
            }
            .alert(
                infoAlertTitle ?? "",
                isPresented: Binding(
                    get: { infoAlertTitle != nil },
                    set: { if !$0 { infoAlertTitle = nil } }
                )
            ) {
                Button("OK", role: .cancel) {}
            } message: {
                Text(infoAlertMessage)
            }
            .sheet(item: $activeModal) { modal in
                switch modal {
                case .exportBackup: ExportBackupSheet()
                case .doctorsReport: DoctorsReportSheet()
                case .messages: AppMessagesSheet()
                }
            }
        }
    }

    // MARK: - Subviews

    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(BloomColors.textSecondary)

            TextField(L10n.t("Search settings...", fr: "Rechercher dans les réglages...", lang: lang), text: $searchText)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textPrimary)

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(BloomColors.textTertiary)
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 14)
        .frame(height: 44)
        .background(
            BloomColors.bgCardSecondary,
            in: RoundedRectangle(cornerRadius: BloomGeometry.rowRadius, style: .continuous)
        )
    }

    private var supportBanner: some View {
        Button {
            presentInfo(
                L10n.t("Support Our Team", fr: "Soutenir l’équipe", lang: lang),
                L10n.t(
                    "Thank you for supporting independent, privacy-first health software.",
                    fr: "Merci de soutenir un projet indépendant respectueux de votre vie privée.",
                    lang: lang
                )
            )
        } label: {
            HStack(spacing: 14) {
                ZStack {
                    Circle()
                        .fill(Color.white.opacity(0.18))
                        .frame(width: 44, height: 44)

                    Image(systemName: "heart.fill")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.95))
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(L10n.t("Support Our Team", fr: "Soutenir l’équipe", lang: lang))
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.white)

                    Text(L10n.t("Enjoying Bloom? Help keep us going", fr: "Vous aimez Bloom ? Aidez-nous à continuer", lang: lang))
                        .font(BloomTypography.caption)
                        .foregroundStyle(Color.white.opacity(0.8))
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.white.opacity(0.75))
            }
            .padding(18)
            .background(
                BloomColors.accentBleed,
                in: RoundedRectangle(cornerRadius: BloomGeometry.cardRadius, style: .continuous)
            )
        }
        .buttonStyle(.plain)
    }

    private func settingsSection<Content: View>(_ title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(BloomColors.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 0) {
                content()
            }
            .bloomCard(cornerRadius: BloomGeometry.cardRadius)
        }
    }

    private func settingsNavRow(
        icon: String,
        color: Color,
        title: String,
        subtitle: String? = nil,
        trailingText: String? = nil
    ) -> some View {
        HStack(spacing: 12) {
            IconBadgeView(systemImage: icon, color: color, style: .solid)

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                if let subtitle {
                    Text(subtitle)
                        .font(BloomTypography.micro)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }

            Spacer()

            if let trailingText {
                Text(trailingText)
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)
            }

            chevron
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 12)
        .contentShape(Rectangle())
    }

    private func settingsActionRow(
        icon: String,
        color: Color,
        title: String,
        trailingText: String? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            settingsNavRow(icon: icon, color: color, title: title, trailingText: trailingText)
        }
        .buttonStyle(.plain)
    }

    private func settingsToggleRow(
        icon: String,
        color: Color,
        title: String,
        isOn: Binding<Bool>
    ) -> some View {
        HStack(spacing: 12) {
            IconBadgeView(systemImage: icon, color: color, style: .solid)

            Text(title)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textPrimary)

            Spacer()

            Toggle("", isOn: isOn)
                .labelsHidden()
                .tint(BloomColors.accentBleed)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
    }

    private func settingsDangerRow(icon: String, title: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                IconBadgeView(systemImage: icon, color: BloomColors.accentDanger, style: .tinted)

                Text(title)
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.accentDanger)

                Spacer()

                chevron
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var divider: some View {
        Divider()
            .overlay(BloomColors.borderSubtle)
            .padding(.leading, 58)
    }

    private var chevron: some View {
        Image(systemName: "chevron.right")
            .font(.system(size: 12, weight: .semibold))
            .foregroundStyle(BloomColors.textTertiary)
    }

    private func prepareBackupImport(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            let isSecurityScoped = url.startAccessingSecurityScopedResource()
            defer {
                if isSecurityScoped {
                    url.stopAccessingSecurityScopedResource()
                }
            }
            do {
                pendingImportJSON = try String(contentsOf: url, encoding: .utf8)
                showImportConfirmation = true
            } catch {
                presentInfo(
                    L10n.t("Import failed", fr: "Échec de l’import", lang: lang),
                    error.localizedDescription
                )
            }
        case .failure(let error):
            presentInfo(
                L10n.t("Import failed", fr: "Échec de l’import", lang: lang),
                error.localizedDescription
            )
        }
    }

    private func importPendingBackup() {
        guard let pendingImportJSON else { return }
        do {
            try store.importJSONString(pendingImportJSON)
            self.pendingImportJSON = nil
            presentInfo(
                L10n.t("Backup imported", fr: "Sauvegarde importée", lang: lang),
                L10n.t("Your local data is up to date.", fr: "Vos données locales sont à jour.", lang: lang)
            )
        } catch {
            presentInfo(
                L10n.t("Invalid Bloom backup", fr: "Sauvegarde Bloom invalide", lang: lang),
                error.localizedDescription
            )
        }
    }

    private func presentInfo(_ title: String, _ message: String) {
        infoAlertTitle = title
        infoAlertMessage = message
    }
}
