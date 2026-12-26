import SwiftUI

struct CalendarLegendView: View {
    let lang: AppLanguage
    let theme: CalendarDayTheme

    var body: some View {
        let content = VStack(spacing: 8) {
            HStack(spacing: 12) {
                legendItem(
                    label: L10n.t("Logged period", fr: "Règles notées", lang: lang)
                ) {
                    CalendarDaySymbolView(state: .loggedPeriod, theme: theme, size: 12)
                }
                legendItem(
                    label: L10n.t("Predicted period", fr: "Règles prévues", lang: lang)
                ) {
                    CalendarDaySymbolView(state: .predictedPeriod, theme: theme, size: 12)
                }
                legendItem(
                    label: L10n.t("Fertile", fr: "Fertilité", lang: lang)
                ) {
                    CalendarDaySymbolView(state: .predictedFertile, theme: theme, size: 12)
                }
            }

            HStack(spacing: 12) {
                legendItem(
                    label: L10n.t("Ovulation", fr: "Ovulation", lang: lang)
                ) {
                    CalendarDaySymbolView(state: .ovulation, theme: theme, size: 12)
                }
                legendItem(
                    label: L10n.t("Today", fr: "Aujourd’hui", lang: lang)
                ) {
                    if theme == .reference {
                        Text("AUJ.")
                            .font(BloomTypography.overline)
                            .foregroundStyle(textColor)
                            .frame(width: 16, height: 16)
                    } else {
                        CalendarDaySymbolView(
                            state: .today,
                            theme: theme,
                            size: 12,
                            isToday: true
                        )
                    }
                }
                legendItem(
                    label: L10n.t("Notes & intimacy", fr: "Notes & intimité", lang: lang)
                ) {
                    HStack(spacing: 2) {
                        Image(systemName: "heart.fill")
                            .font(BloomTypography.overline)
                            .foregroundStyle(intimacyColor)
                        Circle()
                            .fill(logDotColor)
                            .frame(width: 4, height: 4)
                    }
                    .frame(width: 16, height: 16)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)

        if theme == .bloom {
            content
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: 22, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 22, style: .continuous)
                        .stroke(BloomColors.borderSubtle, lineWidth: 1)
                )
                .shadow(color: Color.black.opacity(0.06), radius: 10, x: 0, y: 4)
        } else {
            content
                .background(
                    BloomColors.ReferenceCalendar.background,
                    in: RoundedRectangle(cornerRadius: 16, style: .continuous)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(BloomColors.ReferenceCalendar.loggedDot.opacity(0.35), lineWidth: 1)
                )
        }
    }

    private func legendItem<Icon: View>(
        label: String,
        @ViewBuilder icon: () -> Icon
    ) -> some View {
        HStack(spacing: 5) {
            icon()
            Text(label)
                .font(BloomTypography.overline)
                .foregroundStyle(textColor)
                .lineLimit(2)
                .minimumScaleFactor(0.85)
                .multilineTextAlignment(.leading)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var textColor: Color {
        switch theme {
        case .bloom: BloomColors.textSecondary
        case .reference: BloomColors.ReferenceCalendar.primaryText
        }
    }

    private var intimacyColor: Color {
        switch theme {
        case .bloom: BloomColors.accentIntimacy
        case .reference: BloomColors.ReferenceCalendar.intimacyHeart
        }
    }

    private var logDotColor: Color {
        switch theme {
        case .bloom: BloomColors.textPrimary
        case .reference: BloomColors.ReferenceCalendar.loggedDot
        }
    }
}
