import SwiftUI

struct AboutCycleSheet: View {
    @Environment(\.dismiss) private var dismiss

    private let sources: [(org: String, title: String, url: String)] = [
        ("NHS", "Periods and fertility in the menstrual cycle", "https://www.nhs.uk/conditions/periods/fertility-in-the-menstrual-cycle/"),
        ("NHS", "Periods â€” Overview & normal cycle length", "https://www.nhs.uk/conditions/periods/"),
        ("BMJ (2000)", "Wilcox AJ, Dunson D, Baird DD â€” The timing of the \"fertile window\" in the menstrual cycle", "https://www.bmj.com/content/321/7271/1259")
    ]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 26) {
                // Centered header
                VStack(spacing: 8) {
                    Text("About Your Cycle")
                        .font(BloomTypography.modalHeader)
                        .foregroundStyle(BloomColors.textPrimary)

                    Text("A quick guide to what each phase of your cycle means.")
                        .font(BloomTypography.bodySmall)
                        .foregroundStyle(BloomColors.textSecondary)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 20)

                // THE PHASES
                VStack(alignment: .leading, spacing: 16) {
                    sectionOverline("THE PHASES")

                    VStack(alignment: .leading, spacing: 18) {
                        ForEach(CyclePhase.allCases) { phase in
                            HStack(alignment: .top, spacing: 14) {
                                Image(systemName: phase.systemImage)
                                    .font(.system(size: 16, weight: .semibold))
                                    .foregroundStyle(phase.accentColor)
                                    .frame(width: 24, height: 24)
                                    .padding(.top, 2)

                                VStack(alignment: .leading, spacing: 4) {
                                    Text(phase.displayName)
                                        .font(.system(size: 15, weight: .semibold))
                                        .foregroundStyle(BloomColors.textPrimary)

                                    Text(phase.guideDescription)
                                        .font(BloomTypography.bodySmall)
                                        .foregroundStyle(BloomColors.textSecondary)
                                        .lineSpacing(4)
                                }
                            }
                        }
                    }
                    .padding(18)
                    .BloomCard(cornerRadius: BloomGeometry.cardRadius)
                }

                // HOW PREDICTIONS ARE CALCULATED
                VStack(alignment: .leading, spacing: 12) {
                    sectionOverline("HOW PREDICTIONS ARE CALCULATED")

                    VStack(alignment: .leading, spacing: 12) {
                        Text("Bloom estimates your upcoming periods using your configured cycle length and period duration, anchored to the start date of your last logged period.")
                        Text("Once you have logged at least three complete cycles, Bloom automatically refines predictions using your personal rolling average cycle and period lengths.")
                        Text("Your predicted fertile window is estimated around 14 days prior to your next expected period, spanning the five days leading up to ovulation through the day after.")
                    }
                    .font(BloomTypography.bodySmall)
                    .foregroundStyle(BloomColors.textSecondary)
                    .lineSpacing(4)
                }

                // SOURCES
                VStack(alignment: .leading, spacing: 12) {
                    sectionOverline("SOURCES")

                    VStack(alignment: .leading, spacing: 14) {
                        ForEach(Array(sources.enumerated()), id: \.offset) { _, source in
                            HStack(alignment: .top, spacing: 10) {
                                Image(systemName: "link")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(BloomColors.textSecondary)
                                    .padding(.top, 2)

                                VStack(alignment: .leading, spacing: 3) {
                                    Text(source.org)
                                        .font(.system(size: 14, weight: .semibold))
                                        .foregroundStyle(BloomColors.textPrimary)

                                    if let url = URL(string: source.url) {
                                        Link(source.title, destination: url)
                                            .font(BloomTypography.bodySmall)
                                            .foregroundStyle(BloomColors.accentBleed)
                                            .underline()
                                    }
                                }
                            }
                        }
                    }
                }

                // Disclaimer
                Text("Bloom is intended for personal cycle awareness only and is not a medical device. Predictions should not be used for contraception or medical diagnosis.")
                    .font(.system(size: 12).italic())
                    .foregroundStyle(BloomColors.textSecondary)
                    .lineSpacing(3)
                    .padding(.top, 4)
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.bottom, 24)
        }
        .background(BloomColors.bgCanvas.ignoresSafeArea())
        .safeAreaInset(edge: .bottom) {
            PrimaryCTAButton(title: "Close") {
                dismiss()
            }
            .padding(.horizontal, BloomGeometry.horizontalPadding)
            .padding(.vertical, 12)
            .background(BloomColors.bgCanvas)
        }
    }

    private func sectionOverline(_ text: String) -> some View {
        Text(text)
            .font(BloomTypography.overline)
            .tracking(1.2)
            .foregroundStyle(BloomColors.textSecondary)
    }
}
