import SwiftUI

struct AITutorView: View {
    var onBackToHome: (() -> Void)? = nil

    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @EnvironmentObject private var recognizer: SpeechRecognitionService

    @FocusState private var isInputFocused: Bool
    @State private var selectedScenario: RoleplayScenario = BuiltInData.roleplayScenarios[0]
    @State private var messages: [AIChatMessage] = []
    @State private var inputText: String = ""
    @State private var isSending: Bool = false
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                scenarioStrip

                if !appVM.hasGeminiKey {
                    HStack(spacing: 10) {
                        Image(systemName: "key.fill")
                            .foregroundColor(.orange)
                        Text("Chưa nhập Gemini API Key. Hãy vào tab Cá nhân để thêm khóa API miễn phí từ Google AI Studio.")
                            .font(.caption)
                    }
                    .padding(10)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.orange.opacity(0.14))
                }

                ScrollViewReader { proxy in
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(messages) { msg in
                                chatBubble(msg)
                                    .id(msg.id)
                            }

                            if isSending {
                                HStack {
                                    ProgressView()
                                        .padding(.trailing, 6)
                                    Text("Gemini đang trả lời...")
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }

                            if let err = errorMessage {
                                Text(err)
                                    .font(.caption)
                                    .foregroundColor(.red)
                                    .padding(10)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .background(Color.red.opacity(0.1))
                                    .cornerRadius(10)
                            }
                        }
                        .padding()
                    }
                    .scrollDismissesKeyboard(.interactively)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        dismissKeyboard()
                    }
                    .onChange(of: messages.count) { _ in
                        if let lastId = messages.last?.id {
                            withAnimation {
                                proxy.scrollTo(lastId, anchor: .bottom)
                            }
                        }
                    }
                }

                Divider()
                inputBar
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Gia sư Gemini AI")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button {
                        if isInputFocused {
                            dismissKeyboard()
                        } else {
                            onBackToHome?()
                        }
                    } label: {
                        HStack(spacing: 4) {
                            Image(systemName: isInputFocused ? "keyboard.chevron.compact.down" : "chevron.left")
                                .font(.body.weight(.semibold))
                            Text(isInputFocused ? "Ẩn phím" : "Quay lại")
                                .font(.subheadline.weight(.medium))
                        }
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        dismissKeyboard()
                        startScenario(selectedScenario)
                    } label: {
                        Image(systemName: "arrow.counterclockwise")
                    }
                }
                ToolbarItemGroup(placement: .keyboard) {
                    Spacer()
                    Button {
                        dismissKeyboard()
                    } label: {
                        Label("Ẩn bàn phím", systemImage: "keyboard.chevron.compact.down")
                            .font(.subheadline.weight(.semibold))
                    }
                }
            }
            .onAppear {
                if messages.isEmpty {
                    startScenario(selectedScenario)
                }
            }
            .onChange(of: recognizer.recognizedText) { newText in
                if recognizer.isRecording && !newText.isEmpty {
                    inputText = newText
                }
            }
            .onDisappear {
                recognizer.stopRecording()
            }
        }
    }

    private var scenarioStrip: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(BuiltInData.roleplayScenarios) { scenario in
                    let isSelected = scenario.id == selectedScenario.id
                    Button {
                        selectedScenario = scenario
                        startScenario(scenario)
                    } label: {
                        Label(scenario.title, systemImage: scenario.icon)
                            .font(.caption.weight(.semibold))
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                            .background(isSelected ? Color.indigo : Color(.secondarySystemGroupedBackground))
                            .foregroundColor(isSelected ? .white : .primary)
                            .clipShape(Capsule())
                    }
                }
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
        }
        .background(Color(.systemBackground))
    }

    private func chatBubble(_ msg: AIChatMessage) -> some View {
        HStack {
            if msg.isUser { Spacer(minLength: 40) }

            VStack(alignment: .leading, spacing: 6) {
                Text(msg.text)
                    .font(.subheadline)
                    .foregroundColor(msg.isUser ? .white : .primary)

                if !msg.isUser {
                    HStack {
                        Button {
                            let englishOnly = GeminiService.extractEnglishLine(from: msg.text)
                            speechService.speak(englishOnly, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                        } label: {
                            Label("Nghe câu tiếng Anh", systemImage: "speaker.wave.2.fill")
                                .font(.caption2.weight(.semibold))
                        }
                        .tint(.indigo)
                        Spacer()
                    }
                }
            }
            .padding(12)
            .background(msg.isUser ? Color.indigo : Color(.secondarySystemGroupedBackground))
            .cornerRadius(16)

            if !msg.isUser { Spacer(minLength: 40) }
        }
    }

    private var inputBar: some View {
        HStack(spacing: 8) {
            if isInputFocused {
                Button {
                    dismissKeyboard()
                } label: {
                    Image(systemName: "keyboard.chevron.compact.down")
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundColor(.secondary)
                        .frame(width: 32, height: 32)
                        .background(Color(.secondarySystemGroupedBackground))
                        .clipShape(Circle())
                }
            }

            Button {
                dismissKeyboard()
                if recognizer.isRecording {
                    recognizer.stopRecording()
                } else {
                    speechService.stop()
                    recognizer.startRecording(accent: appVM.settings.voiceAccent)
                }
            } label: {
                Image(systemName: recognizer.isRecording ? "stop.circle.fill" : "mic.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(recognizer.isRecording ? .red : .indigo)
            }

            TextField(recognizer.isRecording ? "Đang nghe bạn nói tiếng Anh..." : "Nhập hoặc nói tiếng Anh...", text: $inputText, axis: .vertical)
                .focused($isInputFocused)
                .lineLimit(1...4)
                .padding(.horizontal, 12)
                .padding(.vertical, 8)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(18)

            Button {
                sendMessage()
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.system(size: 32))
                    .foregroundColor(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending ? .gray : .indigo)
            }
            .disabled(inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.systemBackground))
    }

    private func startScenario(_ scenario: RoleplayScenario) {
        errorMessage = nil
        recognizer.stopRecording()
        let intro = "\(scenario.starterEnglish)\n🇻🇳 Dịch: \(scenario.starterVietnamese)"
        messages = [AIChatMessage(isUser: false, text: intro)]
        if appVM.settings.autoSpeakAIReply {
            speechService.speak(scenario.starterEnglish, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
        }
    }

    private func sendMessage() {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        dismissKeyboard()
        recognizer.stopRecording()
        let apiKey = appVM.currentGeminiKey()
        guard !apiKey.isEmpty else {
            errorMessage = GeminiError.missingAPIKey.localizedDescription
            return
        }

        let userMsg = AIChatMessage(isUser: true, text: trimmed)
        let currentHistory = messages
        messages.append(userMsg)
        inputText = ""
        errorMessage = nil
        isSending = true

        Task {
            do {
                let reply = try await appVM.geminiService.sendRoleplayMessage(
                    history: currentHistory,
                    scenario: selectedScenario,
                    userText: trimmed,
                    apiKey: apiKey,
                    model: appVM.settings.geminiModel
                )
                let botMsg = AIChatMessage(isUser: false, text: reply)
                messages.append(botMsg)
                appVM.recordSpeakingPractice()
                if appVM.settings.autoSpeakAIReply {
                    let englishOnly = GeminiService.extractEnglishLine(from: reply)
                    speechService.speak(englishOnly, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                }
            } catch {
                errorMessage = error.localizedDescription
            }
            isSending = false
        }
    }

    private func dismissKeyboard() {
        isInputFocused = false
        UIApplication.shared.sendAction(#selector(UIResponder.resignFirstResponder), to: nil, from: nil, for: nil)
    }
}
