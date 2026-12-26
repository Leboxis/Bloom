import SwiftUI

enum BloomTab: Hashable {
    case today
    case calendar
    case analytics
}

struct RootTabView: View {
    @Environment(CycleStore.self) private var store
    @State private var selectedTab: BloomTab = .today

    var body: some View {
        #if compiler(>=6.2)
        if #available(iOS 26.0, *) {
            tabViewContent
                .tabBarMinimizeBehavior(.onScrollDown)
        } else {
            tabViewContent
        }
        #else
        tabViewContent
        #endif
    }

    private var tabViewContent: some View {
        let lang = store.language
        return TabView(selection: $selectedTab) {
            Tab(L10n.t("Today", fr: "Aujourd’hui", lang: lang), systemImage: "house.fill", value: BloomTab.today) {
                TodayView()
            }

            Tab(L10n.t("Calendar", fr: "Calendrier", lang: lang), systemImage: "calendar", value: BloomTab.calendar) {
                CalendarView()
            }

            Tab(L10n.t("Analytics", fr: "Analyses", lang: lang), systemImage: "chart.line.uptrend.xyaxis", value: BloomTab.analytics) {
                AnalyticsView()
            }
        }
        .tint(BloomColors.accentBleed)
    }
}
