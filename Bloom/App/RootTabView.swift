import SwiftUI

enum BloomTab: Hashable {
    case today
    case calendar
    case analytics
}

struct RootTabView: View {
    @State private var selectedTab: BloomTab = .today

    var body: some View {
        if #available(iOS 26.0, *) {
            tabViewContent
                .tabBarMinimizeBehavior(.onScrollDown)
        } else {
            tabViewContent
        }
    }

    private var tabViewContent: some View {
        TabView(selection: $selectedTab) {
            Tab("Today", systemImage: "house.fill", value: BloomTab.today) {
                TodayView()
            }

            Tab("Calendar", systemImage: "calendar", value: BloomTab.calendar) {
                CalendarView()
            }

            Tab("Analytics", systemImage: "chart.line.uptrend.xyaxis", value: BloomTab.analytics) {
                AnalyticsView()
            }
        }
        .tint(BloomColors.accentBleed)
    }
}
