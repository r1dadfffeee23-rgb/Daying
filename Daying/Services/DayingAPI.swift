import Foundation

struct DayingAPI {
    let baseURL: URL
    let apiKey: String?

    func generateWidget(prompt: String) async throws -> String {
        let url = baseURL.appending(path: "api/ai/generate-widget")
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let apiKey, !apiKey.isEmpty {
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        }
        request.httpBody = try JSONEncoder().encode(GenerateRequest(prompt: prompt))

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw DayingAPIError.invalidResponse
        }
        guard (200..<300).contains(httpResponse.statusCode) else {
            let message = (try? JSONDecoder().decode(ErrorResponse.self, from: data))?.error
                ?? "Request failed with status \(httpResponse.statusCode)"
            throw DayingAPIError.requestFailed(message)
        }
        let decoded = try JSONDecoder().decode(GenerateResponse.self, from: data)
        guard !decoded.code.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw DayingAPIError.invalidResponse
        }
        return decoded.code
    }
}

private struct GenerateRequest: Encodable {
    let prompt: String
}

private struct GenerateResponse: Decodable {
    let code: String
}

private struct ErrorResponse: Decodable {
    let error: String
}

enum DayingAPIError: LocalizedError {
    case invalidResponse
    case requestFailed(String)

    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Cloudflare Worker повернув некоректну відповідь."
        case .requestFailed(let message):
            return message
        }
    }
}
