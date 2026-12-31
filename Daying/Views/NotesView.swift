import SwiftData
import SwiftUI

struct NotesView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \.updatedAt, order: .reverse) private var notes: [NoteEntry]
    @State private var isPresentingEditor = false
    @State private var selectedNote: NoteEntry?

    var body: some View {
        NavigationStack {
            Group {
                if notes.isEmpty {
                    ContentUnavailableView(
                        "Поки порожньо",
                        systemImage: "pencil.and.outline",
                        description: Text("Додай першу нотатку")
                    )
                } else {
                    List {
                        ForEach(notes) { note in
                            Button {
                                selectedNote = note
                                isPresentingEditor = true
                            } label: {
                                VStack(alignment: .leading, spacing: 8) {
                                    Text(note.title.isEmpty ? "Без назви" : note.title)
                                        .font(.headline)
                                        .foregroundStyle(DayingTheme.text)
                                    Text(note.body)
                                        .lineLimit(3)
                                        .foregroundStyle(DayingTheme.muted)
                                    Text(note.updatedAt, format: .dateTime.day().month().year().hour().minute())
                                        .font(.caption)
                                        .foregroundStyle(DayingTheme.accent)
                                }
                                .padding(.vertical, 6)
                            }
                            .listRowBackground(Color.clear)
                        }
                        .onDelete { indexSet in
                            for index in indexSet {
                                context.delete(notes[index])
                            }
                        }
                    }
                    .listStyle(.plain)
                    .scrollContentBackground(.hidden)
                }
            }
            .background(DayingBackground())
            .navigationTitle("Нотатки")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        selectedNote = nil
                        isPresentingEditor = true
                    } label: {
                        Label("Додати", systemImage: "plus")
                    }
                }
            }
            .sheet(isPresented: $isPresentingEditor) {
                NoteEditorView(note: selectedNote)
            }
        }
        .tint(DayingTheme.accent)
    }
}

struct NoteEditorView: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    let note: NoteEntry?
    @State private var title: String
    @State private var bodyText: String

    init(note: NoteEntry?) {
        self.note = note
        _title = State(initialValue: note?.title ?? "")
        _bodyText = State(initialValue: note?.body ?? "")
    }

    var body: some View {
        NavigationStack {
            Form {
                Section("Заголовок") {
                    TextField("Назва", text: $title)
                }
                Section("Нотатка") {
                    TextEditor(text: $bodyText)
                        .frame(minHeight: 240)
                }
            }
            .navigationTitle(note == nil ? "Нова нотатка" : "Редагувати")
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
                            && bodyText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    )
                }
            }
            .background(DayingBackground())
        }
    }

    private func save() {
        let cleanTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
        let cleanBody = bodyText.trimmingCharacters(in: .whitespacesAndNewlines)
        if let note {
            note.title = cleanTitle.isEmpty ? "Без назви" : cleanTitle
            note.body = cleanBody
            note.updatedAt = .now
        } else {
            context.insert(NoteEntry(title: cleanTitle.isEmpty ? "Без назви" : cleanTitle, body: cleanBody))
        }
        dismiss()
    }
}
