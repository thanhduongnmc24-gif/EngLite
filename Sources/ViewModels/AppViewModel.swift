import Foundation
import SwiftUI

@MainActor
final class AppViewModel: ObservableObject {
    @Published var srsRecords: [String: SRSRecord] = [:]
    @Published var favoriteWordIds: Set<String> = []
    @Published var customWords: [VocabWord] = []
    @Published var settings: AppSettings = AppSettings()
    @Published var stats: UserProgressStats = UserProgressStats()

    @Published var hasGeminiKey: Bool = false
    @Published var highlightedNotificationWord: VocabWord? = nil

    let storage = StorageService()
    let geminiService = GeminiService()

    init() {
        loadAll()
    }

    var allWords: [VocabWord] {
        BuiltInData.words + customWords
    }

    var dueWords: [VocabWord] {
        allWords.filter { word in
            if let rec = srsRecords[word.id] {
                return rec.isDue
            }
            return true
        }
    }

    var masteredCount: Int {
        srsRecords.values.filter { $0.isMastered }.count
    }

    var favoriteWords: [VocabWord] {
        allWords.filter { favoriteWordIds.contains($0.id) }
    }

    func words(for topicId: String) -> [VocabWord] {
        if topicId == "favorites" {
            return favoriteWords
        }
        if topicId == "custom" {
            return customWords
        }
        return allWords.filter { $0.topicId == topicId }
    }

    func masteredCount(for topicId: String) -> Int {
        words(for: topicId).filter { srsRecords[$0.id]?.isMastered == true }.count
    }

    func loadAll() {
        let data = storage.load()
        self.srsRecords = data.srsRecords
        self.favoriteWordIds = data.favoriteWordIds
        self.customWords = data.customWords
        var loadedSettings = data.settings
        if loadedSettings.geminiModel.hasPrefix("gemini-2.") || loadedSettings.geminiModel.isEmpty {
            loadedSettings.geminiModel = "gemini-3.8-flash"
        }
        self.settings = loadedSettings
        self.stats = data.stats
        self.hasGeminiKey = (KeychainHelper.loadGeminiKey() != nil)
        normalizeDailyStatsIfNeeded()
    }

    func persist() {
        let data = PersistedUserData(
            srsRecords: srsRecords,
            favoriteWordIds: favoriteWordIds,
            customWords: customWords,
            settings: settings,
            stats: stats
        )
        storage.save(data)
    }

    func saveGeminiKey(_ key: String) {
        let trimmed = key.trimmingCharacters(in: .whitespacesAndNewlines)
        if trimmed.isEmpty {
            KeychainHelper.deleteGeminiKey()
            hasGeminiKey = false
        } else {
            _ = KeychainHelper.saveGeminiKey(trimmed)
            hasGeminiKey = true
        }
    }

    func currentGeminiKey() -> String {
        KeychainHelper.loadGeminiKey() ?? ""
    }

    func toggleFavorite(_ wordId: String) {
        if favoriteWordIds.contains(wordId) {
            favoriteWordIds.remove(wordId)
        } else {
            favoriteWordIds.insert(wordId)
        }
        persist()
    }

    func addCustomWord(_ word: VocabWord) {
        customWords.insert(word, at: 0)
        persist()
    }

    func addCustomWords(_ words: [VocabWord]) {
        customWords.insert(contentsOf: words, at: 0)
        persist()
    }

    func deleteCustomWord(_ wordId: String) {
        customWords.removeAll { $0.id == wordId }
        favoriteWordIds.remove(wordId)
        srsRecords.removeValue(forKey: wordId)
        persist()
    }

    func recordReview(wordId: String, grade: SRSGrade) {
        let updated = SRSManager.update(record: srsRecords[wordId], wordId: wordId, grade: grade)
        srsRecords[wordId] = updated
        incrementStudyActivity(speaking: false)
        persist()
    }

    func recordSpeakingPractice() {
        incrementStudyActivity(speaking: true)
        persist()
    }

    func openWordFromNotification(wordId: String) {
        if let found = allWords.first(where: { $0.id == wordId }) {
            highlightedNotificationWord = found
        }
    }

    func rescheduleNotifications(using notificationService: NotificationService) {
        let pool = dueWords.isEmpty ? allWords : dueWords
        notificationService.scheduleVocabNotifications(words: pool, settings: settings)
    }

    private func normalizeDailyStatsIfNeeded() {
        let today = Self.dayString(from: Date())
        if stats.todayDateString != today {
            stats.todayDateString = today
            stats.todayReviewedCount = 0
        }
    }

    private func incrementStudyActivity(speaking: Bool) {
        let today = Self.dayString(from: Date())
        let yesterday = Self.dayString(from: Calendar.current.date(byAdding: .day, value: -1, to: Date()) ?? Date())

        if stats.todayDateString != today {
            stats.todayDateString = today
            stats.todayReviewedCount = 0
        }

        if stats.lastStudyDateString != today {
            if stats.lastStudyDateString == yesterday {
                stats.streakDays += 1
            } else {
                stats.streakDays = 1
            }
            stats.lastStudyDateString = today
        }

        if speaking {
            stats.totalSpeakingPractices += 1
        } else {
            stats.todayReviewedCount += 1
            stats.totalReviews += 1
        }
    }

    private static func dayString(from date: Date) -> String {
        let fmt = DateFormatter()
        fmt.calendar = Calendar(identifier: .gregorian)
        fmt.dateFormat = "yyyy-MM-dd"
        return fmt.string(from: date)
    }
}
