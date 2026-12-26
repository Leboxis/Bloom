import SwiftUI

struct CycleDonutView: View {
    let bleedDays: Int
    let follicularDays: Int
    let lutealDays: Int
    let lutealRange: ClosedRange<Int>? = nil
    var lang: AppLanguage = .fr

    private let ringDiameter: CGFloat = 176
    private let strokeWidth: CGFloat = 18
    private let angularGap: Double = 0.025

    init(
        bleedDays: Int,
        follicularDays: Int,
        lutealDays: Int,
        lutealRange: ClosedRange<Int>? = nil,
        lang: AppLanguage = .fr
    ) {
        self.bleedDays = bleedDays
        self.follicularDays = follicularDays
        self.lutealDays = lutealDays
        self.lutealRange = lutealRange
        self.lang = lang
    }

    private var totalDays: Int {
        max(1, bleedDays + follicularDays + lutealDays)
    }

    private var segments: [(start: Double, end: Double, color: Color)] {
        let fractions = [
            (Double(bleedDays) / Double(totalDays), BloomColors.accentBleed),
            (Double(follicularDays) / Double(totalDays), BloomColors.accentFertile),
            (Double(lutealDays) / Double(totalDays), BloomColors.accentLuteal)
        ]

        var cursor = 0.0
        return fractions.map { fraction, color in
            let start = cursor + angularGap / 2
            let end = max(start + 0.01, cursor + fraction - angularGap / 2)
            cursor += fraction
            return (start, end, color)
        }
    }

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                ForEach(Array(segments.enumerated()), id: \.offset) { _, segment in
                    Circle()
                        .trim(from: segment.start, to: segment.end)
                        .stroke(
                            segment.color,
                            style: StrokeStyle(lineWidth: strokeWidth, lineCap: .round)
                        )
                        .rotationEffect(.degrees(-90))
                }

                VStack(spacing: 2) {
                    Text("\(totalDays)")
                        .font(BloomTypography.donutNumber)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text(L10n.t("days avg.", fr: "jours moy.", lang: lang))
                        .font(BloomTypography.caption)
                        .foregroundStyle(BloomColors.textSecondary)
                }
            }
            .frame(width: ringDiameter, height: ringDiameter)

            HStack(spacing: 8) {
                legendColumn(color: BloomColors.accentBleed, name: L10n.t("Bleed", fr: "Règles", lang: lang), days: bleedDays)
                legendColumn(color: BloomColors.accentFertile, name: L10n.t("Follicular", fr: "Folliculaire", lang: lang), days: follicularDays)
                legendColumn(color: BloomColors.accentLuteal, name: L10n.t("Luteal", fr: "Lutéale", lang: lang), days: lutealDays, range: lutealRange)
            }
        }
    }

    private func legendColumn(color: Color, name: String, days: Int, range: ClosedRange<Int>? = nil) -> some View {
        VStack(spacing: 4) {
            HStack(spacing: 6) {
                RoundedRectangle(cornerRadius: 2.5, style: .continuous)
                    .fill(color)
                    .frame(width: 8, height: 8)

                Text(name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(BloomColors.textPrimary)
            }

            Text(range.map { L10n.t("\($0.lowerBound)–\($0.upperBound) days", fr: "\($0.lowerBound)–\($0.upperBound) j", lang: lang) }
                ?? L10n.t("\(days) days", fr: "\(days) jours", lang: lang))
                .font(BloomTypography.micro)
                .foregroundStyle(BloomColors.textSecondary)
        }
        .frame(maxWidth: .infinity)
    }
}
