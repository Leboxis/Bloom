import SwiftUI

struct SettingsView: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss

    @State private var searchText: String = ""
    @State private var showResetConfirmation = false
    @State private var showDeleteConfirmation = false
    @State private var activeModal: SettingsModal?
    @State private var infoAlertTitle: String?
    @State private var infoAlertMessage: String = ""

    enum SettingsModal: Identifiable {
        case exportBackup
        case doctorsReport
        case messages
        var id: Int { hashValue }
    }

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
                    if matches("App Security", "Face ID", "Account", "Security", "Lock") {
                        settingsSection("Account & Security") {
                            NavigationLink {
                                AppLockView()
                            } label: {
                                settingsNavRow(
                                    icon: "faceid",
                                    color: BloomColors.accentInfo,
                                    title: "App Security",
                                    subtitle: store.settings.faceIDEnabled ? "Secured with Face ID" : "Off"
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // My Data
                    if matches("Manage Profiles", "Import from Apple Health", "Import from Bloom Backup", "Export My Data", "My Data") {
                        settingsSection("My Data") {
                            settingsActionRow(icon: "person.2.fill", color: BloomColors.accentFertile, title: "Manage Profiles", trailingText: store.settings.activeProfileName) {
                                presentInfo("Manage Profiles", "Active local profile: \(store.settings.activeProfileName). All profiles remain encrypted on this device.")
                            }
                            divider
                            settingsActionRow(icon: "apple.logo", color: BloomColors.accentFertile, title: "Import from Apple Health") {
                                presentInfo("Apple Health", "Grant HealthKit menstrual cycle read access in iOS Settings to import past cycle entries.")
                            }
                            divider
                            settingsActionRow(icon: "doc.text.fill", color: BloomColors.accentFertile, title: "Import from Bloom Backup") {
                                presentInfo("Import Backup", "Paste or select a Bloom JSON backup file exported from this device.")
                            }
                            divider
                            settingsActionRow(icon: "square.and.arrow.up", color: BloomColors.accentFertile, title: "Export My Data") {
                                activeModal = .exportBackup
                            }
                        }
                    }

                    // Health Profile
                    if matches("Download Doctors Report", "Health Profile", "Doctor") {
                        settingsSection("Health Profile") {
                            settingsActionRow(icon: "doc.text", color: BloomColors.accentBleed, title: "Download Doctors Report") {
                                activeModal = .doctorsReport
                            }
                        }
                    }

                    // App Preferences
                    if matches("Language", "Calendar Style", "Light Mode", "Dark Mode", "Haptic Feedback", "Manage Data Options", "App Messages", "Preferences") {
                        settingsSection("App Preferences") {
                            settingsActionRow(icon: "globe", color: BloomColors.accentPrefs, title: "Language", trailingText: store.settings.languageName) {
                                store.settings.languageName = store.settings.languageName == "English" ? "FranÃ§ais" : "English"
                                store.save()
                            }
                            divider
                            NavigationLink {
                                CalendarStylePickerView()
                            } label: {
                                settingsNavRow(
                                    icon: "calendar",
                                    color: BloomColors.accentPrefs,
                                    title: "Calendar Style",
                                    trailingText: store.settings.calendarStyle.title
                                )
                            }
                            .buttonStyle(.plain)
                            divider
                            settingsToggleRow(
                                icon: store.settings.isDarkMode ? "moon.fill" : "sun.max.fill",
                                color: BloomColors.accentPrefs,
                                title: store.settings.isDarkMode ? "Dark Mode" : "Light Mode",
                                isOn: $bindableStore.settings.isDarkMode
                            )
                            .onChange(of: store.settings.isDarkMode) {
                                store.save()
                            }
                            divider
                            settingsToggleRow(
                                icon: "iphone.radiowaves.left.and.right",
                                color: BloomColors.accentPrefs,
                                title: "Haptic Feedback",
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
                                    title: "Manage Data Options"
                                )
                            }
                            .buttonStyle(.plain)
                            divider
                            settingsActionRow(icon: "envelope.fill", color: BloomColors.accentPrefs, title: "App Messages") {
                                activeModal = .messages
                            }
                        }
                    }

                    // Support
                    if matches("Help", "Contact Us", "Support") {
                        settingsSection("Support") {
                            settingsActionRow(icon: "questionmark.circle", color: BloomColors.accentFertile, title: "Help") {
                                presentInfo("Help", "Tap any day in the Calendar tab to view or edit period, intimacy, symptom, and note logs.")
                            }
                            divider
                            settingsActionRow(icon: "bubble.left.fill", color: BloomColors.accentFertile, title: "Contact Us") {
                                presentInfo("Contact Us", "Reach our independent team anytime at support@Bloom.app.")
                            }
                        }
                    }

                    // About
                    if matches("About Bloom", "About") {
                        settingsSection("About") {
                            NavigationLink {
                                AboutBloomView()
                            } label: {
                                HStack(spacing: 12) {
                                    BloomLogoBadge()
                                    Text("About Bloom")
                                        .font(BloomTypography.bodyMedium)
                                        .foregroundStyle(BloomColors.textPrimary)
                                    Spacer()
                                    chevron
                                }
                                .padding(.horizontal, 14)
                                .padding(.vertical, 12)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    // Legal
                    if matches("Privacy Policy", "Terms of Service", "End User License Agreement", "Legal") {
                        settingsSection("Legal") {
                            settingsActionRow(icon: "hand.raised.fill", color: BloomColors.neutralBadge, title: "Privacy Policy") {
                                presentInfo("Privacy Policy", "Bloom collects zero personal data. Everything stays encrypted locally on your device.")
                            }
                            divider
                            settingsActionRow(icon: "doc.plaintext", color: BloomColors.neutralBadge, title: "Terms of Service") {
                                presentInfo("Terms of Service", "Bloom is provided for personal cycle awareness and is not a medical or contraceptive tool.")
                            }
                            divider
                            settingsActionRow(icon: "checkmark.seal", color: BloomColors.neutralBadge, title: "End User License Agreement") {
                                presentInfo("EULA", "Standard Apple Licensed Application End User License Agreement applies.")
                            }
                        }
                    }

                    // Danger Zone
                    if matches("Reset All Data", "Delete Account", "Danger") {
                        settingsSection("Danger Zone") {
                            settingsDangerRow(icon: "arrow.counterclockwise", title: "Reset All Data") {
                                showResetConfirmation = true
                            }
                            divider
                            settingsDangerRow(icon: "trash", title: "Delete Account") {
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
                        CircularActionButton(systemImage: "xmark", accessibilityLabel: "Close") {
                            dismiss()
                        }
                        Spacer()
                    }
                    Text("Settings")
                        .font(BloomTypography.navTitle)
                        .foregroundStyle(BloomColors.textPrimary)
                }
                .padding(.horizontal, BloomGeometry.horizontalPadding)
                .padding(.vertical, 10)
                .background(BloomColors.bgCanvas)
            }
            .confirmationDialog(
                "Reset all logged cycle data?",
                isPresented: $showResetConfirmation,
                titleVisibility: .visible
            ) {
                Button("Reset All Data", role: .destructive) {
                    store.resetAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("This permanently erases all local period, intimacy, symptom, and note records.")
            }
            .confirmationDialog(
                "Delete local profile and all data?",
                isPresented: $showDeleteConfirmation,
                titleVisibility: .visible
            ) {
                Button("Delete Account", role: .destructive) {
                    store.resetAllData()
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Bloom stores no server account. This deletes your local profile and resets the app.")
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

            TextField("Search settings...", text: $searchText)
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
            presentInfo("Support Our Team", "Thank you for supporting independent, privacy-first health software.")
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
                    Text("Support Our Team")
                        .font(.system(size: 16, weight: .bold))
                        .foregroundStyle(Color.white)

                    Text("Enjoying Bloom? Help keep us going")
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
            .BloomCard(cornerRadius: BloomGeometry.cardRadius)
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

    private func presentInfo(_ title: String, _ message: String) {
        infoAlertTitle = title
        infoAlertMessage = message
    }
}
