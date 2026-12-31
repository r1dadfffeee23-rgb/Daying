import SwiftData
import SwiftUI

@main
struct DayingApp: App {
    var sharedModelContainer: ModelContainer = {
        do {
            return try ModelContainer(for: NoteEntry.self, HealthEntry.self, ExpenseEntry.self)
        } catch {
            fatalError("Could not create Daying model container: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .modelContainer(sharedModelContainer)
        }
    }
}
