import SwiftUI

struct SettingsProgressView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @EnvironmentObject private var notificationService: NotificationService

    @State private var apiKeyInput: String = ""
    @State private var showAPIKey: Bool = false
    @State private var keyStatusMessage: String? = nil
    @State private var isTestingKey: Bool = false
    @State private var testNotifySent: Bool = false

    private let suggestedModels = [
        "gemini-3.8-flash",
        "gemini-3.5-flash-lite",
        "gemini-3.1-flash-lite",
        "gemini-3.1-pro-preview"
    ]

    var body: some View {
        NavigationStack {
            Form {
                Section("Tiến độ học của bạn") {
                    HStack {
                        statTile(title: "Chuỗi ngày", value: "\(appVM.stats.streakDays)", icon: "flame.fill", color: .orange)
                        statTile(title: "Từ đã thuộc", value: "\(appVM.masteredCount)", icon: "checkmark.seal.fill", color: .green)
                        statTile(title: "Luyện nói", value: "\(appVM.stats.totalSpeakingPractices)", icon: "mic.fill", color: .indigo)
                    }
                    .padding(.vertical, 4)

                    Stepper("Mục tiêu mỗi ngày: \(appVM.settings.dailyGoalWords) từ", value: $appVM.settings.dailyGoalWords, in: 5...60, step: 5)
                        .onChange(of: appVM.settings.dailyGoalWords) { _ in
                            appVM.persist()
                        }
                }

                Section {
                    Toggle("Bật thông báo từ vựng hằng ngày", isOn: $appVM.settings.notificationsEnabled)
                        .onChange(of: appVM.settings.notificationsEnabled) { enabled in
                            if enabled {
                                notificationService.requestPermission { granted in
                                    if granted {
                                        appVM.persist()
                                        appVM.rescheduleNotifications(using: notificationService)
                                    } else {
                                        appVM.settings.notificationsEnabled = false
                                        appVM.persist()
                                    }
                                }
                            } else {
                                appVM.persist()
                                appVM.rescheduleNotifications(using: notificationService)
                            }
                        }

                    if appVM.settings.notificationsEnabled {
                        Picker("Số lần nhắc mỗi ngày", selection: $appVM.settings.notificationsPerDay) {
                            Text("2 lần / ngày").tag(2)
                            Text("4 lần / ngày").tag(4)
                            Text("6 lần / ngày").tag(6)
                            Text("8 lần / ngày").tag(8)
                        }
                        .onChange(of: appVM.settings.notificationsPerDay) { _ in
                            appVM.persist()
                            appVM.rescheduleNotifications(using: notificationService)
                        }

                        Picker("Giờ bắt đầu", selection: $appVM.settings.notifyStartHour) {
                            ForEach(6..<20, id: \.self) { h in
                                Text("\(h):00").tag(h)
                            }
                        }
                        .onChange(of: appVM.settings.notifyStartHour) { _ in
                            if appVM.settings.notifyEndHour <= appVM.settings.notifyStartHour {
                                appVM.settings.notifyEndHour = min(23, appVM.settings.notifyStartHour + 2)
                            }
                            appVM.persist()
                            appVM.rescheduleNotifications(using: notificationService)
                        }

                        Picker("Giờ kết thúc", selection: $appVM.settings.notifyEndHour) {
                            ForEach((appVM.settings.notifyStartHour + 1)..<24, id: \.self) { h in
                                Text("\(h):00").tag(h)
                            }
                        }
                        .onChange(of: appVM.settings.notifyEndHour) { _ in
                            appVM.persist()
                            appVM.rescheduleNotifications(using: notificationService)
                        }

                        HStack {
                            Text("Đã lên lịch sẵn")
                            Spacer()
                            Text("\(notificationService.pendingCount) thông báo")
                                .foregroundColor(.secondary)
                        }
                    }

                    Button {
                        notificationService.requestPermission { granted in
                            if granted, let sample = appVM.allWords.randomElement() {
                                notificationService.sendTestNotification(word: sample)
                                testNotifySent = true
                            }
                        }
                    } label: {
                        Label("Gửi thông báo từ vựng thử (sau 5 giây)", systemImage: "bell.badge.fill")
                    }

                    if testNotifySent {
                        Text("Đã hẹn thông báo thử sau 5 giây. Bạn có thể chạm vào thông báo để mở thẳng thẻ từ!")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                } header: {
                    Text("Thông báo nhắc từ vựng")
                } footer: {
                    Text("Hoạt động hoàn toàn offline bằng Local Notification trên iPhone, không cần mạng hay máy chủ.")
                }

                Section {
                    HStack {
                        if showAPIKey {
                            TextField("Dán Gemini API Key (AIza...)", text: $apiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        } else {
                            SecureField("Dán Gemini API Key (AIza...)", text: $apiKeyInput)
                                .textInputAutocapitalization(.never)
                                .autocorrectionDisabled(true)
                        }
                        Button {
                            showAPIKey.toggle()
                        } label: {
                            Image(systemName: showAPIKey ? "eye.slash" : "eye")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(.plain)
                    }

                    Picker("Model Gemini", selection: $appVM.settings.geminiModel) {
                        ForEach(suggestedModels, id: \.self) { m in
                            Text(m).tag(m)
                        }
                    }
                    .onChange(of: appVM.settings.geminiModel) { _ in
                        appVM.persist()
                    }

                    HStack {
                        Button("Lưu API Key") {
                            appVM.saveGeminiKey(apiKeyInput)
                            keyStatusMessage = appVM.hasGeminiKey ? "Đã lưu an toàn vào Keychain." : "Đã xóa API Key."
                        }
                        .buttonStyle(.borderedProminent)

                        Spacer()

                        Button {
                            testGemini()
                        } label: {
                            if isTestingKey {
                                ProgressView()
                            } else {
                                Text("Kiểm tra kết nối")
                            }
                        }
                        .buttonStyle(.bordered)
                        .disabled(isTestingKey || apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }

                    if let status = keyStatusMessage {
                        Text(status)
                            .font(.caption)
                            .foregroundColor(status.contains("Lỗi") ? .red : .green)
                    }
                } header: {
                    Text("Cấu hình Gemini AI")
                } footer: {
                    Text("API Key được lưu cục bộ trong iOS Keychain. Dùng cho Gia sư AI, giải thích từ vựng và tạo từ mới theo chủ đề.")
                }

                Section("Âm thanh & Giọng đọc") {
                    Picker("Giọng phát âm", selection: $appVM.settings.voiceAccent) {
                        ForEach(VoiceAccent.allCases) { accent in
                            Text(accent.label).tag(accent)
                        }
                    }
                    .onChange(of: appVM.settings.voiceAccent) { _ in
                        appVM.persist()
                    }

                    VStack(alignment: .leading) {
                        HStack {
                            Text("Tốc độ đọc")
                            Spacer()
                            Text(String(format: "%.2fx", appVM.settings.speechRate / 0.5))
                                .foregroundColor(.secondary)
                        }
                        Slider(value: $appVM.settings.speechRate, in: 0.32...0.60, step: 0.02)
                            .onChange(of: appVM.settings.speechRate) { _ in
                                appVM.persist()
                            }
                    }

                    Toggle("Tự đọc câu tiếng Anh của Gia sư AI", isOn: $appVM.settings.autoSpeakAIReply)
                        .onChange(of: appVM.settings.autoSpeakAIReply) { _ in
                            appVM.persist()
                        }

                    Button {
                        speechService.speak("Hello! Welcome to EngLite. Let's practice English together.", accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                    } label: {
                        Label("Nghe thử giọng đọc", systemImage: "speaker.wave.2.fill")
                    }
                }
            }
            .scrollDismissesKeyboard(.interactively)
            .navigationTitle("Cá nhân & Cài đặt")
            .onAppear {
                apiKeyInput = appVM.currentGeminiKey()
                notificationService.refreshStatus()
            }
        }
    }

    private func statTile(title: String, value: String, icon: String, color: Color) -> some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title3)
            Text(value)
                .font(.title2.bold())
            Text(title)
                .font(.caption2)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
    }

    private func testGemini() {
        let key = apiKeyInput.trimmingCharacters(in: .whitespacesAndNewlines)
        appVM.saveGeminiKey(key)
        isTestingKey = true
        keyStatusMessage = nil
        Task {
            do {
                let reply = try await appVM.geminiService.testConnection(apiKey: key, model: appVM.settings.geminiModel)
                keyStatusMessage = "Kết nối thành công: \(reply)"
            } catch {
                keyStatusMessage = "Lỗi: \(error.localizedDescription)"
            }
            isTestingKey = false
        }
    }
}
