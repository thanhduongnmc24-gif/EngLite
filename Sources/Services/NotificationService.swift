import Foundation
import UserNotifications

final class NotificationService: NSObject, ObservableObject, UNUserNotificationCenterDelegate {
    @Published var permissionGranted: Bool = false
    @Published var pendingCount: Int = 0

    var onSelectWordId: ((String) -> Void)?

    override init() {
        super.init()
        UNUserNotificationCenter.current().delegate = self
        refreshStatus()
    }

    func refreshStatus() {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { [weak self] settings in
            DispatchQueue.main.async {
                self?.permissionGranted = (settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional)
            }
        }
        center.getPendingNotificationRequests { [weak self] requests in
            DispatchQueue.main.async {
                self?.pendingCount = requests.count
            }
        }
    }

    func requestPermission(completion: @escaping (Bool) -> Void) {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { [weak self] granted, _ in
            DispatchQueue.main.async {
                self?.permissionGranted = granted
                completion(granted)
            }
        }
    }

    func scheduleVocabNotifications(words: [VocabWord], settings: AppSettings) {
        let center = UNUserNotificationCenter.current()
        center.removeAllPendingNotificationRequests()

        guard settings.notificationsEnabled, !words.isEmpty else {
            refreshStatus()
            return
        }

        let perDay = max(1, min(8, settings.notificationsPerDay))
        let startHour = max(6, min(21, settings.notifyStartHour))
        let endHour = max(startHour + 1, min(23, settings.notifyEndHour))
        let totalSpanMinutes = (endHour - startHour) * 60
        let stepMinutes = perDay > 1 ? totalSpanMinutes / (perDay - 1) : 0

        let maxNotifications = 54 // Stay safely below iOS limit of 64 pending local notifications
        let daysToSchedule = max(1, maxNotifications / perDay)

        let calendar = Calendar.current
        let now = Date()
        var shuffledWords = words.shuffled()
        var wordIndex = 0
        var scheduled = 0

        for dayOffset in 0..<daysToSchedule {
            guard let targetDay = calendar.date(byAdding: .day, value: dayOffset, to: now) else { continue }
            for slot in 0..<perDay {
                guard scheduled < maxNotifications else { break }

                let minutesFromStart = slot * stepMinutes
                let hour = startHour + (minutesFromStart / 60)
                let minute = minutesFromStart % 60

                var comps = calendar.dateComponents([.year, .month, .day], from: targetDay)
                comps.hour = hour
                comps.minute = minute
                comps.second = 0

                guard let fireDate = calendar.date(from: comps), fireDate > now.addingTimeInterval(30) else {
                    continue
                }

                if wordIndex >= shuffledWords.count {
                    shuffledWords = words.shuffled()
                    wordIndex = 0
                }
                let word = shuffledWords[wordIndex]
                wordIndex += 1

                let content = UNMutableNotificationContent()
                content.title = "Từ vựng: \(word.english) \(word.ipa)"
                content.subtitle = "Nghĩa: \(word.vietnamese)"
                content.body = "VD: \(word.exampleEn) (\(word.exampleVi))"
                content.sound = .default
                content.userInfo = ["wordId": word.id]

                let trigger = UNCalendarNotificationTrigger(dateMatching: comps, repeats: false)
                let request = UNNotificationRequest(
                    identifier: "englite_vocab_\(dayOffset)_\(slot)_\(word.id)",
                    content: content,
                    trigger: trigger
                )
                center.add(request)
                scheduled += 1
            }
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            self.refreshStatus()
        }
    }

    func sendTestNotification(word: VocabWord) {
        let content = UNMutableNotificationContent()
        content.title = "Từ vựng: \(word.english) \(word.ipa)"
        content.subtitle = "Nghĩa: \(word.vietnamese)"
        content.body = "VD: \(word.exampleEn) (\(word.exampleVi))"
        content.sound = .default
        content.userInfo = ["wordId": word.id]

        let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
        let request = UNNotificationRequest(
            identifier: "englite_test_\(UUID().uuidString)",
            content: content,
            trigger: trigger
        )
        UNUserNotificationCenter.current().add(request)
    }

    // Show notification banner even when the app is in foreground
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        willPresent notification: UNNotification,
        withCompletionHandler completionHandler: @escaping (UNNotificationPresentationOptions) -> Void
    ) {
        completionHandler([.banner, .sound, .list])
    }

    // Open the specific word card when user taps the notification
    func userNotificationCenter(
        _ center: UNUserNotificationCenter,
        didReceive response: UNNotificationResponse,
        withCompletionHandler completionHandler: @escaping () -> Void
    ) {
        if let wordId = response.notification.request.content.userInfo["wordId"] as? String {
            DispatchQueue.main.async {
                self.onSelectWordId?(wordId)
            }
        }
        completionHandler()
    }
}
