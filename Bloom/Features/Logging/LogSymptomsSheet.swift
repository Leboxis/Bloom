import SwiftUI

struct LogSymptomsSheet: View {
    @Environment(CycleStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.colorScheme) private var colorScheme

    let targetDate: Date

    @State private var selectedSymptoms: Set<SymptomType> = []
    @State private var selectedCategory: SymptomCategory? = nil
    @State private var searchText: String = ""
    @State private var notes: String = ""

    private let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]

    init(targetDate: Date = Date()) {
        self.targetDate = targetDate
    }

    private var lang: AppLanguage { store.language }

    private var visibleCategories: [SymptomCategory] {
        let base = selectedCategory.map { [$0] } ?? SymptomCategory.allCases
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return base }
        return base.filter { cat in
            cat.title(lang: lang).lowercased().contains(query) ||
            cat.symptoms.contains { $0.localizedTitle(lang: lang).lowercased().contains(query) }
        }
    }

    private func filteredSymptoms(for category: SymptomCategory) -> [SymptomType] {
        let query = searchText.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        guard !query.isEmpty else { return category.symptoms }
        if category.title(lang: lang).lowercased().contains(query) {
            return category.symptoms
        }
        return category.symptoms.filter {
            $0.localizedTitle(lang: lang).lowercased().contains(query)
        }
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                HStack {
                    CircularActionButton(
                        systemImage: "xmark",
                        accessibilityLabel: L10n.t("Close", fr: "Fermer", lang: lang)
                    ) {
                        dismiss()
                    }
                    Spacer()
                    if !selectedSymptoms.isEmpty {
                        Text(L10n.t(
                            "\(selectedSymptoms.count) selected",
                            fr: "\(selectedSymptoms.count) sélectionné(s)",
                            lang: lang
                        ))
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(BloomColors.accentBleed)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(BloomColors.accentBleed.opacity(0.12), in: Capsule())
                    }
                }
                .padding(.top, 8)

                VStack(alignment: .leading, spacing: 4) {
                    Text(L10n.t("Symptom Journal", fr: "Journal des symptômes", lang: lang))
                        .font(BloomTypography.sheetTitle)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text(L10n.t(
                        "83 symptoms, moods & daily factors across 15 indicators.",
                        fr: "83 symptômes, humeurs et facteurs du quotidien répartis en 15 indicateurs.",
                        lang: lang
                    ))
                    .font(BloomTypography.caption)
                    .foregroundStyle(BloomColors.textSecondary)
                }

                // Search bar
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    TextField(
                        L10n.t("Search a symptom, mood, factor...", fr: "Rechercher un symptôme, une humeur...", lang: lang),
                        text: $searchText
                    )
                    .font(BloomTypography.bodySmall)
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
                .frame(height: 42)
                .background(
                    BloomColors.bgCardSecondary,
                    in: RoundedRectangle(cornerRadius: BloomGeometry.rowRadius, style: .continuous)
                )

                // Category filter pills
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        categoryFilterPill(
                            title: L10n.t("All (15)", fr: "Tous (15)", lang: lang),
                            isSelected: selectedCategory == nil,
                            color: BloomColors.textPrimary
                        ) {
                            selectedCategory = nil
                        }

                        ForEach(SymptomCategory.allCases) { category in
                            let countInCat = category.symptoms.filter { selectedSymptoms.contains($0) }.count
                            let label = countInCat > 0
                                ? "\(category.title(lang: lang)) (\(countInCat))"
                                : category.title(lang: lang)
                            categoryFilterPill(
                                title: label,
                                isSelected: selectedCategory == category,
                                color: category.accentColor
                            ) {
                                selectedCategory = (selectedCategory == category) ? nil : category
                            }
                        }
                    }
                }

                // Categorized symptom grid
                ForEach(visibleCategories) { category in
                    let items = filteredSymptoms(for: category)
                    if !items.isEmpty {
                        VStack(alignment: .leading, spacing: 10) {
                            HStack(spacing: 8) {
                                illustration(for: category, size: 26)
                                    .padding(4)
                                    .background(category.accentColor.opacity(0.14), in: RoundedRectangle(cornerRadius: 8, style: .continuous))

                                Text(category.title(lang: lang))
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundStyle(BloomColors.textPrimary)
                            }
                            .padding(.top, 4)

                            LazyVGrid(columns: columns, spacing: 8) {
                                ForEach(items) { symptom in
                                    let isSelected = selectedSymptoms.contains(symptom)
                                    Button {
                                        if isSelected {
                                            selectedSymptoms.remove(symptom)
                                        } else {
                                            selectedSymptoms.insert(symptom)
                                        }
                                        HapticManager.selection(enabled: store.settings.hapticsEnabled)
                                    } label: {
                                        HStack(spacing: 8) {
                                            illustration(for: category, size: 28)

                                            Text(symptom.localizedTitle(lang: lang))
                                                .font(.system(size: 13.5, weight: isSelected ? .semibold : .regular))
                                                .foregroundStyle(isSelected ? category.accentColor : BloomColors.textPrimary)
                                                .multilineTextAlignment(.leading)
                                                .lineLimit(2)
                                                .minimumScaleFactor(0.85)
                                                .frame(maxWidth: .infinity, alignment: .leading)
                                        }
                                        .padding(.horizontal, 10)
                                        .padding(.vertical, 8)
                                        .frame(maxWidth: .infinity)
                                        .frame(minHeight: 56)
                                        .background(
                                            isSelected ? category.accentColor.opacity(0.14) : BloomColors.bgCard,
                                            in: RoundedRectangle(cornerRadius: BloomGeometry.chipRadius, style: .continuous)
                                        )
                                        .overlay(
                                            RoundedRectangle(cornerRadius: BloomGeometry.chipRadius, style: .continuous)
                                                .stroke(
                                                    isSelected ? category.accentColor : BloomColors.borderSubtle,
                                                    lineWidth: isSelected ? 1.4 : 1
                                                )
                                        )
                                    }
                                    .buttonStyle(.plain)
                                    .accessibilityAddTraits(isSelected ? [.isSelected] : [])
                                }
                            }
                        }
                    }
                }

                VStack(alignment: .leading, spacing: 8) {
                    Text(L10n.t("Notes (Optional)", fr: "Notes (facultatif)", lang: lang))
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(BloomColors.textSecondary)

                    BloomNoteEditor(
                        placeholder: L10n.t("Add any notes...", fr: "Ajouter une note...", lang: lang),
                        text: $notes,
                        height: 96
                    )
                }
                .padding(.top, 6)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .bloomCanvasBackground()
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(
                title: L10n.t("Save", fr: "Enregistrer", lang: lang),
                isDisabled: selectedSymptoms.isEmpty
            ) {
                let ordered = SymptomType.allCases.filter { selectedSymptoms.contains($0) }
                store.logSymptoms(on: targetDate, symptoms: ordered, notes: notes)
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(.ultraThinMaterial)
        }
        .onAppear {
            if let existing = store.record(for: targetDate).symptoms {
                selectedSymptoms = Set(existing.symptoms)
                notes = existing.notes
            }
        }
    }

    private func illustration(for category: SymptomCategory, size: CGFloat) -> some View {
        Image(category.illustrationName)
            .resizable()
            .scaledToFit()
            .frame(width: size, height: size)
            .brightness(colorScheme == .dark ? 0.18 : 0)
            .accessibilityHidden(true)
    }

    private func categoryFilterPill(
        title: String,
        isSelected: Bool,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            HapticManager.selection(enabled: store.settings.hapticsEnabled)
            action()
        } label: {
            Text(title)
                .font(.system(size: 12.5, weight: isSelected ? .semibold : .medium))
                .foregroundStyle(isSelected ? Color.white : BloomColors.textSecondary)
                .padding(.horizontal, 12)
                .padding(.vertical, 7)
                .background(
                    isSelected ? color : BloomColors.bgCardSecondary,
                    in: Capsule()
                )
        }
        .buttonStyle(.plain)
    }
}
