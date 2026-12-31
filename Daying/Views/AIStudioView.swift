import SwiftUI
import UIKit

struct AIStudioView: View {
    @State private var prompt = "Створи компактний SwiftUI WidgetKit-віджет для iPad з темним фоном, неоновим зеленим акцентом і кнопкою ‘Твій день • Твій рух’."
    @State private var generatedCode = ""
    @State private var isGenerating = false
    @State private var errorMessage: String?
    @State private var workerURL = UserDefaults.standard.string(forKey: "daying.workerURL") ?? ""
    @State private var apiKey = DayingKeychain.read("daying.apiKey") ?? ""

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    DayingCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Label("AI Widget Coder", systemImage: "sparkles")
                                .font(.title2.bold())
                                .foregroundStyle(DayingTheme.accent)
                            Text("Опиши віджет — Cloudflare Worker згенерує SwiftUI-код. Нотатки, здоров'я й фінанси залишаються на iPad.")
                                .foregroundStyle(DayingTheme.muted)
                        }
                    }
                    DayingCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Підключення").font(.headline)
                            TextField("https://daying-ai.workers.dev", text: $workerURL)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            SecureField("API key", text: $apiKey)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled()
                            Button("Зберегти підключення") {
                                saveConnection()
                            }
                            .buttonStyle(DayingAccentButtonStyle())
                        }
                    }
                    DayingCard {
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Що створити?").font(.headline)
                            TextEditor(text: $prompt)
                                .frame(minHeight: 140)
                                .scrollContentBackground(.hidden)
                            Button {
                                generate()
                            } label: {
                                Label(isGenerating ? "Генерую…" : "Згенерувати код", systemImage: "bolt.fill")
                            }
                            .buttonStyle(DayingAccentButtonStyle())
                            .disabled(isGenerating || prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            if isGenerating {
                                ProgressView()
                            }
                            if let errorMessage {
                                Text(errorMessage)
                                    .foregroundStyle(.red)
                                    .font(.callout)
                            }
                        }
                    }
                    if !generatedCode.isEmpty {
                        DayingCard {
                            VStack(alignment: .leading, spacing: 12) {
                                HStack {
                                    Text("SwiftUI code").font(.headline)
                                    Spacer()
                                    Button("Копіювати") {
                                        UIPasteboard.general.string = generatedCode
                                    }
                                }
                                Text(generatedCode)
                                    .font(.system(.body, design: .monospaced))
                                    .textSelection(.enabled)
                            }
                        }
                    }
                }
                .padding(24)
            }
            .background(DayingBackground())
            .navigationTitle("AI Studio")
        }
        .tint(DayingTheme.accent)
    }

    private func saveConnection() {
        UserDefaults.standard.set(
            workerURL.trimmingCharacters(in: .whitespaces),
            forKey: "daying.workerURL"
        )
        if apiKey.isEmpty {
            DayingKeychain.delete("daying.apiKey")
        } else {
            DayingKeychain.save(apiKey, for: "daying.apiKey")
        }
        errorMessage = nil
    }

    private func generate() {
        errorMessage = nil
        generatedCode = ""
        guard let baseURL = URL(
            string: workerURL.trimmingCharacters(in: .whitespaces)
        ), baseURL.scheme == "https" else {
            errorMessage = "Вкажи коректну HTTPS-адресу Cloudflare Worker."
            return
        }
        isGenerating = true
        Task {
            defer {
                isGenerating = false
            }
            do {
                let api = DayingAPI(baseURL: baseURL, apiKey: apiKey)
                generatedCode = try await api.generateWidget(prompt: prompt)
            } catch {
                errorMessage = error.localizedDescription
            }
        }
    }
}
