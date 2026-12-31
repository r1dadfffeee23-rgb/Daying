import Foundation
import SwiftData
import SwiftUI

struct FinanceView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \.date, order: .reverse) private var expenses: [ExpenseEntry]
    @State private var isPresentingEditor = false

    private var monthTotal: Double {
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
            List {
                DayingCard {
                    VStack(alignment: .leading, spacing: 8) {
                        Label("Витрати цього місяця", systemImage: "creditcard.fill")
                            .foregroundStyle(DayingTheme.accent)
                        Text(String(format: "%.2f ₴", monthTotal))
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                    }
                }
                .listRowBackground(Color.clear)
                if expenses.isEmpty {
                    ContentUnavailableView(
                        "Немає витрат",
                        systemImage: "creditcard.fill",
                        description: Text("Додай першу витрату")
                    )
                    .listRowBackground(Color.clear)
                } else {
                    ForEach(expenses) { expense in
                        HStack(spacing: 16) {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(expense.title)
                                    .font(.headline)
                                Text("\(expense.category) • \(expense.date.formatted(.dateTime.day().month()))")
                                    .font(.subheadline)
                                    .foregroundStyle(DayingTheme.muted)
                            }
                            Spacer()
                            Text(String(format: "%.2f ₴", expense.amount))
                                .font(.headline)
                                .foregroundStyle(DayingTheme.accent)
                        }
                        .padding(.vertical, 8)
                        .listRowBackground(Color.clear)
                    }
                    .onDelete { indexSet in
                        for index in indexSet {
                            context.delete(expenses[index])
                        }
                    }
                }
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .background(DayingBackground())
            .navigationTitle("Фінанси")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("Додати", systemImage: "plus") {
                        isPresentingEditor = true
                    }
                }
            }
            .sheet(isPresented: $isPresentingEditor) {
                ExpenseEditorView()
            }
        }
        .tint(DayingTheme.accent)
    }
}

struct ExpenseEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @State private var title = ""
    @State private var amountText = ""
    @State private var category = "Їжа"
    private let categories = ["Їжа", "Транспорт", "Побут", "Розваги", "Інше"]

    private var parsedAmount: Double? {
        Double(amountText.replacingOccurrences(of: ",", with: "."))
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Витрата") {
                    TextField("Назва", text: $title)
                    TextField("Сума", text: $amountText)
                        .keyboardType(.decimalPad)
                }
                Section("Категорія") {
                    Picker("Категорія", selection: $category) {
                        ForEach(categories, id: \.self) {
                            Text($0)
                        }
                    }
                }
            }
            .navigationTitle("Нова витрата")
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
                    .disabled(
                        title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                            || parsedAmount == nil
                            || (parsedAmount ?? 0) < 0
                    )
                }
            }
            .background(DayingBackground())
        }
    }

    private func save() {
        guard let amount = parsedAmount, amount >= 0 else {
            return
        }
        context.insert(
            ExpenseEntry(
                title: title.trimmingCharacters(in: .whitespacesAndNewlines),
                amount: amount,
                category: category
            )
        )
        dismiss()
    }
}
