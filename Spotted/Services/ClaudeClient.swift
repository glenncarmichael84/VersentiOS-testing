import Foundation

struct VehicleIdentification {
    var make: String?
    var model: String?
    var year: Int?
    var confidence: Double?
}

enum ClaudeError: LocalizedError {
    case missingKey
    case badResponse(String)
    case decoding

    var errorDescription: String? {
        switch self {
        case .missingKey: return "No Claude API key set. Add one in Settings to use AI."
        case .badResponse(let message): return message
        case .decoding: return "Couldn't read the AI response."
        }
    }
}

/// Calls the Claude Messages API directly over HTTPS (Swift has no official
/// Anthropic SDK). Vehicle identification uses structured JSON output; the fun
/// fact is a short plain-text completion.
actor ClaudeClient {
    static let shared = ClaudeClient()

    private let modelID = "claude-opus-4-8"
    private let endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    // MARK: Identification

    func identify(images: [Data]) async throws -> VehicleIdentification {
        guard let key = Keychain.apiKey() else { throw ClaudeError.missingKey }

        var content: [[String: Any]] = images.prefix(3).map { data in
            [
                "type": "image",
                "source": [
                    "type": "base64",
                    "media_type": "image/jpeg",
                    "data": data.base64EncodedString()
                ]
            ]
        }
        content.append([
            "type": "text",
            "text": """
            Identify the car in these photos: its make, model, and model year. \
            If you are not reasonably sure of a field, return an empty string for \
            make/model and 0 for year rather than guessing. 'confidence' is your \
            overall confidence from 0 to 1.
            """
        ])

        let schema: [String: Any] = [
            "type": "object",
            "properties": [
                "make": ["type": "string"],
                "model": ["type": "string"],
                "year": ["type": "integer"],
                "confidence": ["type": "number"]
            ],
            "required": ["make", "model", "year", "confidence"],
            "additionalProperties": false
        ]

        let body: [String: Any] = [
            "model": modelID,
            "max_tokens": 1024,
            "messages": [["role": "user", "content": content]],
            "output_config": ["format": ["type": "json_schema", "schema": schema]]
        ]

        let text = try await send(body: body, key: key)
        guard let data = text.data(using: .utf8),
              let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            throw ClaudeError.decoding
        }

        let make = (object["make"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let model = (object["model"] as? String).flatMap { $0.isEmpty ? nil : $0 }
        let yearValue = (object["year"] as? Int) ?? Int((object["year"] as? Double) ?? 0)
        let year = yearValue > 1800 ? yearValue : nil
        let confidence = (object["confidence"] as? Double) ?? (object["confidence"] as? Int).map(Double.init)

        return VehicleIdentification(make: make, model: model, year: year, confidence: confidence)
    }

    // MARK: Fun fact

    func funFact(make: String, model: String?, year: Int?) async throws -> String {
        guard let key = Keychain.apiKey() else { throw ClaudeError.missingKey }

        var description = make
        if let model, !model.isEmpty { description += " \(model)" }
        if let year { description += " (\(year))" }

        let body: [String: Any] = [
            "model": modelID,
            "max_tokens": 400,
            "messages": [[
                "role": "user",
                "content": """
                Tell me one genuinely interesting, accurate fact about the \
                \(description). Two or three sentences, friendly and conversational, \
                no preamble or restating the question. If you are unsure of specifics, \
                keep the fact general to the make or model.
                """
            ]]
        ]

        return try await send(body: body, key: key).trimmingCharacters(in: .whitespacesAndNewlines)
    }

    // MARK: Transport

    private func send(body: [String: Any], key: String) async throws -> String {
        var request = URLRequest(url: endpoint)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(key, forHTTPHeaderField: "x-api-key")
        request.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
        request.timeoutInterval = 60
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw ClaudeError.badResponse("No response from Claude.")
        }
        guard (200..<300).contains(http.statusCode) else {
            let detail = (try? JSONSerialization.jsonObject(with: data) as? [String: Any])
                .flatMap { ($0?["error"] as? [String: Any])?["message"] as? String }
            throw ClaudeError.badResponse(detail ?? "Claude returned HTTP \(http.statusCode).")
        }

        guard let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let blocks = object["content"] as? [[String: Any]] else {
            throw ClaudeError.decoding
        }
        let text = blocks
            .filter { ($0["type"] as? String) == "text" }
            .compactMap { $0["text"] as? String }
            .joined()
        guard !text.isEmpty else { throw ClaudeError.decoding }
        return text
    }
}
