import SwiftUI

enum CalendarDayTheme: Equatable {
    case bloom
    case reference
}

struct CalendarDaySymbolView: View {
    let state: CalendarDayVisualState
    let theme: CalendarDayTheme
    let size: CGFloat
    let isToday: Bool

    init(
        state: CalendarDayVisualState,
        theme: CalendarDayTheme,
        size: CGFloat,
        isToday: Bool = false
    ) {
        self.state = state
        self.theme = theme
        self.size = size
        self.isToday = isToday
    }

    var body: some View {
        ZStack {
            switch state {
            case .loggedPeriod:
                Circle()
                    .fill(periodColor)
                    .frame(width: size, height: size)
            case .predictedPeriod:
                Circle()
                    .fill(periodColor.opacity(0.10))
                    .frame(width: size, height: size)
                Circle()
                    .stroke(
                        periodColor,
                        style: StrokeStyle(lineWidth: ringWidth, dash: [dashLength, dashLength])
                    )
                    .frame(width: size, height: size)
            case .predictedFertile:
                Circle()
                    .fill(fertileColor.opacity(0.16))
                    .frame(width: size, height: size)
                Circle()
                    .stroke(fertileColor, lineWidth: ringWidth)
                    .frame(width: size, height: size)
            case .ovulation:
                Circle()
                    .fill(ovulationColor.opacity(0.20))
                    .frame(width: size, height: size)
                if theme == .reference {
                    Circle()
                        .stroke(
                            ovulationColor,
                            style: StrokeStyle(
                                lineWidth: ringWidth,
                                lineCap: .round,
                                dash: [0.1, dotSpacing]
                            )
                        )
                        .frame(width: size, height: size)
                } else {
                    Circle()
                        .stroke(ovulationColor, lineWidth: ringWidth)
                        .frame(width: size, height: size)
                }
                Circle()
                    .stroke(ovulationColor, lineWidth: 1)
                    .frame(width: size * 0.72, height: size * 0.72)
            case .today, .normal, .future:
                Color.clear
                    .frame(width: size, height: size)
            }

            if isToday && theme == .bloom {
                Circle()
                    .stroke(todayColor, lineWidth: 1.5)
                    .frame(width: size + 4, height: size + 4)
            }
        }
        .frame(width: size + 4, height: size + 4)
    }

    private var ringWidth: CGFloat {
        size >= 30 ? 2 : 1.5
    }

    private var dashLength: CGFloat {
        size >= 30 ? 3 : 2
    }

    private var dotSpacing: CGFloat {
        size >= 30 ? 7.36 : 3.2
    }

    private var periodColor: Color {
        switch theme {
        case .bloom: BloomColors.accentBleed
        case .reference: BloomColors.ReferenceCalendar.periodCoral
        }
    }

    private var fertileColor: Color {
        switch theme {
        case .bloom: BloomColors.accentFertile
        case .reference: BloomColors.ReferenceCalendar.fertileTeal
        }
    }

    private var ovulationColor: Color {
        switch theme {
        case .bloom: BloomColors.accentInfo
        case .reference: BloomColors.ReferenceCalendar.fertileTeal
        }
    }

    private var todayColor: Color {
        switch theme {
        case .bloom: BloomColors.textPrimary
        case .reference: BloomColors.ReferenceCalendar.primaryText
        }
    }
}

extension CalendarDayVisualState {
    func accessibilityLabel(lang: AppLanguage) -> String {
        switch self {
        case .normal:
            return L10n.t("No predicted phase", fr: "Aucune phase prévue", lang: lang)
        case .future:
            return L10n.t("Future day", fr: "Jour futur", lang: lang)
        case .loggedPeriod:
            return L10n.t("Logged period", fr: "Règles enregistrées", lang: lang)
        case .predictedPeriod:
            return L10n.t("Predicted period", fr: "Règles prévues", lang: lang)
        case .predictedFertile:
            return L10n.t("Predicted fertile window", fr: "Fenêtre de fertilité prévue", lang: lang)
        case .ovulation:
            return L10n.t("Estimated ovulation", fr: "Ovulation estimée", lang: lang)
        case .today:
            return L10n.t("Today", fr: "Aujourd’hui", lang: lang)
        }
    }
}
