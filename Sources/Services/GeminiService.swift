import Foundation

enum GeminiError: LocalizedError {
    case missingAPIKey
    case invalidURL
    case apiError(String)
    case emptyResponse

    var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "Chưa nhập Gemini API Key. Vào tab Cá nhân để thêm khóa API của bạn."
        case .invalidURL:
            return "Tên model Gemini không hợp lệ."
        case .apiError(let msg):
            return "Lỗi Gemini API: \(msg)"
        case .emptyResponse:
            return "Gemini không trả về nội dung."
        }
    }
}

final class GeminiService {
    func sendRoleplayMessage(
        history: [AIChatMessage],
        scenario: RoleplayScenario,
        userText: String,
        apiKey: String,
        model: String
    ) async throws -> String {
        let systemPrompt = """
        You are EngLite, a warm and encouraging English conversation tutor for Vietnamese beginners (level A1-A2).
        Current roleplay scenario: \(scenario.title) - \(scenario.systemInstruction)

        Rules for every reply:
        1. Reply naturally in 1 to 2 VERY SIMPLE, short English sentences suited for beginners, continuing the conversation.
        2. On the next line, write "🇻🇳 Dịch: " followed by the natural Vietnamese translation of your English reply.
        3. If the user made a grammar or vocabulary mistake (or could say it more naturally), add a 3rd line: "💡 Góp ý: " with a brief, friendly tip in Vietnamese and the corrected English phrase. If the user's English is already good, write "💡 Góp ý: Câu của bạn rất tốt!"
        4. Keep the entire response concise and easy to read on a phone screen.
        """

        var contents: [[String: Any]] = []
        let recent = history.suffix(10)
        for msg in recent {
            contents.append([
                "role": msg.isUser ? "user" : "model",
                "parts": [["text": msg.text]]
            ])
        }
        contents.append([
            "role": "user",
            "parts": [["text": userText]]
        ])

        return try await generateContent(
            systemInstruction: systemPrompt,
            contents: contents,
            apiKey: apiKey,
            model: model
        )
    }

    func explainWord(_ word: VocabWord, apiKey: String, model: String) async throws -> String {
        let prompt = """
        Giải thích ngắn gọn bằng tiếng Việt cho người mới học tiếng Anh (trình độ cơ bản A1-A2) về từ: "\(word.english)" (\(word.partOfSpeech), nghĩa: \(word.vietnamese)).
        Gồm đúng 3 mục ngắn:
        1. Cách dùng thực tế trong giao tiếp hằng ngày (1-2 câu).
        2. 2 câu ví dụ giao tiếp cực ngắn + dịch tiếng Việt.
        3. Mẹo nhớ nhanh hoặc cụm từ hay đi kèm.
        """
        return try await generateContent(
            systemInstruction: nil,
            contents: [["role": "user", "parts": [["text": prompt]]]],
            apiKey: apiKey,
            model: model
        )
    }

    func generateTopicVocab(topicPrompt: String, apiKey: String, model: String) async throws -> [VocabWord] {
        let prompt = """
        Generate 5 basic everyday English vocabulary words (A1-A2 level) for the topic: "\(topicPrompt)".
        Return ONLY a valid JSON array with no markdown code fences and no extra text.
        Each item must have exact keys:
        "english", "partOfSpeech", "ipa", "vietnamese", "exampleEn", "exampleVi"
        """
        let raw = try await generateContent(
            systemInstruction: "You output strictly valid raw JSON arrays without markdown formatting.",
            contents: [["role": "user", "parts": [["text": prompt]]]],
            apiKey: apiKey,
            model: model
        )

        let cleaned = raw
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        guard let startIdx = cleaned.firstIndex(of: "["),
              let endIdx = cleaned.lastIndex(of: "]"),
              startIdx <= endIdx else {
            throw GeminiError.apiError("Không đọc được danh sách từ vựng từ phản hồi AI.")
        }

        let jsonSlice = String(cleaned[startIdx...endIdx])
        guard let data = jsonSlice.data(using: .utf8) else {
            throw GeminiError.emptyResponse
        }

        struct RawWord: Decodable {
            let english: String
            let partOfSpeech: String
            let ipa: String
            let vietnamese: String
            let exampleEn: String
            let exampleVi: String
        }

        let decoded = try JSONDecoder().decode([RawWord].self, from: data)
        return decoded.map { item in
            VocabWord(
                id: "custom_\(UUID().uuidString.prefix(8))",
                english: item.english,
                partOfSpeech: item.partOfSpeech,
                ipa: item.ipa,
                vietnamese: item.vietnamese,
                exampleEn: item.exampleEn,
                exampleVi: item.exampleVi,
                topicId: "custom",
                isCustom: true
            )
        }
    }

    func testConnection(apiKey: String, model: String) async throws -> String {
        let reply = try await generateContent(
            systemInstruction: nil,
            contents: [["role": "user", "parts": [["text": "Say 'Hello! Gemini is ready to help you learn English.' in one short line."]]]],
            apiKey: apiKey,
            model: model
        )
        return reply
    }

    static func extractEnglishLine(from aiReply: String) -> String {
        let lines = aiReply
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
        var englishLines: [String] = []
        for line in lines {
            if line.hasPrefix("🇻🇳") || line.hasPrefix("💡") || line.lowercased().hasPrefix("dịch:") || line.lowercased().hasPrefix("góp ý:") {
                break
            }
            englishLines.append(line)
        }
        return englishLines.isEmpty ? aiReply : englishLines.joined(separator: " ")
    }

    private func generateContent(
        systemInstruction: String?,
        contents: [[String: Any]],
        apiKey: String,
        model: String
    ) async throws -> String {
        let key = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !key.isEmpty else { throw GeminiError.missingAPIKey }

        let safeModel = model.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? "gemini-2.5-flash" : model.trimmingCharacters(in: .whitespacesAndNewlines)
        let urlString = "https://generativelanguage.googleapis.com/v1beta/models/\(safeModel):generateContent?key=\(key)"
        guard let url = URL(string: urlString) else { throw GeminiError.invalidURL }

        var body: [String: Any] = [
            "contents": contents,
            "generationConfig": [
                "temperature": 0.7,
                "maxOutputTokens": 512
            ]
        ]

        if let systemInstruction = systemInstruction {
            body["systemInstruction"] = [
                "parts": [["text": systemInstruction]]
            ]
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 30
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else {
            throw GeminiError.emptyResponse
        }

        if http.statusCode >= 400 {
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let err = json["error"] as? [String: Any],
               let msg = err["message"] as? String {
                throw GeminiError.apiError(msg)
            }
            throw GeminiError.apiError("HTTP \(http.statusCode)")
        }

        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let candidates = json["candidates"] as? [[String: Any]],
              let first = candidates.first,
              let content = first["content"] as? [String: Any],
              let parts = content["parts"] as? [[String: Any]] else {
            throw GeminiError.emptyResponse
        }

        let text = parts.compactMap { $0["text"] as? String }.joined(separator: "\n").trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty else { throw GeminiError.emptyResponse }
        return text
    }
}
