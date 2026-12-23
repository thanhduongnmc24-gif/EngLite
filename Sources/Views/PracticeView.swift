import SwiftUI

enum PracticeMode: String, CaseIterable, Identifiable {
    case speaking = "Luyện nói"
    case quiz = "Trắc nghiệm"
    case matching = "Ghép cặp"
    case fillBlank = "Điền vào câu"
    case dictation = "Nghe & gõ"

    var id: String { rawValue }

    var icon: String {
        switch self {
        case .speaking: return "mic.fill"
        case .quiz: return "checklist"
        case .matching: return "square.grid.2x2.fill"
        case .fillBlank: return "text.insert"
        case .dictation: return "ear.and.waveform"
        }
    }
}

struct PracticeView: View {
    @State private var selectedMode: PracticeMode = .speaking

    var body: some View {
        NavigationStack {
            VStack(spacing: 10) {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 8) {
                        ForEach(PracticeMode.allCases) { mode in
                            let isSelected = (mode == selectedMode)
                            Button {
                                withAnimation(.easeInOut(duration: 0.15)) {
                                    selectedMode = mode
                                }
                            } label: {
                                Label(mode.rawValue, systemImage: mode.icon)
                                    .font(.subheadline.weight(.semibold))
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 8)
                                    .background(isSelected ? Color.indigo : Color(.secondarySystemGroupedBackground))
                                    .foregroundColor(isSelected ? .white : .primary)
                                    .clipShape(Capsule())
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 4)
                }

                switch selectedMode {
                case .speaking:
                    SpeakingPracticeSubView()
                case .quiz:
                    VocabQuizSubView()
                case .matching:
                    MatchingGameSubView()
                case .fillBlank:
                    FillBlankSubView()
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
        let distractors = pool.filter { $0.id != target.id }.shuffled().prefix(3)
        var all = Array(distractors)
        all.append(target)
        currentWord = target
        options = all.shuffled()
        selectedId = nil
        speechService.speak(target.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
    }
}

struct MatchingGameSubView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    @State private var leftWords: [VocabWord] = []
    @State private var rightWords: [VocabWord] = []
    @State private var selectedLeftId: String? = nil
    @State private var selectedRightId: String? = nil
    @State private var matchedIds: Set<String> = []
    @State private var wrongPair: (String, String)? = nil
    @State private var roundsCompleted: Int = 0
    @State private var mistakesInRound: Int = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                HStack {
                    Label("Vòng xong: \(roundsCompleted)", systemImage: "star.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.indigo)
                    Spacer()
                    Button("Đổi bộ 5 từ") {
                        startNewRound()
                    }
                    .font(.subheadline)
                }

                Text("Chạm 1 từ tiếng Anh bên trái và nghĩa tương ứng bên phải để ghép cặp:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)

                HStack(alignment: .top, spacing: 10) {
                    VStack(spacing: 10) {
                        ForEach(leftWords) { word in
                            let isMatched = matchedIds.contains(word.id)
                            let isSelected = selectedLeftId == word.id
                            let isWrong = wrongPair?.0 == word.id

                            Button {
                                guard !isMatched else { return }
                                selectedLeftId = word.id
                                speechService.speak(word.english, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                                checkMatchIfReady()
                            } label: {
                                VStack(spacing: 2) {
                                    Text(word.english)
                                        .font(.subheadline.weight(.bold))
                                        .multilineTextAlignment(.center)
                                    Text(word.ipa)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, minHeight: 58)
                                .background(cardBackground(isMatched: isMatched, isSelected: isSelected, isWrong: isWrong))
                                .foregroundColor(isMatched ? .green : .primary)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 12)
                                        .stroke(borderColor(isMatched: isMatched, isSelected: isSelected, isWrong: isWrong), lineWidth: 1.5)
                                )
                                .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                            .disabled(isMatched)
                        }
                    }

                    VStack(spacing: 10) {
                        ForEach(rightWords) { word in
                            let isMatched = matchedIds.contains(word.id)
                            let isSelected = selectedRightId == word.id
                            let isWrong = wrongPair?.1 == word.id

                            Button {
                                guard !isMatched else { return }
                                selectedRightId = word.id
                                checkMatchIfReady()
                            } label: {
                                Text(word.vietnamese)
                                    .font(.subheadline.weight(.medium))
                                    .multilineTextAlignment(.center)
                                    .padding(10)
                                    .frame(maxWidth: .infinity, minHeight: 58)
                                    .background(cardBackground(isMatched: isMatched, isSelected: isSelected, isWrong: isWrong))
                                    .foregroundColor(isMatched ? .green : .primary)
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 12)
                                            .stroke(borderColor(isMatched: isMatched, isSelected: isSelected, isWrong: isWrong), lineWidth: 1.5)
                                    )
                                    .cornerRadius(12)
                            }
                            .buttonStyle(.plain)
                            .disabled(isMatched)
                        }
                    }
                }

                if !leftWords.isEmpty && matchedIds.count == leftWords.count {
                    VStack(spacing: 10) {
                        Label(
                            mistakesInRound == 0 ? "Hoàn hảo! Không sai cặp nào!" : "Hoàn thành vòng ghép cặp!",
                            systemImage: "checkmark.seal.fill"
                        )
                        .font(.headline)
                        .foregroundColor(.green)

                        Button {
                            roundsCompleted += 1
                            startNewRound()
                        } label: {
                            Text("Chơi vòng tiếp theo")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                        }
                        .buttonStyle(.borderedProminent)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(14)
                }
            }
            .padding()
        }
        .onAppear {
            if leftWords.isEmpty {
                startNewRound()
            }
        }
    }

