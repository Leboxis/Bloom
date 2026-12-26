import SwiftUI

struct InfoButton: View {
    let content: InfoContent

    @State private var isPresented = false

    var body: some View {
        Button {
            isPresented = true
        } label: {
            Image(systemName: "info.circle")
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(BloomColors.textTertiary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text(content.title))
        .sheet(isPresented: $isPresented) {
            InfoSheet(content: content)
        }
    }
}
