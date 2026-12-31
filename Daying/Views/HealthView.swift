import SwiftData
import SwiftUI

struct HealthView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \.date, order: .reverse) private var entries: [HealthEntry]
    @State private var isPresentingEditor = false

    var body: some View {
        NavigationStack {
            Group {
                if entries.isEmpty {
                    ContentUnavailableView(
                        "Немає записів",
                        systemImage: "heart.fill",
                        description: Text("Додай перший щоденний запис")
                    )
                } else {
                    List {
                        ForEach(entries) { entry in
                            DayingCard {
                                HStack(spacing: 16) {
                                    VStack(alignment: .leading, spacing: 6) {
                                        Text(entry.date, format: .dateTime.day().month().year())
                                            .font(.headline)
                                        Text(entry.mood)
                                            .foregroundStyle(DayingTheme.muted)
                                    }
                                    Spacer()
                                    VStack(alignment: .trailing, spacing: 6) {
                                        Label("\(entry.waterGlasses) склянок", systemImage: "drop.fill")
                                            .foregroundStyle(DayingTheme.accent)
                                        Label("\(entry.movementMinutes) хв руху", systemImage: "figure.walk")
                                            .foregroundStyle(DayingTheme.accent)
                                    }
                                }
                            }
                            .listRowBackground(Color.clear)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                context.delete(entries[index])
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DayingBackground())
            .navigationTitle("Здоров'я")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Додати", systemImage: "plus") {
                        isPresentingEditor = true
                    }
                }
            }
            .sheet(isPresented: $isPresentingEditor) {
                HealthEditorView()
            }
        }
        .tint(DayingTheme.accent)
    }
}

struct HealthEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var waterGlasses = 6
    @State private var movementMinutes = 30
    @State private var mood = "Нормально"
    private let moods = ["Спокій", "Нормально", "Добре", "Чудово"]

    var body: some View {
        NavigationStack {
            Form {
                Section("Вода") {
                    Stepper("Склянок: \(waterGlasses)", value: $waterGlasses, in: 0...20)
                }
                Section("Рух") {
                    Stepper("Хвилин: \(movementMinutes)", value: $movementMinutes, in: 0...600, step: 5)
                }
                Section("Настрій") {
                    Picker("Настрій", selection: $mood) {
                        ForEach(moods, id: \.self) {
                            Text($0)
                        }
                    }
                    .pickerStyle(.segmented)
                }
            }
            .navigationTitle("Новий запис")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Скасувати") {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Зберегти") {
                        save()
                    }
                }
            }
            .background(DayingBackground())
        }
    }

    private func save() {
        context.insert(HealthEntry(waterGlasses: waterGlasses, movementMinutes: movementMinutes, mood: mood))
        dismiss()
    }
}
