import SwiftUI

struct EvidenceCenterView: View {
    @Environment(CycleStore.self) private var store

    private var lang: AppLanguage { store.language }
    private let topics: [EvidenceTopic] = [
        .prediction,
        .luteal,
        .symptoms,
        .pmdd,
        .privacy,
        .care
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 12) {
                ForEach(topics) { topic in
                    let content = topic.content(lang: lang)
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(content.title)
                                .font(BloomTypography.bodyMedium)
                                .foregroundStyle(BloomColors.textPrimary)
                            if let sourceTitle = content.sourceTitle {
                                Text(sourceTitle)
                                    .font(BloomTypography.micro)
                                    .foregroundStyle(BloomColors.textSecondary)
                            }
                        }
                        Spacer()
                        InfoButton(content: content)
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .bloomCard(cornerRadius: BloomGeometry.rowRadius)
                }
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 20)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .navigationTitle(L10n.t("Sources & limits", fr: "Sources & limites", lang: lang))
        .navigationBarTitleDisplayMode(.inline)
    }
}
