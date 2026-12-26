import SwiftUI

struct InfoSheet: View {
    let content: InfoContent

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text(content.title)
                    .font(BloomTypography.modalHeader)
                    .foregroundStyle(BloomColors.textPrimary)
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark")
                        .foregroundStyle(BloomColors.textSecondary)
                        .frame(width: 44, height: 44)
                }
                .buttonStyle(.plain)
            }

            Text(content.summary)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textSecondary)
                .lineSpacing(4)
                .fixedSize(horizontal: false, vertical: true)

            if let sourceTitle = content.sourceTitle, let sourceURL = content.sourceURL {
                Link(destination: sourceURL) {
                    Label(sourceTitle, systemImage: "arrow.up.right")
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.accentInfo)
                }
            }

            Spacer()

            PrimaryCTAButton(title: "OK") {
                dismiss()
            }
        }
        .padding(24)
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}
