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

/// Circular header button used across Today, Sheets, and Settings.
struct CircularActionButton: View {
    let systemImage: String
    let accessibilityLabel: String
    let action: () -> Void

    @State private var tapCount = 0

    var body: some View {
        Button {
            tapCount += 1
            action()
        } label: {
            Image(systemName: systemImage)
                .font(.system(.subheadline, design: .rounded, weight: .semibold))
                .symbolRenderingMode(.hierarchical)
                .foregroundStyle(Color.bloomTextPrimary)
                .frame(width: BloomGeometry.headerButtonSize, height: BloomGeometry.headerButtonSize)
                .background(.ultraThinMaterial, in: Circle())
                .overlay(
                    Circle()
                        .strokeBorder(Color.bloomRoseBorder.opacity(0.65), lineWidth: 1)
                )
                .shadow(color: Color.bloomRoseShadow.opacity(0.10), radius: 10, x: 0, y: 4)
        }
        .buttonStyle(.plain)
        .sensoryFeedback(.selection, trigger: tapCount)
        .accessibilityLabel(accessibilityLabel)
    }
}

/// Primary full-width CTA button anchored at the bottom of sheets and forms.
struct PrimaryCTAButton: View {
    let title: String
    var isDisabled: Bool = false
    let action: () -> Void

    @State private var tapCount = 0

    var body: some View {
        Button {
            tapCount += 1
            action()
        } label: {
            Text(title)
                .font(AppTheme.Typography.headline)
                .foregroundStyle(isDisabled ? Color.bloomTextTertiary : BloomColors.ctaForeground)
                .frame(maxWidth: .infinity)
                .frame(minHeight: BloomGeometry.ctaHeight)
                .padding(.horizontal, 16)
                .background {
                    let shape = RoundedRectangle(cornerRadius: BloomGeometry.ctaRadius, style: .continuous)
                    if isDisabled {
                        shape.fill(Color.bloomCardSurfaceSecondary)
                    } else {
                        shape.fill(AppTheme.Gradients.primaryCTA)
                    }
                }
                .shadow(
                    color: isDisabled ? .clear : Color.bloomRaspberry.opacity(0.26),
                    radius: 14,
                    x: 0,
                    y: 6
                )
        }
        .buttonStyle(.plain)
        .disabled(isDisabled)
        .sensoryFeedback(.impact(flexibility: .soft), trigger: tapCount)
    }
}

/// Reusable card surface modifier delegating to AppTheme's feminine card style.
struct BloomCardModifier: ViewModifier {
    var cornerRadius: CGFloat = BloomGeometry.cardRadius
    var fill: Color = BloomColors.bgCard
    var showBorder: Bool = true
    var useMaterial: Bool = false

    func body(content: Content) -> some View {
        content.feminineCardStyle(
            cornerRadius: cornerRadius,
            useMaterial: useMaterial,
            fill: fill,
            showBorder: showBorder
        )
    }
}

extension View {
    func bloomCard(
        cornerRadius: CGFloat = BloomGeometry.cardRadius,
        fill: Color = BloomColors.bgCard,
        showBorder: Bool = true,
        useMaterial: Bool = false
    ) -> some View {
        modifier(
            BloomCardModifier(
                cornerRadius: cornerRadius,
                fill: fill,
                showBorder: showBorder,
                useMaterial: useMaterial
            )
        )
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
            HStack(spacing: 8) {
                leading()

                Text(title)
                    .font(BloomTypography.bodyMedium)
                    .foregroundStyle(BloomColors.textPrimary)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                    .minimumScaleFactor(0.85)
                    .fixedSize(horizontal: false, vertical: true)

                Spacer(minLength: 4)

                ZStack {
                    Circle()
                        .stroke(isSelected ? accentColor : BloomColors.borderSubtle, lineWidth: 1.5)
                        .frame(width: 20, height: 20)

                    if isSelected {
                        Circle()
                            .fill(accentColor)
                            .frame(width: 10, height: 10)
                    }
                }
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .frame(maxWidth: .infinity, minHeight: BloomGeometry.radioRowHeight, maxHeight: .infinity)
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
