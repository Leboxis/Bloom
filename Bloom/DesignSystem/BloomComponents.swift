import SwiftUI
import UIKit

@MainActor
enum HapticManager {
    static func impact(_ style: UIImpactFeedbackGenerator.FeedbackStyle = .light, enabled: Bool) {
        guard enabled else { return }
        let generator = UIImpactFeedbackGenerator(style: style)
        generator.impactOccurred()
    }

    static func selection(enabled: Bool) {
        guard enabled else { return }
        let generator = UISelectionFeedbackGenerator()
        generator.selectionChanged()
    }

    static func notification(_ type: UINotificationFeedbackGenerator.FeedbackType, enabled: Bool) {
        guard enabled else { return }
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(type)
    }
}

/// Circular 38x38 header button used across Today, Sheets, and Settings.
struct CircularActionButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(BloomColors.textPrimary)
                .frame(width: BloomGeometry.headerButtonSize, height: BloomGeometry.headerButtonSize)
                .background(BloomColors.bgCardSecondary, in: Circle())
                .overlay(
                    Circle()
                        .stroke(BloomColors.borderSubtle, lineWidth: 1)
                )
        }
        .buttonStyle(.plain)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// Primary full-width 52pt CTA button anchored at the bottom of sheets and forms.
struct PrimaryCTAButton: View {
    let title: String
    var isDisabled: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(isDisabled ? BloomColors.textTertiary : BloomColors.ctaForeground)
                .frame(maxWidth: .infinity)
                .frame(height: BloomGeometry.ctaHeight)
                .background(
                    isDisabled ? BloomColors.bgCardSecondary : BloomColors.textPrimary,
                    in: RoundedRectangle(cornerRadius: BloomGeometry.ctaRadius, style: .continuous)
                )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
    }
}

/// Reusable card surface modifier matching Bloom's warm paper / soft charcoal elevation.
struct BloomCardModifier: ViewModifier {
    var cornerRadius: CGFloat = BloomGeometry.cardRadius
    var fill: Color = BloomColors.bgCard
    var showBorder: Bool = true

    func body(content: Content) -> some View {
        content
            .background(
                fill,
                in: RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            )
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(showBorder ? BloomColors.borderSubtle : Color.clear, lineWidth: 1)
            )
    }
}

extension View {
    func bloomCard(
        cornerRadius: CGFloat = BloomGeometry.cardRadius,
        fill: Color = BloomColors.bgCard,
        showBorder: Bool = true
    ) -> some View {
        modifier(BloomCardModifier(cornerRadius: cornerRadius, fill: fill, showBorder: showBorder))
    }
}

/// Radio selection row (54pt height, 14pt radius) used in Log Period and Log Intimacy.
struct BloomRadioRow<Leading: View>: View {
    let title: String
    let isSelected: Bool
    var accentColor: Color = BloomColors.accentBleed
    let action: () -> Void
    @ViewBuilder var leading: () -> Leading

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                leading()

                Text(title)
                    .font(BloomTypography.bodyLarge)
                    .foregroundStyle(BloomColors.textPrimary)

                Spacer()

                ZStack {
                    Circle()
                        .stroke(isSelected ? accentColor : BloomColors.borderSubtle, lineWidth: 1.5)
                        .frame(width: 22, height: 22)

                    if isSelected {
                        Circle()
                            .fill(accentColor)
                            .frame(width: 12, height: 12)
                    }
                }
            }
            .padding(.horizontal, 16)
            .frame(height: BloomGeometry.radioRowHeight)
            .bloomCard(cornerRadius: BloomGeometry.rowRadius)
            .overlay(
                RoundedRectangle(cornerRadius: BloomGeometry.rowRadius, style: .continuous)
                    .stroke(isSelected ? accentColor.opacity(0.65) : Color.clear, lineWidth: 1.2)
            )
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? [.isSelected] : [])
    }
}

extension BloomRadioRow where Leading == EmptyView {
    init(
        title: String,
        isSelected: Bool,
        accentColor: Color = BloomColors.accentBleed,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.isSelected = isSelected
        self.accentColor = accentColor
        self.action = action
        self.leading = { EmptyView() }
    }
}

/// Multiline note editor with placeholder and Bloom card styling.
struct BloomNoteEditor: View {
    let placeholder: String
    @Binding var text: String
    var height: CGFloat = 100

    var body: some View {
        ZStack(alignment: .topLeading) {
            TextEditor(text: $text)
                .font(BloomTypography.bodyMedium)
                .foregroundStyle(BloomColors.textPrimary)
                .scrollContentBackground(.hidden)
                .padding(.horizontal, 12)
                .padding(.vertical, 10)

            if text.isEmpty {
                Text(placeholder)
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textTertiary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 18)
                    .allowsHitTesting(false)
            }
        }
        .frame(height: height)
        .bloomCard(cornerRadius: BloomGeometry.rowRadius)
    }
}

/// Small 32x32 rounded square badge used in Settings and Analytics KPIs.
struct IconBadgeView: View {
    let systemImage: String
    let color: Color
    var size: CGFloat = BloomGeometry.settingsBadgeSize
    var style: Style = .tinted

    enum Style {
        case solid
        case tinted
    }

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: BloomGeometry.badgeRadius, style: .continuous)
                .fill(style == .solid ? color : color.opacity(0.14))

            Image(systemName: systemImage)
                .font(.system(size: size * 0.47, weight: .semibold))
                .foregroundStyle(style == .solid ? Color.white : color)
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }
}
