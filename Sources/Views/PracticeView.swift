import SwiftUI

enum PracticeMode: String, CaseIterable, Identifiable {
    case speaking = "Luyện nói"
    case quiz = "Trắc nghiệm"
    case dictation = "Nghe & gõ"

    var id: String { rawValue }
}

struct PracticeView: View {
    @State private var selectedMode: PracticeMode = .speaking

    var body: some View {
        NavigationStack {
            VStack(spacing: 12) {
                Picker("Chế độ luyện tập", selection: $selectedMode) {
                    ForEach(PracticeMode.allCases) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                switch selectedMode {
                case .speaking:
                    SpeakingPracticeSubView()
                case .quiz:
                    VocabQuizSubView()
                case .dictation:
                    DictationSubView()
                }
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Luyện tập & Nói")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct SpeakingPracticeSubView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService
    @EnvironmentObject private var recognizer: SpeechRecognitionService

    @State private var practiceSentences: Bool = true
    @State private var currentIndex: Int = 0
    @State private var evaluation: SpeakingEvaluation? = nil

    private var promptItems: [(target: String, ipa: String, meaning: String)] {
        if practiceSentences {
            let phrases = BuiltInData.survivalPhrases.map { ($0.english, $0.ipa, $0.vietnamese) }
            let examples = appVM.allWords.prefix(20).map { ($0.exampleEn, $0.ipa, $0.exampleVi) }
            return phrases + examples
        } else {
            return appVM.allWords.map { ($0.english, $0.ipa, $0.vietnamese) }
        }
    }

    private var currentItem: (target: String, ipa: String, meaning: String) {
        let items = promptItems
        guard !items.isEmpty else {
            return ("Hello, nice to meet you.", "/həˈloʊ/", "Xin chào, rất vui được gặp bạn.")
        }
        return items[currentIndex % items.count]
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                HStack(spacing: 10) {
                    Button {
                        practiceSentences = true
                        resetCurrent()
                    } label: {
                        Text("Câu giao tiếp")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(practiceSentences ? Color.indigo : Color(.secondarySystemGroupedBackground))
                            .foregroundColor(practiceSentences ? .white : .primary)
                            .cornerRadius(10)
                    }

                    Button {
                        practiceSentences = false
                        resetCurrent()
                    } label: {
                        Text("Từ vựng đơn")
                            .font(.subheadline.weight(.semibold))
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(!practiceSentences ? Color.indigo : Color(.secondarySystemGroupedBackground))
                            .foregroundColor(!practiceSentences ? .white : .primary)
                            .cornerRadius(10)
                    }
                }

                VStack(spacing: 12) {
                    Text("Hãy đọc to câu/từ sau:")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.secondary)

                    if let eval = evaluation {
                        highlightedTargetText(eval.tokens)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                    } else {
                        Text(currentItem.target)
                            .font(.title2.bold())
                            .multilineTextAlignment(.center)
                    }

                    if !currentItem.ipa.isEmpty {
                        Text(currentItem.ipa)
                            .font(.subheadline)
                            .foregroundColor(.indigo)
                    }

                    Text(currentItem.meaning)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)

                    HStack(spacing: 12) {
                        Button {
                            recognizer.stopRecording()
                            speechService.speak(currentItem.target, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                        } label: {
                            Label("Nghe mẫu", systemImage: "speaker.wave.2.fill")
                        }
                        .buttonStyle(.borderedProminent)
                        .controlSize(.small)

                        Button {
                            recognizer.stopRecording()
                            speechService.speak(currentItem.target, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true)
                        } label: {
                            Label("Nghe chậm", systemImage: "tortoise.fill")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding(.top, 4)
                }
                .padding(20)
                .frame(maxWidth: .infinity)
                .background(Color(.secondarySystemGroupedBackground))
                .cornerRadius(18)

                // Microphone Button
                VStack(spacing: 10) {
                    Button {
                        toggleMic()
                    } label: {
                        ZStack {
                            Circle()
                                .fill(recognizer.isRecording ? Color.red.opacity(0.2) : Color.indigo.opacity(0.15))
                                .frame(width: 106, height: 106)
                                .scaleEffect(recognizer.isRecording ? 1.12 : 1.0)
                                .animation(.easeInOut(duration: 0.6).repeatForever(autoreverses: true), value: recognizer.isRecording)

                            Circle()
                                .fill(recognizer.isRecording ? Color.red : Color.indigo)
                                .frame(width: 82, height: 82)
                                .shadow(color: (recognizer.isRecording ? Color.red : Color.indigo).opacity(0.4), radius: 8, y: 4)

                            Image(systemName: recognizer.isRecording ? "stop.fill" : "mic.fill")
                                .font(.system(size: 32))
                                .foregroundColor(.white)
                        }
                    }

                    Text(recognizer.isRecording ? "Đang nghe... Chạm để dừng và chấm điểm" : "Chạm Micro để bắt đầu nói")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(recognizer.isRecording ? .red : .secondary)
                }

                if !recognizer.recognizedText.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Máy nghe được:")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)
                        Text(recognizer.recognizedText)
                            .font(.body.weight(.medium))
                    }
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(14)
                }

                if let eval = evaluation {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Độ khớp phát âm")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(scoreMessage(eval.accuracyPercent))
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(scoreColor(eval.accuracyPercent))
                        }
                        Spacer()
                        Text("\(eval.accuracyPercent)%")
                            .font(.system(size: 30, weight: .bold, design: .rounded))
                            .foregroundColor(scoreColor(eval.accuracyPercent))
                    }
                    .padding()
                    .background(scoreColor(eval.accuracyPercent).opacity(0.12))
                    .cornerRadius(14)
                }

                if let err = recognizer.errorMessage {
                    Text(err)
                        .font(.caption)
                        .foregroundColor(.red)
                        .multilineTextAlignment(.center)
                }

                HStack(spacing: 12) {
                    Button {
                        currentIndex = max(0, currentIndex - 1)
                        resetCurrent()
                    } label: {
                        Label("Câu trước", systemImage: "chevron.left")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.bordered)

                    Button {
                        currentIndex = (currentIndex + 1) % max(1, promptItems.count)
                        resetCurrent()
                    } label: {
                        Label("Câu tiếp", systemImage: "chevron.right")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding()
        }
        .onDisappear {
            recognizer.stopRecording()
        }
    }

    private func toggleMic() {
        if recognizer.isRecording {
            recognizer.stopRecording()
            let spoken = recognizer.recognizedText.trimmingCharacters(in: .whitespacesAndNewlines)
            if !spoken.isEmpty {
                evaluation = SpeechRecognitionService.evaluate(target: currentItem.target, spoken: spoken)
                appVM.recordSpeakingPractice()
            }
        } else {
            speechService.stop()
            evaluation = nil
            recognizer.startRecording(accent: appVM.settings.voiceAccent)
        }
    }

    private func resetCurrent() {
        recognizer.stopRecording()
        recognizer.recognizedText = ""
        recognizer.errorMessage = nil
        evaluation = nil
    }

    private func highlightedTargetText(_ tokens: [WordMatchToken]) -> Text {
        tokens.enumerated().reduce(Text("")) { partial, pair in
            let prefix = pair.offset == 0 ? Text("") : Text(" ")
            let piece = Text(pair.element.word)
                .foregroundColor(pair.element.isMatched ? .green : .red)
            return partial + prefix + piece
        }
    }

    private func scoreColor(_ percent: Int) -> Color {
        if percent >= 80 { return .green }
        if percent >= 50 { return .orange }
        return .red
    }

    private func scoreMessage(_ percent: Int) -> String {
        if percent >= 85 { return "Tuyệt vời! Phát âm rất rõ." }
        if percent >= 60 { return "Khá tốt! Thử đọc rõ các từ màu đỏ nhé." }
        return "Cố lên! Hãy nghe mẫu chậm rồi thử lại."
    }
}

struct VocabQuizSubView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    @State private var currentWord: VocabWord? = nil
    @State private var options: [VocabWord] = []
    @State private var selectedId: String? = nil
    @State private var score: Int = 0
    @State private var totalAnswered: Int = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                HStack {
                    Label("Đúng: \(score)/\(totalAnswered)", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.green)
                    Spacer()
                    Button("Câu khác") {
                        loadNextQuestion()
                    }
                    .font(.subheadline)
                }

                if let word = currentWord {
                    VStack(spacing: 10) {
                        Text("Chọn nghĩa tiếng Việt đúng:")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(word.english)
                            .font(.system(size: 32, weight: .bold, design: .rounded))
                        Text(word.ipa)
                            .font(.subheadline)
                            .foregroundColor(.indigo)
                        Button {
                            speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                        } label: {
                            Label("Nghe phát âm", systemImage: "speaker.wave.2.fill")
                        }
                        .buttonStyle(.bordered)
                        .controlSize(.small)
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(18)

                    VStack(spacing: 10) {
                        ForEach(options) { option in
                            Button {
                                guard selectedId == nil else { return }
                                selectedId = option.id
                                totalAnswered += 1
                                if option.id == word.id {
                                    score += 1
                                    appVM.recordReview(wordId: word.id, grade: .good)
                                } else {
                                    appVM.recordReview(wordId: word.id, grade: .again)
                                }
                            } label: {
                                HStack {
                                    Text(option.vietnamese)
                                        .font(.body.weight(.medium))
                                        .multilineTextAlignment(.leading)
                                    Spacer()
                                    if let sel = selectedId {
                                        if option.id == word.id {
                                            Image(systemName: "checkmark.circle.fill").foregroundColor(.green)
                                        } else if option.id == sel {
                                            Image(systemName: "xmark.circle.fill").foregroundColor(.red)
                                        }
                                    }
                                }
                                .padding(14)
                                .frame(maxWidth: .infinity)
                                .background(optionBackground(option: option, correct: word))
                                .foregroundColor(.primary)
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if selectedId != nil {
                        VStack(alignment: .leading, spacing: 6) {
                            Text("Ví dụ: \(word.exampleEn)")
                                .font(.subheadline.weight(.medium))
                            Text(word.exampleVi)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)

                        Button {
                            loadNextQuestion()
                        } label: {
                            Text("Câu tiếp theo")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            if currentWord == nil {
                loadNextQuestion()
            }
        }
    }

    private func optionBackground(option: VocabWord, correct: VocabWord) -> Color {
        guard let sel = selectedId else {
            return Color(.secondarySystemGroupedBackground)
        }
        if option.id == correct.id {
            return Color.green.opacity(0.18)
        }
        if option.id == sel {
            return Color.red.opacity(0.18)
        }
        return Color(.secondarySystemGroupedBackground)
    }

    private func loadNextQuestion() {
        let pool = appVM.allWords
        guard pool.count >= 4, let target = pool.randomElement() else { return }
        var distractors = pool.filter { $0.id != target.id }.shuffled().prefix(3)
        var all = Array(distractors)
        all.append(target)
        currentWord = target
        options = all.shuffled()
        selectedId = nil
        speechService.speak(target.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
    }
}

struct DictationSubView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    @State private var currentWord: VocabWord? = nil
    @State private var typedAnswer: String = ""
    @State private var resultState: Bool? = nil
    @State private var showHint: Bool = false

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                if let word = currentWord {
                    VStack(spacing: 14) {
                        Text("Nghe và gõ lại từ tiếng Anh:")
                            .font(.subheadline)
                            .foregroundColor(.secondary)

                        HStack(spacing: 14) {
                            Button {
                                speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                            } label: {
                                Label("Nghe chuẩn", systemImage: "speaker.wave.2.fill")
                            }
                            .buttonStyle(.borderedProminent)

                            Button {
                                speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate, slow: true)
                            } label: {
                                Label("Nghe chậm", systemImage: "tortoise.fill")
                            }
                            .buttonStyle(.bordered)
                        }

                        Text("Gợi ý nghĩa: \(word.vietnamese)")
                            .font(.headline)
                            .foregroundColor(.indigo)

                        if showHint {
                            Text("Bắt đầu bằng: \(word.english.prefix(2))... (\(word.english.count) ký tự)")
                                .font(.caption)
                                .foregroundColor(.orange)
                        }
                    }
                    .padding(22)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(18)

                    TextField("Gõ từ tiếng Anh bạn nghe được...", text: $typedAnswer)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled(true)
                        .padding(14)
                        .background(Color(.secondarySystemGroupedBackground))
                        .cornerRadius(12)

                    HStack(spacing: 12) {
                        Button("Gợi ý") {
                            showHint = true
                        }
                        .buttonStyle(.bordered)

                        Button {
                            checkAnswer(word)
                        } label: {
                            Text("Kiểm tra")
                                .fontWeight(.semibold)
                                .frame(maxWidth: .infinity)
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    }

                    if let isCorrect = resultState {
                        VStack(alignment: .leading, spacing: 6) {
                            Label(
                                isCorrect ? "Chính xác!" : "Chưa đúng. Đáp án là: \(word.english)",
                                systemImage: isCorrect ? "checkmark.circle.fill" : "xmark.circle.fill"
                            )
                            .font(.headline)
                            .foregroundColor(isCorrect ? .green : .red)

                            Text("\(word.ipa) — \(word.exampleEn)")
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background((isCorrect ? Color.green : Color.red).opacity(0.12))
                        .cornerRadius(14)

                        Button {
                            nextWord()
                        } label: {
                            Text("Từ tiếp theo")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 10)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                }
            }
            .padding()
        }
        .onAppear {
            if currentWord == nil {
                nextWord()
            }
        }
    }

    private func checkAnswer(_ word: VocabWord) {
        let user = typedAnswer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let target = word.english.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let ok = (user == target)
        resultState = ok
        appVM.recordReview(wordId: word.id, grade: ok ? .good : .again)
    }

    private func nextWord() {
        currentWord = appVM.allWords.randomElement()
        typedAnswer = ""
        resultState = nil
        showHint = false
        if let w = currentWord {
            speechService.speak(w.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
        }
    }
}
