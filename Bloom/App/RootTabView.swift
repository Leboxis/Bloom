import SwiftUI

enum BloomTab: Hashable, CaseIterable, Identifiable {
    case today
    case calendar
    case analytics

    var id: Self { self }

    var systemImage: String {
        switch self {
        case .today: "house.fill"
        case .calendar: "calendar"
        case .analytics: "chart.line.uptrend.xyaxis"
        }
    }

    func title(lang: AppLanguage) -> String {
        switch self {
        case .today: L10n.t("Today", fr: "Aujourd’hui", lang: lang)
        case .calendar: L10n.t("Calendar", fr: "Calendrier", lang: lang)
        case .analytics: L10n.t("Analytics", fr: "Analyses", lang: lang)
        }
    }
}

struct RootTabView: View {
    @Environment(CycleStore.self) private var store
    @State private var selectedTab: BloomTab = .today
    @Namespace private var tabNamespace

    var body: some View {
        Group {
            switch selectedTab {
            case .today:
                TodayView()
            case .calendar:
                CalendarView()
            case .analytics:
                AnalyticsView()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .safeAreaInset(edge: .bottom, spacing: 0) {
            floatingLiquidGlassBar
                .padding(.horizontal, 24)
                .padding(.top, 8)
                .padding(.bottom, 4)
        }
    }

    private var floatingLiquidGlassBar: some View {
        let lang = store.language

        return HStack(spacing: 4) {
            ForEach(BloomTab.allCases) { tab in
                let isSelected = selectedTab == tab

                Button {
                    guard selectedTab != tab else { return }
                    withAnimation(.spring(response: 0.32, dampingFraction: 0.78)) {
                        selectedTab = tab
                    }
                    HapticManager.selection(enabled: store.settings.hapticsEnabled)
                } label: {
                    VStack(spacing: 3) {
                        Image(systemName: tab.systemImage)
                            .font(.system(size: 18, weight: isSelected ? .semibold : .medium))
                            .symbolRenderingMode(.hierarchical)

                        Text(tab.title(lang: lang))
                            .font(.system(size: 10.5, weight: isSelected ? .semibold : .medium))
                            .lineLimit(1)
                    }
                    .foregroundStyle(isSelected ? BloomColors.accentBleed : BloomColors.textSecondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 9)
                    .contentShape(Capsule())
                    .background {
                        if isSelected {
                            Capsule()
                                .fill(BloomColors.accentBleed.opacity(0.14))
                                .overlay(
                                    Capsule()
                                        .strokeBorder(Color.white.opacity(0.35), lineWidth: 0.6)
                                )
                                .matchedGeometryEffect(id: "bloomActiveTabLens", in: tabNamespace)
                        }
                    }
                }
                .buttonStyle(.plain)
                .accessibilityLabel(tab.title(lang: lang))
                .accessibilityAddTraits(isSelected ? [.isSelected] : [])
            }
        }
        .padding(5)
        .liquidGlassFloatingCapsule()
    }
}

private extension View {
    @ViewBuilder
    func liquidGlassFloatingCapsule() -> some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            self
                .glassEffect(.regular.interactive(), in: .capsule)
                .shadow(color: Color.black.opacity(0.12), radius: 16, x: 0, y: 8)
        } else {
            self.liquidGlassFallbackCapsule()
        }
        #else
        self.liquidGlassFallbackCapsule()
        #endif
    }

    func liquidGlassFallbackCapsule() -> some View {
        self
            .background(.ultraThinMaterial, in: Capsule())
            .overlay {
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.28),
                                Color.white.opacity(0.05),
                                Color.clear
                            ],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .allowsHitTesting(false)
            }
            .overlay {
                Capsule()
                    .strokeBorder(
                        LinearGradient(
                            colors: [
                                Color.white.opacity(0.55),
                                Color.white.opacity(0.15),
                                BloomColors.borderSubtle.opacity(0.65)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 0.75
                    )
                    .allowsHitTesting(false)
            }
            .shadow(color: Color.black.opacity(0.14), radius: 18, x: 0, y: 8)
            .shadow(color: Color.black.opacity(0.06), radius: 3, x: 0, y: 1)
    }
}
