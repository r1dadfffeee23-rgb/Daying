import Foundation
import SwiftData
import SwiftUI

struct DayView: View {
    @Query(sort: \.createdAt, order: .reverse) private var notes: [NoteEntry]
    @Query(sort: \.date, order: .reverse) private var healthEntries: [HealthEntry]
    @Query(sort: \.date, order: .reverse) private var expenses: [ExpenseEntry]
    @State private var isPresentingNote = false

    private var latestHealth: HealthEntry? {
        healthEntries.first
    }

    private var monthExpenses: Double {
        let calendar = Calendar.current
        let currentMonth = calendar.component(.month, from: .now)
        let currentYear = calendar.component(.year, from: .now)
        return expenses.filter { expense in
            calendar.component(.month, from: expense.date) == currentMonth
                && calendar.component(.year, from: expense.date) == currentYear
        }.reduce(0) { $0 + $1.amount }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    hero
                    HStack(spacing: 16) {
                        DayingCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Нотатки", systemImage: "pencil.and.outline")
                                    .foregroundStyle(DayingTheme.accent)
                                Text("\(notes.count)")
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                Text("записів")
                                    .foregroundStyle(DayingTheme.muted)
                            }
                        }
                        DayingCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Рух", systemImage: "figure.walk")
                                    .foregroundStyle(DayingTheme.accent)
                                Text("\(latestHealth?.movementMinutes ?? 0) хв")
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                Text("останній запис")
                                    .foregroundStyle(DayingTheme.muted)
                            }
                        }
                        DayingCard {
                            VStack(alignment: .leading, spacing: 8) {
                                Label("Витрати", systemImage: "creditcard.fill")
                                    .foregroundStyle(DayingTheme.accent)
                                Text(String(format: "%.0f ₴", monthExpenses))
                                    .font(.system(size: 34, weight: .bold, design: .rounded))
                                Text("цього місяця")
                                    .foregroundStyle(DayingTheme.muted)
                            }
                        }
                    }
                    DayingCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("Твій день • Твій рух", systemImage: "bolt.fill")
                                .font(.title2.bold())
                                .foregroundStyle(DayingTheme.accent)
                            Text("Усе важливе в одному спокійному просторі. Нотатки, здоров'я, фінанси та AI — без зайвого шуму.")
                                .foregroundStyle(DayingTheme.muted)
                            Button("Відкрити нотатку") {
                                isPresentingNote = true
                            }
                            .buttonStyle(DayingAccentButtonStyle())
                        }
                    }
                }
                .padding(24)
            }
            .background(DayingBackground())
            .navigationTitle("Daying")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Text("🟢 ◼️ ⚡️ ✴️ 💚")
                }
            }
            .sheet(isPresented: $isPresentingNote) {
                NoteEditorView(note: nil)
            }
        }
    }

    private var hero: some View {
        DayingCard {
            HStack(spacing: 20) {
                ZStack {
                    Circle()
                        .fill(DayingTheme.accentSoft)
                        .frame(width: 84, height: 84)
                    Image(systemName: "sparkles")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundStyle(DayingTheme.accent)
                }
                .shadow(color: DayingTheme.accent.opacity(0.35), radius: 24)
                VStack(alignment: .leading, spacing: 6) {
                    Text("Привіт, Daying")
                        .font(.largeTitle.bold())
                    Text("Твій особистий простір на iPad")
                        .foregroundStyle(DayingTheme.muted)
                    Text(Date.now, format: .dateTime.weekday(.wide).day().month(.wide))
                        .font(.subheadline)
                        .foregroundStyle(DayingTheme.accent)
                }
                Spacer()
            }
        }
    }
}