    private func startNewRound() {
        let picked = Array(appVM.allWords.shuffled().prefix(5))
        leftWords = picked
        rightWords = picked.shuffled()
        selectedLeftId = nil
        selectedRightId = nil
        matchedIds = []
        wrongPair = nil
        mistakesInRound = 0
    }

    private func checkMatchIfReady() {
        guard let left = selectedLeftId, let right = selectedRightId else { return }
        if left == right {
            matchedIds.insert(left)
            appVM.recordReview(wordId: left, grade: .good)
            selectedLeftId = nil
            selectedRightId = nil
            wrongPair = nil
        } else {
            mistakesInRound += 1
            wrongPair = (left, right)
            appVM.recordReview(wordId: left, grade: .again)
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                wrongPair = nil
                selectedLeftId = nil
                selectedRightId = nil
            }
        }
    }

    private func cardBackground(isMatched: Bool, isSelected: Bool, isWrong: Bool) -> Color {
        if isWrong { return Color.red.opacity(0.18) }
        if isMatched { return Color.green.opacity(0.14) }
        if isSelected { return Color.indigo.opacity(0.16) }
        return Color(.secondarySystemGroupedBackground)
    }

    private func borderColor(isMatched: Bool, isSelected: Bool, isWrong: Bool) -> Color {
        if isWrong { return .red }
        if isMatched { return .green }
        if isSelected { return .indigo }
        return .clear
    }
}

struct FillBlankSubView: View {
    @EnvironmentObject private var appVM: AppViewModel
    @EnvironmentObject private var speechService: SpeechService

    @State private var currentWord: VocabWord? = nil
    @State private var maskedSentence: String = ""
    @State private var options: [VocabWord] = []
    @State private var selectedId: String? = nil
    @State private var score: Int = 0
    @State private var total: Int = 0

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                HStack {
                    Label("Đúng: \(score)/\(total)", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.green)
                    Spacer()
                    Button("Câu khác") {
                        loadNextSentence()
                    }
                    .font(.subheadline)
                }

                if let word = currentWord {
                    VStack(spacing: 12) {
                        Text("Chọn từ đúng để điền vào chỗ trống:")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.secondary)

                        Text(selectedId == nil ? maskedSentence : word.exampleEn)
                            .font(.title3.bold())
                            .multilineTextAlignment(.center)
                            .foregroundColor(selectedId == nil ? .primary : .indigo)

                        Text(word.exampleVi)
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                            .multilineTextAlignment(.center)

                        if selectedId != nil {
                            Button {
                                speechService.speak(word.exampleEn, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                            } label: {
                                Label("Nghe cả câu hoàn chỉnh", systemImage: "speaker.wave.2.fill")
                            }
                            .buttonStyle(.bordered)
                            .controlSize(.small)
                        }
                    }
                    .padding(20)
                    .frame(maxWidth: .infinity)
                    .background(Color(.secondarySystemGroupedBackground))
                    .cornerRadius(18)

                    VStack(spacing: 10) {
                        ForEach(options) { option in
                            Button {
                                guard selectedId == nil else { return }
                                selectedId = option.id
                                total += 1
                                if option.id == word.id {
                                    score += 1
                                    appVM.recordReview(wordId: word.id, grade: .good)
                                } else {
                                    appVM.recordReview(wordId: word.id, grade: .again)
                                }
                                speechService.speak(word.exampleEn, accent: appVM.settings.voiceAccent, rate: appVM.settings.speechRate)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(option.english)
                                            .font(.headline)
                                        if selectedId != nil {
                                            Text("\(option.ipa) • \(option.vietnamese)")
                                                .font(.caption)
                                                .foregroundColor(.secondary)
                                        }
                                    }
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
                                .background(choiceBackground(option: option, correct: word))
                                .foregroundColor(.primary)
                                .cornerRadius(14)
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    if selectedId != nil {
                        Button {
                            loadNextSentence()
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
                loadNextSentence()
            }
        }
    }

    private func choiceBackground(option: VocabWord, correct: VocabWord) -> Color {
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

    private func loadNextSentence() {
        let candidates = appVM.allWords.filter { word in
            word.exampleEn.range(of: word.english, options: .caseInsensitive) != nil
        }
        let pool = candidates.isEmpty ? appVM.allWords : candidates
        guard pool.count >= 4, let target = pool.randomElement() else { return }

        if let range = target.exampleEn.range(of: target.english, options: .caseInsensitive) {
            maskedSentence = target.exampleEn.replacingCharacters(in: range, with: "________")
        } else {
            maskedSentence = "________ — \(target.exampleEn)"
        }

        let distractors = appVM.allWords.filter { $0.id != target.id }.shuffled().prefix(3)
        var all = Array(distractors)
        all.append(target)
        currentWord = target
        options = all.shuffled()
        selectedId = nil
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
                        .submitLabel(.done)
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
        .scrollDismissesKeyboard(.interactively)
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
