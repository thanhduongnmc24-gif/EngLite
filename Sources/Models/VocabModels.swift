import Foundation

struct VocabWord: Identifiable, Codable, Hashable {
    let id: String
    let english: String
    let partOfSpeech: String
    let ipa: String
    let vietnamese: String
    let exampleEn: String
    let exampleVi: String
    let topicId: String
    var isCustom: Bool = false

    init(
        id: String = UUID().uuidString,
        english: String,
        partOfSpeech: String,
        ipa: String,
        vietnamese: String,
        exampleEn: String,
        exampleVi: String,
        topicId: String,
        isCustom: Bool = false
    ) {
        self.id = id
        self.english = english
        self.partOfSpeech = partOfSpeech
        self.ipa = ipa
        self.vietnamese = vietnamese
        self.exampleEn = exampleEn
        self.exampleVi = exampleVi
        self.topicId = topicId
        self.isCustom = isCustom
    }
}

struct VocabTopic: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let colorName: String
}

enum SRSGrade: Int, CaseIterable {
    case again = 0
    case hard = 1
    case good = 2
    case easy = 3

    var title: String {
        switch self {
        case .again: return "Quên"
        case .hard: return "Khó"
        case .good: return "Nhớ"
        case .easy: return "Rất dễ"
        }
    }

    var hint: String {
        switch self {
        case .again: return "Ôn lại ngay"
        case .hard: return "1 ngày"
        case .good: return "Tăng nhịp"
        case .easy: return "Giãn xa"
        }
    }
}

struct SRSRecord: Codable, Hashable {
    var wordId: String
    var repetitions: Int = 0
    var intervalDays: Int = 0
    var easeFactor: Double = 2.5
    var nextReviewDate: Date = Date()
    var lastReviewedDate: Date? = nil
    var wrongCount: Int = 0

    var isMastered: Bool {
        repetitions >= 3 && intervalDays >= 6
    }

    var isDue: Bool {
        nextReviewDate <= Date()
    }
}

struct DialogueLine: Identifiable, Hashable {
    let id: String
    let speaker: String
    let english: String
    let vietnamese: String
    let pronunciationTip: String

    init(
        id: String = UUID().uuidString,
        speaker: String,
        english: String,
        vietnamese: String,
        pronunciationTip: String = ""
    ) {
        self.id = id
        self.speaker = speaker
        self.english = english
        self.vietnamese = vietnamese
        self.pronunciationTip = pronunciationTip
    }
}

struct DialogueLesson: Identifiable, Hashable {
    let id: String
    let title: String
    let subtitle: String
    let icon: String
    let level: String
    let lines: [DialogueLine]
}

struct SurvivalPhrase: Identifiable, Hashable {
    let id: String
    let category: String
    let english: String
    let vietnamese: String
    let ipa: String
}

struct AIChatMessage: Identifiable, Codable, Hashable {
    let id: UUID
    let isUser: Bool
    let text: String
    let timestamp: Date

    init(id: UUID = UUID(), isUser: Bool, text: String, timestamp: Date = Date()) {
        self.id = id
        self.isUser = isUser
        self.text = text
        self.timestamp = timestamp
    }
}

struct RoleplayScenario: Identifiable, Hashable {
    let id: String
    let title: String
    let icon: String
    let description: String
    let starterEnglish: String
    let starterVietnamese: String
    let systemInstruction: String
}

struct WordMatchToken: Identifiable, Hashable {
    let id = UUID()
    let word: String
    let isMatched: Bool
}

struct SpeakingEvaluation: Hashable {
    let targetText: String
    let spokenText: String
    let tokens: [WordMatchToken]
    let accuracyPercent: Int
}

enum VoiceAccent: String, Codable, CaseIterable, Identifiable {
    case us = "en-US"
    case uk = "en-GB"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .us: return "Giọng Mỹ (US)"
        case .uk: return "Giọng Anh (UK)"
        }
    }
}

struct AppSettings: Codable {
    var voiceAccent: VoiceAccent = .us
    var speechRate: Float = 0.48
    var autoSpeakAIReply: Bool = true
    var geminiModel: String = "gemini-2.5-flash"

    var notificationsEnabled: Bool = false
    var notificationsPerDay: Int = 4
    var notifyStartHour: Int = 8
    var notifyEndHour: Int = 21
    var dailyGoalWords: Int = 15
}

struct UserProgressStats: Codable {
    var streakDays: Int = 0
    var lastStudyDateString: String = ""
    var todayReviewedCount: Int = 0
    var todayDateString: String = ""
    var totalReviews: Int = 0
    var totalSpeakingPractices: Int = 0
}
