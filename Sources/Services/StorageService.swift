import Foundation

struct PersistedUserData: Codable {
    var srsRecords: [String: SRSRecord] = [:]
    var favoriteWordIds: Set<String> = []
    var customWords: [VocabWord] = []
    var settings: AppSettings = AppSettings()
    var stats: UserProgressStats = UserProgressStats()
}

final class StorageService {
    private let fileURL: URL

    init() {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first
            ?? FileManager.default.temporaryDirectory
        self.fileURL = docs.appendingPathComponent("englite_userdata_v1.json")
    }

    func load() -> PersistedUserData {
        guard FileManager.default.fileExists(atPath: fileURL.path),
              let data = try? Data(contentsOf: fileURL),
              let decoded = try? JSONDecoder().decode(PersistedUserData.self, from: data) else {
            return PersistedUserData()
        }
        return decoded
    }

    func save(_ userData: PersistedUserData) {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        if let data = try? encoder.encode(userData) {
            try? data.write(to: fileURL, options: [.atomic])
        }
    }
}
