import SwiftUI

enum DayingTab: Hashable {
    case day
    case notes
    case health
    case finance
    case studio
}

struct ContentView: View {
    @State private var selectedTab: DayingTab = .day

    var body: some View {
        TabView(selection: $selectedTab) {
            DayView()
                .tabItem {
                    Label("День", systemImage: "sun.max.fill")
                }
                .tag(DayingTab.day)
            NotesView()
                .tabItem {
                    Label("Нотатки", systemImage: "pencil.and.outline")
                }
                .tag(DayingTab.notes)
            HealthView()
                .tabItem {
                    Label("Здоров'я", systemImage: "heart.fill")
                }
                .tag(DayingTab.health)
            FinanceView()
                .tabItem {
                    Label("Фінанси", systemImage: "creditcard.fill")
                }
                .tag(DayingTab.finance)
            AIStudioView()
                .tabItem {
                    Label("AI Studio", systemImage: "sparkles")
                }
                .tag(DayingTab.studio)
        }
        .tint(DayingTheme.accent)
        .background(DayingTheme.background)
        .onOpenURL { url in
            guard url.scheme == "daying" else {
                return
            }
            if url.host == "today" || url.path == "/today" {
                selectedTab = .day
            }
        }
    }
}
