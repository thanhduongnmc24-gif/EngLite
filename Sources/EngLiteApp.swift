import SwiftUI

@main
struct EngLiteApp: App {
    @StateObject private var appVM = AppViewModel()
    @StateObject private var speechService = SpeechService()
    @StateObject private var speechRecognizer = SpeechRecognitionService()
    @StateObject private var notificationService = NotificationService()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            MainTabView()
                .environmentObject(appVM)
                .environmentObject(speechService)
                .environmentObject(speechRecognizer)
                .environmentObject(notificationService)
                .onAppear {
                    notificationService.onSelectWordId = { wordId in
                        Task { @MainActor in
                            appVM.openWordFromNotification(wordId: wordId)
                        }
                    }
                    if appVM.settings.notificationsEnabled {
                        appVM.rescheduleNotifications(using: notificationService)
                    }
                }
                .onChange(of: scenePhase) { newPhase in
                    if newPhase == .active {
                        notificationService.refreshStatus()
                    }
                }
        }
    }
}
